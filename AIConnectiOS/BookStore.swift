// Abhijeet Cherungottil
// BookStore.swift
// Persistent @Observable store for the book catalog, wishlist, shopping cart, order history, and AI tool activity log.

import Foundation
import Observation

struct Book: Identifiable, Hashable, Codable, Sendable {
    let id: String
    let title: String
    let author: String
    let genre: String
    let price: Double
    let rating: Double
    let pages: Int
    let inStock: Bool
    let summary: String
    let symbol: String
}

struct CartItem: Identifiable, Hashable, Codable, Sendable {
    let book: Book
    var quantity: Int

    var id: String { book.id }
    var subtotal: Double { book.price * Double(quantity) }
}

struct Order: Identifiable, Hashable, Codable, Sendable {
    let id: String
    let date: Date
    let items: [CartItem]
    let total: Double
}

struct ToolEvent: Identifiable, Hashable, Sendable {
    let id = UUID()
    let timestamp = Date()
    let toolName: String
    let summary: String
}

@MainActor
@Observable
final class BookStore {
    let books: [Book] = [
        Book(
            id: "swift-concurrency",
            title: "Practical Swift Concurrency",
            author: "Maya Lin",
            genre: "Programming",
            price: 39.00,
            rating: 4.9,
            pages: 342,
            inStock: true,
            summary: "Actors, structured concurrency, and Sendable patterns for production Swift 6 apps.",
            symbol: "bolt.horizontal.circle.fill"
        ),
        Book(
            id: "swiftui-craft",
            title: "SwiftUI Interface Craft",
            author: "Daniel Brooks",
            genre: "Programming",
            price: 44.00,
            rating: 4.8,
            pages: 410,
            inStock: true,
            summary: "Layout, animations, accessibility, and multi-platform design in SwiftUI.",
            symbol: "paintbrush.pointed.fill"
        ),
        Book(
            id: "distributed-notes",
            title: "Designing Calm Systems",
            author: "Priya Nair",
            genre: "Architecture",
            price: 48.00,
            rating: 4.7,
            pages: 388,
            inStock: true,
            summary: "Resilient queues, idempotency, and graceful timeouts in production services.",
            symbol: "network"
        ),
        Book(
            id: "local-first-ai",
            title: "User-Owned AI Interfaces",
            author: "Claire Moreau",
            genre: "AI",
            price: 34.00,
            rating: 4.9,
            pages: 276,
            inStock: true,
            summary: "Building web and mobile assistants that connect to each user's own AI account.",
            symbol: "sparkles"
        ),
        Book(
            id: "typography-pocket",
            title: "Pocket Guide to Mobile Type",
            author: "Henrik Lind",
            genre: "Design",
            price: 26.00,
            rating: 4.6,
            pages: 192,
            inStock: false,
            summary: "Dynamic Type, contrast, and readable hierarchy on small screens.",
            symbol: "textformat.size"
        ),
        Book(
            id: "webkit-internals",
            title: "Bridging Native & Web on iOS",
            author: "Sora Takahashi",
            genre: "Programming",
            price: 42.00,
            rating: 4.8,
            pages: 318,
            inStock: true,
            summary: "Deep dive into WKWebView, script message handlers, Universal Links, and Safari extensions.",
            symbol: "safari.fill"
        ),
    ]

    private(set) var cart: [CartItem] = []
    private(set) var wishlistIds: Set<String> = []
    private(set) var orders: [Order] = []
    private(set) var toolEvents: [ToolEvent] = []

