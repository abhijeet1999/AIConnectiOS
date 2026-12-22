// Abhijeet Cherungottil
// ContentView.swift
// The screen that hosts the bookshop page, syncing iOS Light/Dark mode and providing reload and loading state.

import SwiftUI

struct ContentView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var isLoading = true
    @State private var reloadTrigger = 0

    var body: some View {
        NavigationStack {
            ZStack {
                AIConnectWebView(
                    html: BookshopPage.html,
                    baseURL: BookshopPage.baseURL,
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
            .navigationTitle("Bookshop")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        reloadTrigger += 1
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .accessibilityLabel("Reload page")
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
