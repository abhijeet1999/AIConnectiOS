// Abhijeet Cherungottil
// CatalogView.swift
// Native SwiftUI book catalog with search, genre/wishlist filters, book detail sheets, and quick cart/wishlist actions.

import SwiftUI

struct CatalogView: View {
    let store: BookStore
    let onAskAI: (Book) -> Void

    @State private var searchText = ""
    @State private var selectedGenre = "All"
    @State private var selectedBook: Book?

    private var books: [Book] {
        store.filteredBooks(query: searchText, genre: selectedGenre)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(store.genres, id: \.self) { genre in
                                Button {
                                    selectedGenre = genre
                                } label: {
                                    Text(genre)
                                        .font(.subheadline.weight(.medium))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(
                                            selectedGenre == genre ? Color.accentColor : Color.secondary.opacity(0.15),
                                            in: Capsule()
                                        )
                                        .foregroundStyle(selectedGenre == genre ? .white : .primary)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                }

                Section {
                    if books.isEmpty {
                        ContentUnavailableView(
                            selectedGenre == "Saved" ? "No Saved Books" : "No Matching Books",
                            systemImage: selectedGenre == "Saved" ? "heart" : "magnifyingglass",
                            description: Text(
                                selectedGenre == "Saved"
                                    ? "Tap the heart on any book to save it for later."
                                    : "Try a different keyword or filter."
                            )
                        )
                    } else {
                        ForEach(books) { book in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack(alignment: .top, spacing: 12) {
                                    Image(systemName: book.symbol)
                                        .font(.title2)
                                        .foregroundStyle(Color.accentColor)
                                        .frame(width: 36, height: 36)
                                        .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(book.title)
                                            .font(.headline)
                                        Text("\(book.author) · \(book.genre)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }

                                    Spacer()

                                    VStack(alignment: .trailing, spacing: 4) {
                                        Text(book.price, format: .currency(code: "USD"))
                                            .font(.subheadline.weight(.semibold))
                                        Button {
                                            store.toggleWishlist(bookId: book.id)
                                        } label: {
                                            Image(systemName: store.isWishlisted(book.id) ? "heart.fill" : "heart")
                                                .foregroundStyle(store.isWishlisted(book.id) ? .red : .secondary)
                                        }
                                        .buttonStyle(.borderless)
                                        .accessibilityLabel("Toggle wishlist for \(book.title)")
                                    }
                                }

                                Text(book.summary)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)

                                HStack {
                                    Label(
                                        book.inStock ? "In stock" : "Out of stock",
                                        systemImage: book.inStock ? "checkmark.circle.fill" : "xmark.circle.fill"
                                    )
                                    .font(.caption)
                                    .foregroundStyle(book.inStock ? .green : .secondary)

                                    Spacer()

                                    Button("Details") {
                                        selectedBook = book
                                    }
                                    .buttonStyle(.bordered)
                                    .controlSize(.small)

                                    Button("Add") {
                                        store.addToCart(bookId: book.id)
                                    }
                                    .buttonStyle(.borderedProminent)
                                    .controlSize(.small)
                                    .disabled(!book.inStock)
                                }
                                .padding(.top, 2)
                            }
                            .padding(.vertical, 4)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                selectedBook = book
                            }
                        }
                    }
                }
            }
            .navigationTitle("Bookshop")
            .searchable(text: $searchText, prompt: "Search books or authors")
            .sheet(item: $selectedBook) { book in
                BookDetailView(book: book, store: store, onAskAI: onAskAI)
            }
        }
    }
}
