import Testing
@testable import PokerTrainer

struct SimulationRunnerTests {
    @Test
    func baselineAgentProducesLegalActionForSpot() {
        let spot = SampleSpotLibrary.spots[0]
        let agent = BaselineHeuristicAgent()
        let validator = ActionValidator()

        let action = agent.decide(for: spot)

        #expect(throws: Never.self) {
            try validator.validate(action, for: spot)
        }
    }

    @Test
    func simulationRunnerProducesRequestedTrialCount() {
        let runner = SimulationRunner()
        let config = SimulationConfig(
            strategyA: .builtIn(.baselineHeuristic),
            strategyB: .builtIn(.tightPassive),
            sampleSize: 20,
            sourceFilter: .all,
            streetFilter: .all,
            difficultyFilter: .all,
            scenarioFilter: .all
        )

        let result = runner.run(config: config)

        #expect(result.totalTrials == 20)
        #expect(result.strategyA.actionCounts.values.reduce(0, +) == 20)
        #expect(result.strategyB.actionCounts.values.reduce(0, +) == 20)
    }

    @Test
    func simulationRunnerAppliesFilters() {
        let runner = SimulationRunner()
        let config = SimulationConfig(
            strategyA: .builtIn(.baselineHeuristic),
            strategyB: .builtIn(.tightAggressive),
            sampleSize: 10,
            sourceFilter: .all,
            streetFilter: .river,
            difficultyFilter: .all,
            scenarioFilter: .bluffCatch
        )

        let result = runner.run(config: config)

        #expect(result.matchedSpotCount == 2)
        #expect(result.totalTrials == 10)
    }

    @Test
    func zeroSampleSizeReturnsEmptyResult() {
        let runner = SimulationRunner()
        let config = SimulationConfig(
            strategyA: .builtIn(.baselineHeuristic),
            strategyB: .builtIn(.tightAggressive),
            sampleSize: 0,
            sourceFilter: .all,
            streetFilter: .all,
            difficultyFilter: .all,
            scenarioFilter: .all
        )

        let result = runner.run(config: config)

        #expect(result.totalTrials == 0)
        #expect(result.note == "Sample size must be greater than zero.")
    }

    @Test
    func simulationRunnerCanFilterCustomSpotsOnly() {
        let runner = SimulationRunner()
        let customSpot = DecisionSpot(
            heroCards: [
                Card(rank: .ace, suit: .clubs),
                Card(rank: .queen, suit: .clubs)
            ],
            communityCards: [
                Card(rank: .jack, suit: .diamonds),
                Card(rank: .seven, suit: .hearts),
                Card(rank: .two, suit: .spades)
            ],
            potSize: 50,
            effectiveStack: 140,
            heroPosition: .button,
            street: .flop,
            scenarioType: .cBetDecision,
            difficulty: .easy,
            source: .custom,
            amountToCall: 10,
            minimumRaiseTotal: 35
        )
        let config = SimulationConfig(
            strategyA: .builtIn(.baselineHeuristic),
            strategyB: .builtIn(.tightAggressive),
            sampleSize: 4,
            sourceFilter: .custom,
            streetFilter: .all,
            difficultyFilter: .all,
            scenarioFilter: .all
        )

        let result = runner.run(
            config: config,
            availableSpots: SampleSpotLibrary.spots.map { $0.withSource(.builtIn) } + [customSpot]
        )

        #expect(result.matchedSpotCount == 1)
        #expect(result.totalTrials == 4)
    }

    @Test
    func simulationRunnerProducesBreakdownsAndInterpretations() {
        let runner = SimulationRunner()
        let config = SimulationConfig(
            strategyA: .builtIn(.looseAggressive),
            strategyB: .builtIn(.tightPassive),
            sampleSize: 24,
            sourceFilter: .all,
            streetFilter: .all,
            difficultyFilter: .all,
            scenarioFilter: .all
        )

        let result = runner.run(config: config)

        #expect(result.breakdowns.isEmpty == false)
        #expect(result.breakdowns.contains(where: { $0.dimension == .street }))
        #expect(result.breakdowns.contains(where: { $0.dimension == .scenario }))
        #expect(result.breakdowns.contains(where: { $0.dimension == .boardTexture }))
    }
}
