[English](README.md) | [日本語](README.ja.md) | [简体中文](README.zh-CN.md)

# miMind Dual-Generation Backup (`m_MM_backup`)

Windows 版マインドマップアプリ **miMind** のデータを、ローカル保存先とクラウド同期フォルダ（OneDrive）の2系統へ一括バックアップし、世代管理（古いバックアップの自動削除）を行うバッチツールです。

## 主な機能

- **2系統の同時バックアップ**：1回の実行でローカル保存先（バックアップ1）と OneDrive（バックアップ2）の両方へ `YYYYMMDD_HHMMSS` 形式のタイムスタンプ付きフォルダを作成してコピーします。
- **独立した世代ローテーション**：保存先ごとに保持する世代数を個別に設定でき（既定：ローカル `10` 世代、OneDrive `1` 世代）、上限を超えた古い世代フォルダを自動削除します。
- **環境変数＋ローカル設定分離**：標準環境変数（`%APPDATA%` / `%OneDrive%` / `%USERPROFILE%`）で動作し、PC固有の保存先パスは Git 管理外の `config.local.bat` または `<スクリプト名>.local.bat` で安全に上書きできます。
- **文字化け防止（UTF-8 対応）**：UTF-8（BOMなし・CRLF）と `chcp 65001` を採用しており、モダンエディタでの編集時にも Windows コマンドプロンプト実行時にも日本語が文字化けしません。

## 動作環境・前提条件

- **OS**：Windows 10 / Windows 11（標準の `cmd.exe` および `robocopy` を使用）
- **対象アプリ**：デスクトップ版 miMind（標準保存先 `%APPDATA%\CryptoBees\miMind\Maps`）
- **日付形式**：Windows の短い日付形式が `YYYY/MM/DD` であること

## セットアップ／起動方法

1. リポジトリを任意のフォルダに配置します。
2. 保存先パスや保持世代数を変更したい場合は、`config.local.example.bat` をコピーして `config.local.bat`（全スクリプト共通）または `AHMM用.local.bat` / `AH管理用.local.bat`（スクリプト別）を作成し、パスを編集します。

```bat
copy config.local.example.bat config.local.bat
```

3. 用途に応じたバッチファイル（`AHMM用.bat` または `AH管理用.bat`）をダブルクリック、またはタスクスケジューラから実行します（完了後3秒で自動的にウィンドウが閉じます）。

## 設定項目

| 変数名 | 既定値 | 説明 |
| :--- | :--- | :--- |
| `SOURCE_DIR` | `%APPDATA%\CryptoBees\miMind\Maps` | コピー元の miMind マップフォルダ |
| `BACKUP_BASE_DIR_1` | `%USERPROFILE%\Backup\MM` | バックアップ先 1（ローカル保存用専用フォルダ） |
| `KEEP_COUNT_1` | `10` | バックアップ先 1 で保持する最新世代数 |
| `BACKUP_BASE_DIR_2` | `%OneDrive%\MM`（未定義時は `%USERPROFILE%\OneDrive\MM`） | バックアップ先 2（OneDrive 同期用専用フォルダ） |
| `KEEP_COUNT_2` | `1` | バックアップ先 2 で保持する最新世代数 |

設定の読み込み優先順位は以下の通りです（後に読み込まれた設定で上書きされます）：

- バッチファイル内の既定値
- `config.local.bat`（存在する場合・Git 管理外）
- `<スクリプト名>.local.bat`（`AHMM用.local.bat` または `AH管理用.local.bat`、存在する場合・Git 管理外）

## 注意事項・制限事項

- **バックアップ先には必ず専用フォルダを指定してください**：世代削除処理はバックアップ先フォルダ直下のサブフォルダを名前降順で判定して古いものを削除（`rd /s /q`）します。他の用途のフォルダが混在する親フォルダを直接指定しないでください。
- **パス末尾の `\` は不要です**：`config.local.bat` 等でパスを指定する際、末尾にバックスラッシュ（`\`）を付けないでください（例：`D:\Backup\MM`）。
- **文字コード・改行コードの維持**：`.bat` ファイルを編集して保存する際は、必ず **UTF-8（BOMなし）＋ CRLF** を維持してください。
