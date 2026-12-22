// Abhijeet Cherungottil
// CatalogView.swift
// Native SwiftUI book catalog with search, genre filter chips, and one-tap Add to Cart.

import SwiftUI

struct CatalogView: View {
    let store: BookStore
    @State private var searchText = ""
    @State private var selectedGenre = "All"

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
                    ForEach(books) { book in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(book.title)
                                        .font(.headline)
                                    Text("\(book.author) · \(book.genre)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(book.price, format: .currency(code: "USD"))
                                    .font(.subheadline.weight(.semibold))
                            }

                            Text(book.summary)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)

                            HStack {
                                Label(
                                    book.inStock ? "In stock" : "Out of stock",
                                    systemImage: book.inStock ? "checkmark.circle.fill" : "xmark.circle.fill"
                                )
                                .font(.caption)
                                .foregroundStyle(book.inStock ? .green : .secondary)

                                Spacer()

                                Button("Add to Cart") {
                                    store.addToCart(bookId: book.id)
                                }
                                .buttonStyle(.borderedProminent)
                                .controlSize(.small)
                                .disabled(!book.inStock)
                            }
                            .padding(.top, 2)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("Bookshop")
            .searchable(text: $searchText, prompt: "Search books or authors")
        }
    }
}
