// Abhijeet Cherungottil
// BookshopPage.swift
// The HTML page the web view shows. It loads AI Connect's Web Components from jsDelivr and bridges 8 native Swift
// BookStore tools (catalog, wishlist, cart, checkout, orders, store info) to <aiconnect-chat>.

import Foundation

enum BookshopPage {
    // The page's origin. AI Connect needs a secure origin, which an https address gives.
    static let baseURL = URL(string: "https://bookshop.example/")!

    // Builds the Bookshop HTML with an optional TensorPass site key loaded from the iOS Keychain at runtime.
    static func html(siteKey: String? = nil) -> String {
        let safeKey = siteKey?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .filter { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "_" || $0 == "-") }
        let siteKeyAttr = (safeKey?.isEmpty == false) ? " data-site-key=\"\(safeKey!)\"" : ""

        return """
    <!doctype html>
    <html lang="en">
      <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
        <title>Bookshop AI</title>
        <script src="https://cdn.jsdelivr.net/npm/@tensorpass/aiconnect-elements@0.1.26/dist/aiconnect-elements.js"\(siteKeyAttr) defer></script>
        <style>
          :root { color-scheme: light dark; }
          body { font-family: -apple-system, system-ui, sans-serif; margin: 0; padding: 12px 16px; background: transparent; }
          p { opacity: 0.72; margin: 0 0 12px; font-size: 14px; }
        </style>
      </head>
      <body>
        <p>Ask about books, manage your wishlist or cart, place an order, or check past orders.</p>
        <aiconnect-chat
          id="chat"
          variant="inline"
          system="You are the shopping assistant for an iOS Bookshop app. Use search_books, get_cart, add_to_cart, get_wishlist, toggle_wishlist, place_order, get_orders, and get_store_info to help visitors browse, save books, manage their cart, and place orders."
        ></aiconnect-chat>
        <script>
          const nativeTools = [
            {
              name: 'search_books',
              description: 'Search the iOS bookshop catalog by title, author, genre, or topic.',
              inputSchema: {
                type: 'object',
                properties: { query: { type: 'string', description: 'Search keywords, or empty for all books' } },
                required: ['query'],
              },
            },
            {
              name: 'get_cart',
              description: 'Read the visitor\\'s current iOS shopping cart items and total.',
              inputSchema: { type: 'object', properties: {} },
            },
            {
              name: 'add_to_cart',
              description: 'Add an in-stock book by its id directly to the native iOS shopping cart.',
              inputSchema: {
                type: 'object',
                properties: { book_id: { type: 'string', description: 'The id of the book from search_books' } },
                required: ['book_id'],
              },
            },
            {
              name: 'get_wishlist',
              description: 'List all books saved to the visitor\\'s iOS wishlist.',
              inputSchema: { type: 'object', properties: {} },
            },
            {
              name: 'toggle_wishlist',
              description: 'Save or remove a book from the visitor\\'s iOS wishlist by its id.',
              inputSchema: {
                type: 'object',
                properties: { book_id: { type: 'string', description: 'The id of the book from search_books' } },
                required: ['book_id'],
              },
            },
            {
              name: 'place_order',
              description: 'Place an order for all items currently in the visitor\\'s iOS shopping cart.',
              inputSchema: { type: 'object', properties: {} },
            },
            {
              name: 'get_orders',
              description: 'List past orders placed in the iOS Bookshop app.',
              inputSchema: { type: 'object', properties: {} },
            },
            {
              name: 'get_store_info',
              description: 'Get bookshop opening hours, delivery policy, and app info.',
              inputSchema: { type: 'object', properties: {} },
            },
          ];

          customElements.whenDefined('aiconnect-chat').then(() => {
            const chat = document.getElementById('chat');
            if (!chat || !window.webkit?.messageHandlers?.bookshopTool) return;
            chat.tools = {
              async listTools() {
                return nativeTools;
              },
              async callTool(name, args) {
                return await window.webkit.messageHandlers.bookshopTool.postMessage({ name, args });
              },
            };
          });
        </script>
      </body>
    </html>
    """
    }
}
