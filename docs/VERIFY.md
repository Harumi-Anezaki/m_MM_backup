# VERIFY.md — 検証・スモークテスト手順

## 1. 静的チェック（コミット前必須）

### 1.1 シークレットスキャン
リポジトリルートで以下を実行し、ハードコードされたシークレットが検出されないことを確認します。

```powershell
python "$HOME/.gemini/config/scripts/check_secrets.py" --all
```

### 1.2 個人パス・文字コード・改行コード検査
Git 管理対象ファイルに個人ユーザーパスが含まれておらず、かつ `.bat` が **UTF-8（BOMなし）＋ CRLF** であることを確認します。

```powershell
# 1. Git追跡対象候補に Users\ 直書きがないことを確認（出力ゼロが正常）
git status --porcelain
Select-String -Path .\AHMM用.bat, .\AH管理用.bat, .\config.local.example.bat, .\AGENTS.md, .\README*.md, .\docs\*.md -Pattern 'C:\\Users\\'

# 2. 全 .bat が BOMなし UTF-8 かつ裸の LF が 0 件であることを確認
$utf8Strict = New-Object System.Text.UTF8Encoding($false, $true)
Get-ChildItem *.bat | ForEach-Object {
    $b = [System.IO.File]::ReadAllBytes($_.FullName)
    [void]$utf8Strict.GetString($b)
    $hasBom = ($b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF)
    $bareLf = ([regex]::Matches([System.Text.Encoding]::UTF8.GetString($b), "(?<!`r)`n")).Count
    "$($_.Name): ValidUTF8=True, HasBOM=$hasBom, BareLF=$bareLf"
}
```

---

## 2. 非破壊スモークテスト手順（本番データを汚さない検証）

本番の miMind フォルダや OneDrive を変更せずに、一時フォルダ上でバックアップ作成と世代削除（ローテーション）が正常に動作することを検証する手順です。

```powershell
# 1. 一時検証フォルダの作成
$testRoot = Join-Path $env:TEMP "mm_backup_smoke_test"
Remove-Item -Recurse -Force $testRoot -ErrorAction SilentlyContinue
$src = Join-Path $testRoot "Maps"
$bu1 = Join-Path $testRoot "BU1"
$bu2 = Join-Path $testRoot "BU2"
New-Item -ItemType Directory -Force -Path $src, $bu1, $bu2 | Out-Null
Set-Content -Path (Join-Path $src "sample.mm") -Value "dummy-mindmap" -Encoding UTF8

# 2. 古いダミー世代フォルダを事前作成（BU1に2件、BU2に2件）
New-Item -ItemType Directory -Force -Path (Join-Path $bu1 "20200101_000001"), (Join-Path $bu1 "20200102_000001") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $bu2 "20200101_000001"), (Join-Path $bu2 "20200102_000001") | Out-Null

# 3. バッチを一時フォルダへコピーし、テスト用ローカル設定（KEEP_COUNT_1=2, KEEP_COUNT_2=1）で実行
Copy-Item .\AH管理用.bat (Join-Path $testRoot "AH管理用.bat")
@"
set "SOURCE_DIR=$src"
set "BACKUP_BASE_DIR_1=$bu1"
set "KEEP_COUNT_1=2"
set "BACKUP_BASE_DIR_2=$bu2"
set "KEEP_COUNT_2=1"
"@ | Set-Content -Path (Join-Path $testRoot "config.local.bat") -Encoding UTF8

cmd.exe /c "`"$(Join-Path $testRoot 'AH管理用.bat')`""

# 4. 正常系結果確認（BU1 が最新2世代、BU2 が最新1世代、error.log 未生成、終了コード 0）
Write-Output "ExitCode (expected 0): $LASTEXITCODE"
Write-Output "BU1 count (expected 2): $((Get-ChildItem $bu1 -Directory).Count)"
Write-Output "BU2 count (expected 1): $((Get-ChildItem $bu2 -Directory).Count)"
Write-Output "ErrorLog exists (expected False): $(Test-Path (Join-Path $testRoot 'error.log'))"

# 5. 異常系確認（存在しないコピー元を指定した際、error.log に記録され終了コード 1 が返ること）
@"
set "SOURCE_DIR=$testRoot\NonExistentMaps"
set "BACKUP_BASE_DIR_1=$bu1"
set "BACKUP_BASE_DIR_2=$bu2"
"@ | Set-Content -Path (Join-Path $testRoot "config.local.bat") -Encoding UTF8
cmd.exe /c "`"$(Join-Path $testRoot 'AH管理用.bat')`""
Write-Output "Error ExitCode (expected 1): $LASTEXITCODE"
Write-Output "ErrorLog exists (expected True): $(Test-Path (Join-Path $testRoot 'error.log'))"
Get-Content (Join-Path $testRoot "error.log") -Encoding UTF8

# 6. 後片付け
Remove-Item -Recurse -Force $testRoot
```

### 期待される合格基準
- コンソールの日本語メッセージおよび異常時の `error.log` が文字化けせず UTF-8 で出力されること。
- 正常時は終了コード `0` が返り、`error.log` が生成されず、`BU1` が `2` 件・`BU2` が `1` 件にローテーションされ、最新世代に `sample.mm` がコピーされていること。
- 異常時は終了コード `1` が返り、キー入力待ち（`pause`）で停止せず、`error.log` に発生日時・スクリプト名・エラー内容が追記され、既存のバックアップ世代が削除されないこと。
