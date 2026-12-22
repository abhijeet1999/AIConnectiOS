// Abhijeet Cherungottil
// CartView.swift
// Native SwiftUI shopping cart with Checkout, Order History, and live sync with AI Connect tool calls.

import SwiftUI

struct CartView: View {
    let store: BookStore
    @State private var lastPlacedOrder: Order?

    var body: some View {
        NavigationStack {
            List {
                if store.cart.isEmpty {
                    Section {
                        ContentUnavailableView(
                            "Your Cart is Empty",
                            systemImage: "cart",
                            description: Text("Add books from the Catalog or ask the AI assistant to add one for you.")
                        )
                    }
                } else {
                    Section("Items") {
                        ForEach(store.cart) { item in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.book.title)
                                        .font(.headline)
                                    Text(item.subtotal, format: .currency(code: "USD"))
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                HStack(spacing: 12) {
                                    Button {
                                        store.updateQuantity(bookId: item.id, delta: -1)
                                    } label: {
                                        Image(systemName: "minus.circle")
                                    }
                                    .buttonStyle(.borderless)

                                    Text("\(item.quantity)")
                                        .monospacedDigit()
                                        .frame(minWidth: 20)

                                    Button {
                                        store.updateQuantity(bookId: item.id, delta: 1)
                                    } label: {
                                        Image(systemName: "plus.circle")
                                    }
                                    .buttonStyle(.borderless)
                                }
                            }
                        }
                    }

                    Section {
                        HStack {
                            Text("Total")
                                .font(.headline)
                            Spacer()
                            Text(store.cartTotal, format: .currency(code: "USD"))
                                .font(.headline)
                        }

                        Button {
                            lastPlacedOrder = store.placeOrder()
                        } label: {
                            Label("Place Order", systemImage: "checkmark.circle.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                    }
                }

                if !store.orders.isEmpty {
                    Section("Order History") {
                        ForEach(store.orders) { order in
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(order.id)
                                        .font(.headline.monospaced())
                                    Spacer()
                                    Text(order.total, format: .currency(code: "USD"))
                                        .font(.subheadline.weight(.semibold))
                                }
                                Text(order.date, format: .dateTime.month().day().hour().minute())
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Text(order.items.map { "\($0.book.title) ×\($0.quantity)" }.joined(separator: ", "))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }
            }
            .navigationTitle("Cart")
            .toolbar {
                if !store.cart.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Clear", role: .destructive) {
                            store.clearCart()
                        }
                    }
                }
            }
            .alert(
                "Order Placed",
                isPresented: Binding(
                    get: { lastPlacedOrder != nil },
                    set: { if !$0 { lastPlacedOrder = nil } }
                ),
                presenting: lastPlacedOrder
            ) { _ in
                Button("OK", role: .cancel) {}
            } message: { order in
                Text("Order \(order.id) for \(order.total, format: .currency(code: "USD")) has been saved to your Order History.")
            }
        }
    }
}
