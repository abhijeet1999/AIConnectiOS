// A WKWebView that shows a page with AI Connect's chat. Links the web view cannot show itself, such as
// x-safari-https:// and tensorpass.app hand-over links, and links that would open a new window, go to iOS instead,
// as the wallet's connect window needs (see tensorpass/aiconnect#802).

import SwiftUI
import UIKit
import WebKit

struct AIConnectWebView: UIViewRepresentable {
    let html: String
    let baseURL: URL

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView(frame: .zero, configuration: WKWebViewConfiguration())
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.loadHTMLString(html, baseURL: baseURL)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        // Schemes the web view can show itself. Everything else goes to iOS.
        private let pageSchemes: Set<String> = ["http", "https", "about", "data", "blob"]

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {
            guard let url = navigationAction.request.url else {
                decisionHandler(.cancel)
                return
            }
            let isTensorPassHandOver = url.host?.lowercased() == "tensorpass.app"
                && navigationAction.navigationType == .linkActivated
            if !pageSchemes.contains(url.scheme?.lowercased() ?? "") || isTensorPassHandOver {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
            } else {
                decisionHandler(.allow)
            }
        }

        // A link that asks for a new window (target="_blank") opens in iOS, since the web view cannot show two pages.
        func webView(
            _ webView: WKWebView,
            createWebViewWith configuration: WKWebViewConfiguration,
            for navigationAction: WKNavigationAction,
            windowFeatures: WKWindowFeatures
        ) -> WKWebView? {
            if let url = navigationAction.request.url {
                UIApplication.shared.open(url)
            }
            return nil
        }
    }
}
