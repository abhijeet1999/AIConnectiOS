// Abhijeet Cherungottil
// BookStoreTests.swift
// Unit tests for the BookStore's catalog search, cart, wishlist, checkout, persistence, and AI Connect tool handling.

import Foundation
import Testing
@testable import AIConnectiOS

@MainActor
struct BookStoreTests {
    // A fresh, isolated UserDefaults suite per test so no test sees another test's saved cart.
    private func makeStore() -> (BookStore, UserDefaults) {
        let suite = "test.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return (BookStore(defaults: defaults), defaults)
    }

    private func json(_ text: String) throws -> [String: Any] {
        let data = try #require(text.data(using: .utf8))
        return try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
    }

    @Test func searchFindsBooksByTitleAuthorAndGenre() {
        let (store, _) = makeStore()
        #expect(store.filteredBooks(query: "swift", genre: "All").count >= 2)
        #expect(store.filteredBooks(query: "claire moreau", genre: "All").map(\.id) == ["local-first-ai"])
        #expect(store.filteredBooks(query: "", genre: "AI").map(\.id) == ["local-first-ai"])
        #expect(store.filteredBooks(query: "no-such-book", genre: "All").isEmpty)
    }

    @Test func addingTheSameBookIncrementsQuantityAndTotal() {
        let (store, _) = makeStore()
        store.addToCart(bookId: "local-first-ai")
        store.addToCart(bookId: "local-first-ai")
        #expect(store.cart.count == 1)
        #expect(store.cart.first?.quantity == 2)
        #expect(store.cartCount == 2)
        #expect(store.cartTotal == 68.00)
    }

    @Test func outOfStockBooksCannotBeAdded() throws {
        let (store, _) = makeStore()
        #expect(store.addToCart(bookId: "typography-pocket") == nil)
        #expect(store.cart.isEmpty)

        let reply = try json(store.handleToolCall(name: "add_to_cart", args: ["book_id": "typography-pocket"]))
        #expect(reply["ok"] as? Bool == false)
    }

    @Test func decreasingQuantityToZeroRemovesTheItem() {
        let (store, _) = makeStore()
        store.addToCart(bookId: "swift-concurrency")
        store.updateQuantity(bookId: "swift-concurrency", delta: -1)
        #expect(store.cart.isEmpty)
        #expect(store.cartTotal == 0)
    }

    @Test func wishlistTogglesAndFiltersSavedBooks() {
        let (store, _) = makeStore()
        #expect(store.toggleWishlist(bookId: "webkit-internals") == true)
        #expect(store.isWishlisted("webkit-internals"))
        #expect(store.filteredBooks(query: "", genre: "Saved").map(\.id) == ["webkit-internals"])
        #expect(store.toggleWishlist(bookId: "webkit-internals") == false)
        #expect(store.wishlistBooks.isEmpty)
        #expect(store.toggleWishlist(bookId: "does-not-exist") == nil)
    }

    @Test func placingAnOrderEmptiesTheCartAndRecordsHistory() throws {
        let (store, _) = makeStore()

        let emptyReply = try json(store.handleToolCall(name: "place_order", args: [:]))
        #expect(emptyReply["ok"] as? Bool == false)

        store.addToCart(bookId: "swiftui-craft")
        store.addToCart(bookId: "distributed-notes")
        let order = try #require(store.placeOrder())

        #expect(order.total == 92.00)
        #expect(order.items.count == 2)
        #expect(store.cart.isEmpty)
        #expect(store.orders.first?.id == order.id)
    }

    @Test func cartWishlistAndOrdersPersistAcrossStoreInstances() {
        let (store, defaults) = makeStore()
        store.addToCart(bookId: "swift-concurrency")
        store.toggleWishlist(bookId: "local-first-ai")
        store.placeOrder()
        store.addToCart(bookId: "webkit-internals")

        let reloaded = BookStore(defaults: defaults)
        #expect(reloaded.cart.map(\.book.id) == ["webkit-internals"])
        #expect(reloaded.isWishlisted("local-first-ai"))
        #expect(reloaded.orders.count == 1)
    }

    @Test func aiToolCallsReturnJSONAndAreLogged() throws {
        let (store, _) = makeStore()

        // "design" matches a title, a summary, and a genre, so three books come back.
        let searchText = store.handleToolCall(name: "search_books", args: ["query": "design"])
        let data = try #require(searchText.data(using: .utf8))
        let results = try #require(try JSONSerialization.jsonObject(with: data) as? [[String: Any]])
        #expect(results.count == 3)
        #expect(results.allSatisfy { ($0["title"] as? String)?.isEmpty == false })

        let info = try json(store.handleToolCall(name: "get_store_info", args: [:]))
        #expect((info["hours"] as? String)?.isEmpty == false)

        let unknown = try json(store.handleToolCall(name: "launch_rockets", args: [:]))
        #expect((unknown["error"] as? String)?.contains("Unknown tool") == true)

        #expect(store.toolEvents.count == 3)
        #expect(store.toolEvents.first?.toolName == "launch_rockets")
    }

    @Test func aiAddToCartThenWishlistUpdatesNativeState() throws {
        let (store, _) = makeStore()
        let added = try json(store.handleToolCall(name: "add_to_cart", args: ["book_id": "local-first-ai"]))
        #expect(added["ok"] as? Bool == true)
        #expect(added["cartCount"] as? Int == 1)
        #expect(store.cartCount == 1)

        _ = store.handleToolCall(name: "toggle_wishlist", args: ["book_id": "local-first-ai"])
        #expect(store.isWishlisted("local-first-ai"))
    }

    @Test func bookshopPageSanitizesAndOmitsSiteKeyCleanly() {
        let withoutKey = BookshopPage.html(siteKey: nil)
        #expect(!withoutKey.contains("data-site-key"))
        #expect(withoutKey.contains("inputSchema:"))

        let withSyntheticKey = BookshopPage.html(siteKey: " demo_key-123\"<> ")
        #expect(withSyntheticKey.contains("data-site-key=\"demo_key-123\""))
    }

    @Test func keychainSiteKeyStoreRoundTripsAndDeletes() {
        let testService = "com.abhijeet.AIConnectiOS.tests.\(UUID().uuidString)"
        let testAccount = "synthetic-site-key"
        defer { SiteKeyStore.delete(service: testService, account: testAccount) }

        #expect(SiteKeyStore.load(service: testService, account: testAccount) == nil)
        #expect(SiteKeyStore.save("synthetic_value-42", service: testService, account: testAccount))
        #expect(SiteKeyStore.load(service: testService, account: testAccount) == "synthetic_value-42")
        #expect(SiteKeyStore.delete(service: testService, account: testAccount))
        #expect(SiteKeyStore.load(service: testService, account: testAccount) == nil)
    }
}
