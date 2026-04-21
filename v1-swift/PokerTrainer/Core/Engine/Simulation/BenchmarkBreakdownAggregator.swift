import Foundation

struct BenchmarkBreakdownAggregator {
    private struct StrategyAccumulator {
        var actionCounts: [ActionType: Int] = [:]
        var reasonableDecisionCount = 0

        mutating func record(action: PlayerAction, feedback: TrainingFeedback) {
            actionCounts[action.type, default: 0] += 1
            if feedback.isBroadlyReasonable {
                reasonableDecisionCount += 1
            }
        }

        func snapshot() -> BenchmarkStrategyBreakdownMetrics {
            var counts: [String: Int] = [:]
            for (action, value) in actionCounts {
                counts[action.rawValue] = value
            }

            return BenchmarkStrategyBreakdownMetrics(
                reasonableDecisionCount: reasonableDecisionCount,
                heuristicScoreProxy: reasonableDecisionCount,
                actionCounts: counts
            )
        }
    }

    private struct SegmentAccumulator {
        let key: String
        let label: String
        var sampleCount = 0
        var strategyA = StrategyAccumulator()
        var strategyB = StrategyAccumulator()
        var strategyAProxyWins = 0
        var strategyBProxyWins = 0
        var tieCount = 0

        mutating func record(
            actionA: PlayerAction,
            feedbackA: TrainingFeedback,
            actionB: PlayerAction,
            feedbackB: TrainingFeedback
        ) {
            sampleCount += 1
            strategyA.record(action: actionA, feedback: feedbackA)
            strategyB.record(action: actionB, feedback: feedbackB)

            switch (feedbackA.isBroadlyReasonable, feedbackB.isBroadlyReasonable) {
            case (true, false):
                strategyAProxyWins += 1
            case (false, true):
                strategyBProxyWins += 1
            default:
                tieCount += 1
            }
        }

        func snapshot() -> BenchmarkBreakdown.Segment {
            BenchmarkBreakdown.Segment(
                key: key,
                label: label,
                sampleCount: sampleCount,
                strategyA: strategyA.snapshot(),
                strategyB: strategyB.snapshot(),
                comparison: BenchmarkBreakdownSegmentComparison(
                    strategyAProxyWins: strategyAProxyWins,
                    strategyBProxyWins: strategyBProxyWins,
                    tieCount: tieCount
                )
            )
        }
    }

    private var storage: [BenchmarkBreakdownDimension: [String: SegmentAccumulator]] = [:]

    mutating func record(
        spot: DecisionSpot,
        actionA: PlayerAction,
        feedbackA: TrainingFeedback,
        actionB: PlayerAction,
        feedbackB: TrainingFeedback
    ) {
        for descriptor in descriptors(for: spot, boardTexture: feedbackA.boardTexture) {
            var dimensionStorage = storage[descriptor.dimension, default: [:]]
            var accumulator = dimensionStorage[descriptor.key] ?? SegmentAccumulator(
                key: descriptor.key,
                label: descriptor.label
            )
            accumulator.record(
                actionA: actionA,
                feedbackA: feedbackA,
                actionB: actionB,
                feedbackB: feedbackB
            )
            dimensionStorage[descriptor.key] = accumulator
            storage[descriptor.dimension] = dimensionStorage
        }
    }

    func breakdowns() -> [BenchmarkBreakdown] {
        BenchmarkBreakdownDimension.allCases.compactMap { dimension in
            guard let segments = storage[dimension]?.values.map({ $0.snapshot() }), !segments.isEmpty else {
                return nil
            }

            return BenchmarkBreakdown(
                dimension: dimension,
                segments: segments.sorted { lhs, rhs in
                    if lhs.sampleCount == rhs.sampleCount {
                        return lhs.label.localizedCaseInsensitiveCompare(rhs.label) == .orderedAscending
                    }
                    return lhs.sampleCount > rhs.sampleCount
                }
            )
        }
    }

    private func descriptors(
        for spot: DecisionSpot,
        boardTexture: BoardTextureProfile
    ) -> [(dimension: BenchmarkBreakdownDimension, key: String, label: String)] {
        [
            (.street, spot.street.rawValue, spot.street.title),
            (.scenario, spot.scenarioType.rawValue, spot.scenarioType.title),
            (.source, spot.source.rawValue, spot.source.title),
            (.difficulty, spot.difficulty.rawValue, spot.difficulty.title),
            (.boardTexture, boardTexture.category.rawValue, boardTexture.category.title)
        ]
    }
}
