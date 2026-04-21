import Testing
@testable import PokerTrainer

struct UserConfigurableStrategyAgentTests {
    @Test
    func aggressiveCustomProfileRaisesPremiumPreflopSpot() {
        let spot = DecisionSpot(
            heroCards: [
                Card(rank: .ace, suit: .spades),
                Card(rank: .ace, suit: .hearts)
            ],
            communityCards: [],
            potSize: 30,
            effectiveStack: 200,
            heroPosition: .button,
            street: .preflop,
            scenarioType: .preflopFacingRaise,
            difficulty: .easy,
            amountToCall: 10,
            minimumRaiseTotal: 30
        )
        let profile = UserStrategyProfile(
            name: "Pressure",
            parameters: StrategyParameterSet(
                preflopTightness: 0.2,
                flopAggression: 0.9,
                turnAggression: 0.85,
                riverAggression: 0.8,
                bluffTendency: 0.7,
                callDownTendency: 0.4,
                wetBoardCaution: 0.25,
                bluffCatchTendency: 0.35,
                raiseSizingStyle: .larger
            )
        )
        let agent = UserConfigurableStrategyAgent(profile: profile)

        let action = agent.decide(for: spot)

        #expect(action.type == .raise)
        #expect(action.amount >= 30)
    }

    @Test
    func tightCustomProfileFoldsWeakFacingBet() {
        let spot = DecisionSpot(
            heroCards: [
                Card(rank: .seven, suit: .clubs),
                Card(rank: .three, suit: .diamonds)
            ],
            communityCards: [
                Card(rank: .ace, suit: .spades),
                Card(rank: .king, suit: .hearts),
                Card(rank: .queen, suit: .clubs)
            ],
            potSize: 90,
            effectiveStack: 160,
            heroPosition: .bigBlind,
            street: .flop,
            scenarioType: .facingBet,
            difficulty: .easy,
            amountToCall: 30,
            minimumRaiseTotal: 90
        )
        let profile = UserStrategyProfile(
            name: "Nit",
            parameters: StrategyParameterSet(
                preflopTightness: 0.95,
                flopAggression: 0.15,
                turnAggression: 0.1,
                riverAggression: 0.08,
                bluffTendency: 0.05,
                callDownTendency: 0.1,
                wetBoardCaution: 0.85,
                bluffCatchTendency: 0.1,
                raiseSizingStyle: .smaller
            )
        )
        let agent = UserConfigurableStrategyAgent(profile: profile)

        let action = agent.decide(for: spot)

        #expect(action.type == .fold)
    }

    @Test
    func simulationRunnerSupportsCustomProfileSelection() {
        let runner = SimulationRunner()
        let profile = UserStrategyProfile(
            name: "Learner",
            parameters: .default
        )
        let config = SimulationConfig(
            strategyA: .custom(profile),
            strategyB: .builtIn(.baselineHeuristic),
            sampleSize: 8,
            sourceFilter: .all,
            streetFilter: .all,
            difficultyFilter: .all,
            scenarioFilter: .all
        )

        let result = runner.run(config: config)

        #expect(result.totalTrials == 8)
        #expect(result.strategyA.profile.title == "Learner")
        #expect(result.strategyA.actionCounts.values.reduce(0, +) == 8)
    }
}
