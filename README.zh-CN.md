[English](README.md) | [日本語](README.ja.md) | [简体中文](README.zh-CN.md)

# miMind Dual-Generation Backup (`m_MM_backup`)

一款适用于 Windows 版思维导图应用 **miMind** 的轻量级批处理备份工具，可将数据同时备份至本地存储目录与云端同步目录（OneDrive），并自动按保留代数清理旧备份。

## 主要功能

- **双路径同步备份**：单次运行即可同时在本地目录（备份 1）与 OneDrive（备份 2）下创建 `YYYYMMDD_HHMMSS` 时间戳文件夹并完成复制。
- **独立的世代轮替管理**：支持为不同备份目标分别设置保留代数（默认：本地保留 `10` 代，OneDrive 保留最新 `1` 代），自动删除超出上限的旧世代文件夹。
- **支持任务计划程序与错误日志记录**：正常完成时不生成多余日志并以退出码 `0` 结束；仅在复制失败（`robocopy` 退出码 `8` 及以上或源目录不存在）时向 `error.log` 追加时间戳与详细错误信息、跳过旧备份清理以保护既有数据，并返回退出码 `1`（无人值守运行时不会卡死等待按键）。
- **环境变量与本地配置分离**：默认基于 Windows 标准环境变量（`%APPDATA%` / `%OneDrive%` / `%USERPROFILE%`）运行，设备专属路径可通过 Git 忽略的 `config.local.bat` 或 `<脚本名>.local.bat` 安全覆盖。
- **无乱码 UTF-8 批处理**：采用 UTF-8（无 BOM + CRLF）编码并配合 `chcp 65001`，在现代代码编辑器与 Windows 命令提示符中均不会出现文本乱码。

## 运行环境与前提条件

- **操作系统**：Windows 10 / Windows 11（使用系统内置的 `cmd.exe` 与 `robocopy`）
- **目标应用**：Windows 桌面版 miMind（默认数据目录 `%APPDATA%\CryptoBees\miMind\Maps`）
- **日期格式**：Windows 短日期格式需为 `YYYY/MM/DD`

## 安装与使用方法

1. 将本仓库放置于本地任意目录中。
2. 如需自定义备份路径或保留代数，可将 `config.local.example.bat` 复制为 `config.local.bat`（所有脚本共用）或 `AHMM用.local.bat` / `AH管理用.local.bat`（单脚本专属）并修改其中的变量。

```bat
copy config.local.example.bat config.local.bat
```

3. 双击对应环境的批处理文件（`AHMM用.bat` 或 `AH管理用.bat`），或在 Windows 任务计划程序中配置定时运行（正常完成时 3 秒后自动关闭窗口；发生异常时会在脚本同级目录的 `error.log` 中记录错误详情）。

## 配置项

| 变量名 | 默认值 | 说明 |
| :--- | :--- | :--- |
| `SOURCE_DIR` | `%APPDATA%\CryptoBees\miMind\Maps` | miMind 源数据文件夹路径 |
| `BACKUP_BASE_DIR_1` | `%USERPROFILE%\Backup\MM` | 备份目标 1（本地备份专用文件夹） |
| `KEEP_COUNT_1` | `10` | 备份目标 1 保留的最新世代数量 |
| `BACKUP_BASE_DIR_2` | `%OneDrive%\MM`（未定义时回退至 `%USERPROFILE%\OneDrive\MM`） | 备份目标 2（OneDrive 同步专用文件夹） |
| `KEEP_COUNT_2` | `1` | 备份目标 2 保留的最新世代数量 |
| `ERROR_LOG_FILE` | `%~dp0error.log` | 仅在发生错误时追加写入的日志文件路径（不受 Git 版本追踪） |

配置读取与覆盖优先级如下（后加载的配置覆盖前面的默认值）：

- 批处理脚本内置默认值
- `config.local.bat`（若存在，不受 Git 版本追踪）
- `<脚本名>.local.bat`（`AHMM用.local.bat` 或 `AH管理用.local.bat`，若存在，不受 Git 版本追踪）

## 注意事项与限制

- **请务必为备份目标指定专用空文件夹**：世代清理逻辑会将备份目标目录下的所有子文件夹按名称倒序排列并删除超出保留数的旧文件夹（`rd /s /q`），请勿直接指向包含其他无关文件夹的父目录。
- **路径末尾无需添加 `\`**：在 `config.local.bat` 等文件中设置路径时，请勿在末尾添加反斜杠 `\`（例如：`D:\Backup\MM`）。
- **保持编码与换行符格式**：编辑并保存 `.bat` 文件时，请务必保持 **UTF-8（无 BOM）+ CRLF** 格式。
