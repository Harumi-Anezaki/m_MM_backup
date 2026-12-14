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

:: --- エラーログ出力先（異常時のみ追記・Git管理外） ---
set "ERROR_LOG_FILE=%~dp0error.log"

:: --- ローカル設定ファイルの読み込み（Git管理外） ---
if exist "%~dp0config.local.bat" call "%~dp0config.local.bat"
if exist "%~dp0%~n0.local.bat" call "%~dp0%~n0.local.bat"


:: =====================================================
:: 処理本体
:: =====================================================

set "SCRIPT_NAME=%~nx0"
set "HAS_ERROR=0"

echo --- 統合バックアップ処理を開始します ---
echo.

:: コピー元フォルダの存在を確認（パス内の括弧で構文エラーにならないようラベル分岐）
if exist "%SOURCE_DIR%" goto :SourceFound
echo エラー: コピー元フォルダが見つかりません。
echo %SOURCE_DIR%
echo エラーログ出力先: %ERROR_LOG_FILE%
call :WriteErrorHeader "コピー元フォルダが見つかりません" "%SOURCE_DIR%"
timeout /t 5 > nul 2>nul
exit /b 1

:SourceFound
echo コピー元: %SOURCE_DIR%
echo.

:: --- バックアップ処理 1 を実行 ---
echo [バックアップ 1 を開始します]
call :DoBackup "%BACKUP_BASE_DIR_1%" "%KEEP_COUNT_1%"
if errorlevel 1 (
    set "HAS_ERROR=1"
    echo [バックアップ 1 でエラーが発生しました]
) else (
    echo [バックアップ 1 が完了しました]
)
echo.

:: --- バックアップ処理 2 を実行 ---
echo [バックアップ 2 を開始します]
call :DoBackup "%BACKUP_BASE_DIR_2%" "%KEEP_COUNT_2%"
if errorlevel 1 (
    set "HAS_ERROR=1"
    echo [バックアップ 2 でエラーが発生しました]
) else (
    echo [バックアップ 2 が完了しました]
)
echo.

if not "%HAS_ERROR%"=="1" goto :AllSuccess
echo --- 処理が完了しましたが、エラーが発生しました（ログ: %ERROR_LOG_FILE%） ---
timeout /t 5 > nul 2>nul
exit /b 1

:AllSuccess
echo --- 全ての処理が完了しました ---
timeout /t 3 > nul 2>nul
exit /b 0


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
    set "ROBO_TMP=%TEMP%\mm_backup_robo_%RANDOM%_%RANDOM%.tmp"

    echo   ファイルをコピーしています...
    robocopy "%SOURCE_DIR%" "%DEST_DIR%" /E /R:1 /W:1 /NFL /NDL /NJH /NJS /nc /ns /np > "%ROBO_TMP%" 2>&1
    set "ROBO_EXIT=%ERRORLEVEL%"

    if %ROBO_EXIT% lss 8 goto :CopySuccess
    echo   エラー: コピー中に失敗が発生しました (robocopy 終了コード: %ROBO_EXIT%)。
    echo   既存バックアップ保護のため古い世代の削除をスキップし、エラーログを記録します。
    echo   ログ出力先: %ERROR_LOG_FILE%
    echo.
    call :WriteErrorHeader "robocopy コピー失敗 (終了コード: %ROBO_EXIT%)" "%DEST_DIR%" "%ROBO_TMP%"
    del /q "%ROBO_TMP%" 2>nul
    endlocal
    exit /b 1

:CopySuccess
    del /q "%ROBO_TMP%" 2>nul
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
    exit /b 0


:: =====================================================
:: エラーログ追記サブルーチン
:: =====================================================
:WriteErrorHeader
    setlocal
    set "ERR_REASON=%~1"
    set "ERR_TARGET=%~2"
    set "ERR_DETAIL_FILE=%~3"
    set "LOG_TIME=%time: =0%"
    set "LOG_STAMP=%date% %LOG_TIME:~0,8%"

    >> "%ERROR_LOG_FILE%" echo =====================================================
    >> "%ERROR_LOG_FILE%" echo [%LOG_STAMP%] [%SCRIPT_NAME%] %ERR_REASON%
    >> "%ERROR_LOG_FILE%" echo   コピー元: %SOURCE_DIR%
    >> "%ERROR_LOG_FILE%" echo   対象パス: %ERR_TARGET%
    if not "%ERR_DETAIL_FILE%"=="" if exist "%ERR_DETAIL_FILE%" type "%ERR_DETAIL_FILE%" >> "%ERROR_LOG_FILE%"
    >> "%ERROR_LOG_FILE%" echo.

    endlocal
    exit /b 0
