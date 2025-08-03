# MkDocsキャッシュ制御対応プロジェクト

MkDocsでビルドした静的ファイルに対して、クライアント側でのキャッシュクリア操作を不要にし、常に最新の情報が表示されるようにするプロジェクトです。

## 🚀 主な機能

- **HTMLキャッシュ制御**: Cache-Controlメタタグによるブラウザキャッシュの無効化
- **静的ファイルキャッシュバスティング**: CSS、JavaScript、画像ファイルにクエリパラメータを自動追加
- **自動化ビルドプロセス**: MkDocsビルドとキャッシュバスティング処理の一括実行
- **柔軟な設定**: タイムスタンプベースまたはファイルハッシュベースの選択可能

## 📁 プロジェクト構成

```
mkdocs/
├── README.md                   # このファイル
├── mkdocs.yml                  # MkDocs設定ファイル
├── cache_buster.py             # キャッシュバスティングスクリプト
├── build.sh                   # 自動化ビルドスクリプト（Linux/Mac）
├── build.bat                  # 自動化ビルドスクリプト（Windows）
├── build.ps1                  # 自動化ビルドスクリプト（PowerShell）
├── 仕様.md                    # 元の仕様書
├── overrides/                 # カスタムテンプレート
│   └── main.html             # キャッシュ制御メタタグ付きテンプレート
├── docs/                      # ドキュメントソース
│   ├── index.md              # ホームページ
│   ├── 仕様.md               # 仕様書（コピー）
│   ├── 実装ガイド.md          # 詳細な実装ドキュメント
│   ├── css/
│   │   └── custom.css        # カスタムCSS
│   ├── js/
│   │   └── custom.js         # カスタムJavaScript
│   └── images/               # 画像ファイル
└── site/                      # ビルド出力（自動生成）
```

## 🛠️ セットアップ

### 1. 必要な環境

- Python 3.7+
- pip（Pythonパッケージマネージャー）

### 2. 依存関係のインストール

```bash
pip install mkdocs mkdocs-material
```

### 3. プロジェクトのセットアップ

#### Linux/Mac環境

```bash
# このディレクトリに移動
cd /path/to/mkdocs

# ビルドスクリプトに実行権限を付与
chmod +x build.sh
chmod +x cache_buster.py
```

#### Windows環境

```cmd
# このディレクトリに移動
cd C:\path\to\mkdocs

# PowerShell実行ポリシーの確認・設定（必要に応じて）
powershell -Command "Get-ExecutionPolicy"
powershell -Command "Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser"
```

## 🏃‍♂️ 使用方法

### Linux/Mac環境

#### 基本的なビルド（タイムスタンプベース）

```bash
./build.sh
```

#### ハッシュベースのキャッシュバスティング

```bash
./build.sh --hash
```

#### ビルド後にローカルサーバーを起動

```bash
./build.sh --serve
```

#### 詳細出力付きでビルド

```bash
./build.sh --verbose
```

#### すべてのオプションを組み合わせ

```bash
./build.sh --hash --verbose --serve
```

### Windows環境

#### バッチファイル使用（コマンドプロンプト）

```cmd
# 基本的なビルド
build.bat

# ハッシュベースのキャッシュバスティング
build.bat --hash

# ビルド後にローカルサーバーを起動
build.bat --serve

# 詳細出力付きでビルド
build.bat --verbose

# すべてのオプションを組み合わせ
build.bat --hash --verbose --serve
```

#### PowerShellスクリプト使用

```powershell
# 基本的なビルド
.\build.ps1

# ハッシュベースのキャッシュバスティング
.\build.ps1 -Hash

# ビルド後にローカルサーバーを起動
.\build.ps1 -Serve

# 詳細出力付きでビルド
.\build.ps1 -Verbose

# すべてのオプションを組み合わせ
.\build.ps1 -Hash -Verbose -Serve
```

## 📋 利用可能なコマンド

### Linux/Mac環境（bash）

| コマンド | 説明 |
|---------|------|
| `./build.sh` | 通常のビルド |
| `./build.sh --help` | ヘルプ表示 |
| `./build.sh --hash` | ファイルハッシュベースのキャッシュバスティング |
| `./build.sh --verbose` | 詳細な出力を表示 |
| `./build.sh --serve` | ビルド後にローカルサーバー起動 |
| `./build.sh --site-dir DIR` | 出力ディレクトリを指定 |

### Windows環境（バッチファイル）

| コマンド | 説明 |
|---------|------|
| `build.bat` | 通常のビルド |
| `build.bat --help` | ヘルプ表示 |
| `build.bat --hash` | ファイルハッシュベースのキャッシュバスティング |
| `build.bat --verbose` | 詳細な出力を表示 |
| `build.bat --serve` | ビルド後にローカルサーバー起動 |
| `build.bat --site-dir DIR` | 出力ディレクトリを指定 |

### Windows環境（PowerShell）

| コマンド | 説明 |
|---------|------|
| `.\build.ps1` | 通常のビルド |
| `.\build.ps1 -Help` | ヘルプ表示 |
| `.\build.ps1 -Hash` | ファイルハッシュベースのキャッシュバスティング |
| `.\build.ps1 -Verbose` | 詳細な出力を表示 |
| `.\build.ps1 -Serve` | ビルド後にローカルサーバー起動 |
| `.\build.ps1 -SiteDir DIR` | 出力ディレクトリを指定 |

