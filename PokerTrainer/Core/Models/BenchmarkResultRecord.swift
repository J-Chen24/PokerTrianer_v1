import Foundation

/// A persisted snapshot of a completed simulation/benchmark run.
/// Stores only numeric summary metrics plus metadata so the run can be
/// listed, reviewed, or compared later without re-running the simulation.
struct BenchmarkResultRecord: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    let timestamp: Date
    let strategyA: StrategyProfileReferenceDescriptor
    let strategyB: StrategyProfileReferenceDescriptor
    let sampleSize: Int
    let totalTrials: Int
    let matchedSpotCount: Int
    let sourceFilter: SpotSourceFilter
    let streetFilter: StreetFilter
    let difficultyFilter: DifficultyFilter
    let scenarioFilter: ScenarioFilter
    let spotPackID: UUID?
    let spotPackName: String?
    let metricsA: Metrics
    let metricsB: Metrics
    let comparison: Comparison
    let breakdowns: [BenchmarkBreakdown]
    let interpretations: [BenchmarkInterpretation]
    let note: String?

    struct Metrics: Codable, Equatable, Hashable {
        let reasonableDecisionCount: Int
        let heuristicScoreProxy: Int
        let actionCounts: [String: Int]

        init(reasonableDecisionCount: Int, heuristicScoreProxy: Int, actionCounts: [String: Int]) {
            self.reasonableDecisionCount = reasonableDecisionCount
            self.heuristicScoreProxy = heuristicScoreProxy
            self.actionCounts = actionCounts
        }

        init(metrics: StrategySimulationMetrics) {
            self.reasonableDecisionCount = metrics.reasonableDecisionCount
            self.heuristicScoreProxy = metrics.heuristicScoreProxy
            var counts: [String: Int] = [:]
            for (action, value) in metrics.actionCounts {
                counts[action.rawValue] = value
            }
            self.actionCounts = counts
        }

        func count(for action: ActionType) -> Int {
            actionCounts[action.rawValue, default: 0]
        }

        var totalActionCount: Int {
            actionCounts.values.reduce(0, +)
        }

        var reasonableDecisionRate: Double {
            let total = totalActionCount
            guard total > 0 else { return 0 }
            return Double(reasonableDecisionCount) / Double(total)
        }
    }

    struct Comparison: Codable, Equatable, Hashable {
        let strategyAProxyWins: Int
        let strategyBProxyWins: Int
        let tieCount: Int

        init(strategyAProxyWins: Int, strategyBProxyWins: Int, tieCount: Int) {
            self.strategyAProxyWins = strategyAProxyWins
            self.strategyBProxyWins = strategyBProxyWins
            self.tieCount = tieCount
        }

        init(summary: SimulationComparisonSummary) {
            self.strategyAProxyWins = summary.strategyAProxyWins
            self.strategyBProxyWins = summary.strategyBProxyWins
            self.tieCount = summary.tieCount
        }
    }

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        result: SimulationResult,
        spotPackID: UUID? = nil,
        spotPackName: String? = nil
    ) {
        self.id = id
        self.timestamp = timestamp
        self.strategyA = StrategyProfileReferenceDescriptor(reference: result.strategyA.profile)
        self.strategyB = StrategyProfileReferenceDescriptor(reference: result.strategyB.profile)
        self.sampleSize = result.config.sampleSize
        self.totalTrials = result.totalTrials
        self.matchedSpotCount = result.matchedSpotCount
        self.sourceFilter = result.config.sourceFilter
        self.streetFilter = result.config.streetFilter
        self.difficultyFilter = result.config.difficultyFilter
        self.scenarioFilter = result.config.scenarioFilter
        self.spotPackID = spotPackID
        self.spotPackName = spotPackName
        self.metricsA = Metrics(metrics: result.strategyA)
        self.metricsB = Metrics(metrics: result.strategyB)
        self.comparison = Comparison(summary: result.comparison)
        self.breakdowns = result.breakdowns
        self.interpretations = result.interpretations
        self.note = result.note
    }

    init(
        id: UUID,
        timestamp: Date,
        strategyA: StrategyProfileReferenceDescriptor,
        strategyB: StrategyProfileReferenceDescriptor,
        sampleSize: Int,
        totalTrials: Int,
        matchedSpotCount: Int,
        sourceFilter: SpotSourceFilter,
        streetFilter: StreetFilter,
        difficultyFilter: DifficultyFilter,
        scenarioFilter: ScenarioFilter,
        spotPackID: UUID?,
        spotPackName: String?,
        metricsA: Metrics,
        metricsB: Metrics,
        comparison: Comparison,
        breakdowns: [BenchmarkBreakdown],
        interpretations: [BenchmarkInterpretation],
        note: String?
    ) {
        self.id = id
        self.timestamp = timestamp
        self.strategyA = strategyA
        self.strategyB = strategyB
        self.sampleSize = sampleSize
        self.totalTrials = totalTrials
        self.matchedSpotCount = matchedSpotCount
        self.sourceFilter = sourceFilter
        self.streetFilter = streetFilter
        self.difficultyFilter = difficultyFilter
        self.scenarioFilter = scenarioFilter
        self.spotPackID = spotPackID
        self.spotPackName = spotPackName
        self.metricsA = metricsA
        self.metricsB = metricsB
        self.comparison = comparison
        self.breakdowns = breakdowns
        self.interpretations = interpretations
        self.note = note
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        timestamp = try container.decodeIfPresent(Date.self, forKey: .timestamp) ?? Date()
        strategyA = try container.decode(StrategyProfileReferenceDescriptor.self, forKey: .strategyA)
        strategyB = try container.decode(StrategyProfileReferenceDescriptor.self, forKey: .strategyB)
        sampleSize = try container.decodeIfPresent(Int.self, forKey: .sampleSize) ?? 0
        totalTrials = try container.decodeIfPresent(Int.self, forKey: .totalTrials) ?? 0
        matchedSpotCount = try container.decodeIfPresent(Int.self, forKey: .matchedSpotCount) ?? 0
        sourceFilter = BenchmarkResultRecord.decodeFilter(container, key: .sourceFilter) ?? .all
        streetFilter = BenchmarkResultRecord.decodeFilter(container, key: .streetFilter) ?? .all
        difficultyFilter = BenchmarkResultRecord.decodeFilter(container, key: .difficultyFilter) ?? .all
        scenarioFilter = BenchmarkResultRecord.decodeFilter(container, key: .scenarioFilter) ?? .all
        spotPackID = try container.decodeIfPresent(UUID.self, forKey: .spotPackID)
        spotPackName = try container.decodeIfPresent(String.self, forKey: .spotPackName)
        metricsA = try container.decode(Metrics.self, forKey: .metricsA)
        metricsB = try container.decode(Metrics.self, forKey: .metricsB)
        comparison = try container.decode(Comparison.self, forKey: .comparison)
        breakdowns = try container.decodeIfPresent([BenchmarkBreakdown].self, forKey: .breakdowns) ?? []
        interpretations = try container.decodeIfPresent([BenchmarkInterpretation].self, forKey: .interpretations) ?? []
        note = try container.decodeIfPresent(String.self, forKey: .note)
    }

    private static func decodeFilter<K: CodingKey, T: RawRepresentable>(
        _ container: KeyedDecodingContainer<K>,
        key: K
    ) -> T? where T.RawValue == String {
        guard let raw = try? container.decodeIfPresent(String.self, forKey: key) else {
            return nil
        }
        return T(rawValue: raw)
    }
}
