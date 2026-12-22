// Abhijeet Cherungottil
// BookDetailView.swift
// Detail sheet for a book with wishlist toggle, Add to Cart, and "Ask AI about this book" handoff to the Ask AI tab.

import SwiftUI

struct BookDetailView: View {
    let book: Book
    let store: BookStore
    let onAskAI: (Book) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 18)
                            .fill(Color.accentColor.gradient.opacity(0.18))
                            .frame(height: 160)
                        Image(systemName: book.symbol)
                            .font(.system(size: 56))
                            .foregroundStyle(Color.accentColor)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text(book.genre.uppercased())
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Text(book.title)
                            .font(.title2.bold())
                        Text("by \(book.author)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    HStack(spacing: 16) {
                        Label(String(format: "%.1f", book.rating), systemImage: "star.fill")
                            .foregroundStyle(.orange)
                        Label("\(book.pages) pages", systemImage: "book.pages")
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(book.price, format: .currency(code: "USD"))
                            .font(.title3.bold())
                    }
                    .font(.subheadline)

                    Text(book.summary)
                        .font(.body)

                    VStack(spacing: 10) {
                        Button {
                            store.addToCart(bookId: book.id)
                            dismiss()
                        } label: {
                            Label(book.inStock ? "Add to Cart" : "Out of Stock", systemImage: "cart.badge.plus")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .disabled(!book.inStock)

                        Button {
                            dismiss()
                            onAskAI(book)
                        } label: {
                            Label("Ask AI About This Book", systemImage: "sparkles")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.large)
                    }
                }
                .padding()
            }
            .navigationTitle("Book Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        store.toggleWishlist(bookId: book.id)
                    } label: {
                        Image(systemName: store.isWishlisted(book.id) ? "heart.fill" : "heart")
                            .foregroundStyle(store.isWishlisted(book.id) ? .red : .primary)
                    }
                    .accessibilityLabel("Toggle wishlist")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
