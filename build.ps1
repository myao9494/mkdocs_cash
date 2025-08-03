# MkDocsビルド＋キャッシュバスティング自動化スクリプト（PowerShell版）
# 使用方法: .\build.ps1 [オプション]

param(
    [switch]$Hash,           # ファイルハッシュベースのキャッシュバスティング
    [switch]$Verbose,        # 詳細出力
    [switch]$Serve,          # ビルド後にローカルサーバー起動
    [string]$SiteDir = "site", # 出力ディレクトリ
    [switch]$Help            # ヘルプ表示
)

# エラー時に停止
$ErrorActionPreference = "Stop"

# スクリプトの場所を取得
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ScriptDir

# 色付き出力用の関数
function Write-InfoMessage {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor Blue
}

function Write-SuccessMessage {
    param([string]$Message)
    Write-Host "[SUCCESS] $Message" -ForegroundColor Green
}

function Write-ErrorMessage {
    param([string]$Message)
    Write-Host "[ERROR] $Message" -ForegroundColor Red
}

function Write-WarningMessage {
    param([string]$Message)
    Write-Host "[WARNING] $Message" -ForegroundColor Yellow
}

# ヘルプ表示関数
function Show-Help {
    Write-Host "MkDocsビルド＋キャッシュバスティング自動化スクリプト（PowerShell版）" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "使用方法: .\build.ps1 [オプション]" -ForegroundColor White
    Write-Host ""
    Write-Host "オプション:" -ForegroundColor White
    Write-Host "    -Hash           ファイルハッシュベースのキャッシュバスティングを使用" -ForegroundColor Gray
    Write-Host "                    （デフォルト: タイムスタンプベース）" -ForegroundColor Gray
    Write-Host "    -Verbose        詳細出力を有効にする" -ForegroundColor Gray
    Write-Host "    -Serve          ビルド後にローカルサーバーを起動" -ForegroundColor Gray
    Write-Host "    -SiteDir DIR    出力ディレクトリを指定（デフォルト: site）" -ForegroundColor Gray
    Write-Host "    -Help           このヘルプを表示" -ForegroundColor Gray
    Write-Host ""
    Write-Host "例:" -ForegroundColor White
    Write-Host "    .\build.ps1                    # 通常のビルド（タイムスタンプベース）" -ForegroundColor Gray
    Write-Host "    .\build.ps1 -Hash              # ハッシュベースのキャッシュバスティング" -ForegroundColor Gray
    Write-Host "    .\build.ps1 -Serve             # ビルド後にサーバー起動" -ForegroundColor Gray
    Write-Host "    .\build.ps1 -Verbose -Hash     # 詳細出力とハッシュベース" -ForegroundColor Gray
    Write-Host ""
    Write-Host "注意: PowerShellの実行ポリシーが制限されている場合は、" -ForegroundColor Yellow
    Write-Host "      以下のコマンドで実行ポリシーを変更してください：" -ForegroundColor Yellow
    Write-Host "      Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser" -ForegroundColor Yellow
}

# 必要なファイルの存在確認
function Test-Requirements {
    Write-InfoMessage "必要なファイルの確認中..."
    
    if (-not (Test-Path "mkdocs.yml")) {
        Write-ErrorMessage "mkdocs.yml が見つかりません"
        return $false
    }
    
    if (-not (Test-Path "cache_buster.py")) {
        Write-ErrorMessage "cache_buster.py が見つかりません"
        return $false
    }
    
    if (-not (Test-Path "docs")) {
        Write-WarningMessage "docs ディレクトリが見つかりません。作成します..."
        New-Item -ItemType Directory -Path "docs" -Force | Out-Null
    }
    
    Write-SuccessMessage "必要なファイルの確認完了"
    return $true
}

# MkDocsがインストールされているか確認
function Test-MkDocs {
    try {
        $mkdocsVersion = & mkdocs --version 2>&1
        Write-InfoMessage "MkDocsバージョン: $mkdocsVersion"
        return $true
    }
    catch {
        Write-ErrorMessage "MkDocsがインストールされていません"
        Write-InfoMessage "インストール方法: pip install mkdocs mkdocs-material"
        return $false
    }
}

# Pythonコマンドの確認
function Get-PythonCommand {
    $pythonCommands = @("python", "python3", "py")
    
    foreach ($cmd in $pythonCommands) {
        try {
            $version = & $cmd --version 2>&1
            Write-InfoMessage "Pythonバージョン: $version"
            return $cmd
        }
        catch {
            continue
        }
    }
    
    Write-ErrorMessage "Pythonが見つかりません"
    Write-InfoMessage "Pythonをインストールしてください: https://www.python.org/"
    return $null
}

# MkDocsビルド実行
function Invoke-MkDocsBuild {
    Write-InfoMessage "MkDocsビルドを開始..."
    
    try {
        if ($Verbose) {
            & mkdocs build --site-dir $SiteDir --verbose
        } else {
            & mkdocs build --site-dir $SiteDir
        }
        
        if ($LASTEXITCODE -ne 0) {
            throw "MkDocsビルドに失敗しました（終了コード: $LASTEXITCODE）"
        }
        
        Write-SuccessMessage "MkDocsビルドが完了しました"
        return $true
    }
    catch {
        Write-ErrorMessage "MkDocsビルドに失敗しました: $($_.Exception.Message)"
        return $false
    }
}

