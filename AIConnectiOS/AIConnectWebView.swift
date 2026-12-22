// Abhijeet Cherungottil
// AIConnectWebView.swift
// A WKWebView that embeds AI Connect's chat, syncs iOS Light/Dark mode, and hands off x-safari-https://,
// tensorpass.app, and target="_blank" links to iOS (see tensorpass/aiconnect#802).

import SwiftUI
import UIKit
import WebKit

struct AIConnectWebView: UIViewRepresentable {
    let html: String
    let baseURL: URL
    let colorScheme: ColorScheme
    let reloadTrigger: Int
    @Binding var isLoading: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(isLoading: $isLoading)
    }

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView(frame: .zero, configuration: WKWebViewConfiguration())
        webView.isOpaque = false
        webView.backgroundColor = .systemBackground
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        context.coordinator.lastReloadTrigger = reloadTrigger
        context.coordinator.lastColorScheme = colorScheme
        webView.loadHTMLString(html, baseURL: baseURL)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        if context.coordinator.lastReloadTrigger != reloadTrigger {
            context.coordinator.lastReloadTrigger = reloadTrigger
            webView.loadHTMLString(html, baseURL: baseURL)
        }
        if context.coordinator.lastColorScheme != colorScheme {
            context.coordinator.lastColorScheme = colorScheme
            applyTheme(to: webView, colorScheme: colorScheme)
        }
    }

    private func applyTheme(to webView: WKWebView, colorScheme: ColorScheme) {
        let theme = colorScheme == .dark ? "dark" : "light"
        let js = "document.documentElement.setAttribute('data-aic-theme', '\(theme)');"
        webView.evaluateJavaScript(js)
    }

    @MainActor
    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        @Binding var isLoading: Bool
        var lastReloadTrigger = 0
        var lastColorScheme: ColorScheme = .light

        // Schemes the web view can show itself. Everything else goes to iOS.
        private let pageSchemes: Set<String> = ["http", "https", "about", "data", "blob"]

        init(isLoading: Binding<Bool>) {
            _isLoading = isLoading
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            isLoading = true
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            let theme = lastColorScheme == .dark ? "dark" : "light"
            webView.evaluateJavaScript("document.documentElement.setAttribute('data-aic-theme', '\(theme)');")
            isLoading = false
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            isLoading = false
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            isLoading = false
        }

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
