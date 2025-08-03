/**
 * カスタムJavaScript - キャッシュバスティングテスト用
 * このファイルはキャッシュバスティング機能のテスト対象です
 */

(function() {
    'use strict';
    
    // ページ読み込み完了時の処理
    document.addEventListener('DOMContentLoaded', function() {
        initializeCacheBusterDemo();
        addBuildInfoDisplay();
        setupInteractiveElements();
    });
    
    /**
     * キャッシュバスターデモの初期化
     */
    function initializeCacheBusterDemo() {
        console.log('🔄 キャッシュバスティング機能がアクティブです');
        console.log('📅 ページ読み込み時刻:', new Date().toLocaleString('ja-JP'));
        
        // キャッシュ情報を表示
        displayCacheInfo();
    }
    
    /**
     * キャッシュ情報の表示
     */
    function displayCacheInfo() {
        const cacheInfoElements = document.querySelectorAll('.cache-info');
        if (cacheInfoElements.length === 0) {
            // キャッシュ情報要素を動的に作成
            const cacheInfo = document.createElement('div');
            cacheInfo.className = 'cache-info';
            cacheInfo.innerHTML = `
                <strong>キャッシュバスティング情報</strong><br>
                読み込み時刻: ${new Date().toLocaleString('ja-JP')}<br>
                ユーザーエージェント: ${navigator.userAgent.substring(0, 50)}...
            `;
            
            // メインコンテンツの最初に挿入
            const mainContent = document.querySelector('.md-content__inner');
            if (mainContent && mainContent.firstChild) {
                mainContent.insertBefore(cacheInfo, mainContent.firstChild);
            }
        }
    }
    
    /**
     * ビルド情報の表示を追加
     */
    function addBuildInfoDisplay() {
        // HTMLコメントからビルド情報を取得
        const htmlSource = document.documentElement.outerHTML;
        const buildDateMatch = htmlSource.match(/<!-- ビルド日時: (.+?) -->/);
        const cacheBusterMatch = htmlSource.match(/<!-- キャッシュバスター: (.+?) -->/);
        
        if (buildDateMatch || cacheBusterMatch) {
            const buildInfo = document.createElement('div');
            buildInfo.className = 'build-info';
            
            let infoText = '⚙️ ビルド情報: ';
            if (buildDateMatch) {
                infoText += `ビルド日時: ${buildDateMatch[1]} `;
            }
            if (cacheBusterMatch) {
                infoText += `キャッシュID: ${cacheBusterMatch[1]}`;
            }
            
            buildInfo.textContent = infoText;
            
            // フッターの前に挿入
            const footer = document.querySelector('.md-footer');
            if (footer) {
                footer.parentNode.insertBefore(buildInfo, footer);
            }
        }
    }
    
    /**
     * インタラクティブ要素のセットアップ
     */
    function setupInteractiveElements() {
        // キャッシュテストボタンを追加
        addCacheTestButton();
        
        // ページ更新時間の表示
        updatePageTimestamp();
    }
    
    /**
     * キャッシュテストボタンの追加
     */
    function addCacheTestButton() {
        const testButton = document.createElement('button');
        testButton.textContent = '🔄 キャッシュテスト実行';
        testButton.style.cssText = `
            background-color: var(--cache-buster-color, #2196F3);
            color: white;
            border: none;
            padding: 8px 16px;
            border-radius: 4px;
            cursor: pointer;
            margin: 10px 5px;
            font-size: 0.9em;
        `;
        
        testButton.addEventListener('click', function() {
            performCacheTest();
        });
        
        // 最初のキャッシュ情報要素の後に追加
        const cacheInfo = document.querySelector('.cache-info');
        if (cacheInfo) {
            cacheInfo.appendChild(testButton);
        }
    }
    
    /**
     * キャッシュテストの実行
     */
    function performCacheTest() {
        const results = {
            timestamp: new Date().toISOString(),
            userAgent: navigator.userAgent,
            language: navigator.language,
            cookiesEnabled: navigator.cookieEnabled,
            onlineStatus: navigator.onLine,
            screenResolution: `${screen.width}x${screen.height}`,
            windowSize: `${window.innerWidth}x${window.innerHeight}`
        };
        
        console.log('🧪 キャッシュテスト結果:', results);
        
        // 結果をアラートで表示
        alert(`キャッシュテスト完了!\n\n現在時刻: ${new Date().toLocaleString('ja-JP')}\n画面サイズ: ${results.windowSize}\nオンライン: ${results.onlineStatus ? 'はい' : 'いいえ'}`);
    }
    
    /**
     * ページタイムスタンプの更新
     */
    function updatePageTimestamp() {
        // 1分ごとにタイムスタンプを更新
        setInterval(function() {
            const timestampElements = document.querySelectorAll('.live-timestamp');
            timestampElements.forEach(function(element) {
                element.textContent = new Date().toLocaleString('ja-JP');
            });
        }, 60000);
    }
    
    /**
     * ページ表示時の追加処理
     */
    function handlePageShow() {
        // ページがキャッシュから復元された場合の処理
        window.addEventListener('pageshow', function(event) {
            if (event.persisted) {
                console.log('📄 ページがキャッシュから復元されました');
                // 必要に応じて再初期化
                displayCacheInfo();
            }
        });
    }
    
    // ページ表示イベントの設定
    handlePageShow();
    
    // エラーハンドリング
    window.addEventListener('error', function(event) {
        console.error('❌ JavaScript エラー:', event.error);
    });
    
    // デバッグ情報の出力
    if (window.location.hostname === 'localhost' || window.location.hostname === '127.0.0.1') {
        console.log('🚀 開発モードで実行中');
        console.log('📍 現在のURL:', window.location.href);
        console.log('🕐 スクリプト読み込み完了:', new Date().toLocaleString('ja-JP'));
    }
    
})();