import Foundation

struct SimulationRunner {
    private let adviceEngine = AdviceEngine()
    private let interpreter = BenchmarkInterpreter()

    func run(
        config: SimulationConfig,
        availableSpots: [DecisionSpot] = SampleSpotLibrary.spots
    ) -> SimulationResult {
        guard config.sampleSize > 0 else {
            return emptyResult(
                config: config,
                matchedSpotCount: 0,
                note: "Sample size must be greater than zero."
            )
        }

        let filteredSpots = availableSpots.filter { spot in
            let sourceMatches = config.sourceFilter.matches(spot.source)
            let streetMatches = config.streetFilter.street.map { spot.street == $0 } ?? true
            let difficultyMatches = config.difficultyFilter.difficulty.map { spot.difficulty == $0 } ?? true
            let scenarioMatches = config.scenarioFilter.scenarioType.map { spot.scenarioType == $0 } ?? true
            return sourceMatches && streetMatches && difficultyMatches && scenarioMatches
        }

        guard !filteredSpots.isEmpty else {
            return emptyResult(
                config: config,
                matchedSpotCount: 0,
                note: "No training spots matched the current simulation filter."
            )
        }

        let agentA = StrategyAgentFactory.makeAgent(for: config.strategyA)
        let agentB = StrategyAgentFactory.makeAgent(for: config.strategyB)

        var statsA = StatAggregator()
        var statsB = StatAggregator()
        var breakdownAggregator = BenchmarkBreakdownAggregator()
        var winsA = 0
        var winsB = 0
        var ties = 0

        for index in 0..<config.sampleSize {
            let spot = filteredSpots[index % filteredSpots.count]

            let actionA = agentA.decide(for: spot)
            let actionB = agentB.decide(for: spot)
            let feedbackA = adviceEngine.feedback(for: spot, action: actionA)
            let feedbackB = adviceEngine.feedback(for: spot, action: actionB)

            statsA.record(action: actionA, feedback: feedbackA)
            statsB.record(action: actionB, feedback: feedbackB)
            breakdownAggregator.record(
                spot: spot,
                actionA: actionA,
                feedbackA: feedbackA,
                actionB: actionB,
                feedbackB: feedbackB
            )

            switch (feedbackA.isBroadlyReasonable, feedbackB.isBroadlyReasonable) {
            case (true, false):
                winsA += 1
            case (false, true):
                winsB += 1
            default:
                ties += 1
            }
        }

        let breakdowns = breakdownAggregator.breakdowns()
        let interpretations = interpreter.interpretations(
            strategyAName: config.strategyA.title,
            strategyBName: config.strategyB.title,
            breakdowns: breakdowns
        )

        return SimulationResult(
            config: config,
            totalTrials: config.sampleSize,
            matchedSpotCount: filteredSpots.count,
            strategyA: statsA.metrics(for: config.strategyA),
            strategyB: statsB.metrics(for: config.strategyB),
            comparison: SimulationComparisonSummary(
                strategyAProxyWins: winsA,
                strategyBProxyWins: winsB,
                tieCount: ties
            ),
            breakdowns: breakdowns,
            interpretations: interpretations,
            note: "Proxy comparison is based on whether each strategy's action matched the app's current training heuristic."
        )
    }

    private func emptyResult(
        config: SimulationConfig,
        matchedSpotCount: Int,
        note: String
    ) -> SimulationResult {
        let emptyCounts: [ActionType: Int] = [:]

        return SimulationResult(
            config: config,
            totalTrials: 0,
            matchedSpotCount: matchedSpotCount,
            strategyA: StrategySimulationMetrics(
                profile: config.strategyA,
                actionCounts: emptyCounts,
                reasonableDecisionCount: 0,
                heuristicScoreProxy: 0
            ),
            strategyB: StrategySimulationMetrics(
                profile: config.strategyB,
                actionCounts: emptyCounts,
                reasonableDecisionCount: 0,
                heuristicScoreProxy: 0
            ),
            comparison: SimulationComparisonSummary(
                strategyAProxyWins: 0,
                strategyBProxyWins: 0,
                tieCount: 0
            ),
            breakdowns: [],
            interpretations: [],
            note: note
        )
    }
}
