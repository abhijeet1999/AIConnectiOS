// Abhijeet Cherungottil
// ContentView.swift
// Root 3-tab SwiftUI interface: native Book Catalog, AI Connect Assistant (wired to BookStore tools), and Cart.

import SwiftUI

struct ContentView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var store = BookStore()
    @State private var isLoading = true
    @State private var reloadTrigger = 0

    var body: some View {
        TabView {
            Tab("Catalog", systemImage: "books.vertical") {
                CatalogView(store: store)
            }

            Tab("Ask AI", systemImage: "sparkles") {
                NavigationStack {
                    ZStack {
                        AIConnectWebView(
                            html: BookshopPage.html,
                            baseURL: BookshopPage.baseURL,
                            store: store,
                            colorScheme: colorScheme,
                            reloadTrigger: reloadTrigger,
                            isLoading: $isLoading
                        )
                        .ignoresSafeArea(edges: .bottom)

                        if isLoading {
                            ProgressView("Loading AI Connect…")
                                .padding()
                                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .navigationTitle("Ask AI")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button {
                                reloadTrigger += 1
                            } label: {
                                Image(systemName: "arrow.clockwise")
                            }
                            .accessibilityLabel("Reload AI Connect")
                        }
                    }
                }
            }

            Tab("Cart", systemImage: "cart") {
                CartView(store: store)
            }
            .badge(store.cartCount)
        }
    }
}

#Preview {
    ContentView()
}
