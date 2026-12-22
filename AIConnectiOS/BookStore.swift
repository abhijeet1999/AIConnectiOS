// Abhijeet Cherungottil
// BookStore.swift
// Observable in-memory book catalog and shopping cart shared between SwiftUI views and the AI Connect JS tool bridge.

import Foundation
import Observation

struct Book: Identifiable, Hashable, Codable, Sendable {
    let id: String
    let title: String
    let author: String
    let genre: String
    let price: Double
    let inStock: Bool
    let summary: String
}

struct CartItem: Identifiable, Hashable, Sendable {
    let book: Book
    var quantity: Int

    var id: String { book.id }
    var subtotal: Double { book.price * Double(quantity) }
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
            inStock: true,
            summary: "Actors, structured concurrency, and Sendable patterns for Swift 6 apps."
        ),
        Book(
            id: "swiftui-craft",
            title: "SwiftUI Interface Craft",
            author: "Daniel Brooks",
            genre: "Programming",
            price: 44.00,
            inStock: true,
            summary: "Layout, animations, accessibility, and multi-platform design in SwiftUI."
        ),
        Book(
            id: "distributed-notes",
            title: "Designing Calm Systems",
            author: "Priya Nair",
            genre: "Architecture",
            price: 48.00,
            inStock: true,
            summary: "Resilient queues, idempotency, and graceful timeouts in production services."
        ),
        Book(
            id: "local-first-ai",
            title: "User-Owned AI Interfaces",
            author: "Claire Moreau",
            genre: "AI",
            price: 34.00,
            inStock: true,
            summary: "Building web and mobile assistants that connect to each user's own AI account."
        ),
        Book(
            id: "typography-pocket",
            title: "Pocket Guide to Mobile Type",
            author: "Henrik Lind",
            genre: "Design",
            price: 26.00,
            inStock: false,
            summary: "Dynamic Type, contrast, and readable hierarchy on small screens."
        ),
    ]

    private(set) var cart: [CartItem] = []

    var genres: [String] {
        ["All"] + Array(Set(books.map(\.genre))).sorted()
    }

    var cartCount: Int {
        cart.reduce(0) { $0 + $1.quantity }
    }

    var cartTotal: Double {
        cart.reduce(0) { $0 + $1.subtotal }
    }

    func filteredBooks(query: String, genre: String) -> [Book] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return books.filter { book in
            let matchesGenre = genre == "All" || book.genre == genre
            let matchesQuery = trimmed.isEmpty
                || book.title.lowercased().contains(trimmed)
                || book.author.lowercased().contains(trimmed)
                || book.genre.lowercased().contains(trimmed)
                || book.summary.lowercased().contains(trimmed)
            return matchesGenre && matchesQuery
        }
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
    }

    func clearCart() {
        cart.removeAll()
    }

    // Executes a tool call sent from AI Connect's JS bridge and returns a JSON string result.
    func handleToolCall(name: String, args: [String: Any]) -> String {
        switch name {
        case "search_books":
            let query = (args["query"] as? String) ?? ""
            let matches = filteredBooks(query: query, genre: "All")
            return encodeJSON(matches)

        case "get_cart":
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
                return serializeDict(["ok": false, "error": "Missing book_id"])
            }
            if let added = addToCart(bookId: bookId) {
                return serializeDict([
                    "ok": true,
                    "added": added.title,
                    "cartCount": cartCount,
                    "cartTotal": String(format: "$%.2f", cartTotal),
                ])
            }
            return serializeDict(["ok": false, "error": "Book not found or out of stock: \(bookId)"])

        case "get_store_info":
            return serializeDict([
                "name": "AI Connect iOS Bookshop",
                "hours": "Mon–Sat 9:00–19:00, Sun 10:00–17:00",
                "delivery": "Free delivery on orders over $50; standard shipping $4.95.",
                "platform": "iOS 18+ SwiftUI + WKWebView",
            ])

        default:
            return serializeDict(["error": "Unknown tool: \(name)"])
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
