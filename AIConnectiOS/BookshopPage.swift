// Abhijeet Cherungottil
// BookshopPage.swift
// The HTML page the web view shows. It loads AI Connect's Web Components from jsDelivr, pinned to the release
// this app was built against, and places the chat in the page with `variant="inline"`.

import Foundation

enum BookshopPage {
    // The page's origin. AI Connect needs a secure origin, which an https address gives.
    static let baseURL = URL(string: "https://bookshop.example/")!

    static let html = """
    <!doctype html>
    <html lang="en">
      <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
        <title>Bookshop</title>
        <script src="https://cdn.jsdelivr.net/npm/@tensorpass/aiconnect-elements@0.1.26/dist/aiconnect-elements.js" defer></script>
        <style>
          :root { color-scheme: light dark; }
          body { font-family: -apple-system, system-ui, sans-serif; margin: 0; padding: 16px; background: transparent; }
          h1 { font-size: 22px; margin: 0 0 8px; }
          p { opacity: 0.72; margin: 0 0 16px; }
        </style>
      </head>
      <body>
        <h1>Bookshop</h1>
        <p>Ask about our books, opening hours, or delivery.</p>
        <aiconnect-chat variant="inline" system="You answer questions about this bookshop."></aiconnect-chat>
      </body>
    </html>
    """
}
