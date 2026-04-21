import SwiftUI

struct BenchmarkResultDetailView: View {
    let record: BenchmarkResultRecord

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                summarySection
                metricsSection(title: "Strategy A", name: record.strategyA.displayName, metrics: record.metricsA)
                metricsSection(title: "Strategy B", name: record.strategyB.displayName, metrics: record.metricsB)
                comparisonSection
                filtersSection
                breakdownsSection
                interpretationsSection

                if let note = record.note {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Note")
                            .font(.headline)
                        Text(note)
                            .foregroundStyle(.secondary)
                    }
                }

                NavigationLink {
                    BenchmarkComparisonView(
                        viewModel: BenchmarkComparisonViewModel(baseline: record)
                    )
                } label: {
                    Text("Compare with another run")
                }
                .buttonStyle(.bordered)
            }
            .padding()
        }
        .navigationTitle("Result Detail")
    }

    private var summarySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("\(record.strategyA.displayName) vs \(record.strategyB.displayName)")
                .font(.title3)
                .fontWeight(.semibold)
            detailRow(label: "Saved", value: record.timestamp.formatted(date: .abbreviated, time: .standard))
            detailRow(label: "Sample size", value: "\(record.sampleSize)")
            detailRow(label: "Total trials", value: "\(record.totalTrials)")
            detailRow(label: "Matched spots", value: "\(record.matchedSpotCount)")
            if let packName = record.spotPackName {
                detailRow(label: "Pack", value: packName)
            } else {
                detailRow(label: "Pack", value: "None")
            }
        }
    }

    private var breakdownsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !record.breakdowns.isEmpty {
                Text("Breakdowns")
                    .font(.headline)
            }

            ForEach(record.breakdowns) { breakdown in
                VStack(alignment: .leading, spacing: 8) {
                    Text(breakdown.dimension.title)
                        .font(.subheadline)
                        .fontWeight(.medium)

                    ForEach(breakdown.segments) { segment in
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(segment.label) • \(segment.sampleCount) trial\(segment.sampleCount == 1 ? "" : "s")")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                            detailRow(
                                label: record.strategyA.displayName,
                                value: segmentSummary(metrics: segment.strategyA)
                            )
                            detailRow(
                                label: record.strategyB.displayName,
                                value: segmentSummary(metrics: segment.strategyB)
                            )
                        }
                    }
                }
            }
        }
    }

    private var interpretationsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !record.interpretations.isEmpty {
                Text("Interpretation")
                    .font(.headline)
            }

            ForEach(record.interpretations) { note in
                Text(note.summary)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func metricsSection(title: String, name: String, metrics: BenchmarkResultRecord.Metrics) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            detailRow(label: "Profile", value: name)
            detailRow(label: "Reasonable rate (proxy)", value: percent(metrics.reasonableDecisionRate))
            detailRow(label: "Heuristic score (proxy)", value: "\(metrics.heuristicScoreProxy)")
            detailRow(label: "Fold", value: "\(metrics.count(for: .fold))")
            detailRow(label: "Check", value: "\(metrics.count(for: .check))")
            detailRow(label: "Call", value: "\(metrics.count(for: .call))")
            detailRow(label: "Raise", value: "\(metrics.count(for: .raise))")
        }
    }

    private var comparisonSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Proxy Comparison")
                .font(.headline)
            detailRow(label: "\(record.strategyA.displayName) proxy wins", value: "\(record.comparison.strategyAProxyWins)")
            detailRow(label: "\(record.strategyB.displayName) proxy wins", value: "\(record.comparison.strategyBProxyWins)")
            detailRow(label: "Ties", value: "\(record.comparison.tieCount)")
        }
    }

    private var filtersSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Filters")
                .font(.headline)
            detailRow(label: "Source", value: record.sourceFilter.title)
            detailRow(label: "Street", value: record.streetFilter.title)
            detailRow(label: "Difficulty", value: record.difficultyFilter.title)
            detailRow(label: "Scenario", value: record.scenarioFilter.title)
        }
    }

    private func detailRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
        }
        .font(.footnote)
    }

    private func percent(_ value: Double) -> String {
        "\(Int((value * 100).rounded()))%"
    }

    private func segmentSummary(metrics: BenchmarkStrategyBreakdownMetrics) -> String {
        "rate \(percent(metrics.reasonableDecisionRate)) • aggro \(percent(metrics.aggressionRate)) • continue \(percent(metrics.continueRate))"
    }
}
