import SwiftUI

struct ReviewListView: View {
    @ObservedObject var viewModel: ReviewListViewModel

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.entries.isEmpty {
                    emptyState
                } else {
                    List(viewModel.entries) { entry in
                        NavigationLink {
                            ReviewDetailView(entry: entry)
                        } label: {
                            ReviewEntryRow(entry: entry)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Review History")
            .onAppear {
                viewModel.loadEntries()
            }
        }
    }

    private var emptyState: some View {
        VStack(alignment: .center, spacing: 12) {
            Text("No saved decisions yet.")
                .font(.headline)

            if let loadErrorMessage = viewModel.loadErrorMessage {
                Text(loadErrorMessage)
                    .foregroundStyle(.red)
            } else {
                Text("Complete a training action to add the first review entry.")
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

private struct ReviewEntryRow: View {
    let entry: ReviewEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(entry.spotSummary)
                .font(.headline)

            Text(entry.categorySummary)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("Source: \(entry.sourceSummary)")
                .font(.footnote)
                .foregroundStyle(.secondary)

            Text(entry.boardSummary)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("Action: \(entry.actionSummary)  Recommendation: \(entry.feedback.recommendedAction.title)")
                .font(.footnote)

            Text("Theme: \(entry.feedback.coachingConcept.decisionTheme.title)")
                .font(.footnote)
                .foregroundStyle(.secondary)

            Text(entry.feedback.isBroadlyReasonable ? "Broadly reasonable" : "Not broadly reasonable")
                .font(.footnote)
                .foregroundStyle(entry.feedback.isBroadlyReasonable ? .green : .secondary)

            Text(entry.timestamp.formatted(date: .abbreviated, time: .shortened))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ReviewListView(viewModel: ReviewListViewModel())
}
