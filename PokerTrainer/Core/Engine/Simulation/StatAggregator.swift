import Foundation

struct StatAggregator {
    private(set) var actionCounts: [ActionType: Int] = [:]
    private(set) var reasonableDecisionCount = 0

    mutating func record(action: PlayerAction, feedback: TrainingFeedback) {
        actionCounts[action.type, default: 0] += 1
        if feedback.isBroadlyReasonable {
            reasonableDecisionCount += 1
        }
    }

    func metrics(for profile: StrategyProfileReference) -> StrategySimulationMetrics {
        StrategySimulationMetrics(
            profile: profile,
            actionCounts: actionCounts,
            reasonableDecisionCount: reasonableDecisionCount,
            heuristicScoreProxy: reasonableDecisionCount
        )
    }
}
