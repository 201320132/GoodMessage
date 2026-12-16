import SwiftUI
import WebKit

struct ContentView: View {
    var body: some View {
        GoodMessageWebView()
            .ignoresSafeArea(edges: .bottom)
            .background(Color(red: 31/255, green: 100/255, blue: 1))
    }
}

struct GoodMessageWebView: UIViewRepresentable {
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.preferences.javaScriptCanOpenWindowsAutomatically = false

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.isOpaque = false
        webView.backgroundColor = UIColor(red: 31/255, green: 100/255, blue: 1, alpha: 1)
        webView.scrollView.backgroundColor = webView.backgroundColor
        webView.load(URLRequest(
            url: URL(string: "https://good-msg.base44.app")!,
            cachePolicy: .useProtocolCachePolicy,
            timeoutInterval: 30
        ))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator: NSObject, WKNavigationDelegate {
        func webView(_ webView: WKWebView,
                     decidePolicyFor navigationAction: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = navigationAction.request.url else {
                decisionHandler(.cancel)
                return
            }

            // Keep the GoodMessage site inside the app. Open other websites in Safari.
            if url.host == "good-msg.base44.app" ||
               url.host == "app.base44.com" ||
               url.host?.hasSuffix(".base44.app") == true {
                decisionHandler(.allow)
            } else if navigationAction.navigationType == .linkActivated {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
            } else {
                decisionHandler(.allow)
            }
        }
    }
}
