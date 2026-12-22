// The screen that hosts the bookshop page. The page itself lives in BookshopPage.swift.

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            AIConnectWebView(html: BookshopPage.html, baseURL: BookshopPage.baseURL)
                .ignoresSafeArea(edges: .bottom)
                .navigationTitle("Bookshop")
                .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    ContentView()
}
