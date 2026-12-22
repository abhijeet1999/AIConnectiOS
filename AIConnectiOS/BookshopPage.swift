// Abhijeet Cherungottil
// BookshopPage.swift
// The HTML page the web view shows. It loads AI Connect's Web Components from jsDelivr and bridges native Swift
// BookStore tools (search_books, get_cart, add_to_cart, get_store_info) to <aiconnect-chat>.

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
        <title>Bookshop AI</title>
        <script src="https://cdn.jsdelivr.net/npm/@tensorpass/aiconnect-elements@0.1.26/dist/aiconnect-elements.js" defer></script>
        <style>
          :root { color-scheme: light dark; }
          body { font-family: -apple-system, system-ui, sans-serif; margin: 0; padding: 12px 16px; background: transparent; }
          p { opacity: 0.72; margin: 0 0 12px; font-size: 14px; }
        </style>
      </head>
      <body>
        <p>Ask about books, store hours, or have the assistant add a book directly to your iOS cart.</p>
        <aiconnect-chat
          id="chat"
          variant="inline"
          system="You are the assistant for an iOS Bookshop app. Use search_books, get_cart, add_to_cart, and get_store_info to answer accurately and help visitors manage their cart."
        ></aiconnect-chat>
        <script>
          const nativeTools = [
            {
              name: 'search_books',
              description: 'Search the iOS bookshop catalog by title, author, genre, or topic.',
              parameters: {
                type: 'object',
                properties: { query: { type: 'string', description: 'Search keywords, or empty for all books' } },
                required: ['query'],
              },
            },
            {
              name: 'get_cart',
              description: 'Read the visitor\\'s current iOS shopping cart items and total.',
              parameters: { type: 'object', properties: {} },
            },
            {
              name: 'add_to_cart',
              description: 'Add an in-stock book by its id directly to the native iOS shopping cart.',
              parameters: {
                type: 'object',
                properties: { book_id: { type: 'string', description: 'The id of the book from search_books' } },
                required: ['book_id'],
              },
            },
            {
              name: 'get_store_info',
              description: 'Get bookshop opening hours, delivery policy, and app info.',
              parameters: { type: 'object', properties: {} },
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
