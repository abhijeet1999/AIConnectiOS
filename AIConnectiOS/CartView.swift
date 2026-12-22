// Abhijeet Cherungottil
// CartView.swift
// Native SwiftUI shopping cart synced live with both manual additions and AI Connect tool calls.

import SwiftUI

struct CartView: View {
    let store: BookStore

    var body: some View {
        NavigationStack {
            Group {
                if store.cart.isEmpty {
                    ContentUnavailableView(
                        "Your Cart is Empty",
                        systemImage: "cart",
                        description: Text("Add books from the Catalog or ask the AI assistant to add one for you.")
                    )
                } else {
                    List {
                        Section {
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
        }
    }
}
