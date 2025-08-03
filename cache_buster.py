#!/usr/bin/env python3
"""
MkDocsビルド後処理スクリプト - キャッシュバスティング機能
静的ファイル（CSS、JS、画像）にクエリパラメータを追加してキャッシュ制御を行う
"""

import os
import re
import hashlib
import time
import argparse
from pathlib import Path
from typing import Dict, List, Set


class CacheBuster:
    """キャッシュバスティング処理を行うクラス"""
    
    def __init__(self, site_dir: str, use_hash: bool = False):
        """
        初期化
        
        Args:
            site_dir: MkDocsのビルド出力ディレクトリ
            use_hash: ファイルハッシュを使用するかどうか（Falseの場合はタイムスタンプ使用）
        """
        self.site_dir = Path(site_dir)
        self.use_hash = use_hash
        self.timestamp = str(int(time.time()))
        self.file_hashes: Dict[str, str] = {}
        self.processed_files: Set[str] = set()
        
        # 対象ファイル拡張子
        self.css_extensions = {'.css'}
        self.js_extensions = {'.js'}
        self.image_extensions = {'.png', '.jpg', '.jpeg', '.gif', '.svg', '.webp', '.ico'}
        self.html_extensions = {'.html'}
        
    def get_file_hash(self, file_path: Path) -> str:
        """ファイルのMD5ハッシュを取得"""
        if not file_path.exists():
            return self.timestamp
            
        try:
            with open(file_path, 'rb') as f:
                content = f.read()
                return hashlib.md5(content).hexdigest()[:8]
        except Exception as e:
            print(f"警告: {file_path}のハッシュ計算に失敗: {e}")
            return self.timestamp
    
    def get_cache_buster(self, file_path: Path) -> str:
        """キャッシュバスター文字列を取得"""
        if self.use_hash:
            if str(file_path) not in self.file_hashes:
                self.file_hashes[str(file_path)] = self.get_file_hash(file_path)
            return self.file_hashes[str(file_path)]
        else:
            return self.timestamp
    
    def find_static_files(self) -> List[Path]:
        """静的ファイル（CSS、JS、画像）を検索"""
        static_files = []
        
        for file_path in self.site_dir.rglob('*'):
            if file_path.is_file():
                ext = file_path.suffix.lower()
                if ext in (self.css_extensions | self.js_extensions | self.image_extensions):
                    static_files.append(file_path)
        
        return static_files
    
    def find_html_files(self) -> List[Path]:
        """HTMLファイルを検索"""
        html_files = []
        
        for file_path in self.site_dir.rglob('*.html'):
            if file_path.is_file():
                html_files.append(file_path)
        
        return html_files
    
    def update_html_references(self, html_file: Path) -> bool:
        """HTMLファイル内の静的ファイル参照を更新"""
        try:
            with open(html_file, 'r', encoding='utf-8') as f:
                content = f.read()
            
            original_content = content
            
            # CSS ファイルの参照を更新
            css_pattern = r'<link[^>]+href=["\']([^"\']+\.css)["\'][^>]*>'
            for match in re.finditer(css_pattern, content, re.IGNORECASE):
                original_href = match.group(1)
                if '?' not in original_href:  # すでに処理済みでない場合
                    css_file_path = self.resolve_file_path(html_file, original_href)
                    if css_file_path and css_file_path.exists():
                        cache_buster = self.get_cache_buster(css_file_path)
                        new_href = f"{original_href}?v={cache_buster}"
                        content = content.replace(f'href="{original_href}"', f'href="{new_href}"')
                        content = content.replace(f"href='{original_href}'", f"href='{new_href}'")
            
            # JavaScript ファイルの参照を更新
            js_pattern = r'<script[^>]+src=["\']([^"\']+\.js)["\'][^>]*>'
            for match in re.finditer(js_pattern, content, re.IGNORECASE):
                original_src = match.group(1)
                if '?' not in original_src:  # すでに処理済みでない場合
                    js_file_path = self.resolve_file_path(html_file, original_src)
                    if js_file_path and js_file_path.exists():
                        cache_buster = self.get_cache_buster(js_file_path)
                        new_src = f"{original_src}?v={cache_buster}"
                        content = content.replace(f'src="{original_src}"', f'src="{new_src}"')
                        content = content.replace(f"src='{original_src}'", f"src='{new_src}'")
            
            # 画像ファイルの参照を更新
            img_patterns = [
                r'<img[^>]+src=["\']([^"\']+\.(png|jpg|jpeg|gif|svg|webp|ico))["\'][^>]*>',
                r'<source[^>]+src=["\']([^"\']+\.(png|jpg|jpeg|gif|svg|webp|ico))["\'][^>]*>',
                r'background-image:\s*url\(["\']?([^"\']+\.(png|jpg|jpeg|gif|svg|webp|ico))["\']?\)',
            ]
            
            for pattern in img_patterns:
                for match in re.finditer(pattern, content, re.IGNORECASE):
                    original_src = match.group(1)
                    if '?' not in original_src:  # すでに処理済みでない場合
                        img_file_path = self.resolve_file_path(html_file, original_src)
                        if img_file_path and img_file_path.exists():
                            cache_buster = self.get_cache_buster(img_file_path)
                            new_src = f"{original_src}?v={cache_buster}"
                            content = content.replace(original_src, new_src)
            
            # 変更があった場合のみファイルを更新
            if content != original_content:
                with open(html_file, 'w', encoding='utf-8') as f:
                    f.write(content)
                return True
            
            return False
            
        except Exception as e:
            print(f"エラー: {html_file}の処理中にエラーが発生: {e}")
            return False
    
    def resolve_file_path(self, html_file: Path, relative_path: str) -> Path:
        """相対パスを絶対パスに解決"""
        try:
            # 相対パスの場合
            if not relative_path.startswith('/'):
                resolved_path = (html_file.parent / relative_path).resolve()
            else:
                # サイトルートからの絶対パス
                resolved_path = (self.site_dir / relative_path.lstrip('/')).resolve()
            
            # サイトディレクトリ内であることを確認
            if self.site_dir.resolve() in resolved_path.parents or resolved_path == self.site_dir.resolve():
                return resolved_path
            else:
                return None
                
        except Exception:
            return None
    
    def process_site(self) -> Dict[str, int]:
        """サイト全体を処理"""
        print("キャッシュバスティング処理を開始します...")
        print(f"対象ディレクトリ: {self.site_dir}")
        print(f"ハッシュ使用: {'有効' if self.use_hash else '無効（タイムスタンプ使用）'}")
        
        # 静的ファイルを検索
        static_files = self.find_static_files()
        print(f"検出された静的ファイル数: {len(static_files)}")
        
        # HTMLファイルを検索
        html_files = self.find_html_files()
        print(f"検出されたHTMLファイル数: {len(html_files)}")
        
        # HTMLファイルを処理
        updated_files = 0
        for html_file in html_files:
            if self.update_html_references(html_file):
                updated_files += 1
                print(f"更新: {html_file.relative_to(self.site_dir)}")
        
        results = {
            'static_files': len(static_files),
            'html_files': len(html_files),
            'updated_files': updated_files
        }
        
        print("\n処理完了!")
        print(f"静的ファイル数: {results['static_files']}")
        print(f"HTMLファイル数: {results['html_files']}")
        print(f"更新されたHTMLファイル数: {results['updated_files']}")
        
        if self.use_hash:
            print(f"生成されたハッシュ数: {len(self.file_hashes)}")
        else:
            print(f"使用されたタイムスタンプ: {self.timestamp}")
        
        return results


