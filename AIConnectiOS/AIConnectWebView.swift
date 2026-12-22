// Abhijeet Cherungottil
// AIConnectWebView.swift
// A WKWebView that embeds AI Connect's chat, bridges native Swift BookStore tools via WKScriptMessageHandlerWithReply,
// syncs iOS Light/Dark mode, and hands off x-safari-https://, tensorpass.app, and target="_blank" links to iOS.

import SwiftUI
import UIKit
import WebKit

struct AIConnectWebView: UIViewRepresentable {
    let html: String
    let baseURL: URL
    let store: BookStore
    let colorScheme: ColorScheme
    let reloadTrigger: Int
    @Binding var isLoading: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(store: store, isLoading: $isLoading)
    }

    func makeUIView(context: Context) -> WKWebView {
        let userContentController = WKUserContentController()
        userContentController.addScriptMessageHandler(
            context.coordinator,
            contentWorld: .page,
            name: "bookshopTool"
        )

        let configuration = WKWebViewConfiguration()
        configuration.userContentController = userContentController

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.isOpaque = false
        webView.backgroundColor = .systemBackground
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        context.coordinator.lastReloadTrigger = reloadTrigger
        context.coordinator.lastColorScheme = colorScheme
        webView.loadHTMLString(html, baseURL: baseURL)
        return webView
    }

    static func dismantleUIView(_ webView: WKWebView, coordinator: Coordinator) {
        webView.configuration.userContentController.removeScriptMessageHandler(
            forName: "bookshopTool",
            contentWorld: .page
        )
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
    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandlerWithReply {
        let store: BookStore
        @Binding var isLoading: Bool
        var lastReloadTrigger = 0
        var lastColorScheme: ColorScheme = .light

        // Schemes the web view can show itself. Everything else goes to iOS.
        private let pageSchemes: Set<String> = ["http", "https", "about", "data", "blob"]

        init(store: BookStore, isLoading: Binding<Bool>) {
            self.store = store
            _isLoading = isLoading
        }

        // Handles tool calls from AI Connect's JS ToolSource and returns the JSON result to the Promise.
        func userContentController(
            _ userContentController: WKUserContentController,
            didReceive message: WKScriptMessage
        ) async -> (Any?, String?) {
            guard message.name == "bookshopTool",
                  let payload = message.body as? [String: Any],
                  let name = payload["name"] as? String else {
                return (nil, "Invalid tool message")
            }
            let args = (payload["args"] as? [String: Any]) ?? [:]
            let result = store.handleToolCall(name: name, args: args)
            return (result, nil)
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

        func webView(
            _ webView: WKWebView,
            didFailProvisionalNavigation navigation: WKNavigation!,
            withError error: Error
        ) {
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
