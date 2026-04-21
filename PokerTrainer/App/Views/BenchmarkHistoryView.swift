import SwiftUI

struct BenchmarkHistoryView: View {
    @StateObject var viewModel: BenchmarkHistoryViewModel

    var body: some View {
        List {
            Section {
                Text("Completed simulation runs are saved here so you can revisit or compare them. Numbers are heuristic proxies, not solver output.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            if viewModel.records.isEmpty {
                Section("History") {
                    Text("No benchmark runs saved yet.")
                        .foregroundStyle(.secondary)
                }
            } else {
                Section("History") {
                    ForEach(viewModel.records) { record in
                        NavigationLink {
                            BenchmarkResultDetailView(record: record)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(title(for: record))
                                Text(subtitle(for: record))
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .onDelete(perform: viewModel.deleteRecords)
                }
            }

            if let errorMessage = viewModel.errorMessage {
                Section {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }
        }
        .navigationTitle("Benchmark History")
        .onAppear {
            viewModel.loadRecords()
        }
    }

    private func title(for record: BenchmarkResultRecord) -> String {
        "\(record.strategyA.displayName) vs \(record.strategyB.displayName)"
    }

    private func subtitle(for record: BenchmarkResultRecord) -> String {
        let dateText = record.timestamp.formatted(date: .abbreviated, time: .shortened)
        let packText = record.spotPackName.map { "pack: \($0)" } ?? "no pack"
        return "\(dateText) • n=\(record.sampleSize) • \(packText)"
    }
}

#Preview {
    NavigationStack {
        BenchmarkHistoryView(viewModel: BenchmarkHistoryViewModel())
    }
}