# キャッシュバスティング実行
function Invoke-CacheBusting {
    param([string]$PythonCmd)
    
    Write-InfoMessage "キャッシュバスティング処理を開始..."
    
    $cacheArgs = @($SiteDir)
    
    if ($Hash) {
        $cacheArgs += "--hash"
    }
    
    if ($Verbose) {
        $cacheArgs += "--verbose"
    }
    
    try {
        & $PythonCmd cache_buster.py @cacheArgs
        
        if ($LASTEXITCODE -ne 0) {
            throw "キャッシュバスティング処理に失敗しました（終了コード: $LASTEXITCODE）"
        }
        
        Write-SuccessMessage "キャッシュバスティング処理が完了しました"
        return $true
    }
    catch {
        Write-ErrorMessage "キャッシュバスティング処理に失敗しました: $($_.Exception.Message)"
        return $false
    }
}

# ローカルサーバー起動
function Start-LocalServer {
    param([string]$PythonCmd)
    
    if ($Serve) {
        Write-InfoMessage "ローカルサーバーを起動します..."
        Write-InfoMessage "ブラウザで http://localhost:8000 にアクセスしてください"
        Write-InfoMessage "サーバーを停止するにはCtrl+Cを押してください"
        Write-Host ""
        
        try {
            & $PythonCmd -m http.server 8000 --directory $SiteDir
        }
        catch {
            Write-ErrorMessage "ローカルサーバーの起動に失敗しました: $($_.Exception.Message)"
        }
    }
}

# ビルド情報の表示
function Show-BuildInfo {
    Write-InfoMessage "=== ビルド設定 ==="
    Write-InfoMessage "出力ディレクトリ: $SiteDir"
    
    if ($Hash) {
        Write-InfoMessage "キャッシュバスティング方式: ハッシュベース"
    } else {
        Write-InfoMessage "キャッシュバスティング方式: タイムスタンプベース"
    }
    
    if ($Verbose) {
        Write-InfoMessage "詳細出力: 有効"
    } else {
        Write-InfoMessage "詳細出力: 無効"
    }
    
    if ($Serve) {
        Write-InfoMessage "サーバー起動: 有効"
    } else {
        Write-InfoMessage "サーバー起動: 無効"
    }
    
    Write-Host ""
}

# ビルド結果の概要を表示
function Show-BuildSummary {
    if (Test-Path $SiteDir) {
        try {
            $files = Get-ChildItem -Path $SiteDir -Recurse -File
            $fileCount = $files.Count
            $totalSize = ($files | Measure-Object -Property Length -Sum).Sum
            
            Write-InfoMessage "生成されたファイル数: $fileCount"
            
            # サイズを人間が読みやすい形式に変換
            if ($totalSize -lt 1KB) {
                $sizeStr = "$totalSize バイト"
            } elseif ($totalSize -lt 1MB) {
                $sizeStr = "{0:N1} KB" -f ($totalSize / 1KB)
            } elseif ($totalSize -lt 1GB) {
                $sizeStr = "{0:N1} MB" -f ($totalSize / 1MB)
            } else {
                $sizeStr = "{0:N1} GB" -f ($totalSize / 1GB)
            }
            
            Write-InfoMessage "総サイズ: $sizeStr"
        }
        catch {
            Write-WarningMessage "ビルド結果の集計中にエラーが発生しました: $($_.Exception.Message)"
        }
    }
}

# PowerShell実行ポリシーの確認
function Test-ExecutionPolicy {
    $policy = Get-ExecutionPolicy
    if ($policy -eq "Restricted") {
        Write-WarningMessage "PowerShellの実行ポリシーが制限されています"
        Write-InfoMessage "以下のコマンドで実行ポリシーを変更してください："
        Write-Host "Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser" -ForegroundColor Yellow
        Write-Host ""
    }
}

# メイン処理
function Main {
    # ヘルプ表示
    if ($Help) {
        Show-Help
        return
    }
    
    Write-InfoMessage "MkDocsキャッシュバスティング対応ビルドを開始します"
    Write-Host ""
    
    # 実行ポリシーの確認
    Test-ExecutionPolicy
    
    # ビルド設定の表示
    Show-BuildInfo
    
    # 必要なファイルの確認
    if (-not (Test-Requirements)) {
        exit 1
    }
    
    # MkDocsの確認
    if (-not (Test-MkDocs)) {
        exit 1
    }
    
    # Pythonコマンドの確認
    $pythonCmd = Get-PythonCommand
    if (-not $pythonCmd) {
        exit 1
    }
    
    Write-Host ""
    
    # MkDocsビルド実行
    if (-not (Invoke-MkDocsBuild)) {
        exit 1
    }
    
    Write-Host ""
    
    # キャッシュバスティング実行
    if (-not (Invoke-CacheBusting -PythonCmd $pythonCmd)) {
        exit 1
    }
    
    Write-Host ""
    Write-SuccessMessage "すべての処理が完了しました！"
    
    # ビルド結果の概要を表示
    Show-BuildSummary
    
    Write-Host ""
    
    # ローカルサーバー起動
    Start-LocalServer -PythonCmd $pythonCmd
}

# エラートラップの設定
trap {
    Write-ErrorMessage "スクリプトの実行中にエラーが発生しました: $($_.Exception.Message)"
    if ($Verbose) {
        Write-Host $_.ScriptStackTrace -ForegroundColor Red
    }
    exit 1
}

# メイン処理の実行
Main