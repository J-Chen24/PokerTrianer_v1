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
            strategyA: .baselineHeuristic,
            strategyB: .tightPassive,
            sampleSize: 20,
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
            strategyA: .baselineHeuristic,
            strategyB: .tightAggressive,
            sampleSize: 10,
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
            strategyA: .baselineHeuristic,
            strategyB: .tightAggressive,
            sampleSize: 0,
            streetFilter: .all,
            difficultyFilter: .all,
            scenarioFilter: .all
        )

        let result = runner.run(config: config)

        #expect(result.totalTrials == 0)
        #expect(result.note == "Sample size must be greater than zero.")
    }
}
