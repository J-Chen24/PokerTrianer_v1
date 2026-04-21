import SwiftUI

struct SimulationResultView: View {
    let result: SimulationResult

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Simulation Results")
                .font(.headline)

            detailRow(label: "Strategy A", value: result.strategyA.profile.title)
            detailRow(label: "Strategy B", value: result.strategyB.profile.title)
            detailRow(label: "Trials", value: "\(result.totalTrials)")
            detailRow(label: "Matched spots", value: "\(result.matchedSpotCount)")

            strategySection(title: "Strategy A Metrics", metrics: result.strategyA)
            strategySection(title: "Strategy B Metrics", metrics: result.strategyB)

            VStack(alignment: .leading, spacing: 8) {
                Text("Proxy Comparison")
                    .font(.headline)
                Text("\(result.strategyA.profile.title): \(result.comparison.strategyAProxyWins)")
                Text("\(result.strategyB.profile.title): \(result.comparison.strategyBProxyWins)")
                Text("Ties: \(result.comparison.tieCount)")
            }

            if let note = result.note {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Note")
                        .font(.headline)
                    Text(note)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func strategySection(title: String, metrics: StrategySimulationMetrics) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            detailRow(label: "Reasonable rate", value: "\(Int((metrics.reasonableDecisionRate * 100).rounded()))%")
            detailRow(label: "Heuristic score proxy", value: "\(metrics.heuristicScoreProxy)")
            detailRow(label: "Fold", value: "\(metrics.actionCounts[.fold, default: 0])")
            detailRow(label: "Check", value: "\(metrics.actionCounts[.check, default: 0])")
            detailRow(label: "Call", value: "\(metrics.actionCounts[.call, default: 0])")
            detailRow(label: "Raise", value: "\(metrics.actionCounts[.raise, default: 0])")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func detailRow(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
        }
    }
}

#Preview {
    SimulationResultView(
        result: SimulationRunner().run(
            config: SimulationConfig(
                strategyA: .builtIn(.baselineHeuristic),
                strategyB: .builtIn(.tightAggressive),
                sampleSize: 20,
                sourceFilter: .all,
                streetFilter: .all,
                difficultyFilter: .all,
                scenarioFilter: .all
            )
        )
    )
}
