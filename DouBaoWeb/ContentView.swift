import SwiftUI
import WebKit

struct ContentView: View {
    // 改成你要打开的网址
    private let targetURL = URL(string: "https://www.doubao.com/chat/")!

    var body: some View {
        WebView(url: targetURL)
            // 推荐先不忽略顶部安全区：
            // 状态栏背景会跟随系统的 systemBackground（浅色白/深色黑），
            // 状态栏文字也会自动适配深色模式。
            .background(Color(.systemBackground))
    }
}

struct WebView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.defaultWebpagePreferences.allowsContentJavaScript = true

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator

        // 适配深色模式，避免加载过程/回弹时出现白屏闪烁
        webView.isOpaque = false
        webView.backgroundColor = .systemBackground
        webView.scrollView.backgroundColor = .systemBackground
        webView.underPageBackgroundColor = .systemBackground

        // 跟随系统浅色/深色模式
        webView.overrideUserInterfaceStyle = .unspecified

        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        uiView.backgroundColor = .systemBackground
        uiView.scrollView.backgroundColor = .systemBackground
        uiView.underPageBackgroundColor = .systemBackground
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        // 处理 target="_blank" 或新窗口链接，尽量在当前 WebView 内打开
        func webView(
            _ webView: WKWebView,
            createWebViewWith configuration: WKWebViewConfiguration,
            for navigationAction: WKNavigationAction,
            windowFeatures: WKWindowFeatures
        ) -> WKWebView? {
            if navigationAction.targetFrame == nil, let url = navigationAction.request.url {
                webView.load(URLRequest(url: url))
            }
            return nil
        }
    }
}
