// Abhijeet Cherungottil
// ToolLogView.swift
// Sheet displaying live Swift <-> AI Connect tool calls handled through WKScriptMessageHandlerWithReply.

import SwiftUI

struct ToolLogView: View {
    let store: BookStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if store.toolEvents.isEmpty {
                    ContentUnavailableView(
                        "No Tool Calls Yet",
                        systemImage: "wrench.and.screwdriver",
                        description: Text("When the AI assistant calls native Swift tools like search_books or add_to_cart, they will appear here live.")
                    )
                } else {
                    List(store.toolEvents) { event in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(event.toolName)
                                    .font(.headline.monospaced())
                                Spacer()
                                Text(event.timestamp, style: .time)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Text(event.summary)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
            .navigationTitle("Native Tool Calls")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !store.toolEvents.isEmpty {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Clear") { store.clearToolEvents() }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
