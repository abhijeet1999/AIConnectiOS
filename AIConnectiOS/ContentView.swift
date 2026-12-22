// Abhijeet Cherungottil
// ContentView.swift
// Root 3-tab SwiftUI interface: Catalog, AI Connect Assistant (with live tool inspector & prompt suggestions), and Cart.

import SwiftUI
import UIKit

enum AppTab: Hashable {
    case catalog
    case askAI
    case cart
}

struct ContentView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var store = BookStore()
    @State private var selectedTab: AppTab = .catalog
    @State private var isLoading = true
    @State private var reloadTrigger = 0
    @State private var showingToolLog = false
    @State private var showingSiteKeySheet = false
    @State private var siteKey: String? = SiteKeyStore.load()
    @State private var suggestedPrompt: String?

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Catalog", systemImage: "books.vertical", value: AppTab.catalog) {
                CatalogView(store: store) { book in
                    suggestedPrompt = "Tell me about \"\(book.title)\" by \(book.author) and whether it's in stock."
                    selectedTab = .askAI
                }
            }

            Tab("Ask AI", systemImage: "sparkles", value: AppTab.askAI) {
                NavigationStack {
                    VStack(spacing: 0) {
                        if let prompt = suggestedPrompt {
                            HStack(spacing: 8) {
                                Image(systemName: "sparkles")
                                    .foregroundStyle(Color.accentColor)
                                Text(prompt)
                                    .font(.caption)
                                    .lineLimit(2)
                                Spacer()
                                Button("Copy") {
                                    UIPasteboard.general.string = prompt
                                }
                                .buttonStyle(.bordered)
                                .controlSize(.mini)
                                Button {
                                    suggestedPrompt = nil
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(.secondary)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(.bar)
                        }

                        ZStack {
                            AIConnectWebView(
                                html: BookshopPage.html(siteKey: siteKey),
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
                    }
                    .navigationTitle("Ask AI")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button {
                                showingToolLog = true
                            } label: {
                                Label("Tools (\(store.toolEvents.count))", systemImage: "wrench.and.screwdriver")
                                    .labelStyle(.titleAndIcon)
                                    .font(.caption.weight(.medium))
                            }
                        }
                        ToolbarItemGroup(placement: .topBarTrailing) {
                            Button {
                                showingSiteKeySheet = true
                            } label: {
                                Image(systemName: siteKey == nil ? "key" : "key.fill")
                            }
                            .accessibilityLabel("Configure TensorPass Site Key")

                            Button {
                                reloadTrigger += 1
                            } label: {
                                Image(systemName: "arrow.clockwise")
                            }
                            .accessibilityLabel("Reload AI Connect")
                        }
                    }
                    .sheet(isPresented: $showingToolLog) {
                        ToolLogView(store: store)
                    }
                    .sheet(isPresented: $showingSiteKeySheet) {
                        SiteKeySheet(currentKey: siteKey) { updatedKey in
                            siteKey = updatedKey
                            reloadTrigger += 1
                        }
                    }
                }
            }

            Tab("Cart", systemImage: "cart", value: AppTab.cart) {
                CartView(store: store)
            }
            .badge(store.cartCount)
        }
    }
}

#Preview {
    ContentView()
}
