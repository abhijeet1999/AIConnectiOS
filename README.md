# AIConnectiOS

An iOS 18+ / Swift 6 SwiftUI Bookshop app demonstrating how to embed [TensorPass AI Connect](https://github.com/tensorpass/aiconnect) (`<aiconnect-chat>`) inside `WKWebView` and bridge native Swift app state as MCP-compatible tools.

## Features

- **Native Bookshop Experience**: Browse and search books, filter by genre or Saved wishlist, view book details, manage a persistent shopping cart, place orders, and view order history (`@Observable`, `UserDefaults` persistence).
- **AI Connect `<aiconnect-chat>` Integration**: Loads `@tensorpass/aiconnect-elements` inside `WKWebView` with automatic iOS Light/Dark mode syncing (`data-aic-theme`).
- **8 Native Swift Tools (`ToolSource` Bridge)**: Exposes native `BookStore` actions to the visitor's AI model via `WKScriptMessageHandlerWithReply` using MCP `inputSchema`:
  - `search_books`
  - `get_cart`
  - `add_to_cart`
  - `get_wishlist`
  - `toggle_wishlist`
  - `place_order`
  - `get_orders`
  - `get_store_info`
- **Live Tool Inspector**: Tap **Tools (N)** in the **Ask AI** tab to inspect every native tool call and summary in real time.
- **Keychain Site Key Storage**: Tap the key icon in the **Ask AI** toolbar to store or remove an optional TensorPass site key (`tpk_...`) locally in the iOS Keychain — no keys are ever hardcoded or committed.
- **iOS Hand-Over & In-App OAuth Popups**: Hands off `x-safari-https://`, `tensorpass.app`, and external links to iOS while keeping `plan.tensorpass.app` and `openrouter.ai` OAuth popups in-app so `window.opener.postMessage` stays intact.
- **Swift Testing Suite**: 11 unit tests covering catalog search, cart math, stock checks, wishlist, checkout, persistence, tool JSON responses, HTML site-key sanitization, and Keychain storage.

## Requirements

- Xcode 16+ (tested on Xcode 27.1)
- iOS 18.0+ Simulator or Device
- Swift 6.0

## Running & Testing

1. Open `AIConnectiOS.xcodeproj` in Xcode.
2. Press **⌘U** to run the 11 Swift Testing unit tests (`AIConnectiOSTests`).
3. Press **⌘R** to run the app on an iOS 18+ simulator or device.
4. *(Optional)* To enable free anonymous answers and **Continue with TensorPass** inside the **Ask AI** tab:
   - Generate a site key via `npx @tensorpass/aiconnect site-key bookshop.example` or at [plan.tensorpass.app/sites](https://plan.tensorpass.app/sites).
   - Tap the key icon in the top-right toolbar of the **Ask AI** tab and save it to your local Keychain.

## Project Structure

```text
AIConnectiOS/
├── AIConnectiOSApp.swift     # App entry point
├── ContentView.swift         # 3-tab root view (Catalog, Ask AI, Cart)
├── BookStore.swift           # @Observable native store, persistence, & tool dispatcher
├── BookshopPage.swift        # HTML host page & 8 MCP ToolSource definitions
├── AIConnectWebView.swift    # WKWebView bridge, theme sync, hand-over, & OAuth popups
├── SiteKeyStore.swift        # iOS Keychain storage & settings sheet
├── CatalogView.swift         # Searchable book catalog & genre/saved filters
├── BookDetailView.swift      # Book detail sheet with "Ask AI About This Book"
├── CartView.swift            # Cart quantities, checkout, & order history
└── ToolLogView.swift         # Live native tool-call inspector
AIConnectiOSTests/
└── BookStoreTests.swift      # 11 Swift Testing unit tests
```

## Author

Abhijeet Cherungottil ([@abhijeet1999](https://github.com/abhijeet1999))
