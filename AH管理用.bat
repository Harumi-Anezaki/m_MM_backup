@echo off
setlocal
chcp 65001 > nul
:: UTF-8 (BOMなし / CRLF) 環境向けに文字コードを設定

:: =====================================================
:: 設定項目（既定値）
:: ※PC固有のパスは config.local.bat または AH管理用.local.bat で上書き可能
:: =====================================================

:: [共通] コピー元のフォルダ
set "SOURCE_DIR=%APPDATA%\CryptoBees\miMind\Maps"

:: --- バックアップ先 1 の設定 ---
set "BACKUP_BASE_DIR_1=%USERPROFILE%\Backup\MM"
set "KEEP_COUNT_1=10"

:: --- バックアップ先 2 の設定 ---
if defined OneDrive (
    set "BACKUP_BASE_DIR_2=%OneDrive%\MM"
) else (
    set "BACKUP_BASE_DIR_2=%USERPROFILE%\OneDrive\MM"
)
set "KEEP_COUNT_2=1"

:: --- ローカル設定ファイルの読み込み（Git管理外） ---
if exist "%~dp0config.local.bat" call "%~dp0config.local.bat"
if exist "%~dp0%~n0.local.bat" call "%~dp0%~n0.local.bat"


:: =====================================================
:: 処理本体
:: =====================================================

echo --- 統合バックアップ処理を開始します ---
echo.

:: コピー元フォルダの存在を確認
if not exist "%SOURCE_DIR%" (
    echo エラー: コピー元フォルダが見つかりません。
    echo %SOURCE_DIR%
    pause
    exit /b
)
echo コピー元: %SOURCE_DIR%
echo.

:: --- バックアップ処理 1 を実行 ---
echo [バックアップ 1 を開始します]
call :DoBackup "%BACKUP_BASE_DIR_1%" "%KEEP_COUNT_1%"
echo [バックアップ 1 が完了しました]
echo.

:: --- バックアップ処理 2 を実行 ---
echo [バックアップ 2 を開始します]
call :DoBackup "%BACKUP_BASE_DIR_2%" "%KEEP_COUNT_2%"
echo [バックアップ 2 が完了しました]
echo.

echo --- 全ての処理が完了しました ---
timeout /t 3 > nul
goto :EOF


:: =====================================================
:: バックアップ実行サブルーチン
:: =====================================================
:DoBackup
    setlocal
    set "TARGET_BACKUP_DIR=%~1"
    set "TARGET_KEEP_COUNT=%~2"

    echo   バックアップ先: %TARGET_BACKUP_DIR%
    echo   保持する世代数: %TARGET_KEEP_COUNT%
    echo.

    :: 1. タイムスタンプ付きでバックアップを作成
    set "DATETIME=%date:/=%_%time: =0%"
    set "DATETIME=%DATETIME:~0,8%_%DATETIME:~9,2%%DATETIME:~12,2%%DATETIME:~15,2%"
    set "DEST_DIR=%TARGET_BACKUP_DIR%\%DATETIME%"

    echo   ファイルをコピーしています...
    robocopy "%SOURCE_DIR%" "%DEST_DIR%" /E /R:1 /W:1 /NFL /NDL /NJH /NJS /nc /ns /np > nul
    echo   バックアップを作成しました: %DEST_DIR%
    echo.

    :: 2. 古いバックアップを削除
    echo   古いバックアップを削除しています...
    pushd "%TARGET_BACKUP_DIR%" 2>nul || (
        echo   バックアップ先フォルダが存在しないため、削除処理はスキップします。
        goto :EndSub
    )

    for /f "skip=%TARGET_KEEP_COUNT% tokens=*" %%i in ('dir /b /ad /o-n') do (
        echo     - 削除対象: %%i
        rd /s /q "%%i"
    )

    popd

:EndSub
    endlocal
    goto :EOF