    private let defaults: UserDefaults
    private let cartKey = "aiconnect.bookshop.cart"
    private let wishlistKey = "aiconnect.bookshop.wishlist"
    private let ordersKey = "aiconnect.bookshop.orders"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        loadPersistedState()
    }

    var genres: [String] {
        ["All", "Saved"] + Array(Set(books.map(\.genre))).sorted()
    }

    var cartCount: Int {
        cart.reduce(0) { $0 + $1.quantity }
    }

    var cartTotal: Double {
        cart.reduce(0) { $0 + $1.subtotal }
    }

    var wishlistBooks: [Book] {
        books.filter { wishlistIds.contains($0.id) }
    }

    func isWishlisted(_ bookId: String) -> Bool {
        wishlistIds.contains(bookId)
    }

    func filteredBooks(query: String, genre: String) -> [Book] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return books.filter { book in
            let matchesGenre: Bool
            if genre == "All" {
                matchesGenre = true
            } else if genre == "Saved" {
                matchesGenre = wishlistIds.contains(book.id)
            } else {
                matchesGenre = book.genre == genre
            }
            let matchesQuery = trimmed.isEmpty
                || book.title.lowercased().contains(trimmed)
                || book.author.lowercased().contains(trimmed)
                || book.genre.lowercased().contains(trimmed)
                || book.summary.lowercased().contains(trimmed)
            return matchesGenre && matchesQuery
        }
    }

    @discardableResult
    func toggleWishlist(bookId: String) -> Bool? {
        guard books.contains(where: { $0.id == bookId }) else { return nil }
        let saved: Bool
        if wishlistIds.contains(bookId) {
            wishlistIds.remove(bookId)
            saved = false
        } else {
            wishlistIds.insert(bookId)
            saved = true
        }
        persistState()
        return saved
    }

    @discardableResult
    func addToCart(bookId: String) -> Book? {
        guard let book = books.first(where: { $0.id == bookId && $0.inStock }) else {
            return nil
        }
        if let index = cart.firstIndex(where: { $0.id == bookId }) {
            cart[index].quantity += 1
        } else {
            cart.append(CartItem(book: book, quantity: 1))
        }
        persistState()
        return book
    }

    func updateQuantity(bookId: String, delta: Int) {
        guard let index = cart.firstIndex(where: { $0.id == bookId }) else { return }
        let next = cart[index].quantity + delta
        if next <= 0 {
            cart.remove(at: index)
        } else {
            cart[index].quantity = next
        }
        persistState()
    }

    func clearCart() {
        cart.removeAll()
        persistState()
    }

    @discardableResult
    func placeOrder() -> Order? {
        guard !cart.isEmpty else { return nil }
        let order = Order(
            id: "ORD-\(Int.random(in: 1000...9999))",
            date: Date(),
            items: cart,
            total: cartTotal
        )
        orders.insert(order, at: 0)
        cart.removeAll()
        persistState()
        return order
    }

    func clearToolEvents() {
        toolEvents.removeAll()
    }

    // Executes a tool call sent from AI Connect's JS bridge and logs it for live inspection.
    func handleToolCall(name: String, args: [String: Any]) -> String {
        switch name {
        case "search_books":
            let query = (args["query"] as? String) ?? ""
            let matches = filteredBooks(query: query, genre: "All")
            recordTool(name, summary: "query=\"\(query)\" → \(matches.count) book(s)")
            return encodeJSON(matches)

        case "get_cart":
            recordTool(name, summary: "\(cartCount) item(s), \(String(format: "$%.2f", cartTotal))")
            let payload: [String: Any] = [
                "itemCount": cartCount,
                "total": String(format: "$%.2f", cartTotal),
                "items": cart.map { item in
                    [
                        "id": item.book.id,
                        "title": item.book.title,
                        "quantity": item.quantity,
                        "subtotal": String(format: "$%.2f", item.subtotal),
                    ] as [String: Any]
                },
            ]
            return serializeDict(payload)

        case "add_to_cart":
            guard let bookId = args["book_id"] as? String else {
                recordTool(name, summary: "error: missing book_id")
                return serializeDict(["ok": false, "error": "Missing book_id"])
            }
            if let added = addToCart(bookId: bookId) {
                recordTool(name, summary: "added \"\(added.title)\" (cart: \(cartCount))")
                return serializeDict([
                    "ok": true,
                    "added": added.title,
                    "cartCount": cartCount,
                    "cartTotal": String(format: "$%.2f", cartTotal),
                ])
            }
            recordTool(name, summary: "unavailable: \(bookId)")
            return serializeDict(["ok": false, "error": "Book not found or out of stock: \(bookId)"])

        case "get_wishlist":
            recordTool(name, summary: "\(wishlistBooks.count) saved book(s)")
            return encodeJSON(wishlistBooks)

        case "toggle_wishlist":
            guard let bookId = args["book_id"] as? String,
                  let saved = toggleWishlist(bookId: bookId) else {
                recordTool(name, summary: "error: invalid book_id")
                return serializeDict(["ok": false, "error": "Book not found"])
            }
            recordTool(name, summary: "\(saved ? "saved" : "removed") \(bookId)")
            return serializeDict(["ok": true, "book_id": bookId, "saved": saved])

        case "place_order":
            guard let order = placeOrder() else {
                recordTool(name, summary: "cart is empty")
                return serializeDict(["ok": false, "error": "Cart is empty"])
            }
            recordTool(name, summary: "placed \(order.id) (\(String(format: "$%.2f", order.total)))")
            return serializeDict([
                "ok": true,
                "orderId": order.id,
                "itemCount": order.items.reduce(0) { $0 + $1.quantity },
                "total": String(format: "$%.2f", order.total),
            ])

        case "get_orders":
            recordTool(name, summary: "\(orders.count) order(s)")
            let list = orders.map { order in
                [
                    "id": order.id,
                    "total": String(format: "$%.2f", order.total),
                    "items": order.items.map { "\($0.book.title) ×\($0.quantity)" },
                ] as [String: Any]
            }
            return serializeDict(["orders": list])

        case "get_store_info":
            recordTool(name, summary: "returned store hours & shipping info")
            return serializeDict([
                "name": "AI Connect iOS Bookshop",
                "hours": "Mon–Sat 9:00–19:00, Sun 10:00–17:00",
                "delivery": "Free delivery on orders over $50; standard shipping $4.95.",
                "platform": "iOS 18+ SwiftUI + WKWebView",
            ])

        default:
            recordTool(name, summary: "unknown tool")
            return serializeDict(["error": "Unknown tool: \(name)"])
        }
    }

    private func recordTool(_ name: String, summary: String) {
        toolEvents.insert(ToolEvent(toolName: name, summary: summary), at: 0)
    }

    private func persistState() {
        if let data = try? JSONEncoder().encode(cart) {
            defaults.set(data, forKey: cartKey)
        }
        defaults.set(Array(wishlistIds), forKey: wishlistKey)
        if let data = try? JSONEncoder().encode(orders) {
            defaults.set(data, forKey: ordersKey)
        }
    }

    private func loadPersistedState() {
        if let data = defaults.data(forKey: cartKey),
           let decoded = try? JSONDecoder().decode([CartItem].self, from: data) {
            cart = decoded
        }
        if let saved = defaults.stringArray(forKey: wishlistKey) {
            wishlistIds = Set(saved)
        }
        if let data = defaults.data(forKey: ordersKey),
           let decoded = try? JSONDecoder().decode([Order].self, from: data) {
            orders = decoded
        }
    }

    private func encodeJSON<T: Encodable>(_ value: T) -> String {
        guard let data = try? JSONEncoder().encode(value),
              let text = String(data: data, encoding: .utf8) else {
            return "[]"
        }
        return text
    }

    private func serializeDict(_ dict: [String: Any]) -> String {
        guard let data = try? JSONSerialization.data(withJSONObject: dict),
              let text = String(data: data, encoding: .utf8) else {
            return "{}"
        }
        return text
    }
}
