@echo off
:: MkDocsビルド＋キャッシュバスティング自動化スクリプト（Windows版）
:: 使用方法: build.bat [オプション]

setlocal enabledelayedexpansion

:: デフォルト設定
set USE_HASH=false
set VERBOSE=false
set SERVE=false
set SITE_DIR=site
set PYTHON_CMD=python

:: 色付き出力のための設定
set ESC=

:: スクリプトの場所を取得
set SCRIPT_DIR=%~dp0
cd /d "%SCRIPT_DIR%"

:: コマンドライン引数の解析
:parse_args
if "%~1"=="" goto :start_build
if /i "%~1"=="-h" goto :show_help
if /i "%~1"=="--help" goto :show_help
if /i "%~1"=="-v" (
    set VERBOSE=true
    shift
    goto :parse_args
)
if /i "%~1"=="--verbose" (
    set VERBOSE=true
    shift
    goto :parse_args
)
if /i "%~1"=="--hash" (
    set USE_HASH=true
    shift
    goto :parse_args
)
if /i "%~1"=="--serve" (
    set SERVE=true
    shift
    goto :parse_args
)
if /i "%~1"=="--site-dir" (
    set SITE_DIR=%~2
    shift
    shift
    goto :parse_args
)
echo 不明なオプション: %~1
echo ヘルプを表示するには: build.bat --help
exit /b 1

:show_help
echo MkDocsビルド＋キャッシュバスティング自動化スクリプト（Windows版）
echo.
echo 使用方法: %~nx0 [オプション]
echo.
echo オプション:
echo     -h, --help      このヘルプを表示
echo     -v, --verbose   詳細出力を有効にする
echo     --hash          ファイルハッシュベースのキャッシュバスティングを使用
echo                     （デフォルト: タイムスタンプベース）
echo     --serve         ビルド後にローカルサーバーを起動
echo     --site-dir DIR  出力ディレクトリを指定（デフォルト: site）
echo.
echo 例:
echo     %~nx0                    # 通常のビルド（タイムスタンプベース）
echo     %~nx0 --hash             # ハッシュベースのキャッシュバスティング
echo     %~nx0 --serve            # ビルド後にサーバー起動
echo     %~nx0 --verbose --hash   # 詳細出力とハッシュベース
goto :eof

:start_build
echo [INFO] MkDocsキャッシュバスティング対応ビルドを開始します
echo.

:: ビルド設定の表示
call :show_build_info

:: 必要なファイルの確認
call :check_requirements
if errorlevel 1 exit /b 1

:: MkDocsの確認
call :check_mkdocs
if errorlevel 1 exit /b 1

:: Pythonコマンドの確認
call :check_python
if errorlevel 1 exit /b 1

echo.

:: MkDocsビルド実行
call :run_mkdocs_build
if errorlevel 1 exit /b 1

echo.

:: キャッシュバスティング実行
call :run_cache_busting
if errorlevel 1 exit /b 1

echo.
echo [SUCCESS] すべての処理が完了しました！

:: ビルド結果の概要を表示
call :show_build_summary

echo.

:: ローカルサーバー起動
if "%SERVE%"=="true" call :start_server

goto :eof

:show_build_info
echo [INFO] === ビルド設定 ===
echo [INFO] 出力ディレクトリ: %SITE_DIR%
if "%USE_HASH%"=="true" (
    echo [INFO] キャッシュバスティング方式: ハッシュベース
) else (
    echo [INFO] キャッシュバスティング方式: タイムスタンプベース
)
if "%VERBOSE%"=="true" (
    echo [INFO] 詳細出力: 有効
) else (
    echo [INFO] 詳細出力: 無効
)
if "%SERVE%"=="true" (
    echo [INFO] サーバー起動: 有効
) else (
    echo [INFO] サーバー起動: 無効
)
echo.
goto :eof

:check_requirements
echo [INFO] 必要なファイルの確認中...

if not exist "mkdocs.yml" (
    echo [ERROR] mkdocs.yml が見つかりません
    exit /b 1
)

if not exist "cache_buster.py" (
    echo [ERROR] cache_buster.py が見つかりません
    exit /b 1
)

if not exist "docs" (
    echo [WARNING] docs ディレクトリが見つかりません。作成します...
    mkdir docs
)

echo [SUCCESS] 必要なファイルの確認完了
goto :eof

:check_mkdocs
mkdocs --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] MkDocsがインストールされていません
    echo [INFO] インストール方法: pip install mkdocs mkdocs-material
    exit /b 1
)

for /f "tokens=*" %%i in ('mkdocs --version 2^>^&1') do (
    echo [INFO] MkDocsバージョン: %%i
)
goto :eof

:check_python
:: Pythonコマンドの確認（python, python3, py の順で試す）
python --version >nul 2>&1
if not errorlevel 1 (
    set PYTHON_CMD=python
    goto :python_found
)

python3 --version >nul 2>&1
if not errorlevel 1 (
    set PYTHON_CMD=python3
    goto :python_found
)

py --version >nul 2>&1
if not errorlevel 1 (
    set PYTHON_CMD=py
    goto :python_found
)

echo [ERROR] Pythonが見つかりません
echo [INFO] Pythonをインストールしてください: https://www.python.org/
exit /b 1

:python_found
for /f "tokens=*" %%i in ('%PYTHON_CMD% --version 2^>^&1') do (
    echo [INFO] Pythonバージョン: %%i
)
goto :eof

:run_mkdocs_build
echo [INFO] MkDocsビルドを開始...

if "%VERBOSE%"=="true" (
    mkdocs build --site-dir "%SITE_DIR%" --verbose
) else (
    mkdocs build --site-dir "%SITE_DIR%"
)

if errorlevel 1 (
    echo [ERROR] MkDocsビルドに失敗しました
    exit /b 1
)

echo [SUCCESS] MkDocsビルドが完了しました
goto :eof

:run_cache_busting
echo [INFO] キャッシュバスティング処理を開始...

set CACHE_ARGS="%SITE_DIR%"

if "%USE_HASH%"=="true" (
    set CACHE_ARGS=!CACHE_ARGS! --hash
)

if "%VERBOSE%"=="true" (
    set CACHE_ARGS=!CACHE_ARGS! --verbose
)

%PYTHON_CMD% cache_buster.py !CACHE_ARGS!

if errorlevel 1 (
    echo [ERROR] キャッシュバスティング処理に失敗しました
    exit /b 1
)

echo [SUCCESS] キャッシュバスティング処理が完了しました
goto :eof

:show_build_summary
if exist "%SITE_DIR%" (
    :: ファイル数の計算（Windows版）
    set file_count=0
    for /f %%a in ('dir /s /a-d "%SITE_DIR%" 2^>nul ^| find " ファイル" ^| find /v "個のディレクトリ"') do (
        for %%b in (%%a) do set /a file_count=%%b
    )
    
    :: ディレクトリサイズの計算
    for /f "tokens=3" %%a in ('dir /s "%SITE_DIR%" 2^>nul ^| findstr /c:" バイト"') do set dir_size=%%a
    
    echo [INFO] 生成されたファイル数: !file_count!
    if defined dir_size echo [INFO] 総サイズ: !dir_size! バイト
)
goto :eof

:start_server
echo [INFO] ローカルサーバーを起動します...
echo [INFO] ブラウザで http://localhost:8000 にアクセスしてください
echo [INFO] サーバーを停止するにはCtrl+Cを押してください
echo.

%PYTHON_CMD% -m http.server 8000 --directory "%SITE_DIR%"
goto :eof