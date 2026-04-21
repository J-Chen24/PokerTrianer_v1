import SwiftUI

struct BenchmarkComparisonView: View {
    @StateObject var viewModel: BenchmarkComparisonViewModel

    var body: some View {
        List {
            Section("Baseline (A)") {
                summaryRows(record: viewModel.baseline)
            }

            Section("Candidate (B)") {
                if viewModel.availableRecords.isEmpty {
                    Text("No other saved runs to compare with.")
                        .foregroundStyle(.secondary)
                } else if let candidate = viewModel.candidate {
                    summaryRows(record: candidate)
                    Button("Change candidate") {
                        viewModel.candidate = nil
                    }
                } else {
                    ForEach(viewModel.availableRecords) { record in
                        Button {
                            viewModel.candidate = record
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("\(record.strategyA.displayName) vs \(record.strategyB.displayName)")
                                Text(record.timestamp.formatted(date: .abbreviated, time: .shortened))
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if let comparison = viewModel.comparison {
                Section("Differences (B minus A)") {
                    ForEach(comparison.rows.indices, id: \.self) { index in
                        comparisonRowView(comparison.rows[index])
                    }
                }

                ForEach(comparison.breakdownSections) { section in
                    Section(section.title) {
                        ForEach(section.rows.indices, id: \.self) { index in
                            comparisonRowView(section.rows[index])
                        }
                    }
                }

                if !comparison.interpretationNotes.isEmpty {
                    Section("Interpretation") {
                        ForEach(Array(comparison.interpretationNotes.enumerated()), id: \.offset) { _, note in
                            Text(note)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section {
                    Text(comparison.note)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            if let errorMessage = viewModel.errorMessage {
                Section {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }
        }
        .navigationTitle("Compare")
        .onAppear {
            viewModel.loadCandidates()
        }
    }

    private func comparisonRowView(_ row: BenchmarkComparison.MetricRow) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(row.label)
                .font(.footnote)
                .foregroundStyle(.secondary)
            HStack {
                Text("A: \(row.valueA)")
                Spacer()
                Text("B: \(row.valueB)")
                if let delta = row.deltaDescription {
                    Spacer()
                    Text("Δ \(delta)")
                        .foregroundStyle(Color.accentColor)
                }
            }
            .font(.footnote)
        }
    }

    private func summaryRows(record: BenchmarkResultRecord) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(record.strategyA.displayName) vs \(record.strategyB.displayName)")
                .fontWeight(.semibold)
            Text(record.timestamp.formatted(date: .abbreviated, time: .shortened))
                .font(.footnote)
                .foregroundStyle(.secondary)
            Text("n=\(record.sampleSize) • trials=\(record.totalTrials) • matched=\(record.matchedSpotCount)")
                .font(.footnote)
                .foregroundStyle(.secondary)
            if let pack = record.spotPackName {
                Text("pack: \(pack)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
