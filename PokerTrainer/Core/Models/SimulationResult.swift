import Foundation

struct StrategySimulationMetrics: Equatable {
    let profile: StrategyProfileReference
    let actionCounts: [ActionType: Int]
    let reasonableDecisionCount: Int
    let heuristicScoreProxy: Int

    var reasonableDecisionRate: Double {
        let total = actionCounts.values.reduce(0, +)
        guard total > 0 else {
            return 0
        }

        return Double(reasonableDecisionCount) / Double(total)
    }
}

struct SimulationComparisonSummary: Equatable {
    let strategyAProxyWins: Int
    let strategyBProxyWins: Int
    let tieCount: Int
}

struct SimulationResult: Equatable {
    let config: SimulationConfig
    let totalTrials: Int
    let matchedSpotCount: Int
    let strategyA: StrategySimulationMetrics
    let strategyB: StrategySimulationMetrics
    let comparison: SimulationComparisonSummary
    let breakdowns: [BenchmarkBreakdown]
    let interpretations: [BenchmarkInterpretation]
    let note: String?
}
