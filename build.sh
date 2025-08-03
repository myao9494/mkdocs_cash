#!/bin/bash

# MkDocsビルド＋キャッシュバスティング自動化スクリプト
# 使用方法: ./build.sh [オプション]

set -e  # エラー時に停止

# スクリプトの場所を取得
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# デフォルト設定
USE_HASH=false
VERBOSE=false
SERVE=false
SITE_DIR="site"

# ヘルプ表示関数
show_help() {
    cat << EOF
MkDocsビルド＋キャッシュバスティング自動化スクリプト

使用方法: $0 [オプション]

オプション:
    -h, --help      このヘルプを表示
    -v, --verbose   詳細出力を有効にする
    --hash          ファイルハッシュベースのキャッシュバスティングを使用
                    （デフォルト: タイムスタンプベース）
    --serve         ビルド後にローカルサーバーを起動
    --site-dir DIR  出力ディレクトリを指定（デフォルト: site）

例:
    $0                    # 通常のビルド（タイムスタンプベース）
    $0 --hash             # ハッシュベースのキャッシュバスティング
    $0 --serve            # ビルド後にサーバー起動
    $0 --verbose --hash   # 詳細出力とハッシュベース
EOF
}

# コマンドライン引数の解析
while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            show_help
            exit 0
            ;;
        -v|--verbose)
            VERBOSE=true
            shift
            ;;
        --hash)
            USE_HASH=true
            shift
            ;;
        --serve)
            SERVE=true
            shift
            ;;
        --site-dir)
            SITE_DIR="$2"
            shift 2
            ;;
        *)
            echo "不明なオプション: $1"
            echo "ヘルプを表示するには: $0 --help"
            exit 1
            ;;
    esac
done

# 色付き出力用の関数
print_info() {
    echo -e "\033[34m[INFO]\033[0m $1"
}

print_success() {
    echo -e "\033[32m[SUCCESS]\033[0m $1"
}

print_error() {
    echo -e "\033[31m[ERROR]\033[0m $1"
}

print_warning() {
    echo -e "\033[33m[WARNING]\033[0m $1"
}

# 必要なファイルの存在確認
check_requirements() {
    print_info "必要なファイルの確認中..."
    
    if [[ ! -f "mkdocs.yml" ]]; then
        print_error "mkdocs.yml が見つかりません"
        exit 1
    fi
    
    if [[ ! -f "cache_buster.py" ]]; then
        print_error "cache_buster.py が見つかりません"
        exit 1
    fi
    
    if [[ ! -d "docs" ]]; then
        print_warning "docs ディレクトリが見つかりません。作成します..."
        mkdir -p docs
    fi
    
    print_success "必要なファイルの確認完了"
}

# MkDocsがインストールされているか確認
check_mkdocs() {
    if ! command -v mkdocs &> /dev/null; then
        print_error "MkDocsがインストールされていません"
        print_info "インストール方法: pip install mkdocs mkdocs-material"
        exit 1
    fi
    
    local mkdocs_version=$(mkdocs --version)
    print_info "MkDocsバージョン: $mkdocs_version"
}

# Pythonスクリプトの実行権限を設定
setup_permissions() {
    chmod +x cache_buster.py
    if [[ $VERBOSE == true ]]; then
        print_info "cache_buster.pyに実行権限を付与しました"
    fi
}

# MkDocsビルド実行
run_mkdocs_build() {
    print_info "MkDocsビルドを開始..."
    
    if [[ $VERBOSE == true ]]; then
        mkdocs build --site-dir "$SITE_DIR" --verbose
    else
        mkdocs build --site-dir "$SITE_DIR"
    fi
    
    if [[ $? -eq 0 ]]; then
        print_success "MkDocsビルドが完了しました"
    else
        print_error "MkDocsビルドに失敗しました"
        exit 1
    fi
}

# キャッシュバスティング実行
run_cache_busting() {
    print_info "キャッシュバスティング処理を開始..."
    
    local cache_buster_args=("$SITE_DIR")
    
    if [[ $USE_HASH == true ]]; then
        cache_buster_args+=("--hash")
    fi
    
    if [[ $VERBOSE == true ]]; then
        cache_buster_args+=("--verbose")
    fi
    
    python3 cache_buster.py "${cache_buster_args[@]}"
    
    if [[ $? -eq 0 ]]; then
        print_success "キャッシュバスティング処理が完了しました"
    else
        print_error "キャッシュバスティング処理に失敗しました"
        exit 1
    fi
}

# ローカルサーバー起動
start_server() {
    if [[ $SERVE == true ]]; then
        print_info "ローカルサーバーを起動します..."
        print_info "ブラウザで http://localhost:8000 にアクセスしてください"
        print_info "サーバーを停止するにはCtrl+Cを押してください"
        
        # バックグラウンドでサーバーを起動
        python3 -m http.server 8000 --directory "$SITE_DIR"
    fi
}

# ビルド情報の表示
show_build_info() {
    print_info "=== ビルド設定 ==="
    print_info "出力ディレクトリ: $SITE_DIR"
    print_info "キャッシュバスティング方式: $([ "$USE_HASH" == true ] && echo "ハッシュベース" || echo "タイムスタンプベース")"
    print_info "詳細出力: $([ "$VERBOSE" == true ] && echo "有効" || echo "無効")"
    print_info "サーバー起動: $([ "$SERVE" == true ] && echo "有効" || echo "無効")"
    echo
}

# メイン処理
main() {
    print_info "MkDocsキャッシュバスティング対応ビルドを開始します"
    echo
    
    show_build_info
    check_requirements
    check_mkdocs
    setup_permissions
    
    echo
    run_mkdocs_build
    echo
    
    run_cache_busting
    echo
    
    print_success "すべての処理が完了しました！"
    
    # ビルド結果の概要を表示
    if [[ -d "$SITE_DIR" ]]; then
        local file_count=$(find "$SITE_DIR" -type f | wc -l)
        local dir_size=$(du -sh "$SITE_DIR" | cut -f1)
        print_info "生成されたファイル数: $file_count"
        print_info "総サイズ: $dir_size"
    fi
    
    echo
    start_server
}

# エラートラップの設定
trap 'print_error "スクリプトの実行中にエラーが発生しました"; exit 1' ERR

# メイン処理の実行
main "$@"