def main():
    """メイン処理"""
    parser = argparse.ArgumentParser(
        description='MkDocsサイトにキャッシュバスティング機能を追加'
    )
    parser.add_argument(
        'site_dir',
        nargs='?',
        default='site',
        help='MkDocsのビルド出力ディレクトリ（デフォルト: site）'
    )
    parser.add_argument(
        '--hash',
        action='store_true',
        help='ファイルハッシュを使用（デフォルト: タイムスタンプ使用）'
    )
    parser.add_argument(
        '--verbose',
        '-v',
        action='store_true',
        help='詳細な出力を表示'
    )
    
    args = parser.parse_args()
    
    # サイトディレクトリの存在確認
    site_path = Path(args.site_dir)
    if not site_path.exists():
        print(f"エラー: ディレクトリ '{site_path}' が見つかりません")
        print("MkDocsのビルドを先に実行してください: mkdocs build")
        return 1
    
    if not site_path.is_dir():
        print(f"エラー: '{site_path}' はディレクトリではありません")
        return 1
    
    try:
        # キャッシュバスター実行
        cache_buster = CacheBuster(args.site_dir, use_hash=args.hash)
        results = cache_buster.process_site()
        
        if results['updated_files'] > 0:
            print("\nキャッシュバスティング処理が正常に完了しました。")
        else:
            print("\n処理対象のファイルがありませんでした。")
        
        return 0
        
    except Exception as e:
        print(f"エラー: 処理中に予期しないエラーが発生しました: {e}")
        if args.verbose:
            import traceback
            traceback.print_exc()
        return 1


if __name__ == '__main__':
    exit(main())