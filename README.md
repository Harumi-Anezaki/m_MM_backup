[English](README.md) | [日本語](README.ja.md) | [简体中文](README.zh-CN.md)

# miMind Dual-Generation Backup (`m_MM_backup`)

A lightweight Windows batch utility that backs up **miMind** mind map data simultaneously to a local backup directory and a cloud-synced folder (OneDrive), with automatic generation retention and rotation.

## Features

- **Dual-Destination Backup**: Copies mind map data into timestamped folders (`YYYYMMDD_HHMMSS`) across both a local directory (Backup 1) and OneDrive (Backup 2) in a single run.
- **Independent Generation Rotation**: Maintains separate retention counts per destination (default: `10` generations locally, `1` latest generation on OneDrive) and automatically removes older backup folders.
- **Task Scheduler Friendly & Error Logging**: Exits silently with code `0` on normal runs without creating clutter logs; when a failure occurs (`robocopy` exit code `8+` or missing source directory), appends timestamped details to `error.log`, skips deleting existing backup generations, and returns exit code `1` without hanging unattended schedules.
- **Environment Variables & Local Config Separation**: Works out of the box using standard Windows environment variables (`%APPDATA%` / `%OneDrive%` / `%USERPROFILE%`), while machine-specific paths can be safely overridden via Git-ignored `config.local.bat` or `<script-name>.local.bat`.
- **Mojibake-Free UTF-8 Batch Scripts**: Encoded in UTF-8 (without BOM, CRLF) with `chcp 65001`, ensuring clean Japanese text both in modern code editors and during Windows Command Prompt execution.

## Requirements

- **OS**: Windows 10 / Windows 11 (uses built-in `cmd.exe` and `robocopy`)
- **Target Application**: miMind for Windows Desktop (default data folder `%APPDATA%\CryptoBees\miMind\Maps`)
- **Date Format**: Windows short date format configured as `YYYY/MM/DD`

## Installation & Usage

1. Place this repository in any folder on your Windows PC.
2. To customize backup paths or retention counts, copy `config.local.example.bat` to `config.local.bat` (shared across scripts) or `AHMM用.local.bat` / `AH管理用.local.bat` (per-script) and edit the variables.

```bat
copy config.local.example.bat config.local.bat
```

3. Double-click the batch script for your environment (`AHMM用.bat` or `AH管理用.bat`) or register it in Windows Task Scheduler (closes automatically after 3 seconds on success, and records failure details in `error.log` next to the script if an error occurs).

## Configuration

| Variable | Default Value | Description |
| :--- | :--- | :--- |
| `SOURCE_DIR` | `%APPDATA%\CryptoBees\miMind\Maps` | Source miMind maps directory |
| `BACKUP_BASE_DIR_1` | `%USERPROFILE%\Backup\MM` | Backup destination 1 (dedicated local backup folder) |
| `KEEP_COUNT_1` | `10` | Number of latest generations retained in Backup 1 |
| `BACKUP_BASE_DIR_2` | `%OneDrive%\MM` (falls back to `%USERPROFILE%\OneDrive\MM`) | Backup destination 2 (dedicated OneDrive folder) |
| `KEEP_COUNT_2` | `1` | Number of latest generations retained in Backup 2 |
| `ERROR_LOG_FILE` | `%~dp0error.log` | Error log file path appended only when an error occurs (excluded from Git) |

Configuration values are loaded and overridden in the following order (later files take precedence):

- Built-in defaults inside the batch script
- `config.local.bat` (if present; excluded from Git)
- `<script-name>.local.bat` (`AHMM用.local.bat` or `AH管理用.local.bat`, if present; excluded from Git)

## Notes & Limitations

- **Always use dedicated backup directories**: Generation pruning sorts all subdirectories inside each target backup folder in reverse alphabetical order and deletes older directories (`rd /s /q`). Never point a backup destination directly to a shared parent folder containing unrelated subdirectories.
- **Omit trailing backslashes**: Do not add a trailing backslash (`\`) when setting directory paths in `config.local.bat` (e.g., use `D:\Backup\MM`).
- **Preserve encoding and line endings**: When editing `.bat` files, always save them as **UTF-8 without BOM** with **CRLF** line endings.
