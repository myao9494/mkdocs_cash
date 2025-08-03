# Windows環境セットアップガイド

## 概要

このガイドでは、WindowsでMkDocsキャッシュ制御対応プロジェクトをセットアップする方法を詳しく説明します。

## 前提条件

- Windows 10/11
- 管理者権限での操作が可能であること

## セットアップ手順

### 1. Pythonのインストール

#### 1.1 Python公式サイトからダウンロード

1. [Python公式サイト](https://www.python.org/downloads/)にアクセス
2. 最新のPython 3.x（3.7以上）をダウンロード
3. インストーラーを実行

#### 1.2 インストール時の重要な設定

✅ **重要**: 以下のオプションを必ずチェックしてください：

- ☑️ **Add Python to PATH** - PATHに追加
- ☑️ **Install pip** - pipをインストール

#### 1.3 インストール確認

コマンドプロンプトまたはPowerShellで確認：

```cmd
python --version
pip --version
```

### 2. MkDocsとMaterialテーマのインストール

```cmd
pip install mkdocs mkdocs-material
```

#### インストール確認

```cmd
mkdocs --version
```

### 3. PowerShellの実行ポリシー設定

PowerShellスクリプトを使用する場合、実行ポリシーの変更が必要です。

#### 3.1 現在の実行ポリシーを確認

```powershell
Get-ExecutionPolicy
```

#### 3.2 実行ポリシーの変更

管理者権限でPowerShellを開いて実行：

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

または、一時的な変更の場合：

```powershell
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process
```

## 実行方法

### 方法1: バッチファイル使用（推奨）

コマンドプロンプト（cmd）で実行：

```cmd
# プロジェクトディレクトリに移動
cd C:\path\to\mkdocs

# 基本的なビルド
build.bat

# オプション付きビルド
build.bat --hash --verbose --serve
```

### 方法2: PowerShellスクリプト使用

PowerShellで実行：

```powershell
# プロジェクトディレクトリに移動
Set-Location "C:\path\to\mkdocs"

# 基本的なビルド
.\build.ps1

# オプション付きビルド
.\build.ps1 -Hash -Verbose -Serve
```

### 方法3: 直接Python実行

```cmd
# MkDocsビルド
mkdocs build

# キャッシュバスティング
python cache_buster.py site

# ローカルサーバー起動
python -m http.server 8000 --directory site
```

## Windows固有のトラブルシューティング

### 問題1: Pythonコマンドが見つからない

**症状**: `'python' は、内部コマンドまたは外部コマンド...として認識されていません。`

**解決方法**:

1. PythonがPATHに追加されているか確認
2. 環境変数の設定を確認
3. コマンドプロンプトを再起動

**代替方法**:

```cmd
# py コマンドを使用
py --version
py cache_buster.py site

# フルパスで指定
C:\Python39\python.exe cache_buster.py site
```

### 問題2: PowerShell実行ポリシーエラー

**症状**: `このシステムではスクリプトの実行が無効になっているため...`

**解決方法**:

```powershell
# 現在の実行ポリシーを確認
Get-ExecutionPolicy

# 実行ポリシーを変更
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# 一時的な実行許可
powershell -ExecutionPolicy Bypass -File build.ps1
```

### 問題3: 文字化け問題

**症状**: 日本語が文字化けする

**解決方法**:

```cmd
# コマンドプロンプトの文字コードを変更
chcp 65001

# または、PowerShellを使用
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
```

### 問題4: パスにスペースが含まれる場合

**症状**: パスにスペースがあるとコマンドが失敗する

**解決方法**:

```cmd
# ダブルクォートで囲む
cd "C:\Program Files\My Project\mkdocs"
python "C:\Program Files\Python39\Scripts\mkdocs" build

# 短縮パス名を使用
cd C:\PROGRA~1\MYPROJEC~1\mkdocs
```

### 問題5: ウイルス対策ソフトの誤検知

**症状**: バッチファイルやPythonスクリプトが実行できない

**解決方法**:

1. ウイルス対策ソフトの除外設定にプロジェクトフォルダを追加
2. 信頼できるファイルとして登録
3. 一時的にリアルタイム保護を無効化

## 環境変数の設定

### システム環境変数の確認・設定

1. **システムのプロパティ**を開く
2. **詳細設定**タブ → **環境変数**をクリック
3. **Path**変数を確認・編集

#### 必要な環境変数

```
C:\Python39\
C:\Python39\Scripts\
C:\Users\[ユーザー名]\AppData\Local\Programs\Python\Python39\
```

### 環境変数の確認コマンド

```cmd
# PATH確認
echo %PATH%

# Python関連の確認
where python
where pip
where mkdocs
```

## ファイルアソシエーション設定

### .py ファイルの関連付け

```cmd
# Pythonファイルの関連付け確認
assoc .py

# 関連付け設定
assoc .py=Python.File
ftype Python.File=C:\Python39\python.exe "%1" %*
```

### .bat ファイルの実行設定

```cmd
# バッチファイルの関連付け確認
assoc .bat

# 通常は以下のように設定されている
assoc .bat=batfile
```

## パフォーマンス最適化

### Windows Defender除外設定

パフォーマンス向上のため、以下のフォルダをWindows Defenderの除外設定に追加：

1. プロジェクトフォルダ全体
2. `C:\Python39\` (Pythonインストールフォルダ)
3. `site\` ディレクトリ（ビルド出力）

### ファイルインデックス無効化

大量のファイルが生成される`site\`ディレクトリのインデックスを無効化：

1. フォルダのプロパティを開く
2. **詳細設定**をクリック
3. **このフォルダーの内容にインデックスを付ける**のチェックを外す

## セキュリティ考慮事項

### スクリプト実行の安全性

1. **実行ポリシーの適切な設定**
   - `Restricted`（デフォルト）: 最も安全だが機能制限あり
   - `RemoteSigned`: ローカルスクリプトは実行可、リモートは署名必要
   - `Unrestricted`: すべて実行可（セキュリティリスク高）

2. **スクリプトの検証**
   ```powershell
   # スクリプトのハッシュ値確認
   Get-FileHash .\build.ps1 -Algorithm SHA256
   ```

3. **ファイアウォール設定**
   - ローカルサーバー使用時のポート8000の許可設定

## 開発環境の最適化

### Visual Studio Code設定

推奨拡張機能：

- Python
- PowerShell
- Batch Language Support
- MkDocs

### Windows Terminal設定

```json
{
    "name": "MkDocs Development",
    "commandline": "cmd.exe /k cd /d C:\\path\\to\\mkdocs",
    "startingDirectory": "C:\\path\\to\\mkdocs",
    "colorScheme": "Campbell"
}
```

## まとめ

Windows環境でのMkDocsキャッシュ制御プロジェクトのセットアップが完了しました。

### 推奨の実行方法

1. **初心者**: バッチファイル（`build.bat`）を使用
2. **中級者**: PowerShellスクリプト（`build.ps1`）を使用
3. **上級者**: 個別コマンドで細かく制御

### 定期的なメンテナンス

```cmd
# Pythonパッケージの更新
pip install --upgrade mkdocs mkdocs-material

# キャッシュクリア
pip cache purge

# プロジェクトファイルの整合性確認
python cache_buster.py site --verbose
```

問題が発生した場合は、詳細ログ（`--verbose`オプション）を確認して、Windows固有の問題かどうかを判断してください。