### 個別実行

#### Linux/Mac環境

```bash
# MkDocsビルドのみ
mkdocs build

# キャッシュバスティングスクリプトのみ
python3 cache_buster.py site

# キャッシュバスティング（ハッシュベース）
python3 cache_buster.py site --hash

# ローカルサーバー起動
python3 -m http.server 8000 --directory site
```

#### Windows環境

```cmd
# MkDocsビルドのみ
mkdocs build

# キャッシュバスティングスクリプトのみ
python cache_buster.py site

# キャッシュバスティング（ハッシュベース）
python cache_buster.py site --hash

# ローカルサーバー起動
python -m http.server 8000 --directory site
```

## 🔧 仕組みの説明

### 1. HTMLキャッシュ制御

`overrides/main.html`で以下のメタタグを全ページに自動追加：

```html
<meta http-equiv="Cache-Control" content="no-cache, no-store, must-revalidate">
<meta http-equiv="Pragma" content="no-cache">
<meta http-equiv="Expires" content="0">
```

### 2. 静的ファイルキャッシュバスティング

- **タイムスタンプ方式**: `style.css?v=1704034800`
- **ハッシュ方式**: `style.css?v=a1b2c3d4`

### 3. 処理対象ファイル

- **CSS**: `.css`ファイル
- **JavaScript**: `.js`ファイル
- **画像**: `.png`, `.jpg`, `.jpeg`, `.gif`, `.svg`, `.webp`, `.ico`

## 🚨 トラブルシューティング

### よくある問題

#### 共通問題

1. **「mkdocs: command not found」**
   ```bash
   pip install mkdocs mkdocs-material
   ```

2. **Python スクリプトが動かない**
   ```bash
   python --version  # Python 3.7+ が必要
   ```

3. **キャッシュが効かない**
   - ブラウザの開発者ツールで「Disable cache」を確認
   - 生成されたHTMLファイルのソースを確認してクエリパラメータが付いているか確認

#### Linux/Mac固有の問題

4. **「Permission denied」エラー**
   ```bash
   chmod +x build.sh cache_buster.py
   ```

#### Windows固有の問題

5. **PowerShell実行ポリシーエラー**
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```

6. **バッチファイルが実行できない**
   - ファイルの関連付けを確認
   - コマンドプロンプトで直接実行

7. **パスにスペースが含まれる場合**
   ```cmd
   cd "C:\Program Files\My Project\mkdocs"
   ```

### デバッグ方法

#### Linux/Mac環境

```bash
# 詳細モードでビルド
./build.sh --verbose

# キャッシュバスティングスクリプトの詳細実行
python3 cache_buster.py site --verbose

# MkDocs設定の確認
mkdocs config
```

#### Windows環境

```cmd
# 詳細モードでビルド（バッチファイル）
build.bat --verbose

# 詳細モードでビルド（PowerShell）
.\build.ps1 -Verbose

# キャッシュバスティングスクリプトの詳細実行
python cache_buster.py site --verbose

# MkDocs設定の確認
mkdocs config
```

## 📈 カスタマイズ

### 1. テーマの変更

`mkdocs.yml`の`theme.name`を変更：

```yaml
theme:
  name: 'readthedocs'  # または他のテーマ
```

### 2. 追加CSS/JSファイル

`mkdocs.yml`に追加：

```yaml
extra_css:
  - 'css/custom.css'
  - 'css/additional.css'

extra_javascript:
  - 'js/custom.js'
  - 'js/analytics.js'
```

### 3. キャッシュバスティングの設定変更

`cache_buster.py`内の設定を変更：

```python
# 対象拡張子の追加
self.image_extensions = {'.png', '.jpg', '.jpeg', '.gif', '.svg', '.webp', '.ico', '.bmp'}
```

## 🌐 デプロイメント

### GitHub Pages

```bash
# GitHub Pagesブランチにデプロイ
mkdocs gh-deploy
```

### 手動デプロイ

```bash
# ビルド実行
./build.sh --hash

# siteディレクトリをWebサーバーにアップロード
rsync -av site/ user@server:/var/www/html/
```

## 📚 詳細ドキュメント

- [実装ガイド](docs/実装ガイド.md) - 詳細な技術仕様と実装方法
- [元の仕様書](仕様.md) - プロジェクトの要件定義

## 🤝 貢献

このプロジェクトへの貢献を歓迎します：

1. このリポジトリをフォーク
2. 機能ブランチを作成 (`git checkout -b feature/AmazingFeature`)
3. 変更をコミット (`git commit -m 'Add some AmazingFeature'`)
4. ブランチにプッシュ (`git push origin feature/AmazingFeature`)
5. プルリクエストを作成

## 📄 ライセンス

このプロジェクトはMITライセンスの下で公開されています。

## 📞 サポート

問題が発生した場合は、以下の方法でサポートを受けることができます：

1. **GitHub Issues**: バグ報告や機能要求
2. **実装ガイド**: `docs/実装ガイド.md`で詳細な技術情報を確認
3. **ログ確認**: `--verbose`オプション付きでビルドして詳細ログを確認

---

**作成日**: 2025年8月3日  
**バージョン**: 1.0.0  
**作成者**: Claude Code Assistant