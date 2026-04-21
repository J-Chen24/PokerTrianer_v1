import SwiftUI

struct OfflineAnalysisQueueView: View {
    @ObservedObject var viewModel: OfflineAnalysisQueueViewModel

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.items.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(viewModel.items) { item in
                            NavigationLink {
                                OfflineAnalysisQueueDetailView(item: item)
                            } label: {
                                OfflineAnalysisQueueRow(item: item)
                            }
                            .swipeActions {
                                Button(role: .destructive) {
                                    viewModel.delete(item)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Queued Hands")
            .onAppear {
                viewModel.loadItems()
            }
        }
    }

    private var emptyState: some View {
        VStack(alignment: .center, spacing: 12) {
            Text("No queued sandbox hands.")
                .font(.headline)

            if let loadErrorMessage = viewModel.loadErrorMessage {
                Text(loadErrorMessage)
                    .foregroundStyle(.red)
            } else {
                Text("Complete an offline sandbox hand to queue it for later coach analysis.")
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

private struct OfflineAnalysisQueueRow: View {
    let item: OfflineAnalysisQueueItem

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(item.hand.heroCards.map(\.displayText).joined(separator: " "))
                .font(.headline)
            Text(item.hand.resultSummary)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text("\(item.hand.opponentStyle.title) • \(item.status.title)")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Text(item.createdAt.formatted(date: .abbreviated, time: .shortened))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

private struct OfflineAnalysisQueueDetailView: View {
    let item: OfflineAnalysisQueueItem

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                section("Summary") {
                    detailRow(label: "Status", value: item.status.title)
                    detailRow(label: "Payload version", value: item.hand.coachUploadRequest.payloadVersion)
                    detailRow(label: "Hero", value: cardList(item.hand.heroCards))
                    detailRow(label: "Board runout", value: cardList(item.hand.boardRunout))
                    detailRow(label: "Opponent", value: item.hand.opponentStyle.title)
                    detailRow(label: "Result", value: item.hand.resultSummary)
                }

                section("Actions") {
                    ForEach(item.hand.actions) { action in
                        Text("\(action.street.title) • \(action.actor.title): \(action.action.type.title)\(action.action.amount > 0 ? " \(action.action.amount)" : "")")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .navigationTitle("Queued Hand")
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            content()
        }
    }

    private func detailRow(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
        }
    }

    private func cardList(_ cards: [Card]) -> String {
        if cards.isEmpty {
            return "-"
        }

        return cards.map(\.displayText).joined(separator: " ")
    }
}

#Preview {
    OfflineAnalysisQueueView(viewModel: OfflineAnalysisQueueViewModel())
}
