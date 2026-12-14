:: =====================================================
:: ローカル設定テンプレート（UTF-8 BOMなし / CRLF）
:: =====================================================
:: 使い方:
::   1. 全スクリプト共通で上書きする場合: このファイルを config.local.bat にコピーして編集
::   2. スクリプト別に上書きする場合:     AHMM用.local.bat または AH管理用.local.bat としてコピーして編集
:: ※ *.local.bat は .gitignore により Git 管理対象外となります。
:: ※ パス末尾に「\」は付けないでください。

:: set "SOURCE_DIR=%APPDATA%\CryptoBees\miMind\Maps"
:: set "BACKUP_BASE_DIR_1=D:\Backup\MM"
:: set "KEEP_COUNT_1=10"
:: set "BACKUP_BASE_DIR_2=%OneDrive%\MM"
:: set "KEEP_COUNT_2=1"
:: set "ERROR_LOG_FILE=%~dp0error.log"
