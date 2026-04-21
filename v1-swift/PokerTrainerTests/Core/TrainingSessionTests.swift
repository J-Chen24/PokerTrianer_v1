import Foundation
import Testing
@testable import PokerTrainer

struct TrainingSessionTests {
    @Test
    @MainActor
    func trainingViewModelLoadsMultipleSpotsAndAdvances() {
        let spots = Array(SampleSpotLibrary.spots.prefix(2))
        let viewModel = TrainingViewModel(spots: spots, historyStore: ReviewHistoryStore())

        #expect(viewModel.spot == spots[0])
        #expect(viewModel.sessionState.currentSpotNumber == 1)

        viewModel.submit(actionType: .fold)
        viewModel.loadNextSpot()

        #expect(viewModel.spot == spots[1])
        #expect(viewModel.sessionState.currentSpotNumber == 2)
    }

    @Test
    @MainActor
    func loadingNextSpotClearsFeedbackAndSelectedAction() {
        let spots = Array(SampleSpotLibrary.spots.prefix(2))
        let viewModel = TrainingViewModel(spots: spots, historyStore: ReviewHistoryStore())

        viewModel.submit(actionType: .fold)
        #expect(viewModel.feedback != nil)
        #expect(viewModel.selectedAction?.type == .fold)

        viewModel.loadNextSpot()

        #expect(viewModel.feedback == nil)
        #expect(viewModel.selectedAction == nil)
        #expect(viewModel.validationMessage == nil)
    }

    @Test
    @MainActor
    func reasonableDecisionCountIncrementsWhenActionMatchesRecommendation() {
        let premiumSpot = DecisionSpot(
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
        let viewModel = TrainingViewModel(spots: [premiumSpot], historyStore: ReviewHistoryStore())

        viewModel.submit(actionType: .raise)

        #expect(viewModel.sessionState.completedSpotCount == 1)
        #expect(viewModel.sessionState.reasonableDecisionCount == 1)
    }

    @Test
    @MainActor
    func applyingStreetFilterLimitsTrainingSpots() {
        let viewModel = TrainingViewModel(spots: SampleSpotLibrary.spots, historyStore: ReviewHistoryStore())

        viewModel.selectedStreetFilter = .river
        viewModel.applyFilters()

        #expect(viewModel.spot?.street == .river)
        #expect(viewModel.sessionState.totalSpots == 2)
    }

    @Test
    @MainActor
    func sessionSummaryAppearsAfterAllFilteredSpotsCompleted() {
        let spots = Array(SampleSpotLibrary.spots.prefix(2))
        let viewModel = TrainingViewModel(spots: spots, historyStore: ReviewHistoryStore())

        viewModel.submit(actionType: .call)
        #expect(viewModel.sessionSummary == nil)
        viewModel.loadNextSpot()
        viewModel.submit(actionType: .call)

        #expect(viewModel.sessionSummary?.completedSpotCount == 2)
    }

    @Test
    @MainActor
    func customSourceFilterUsesOnlySavedCustomSpots() throws {
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("custom-decision-spots.json")
        let spotStore = DecisionSpotStore(fileURL: fileURL)
        let customSpot = DecisionSpot(
            heroCards: [
                Card(rank: .ace, suit: .clubs),
                Card(rank: .jack, suit: .clubs)
            ],
            communityCards: [
                Card(rank: .queen, suit: .hearts),
                Card(rank: .seven, suit: .spades),
                Card(rank: .two, suit: .diamonds)
            ],
            potSize: 45,
            effectiveStack: 120,
            heroPosition: .cutoff,
            street: .flop,
            scenarioType: .cBetDecision,
            difficulty: .medium,
            source: .custom,
            amountToCall: 12,
            minimumRaiseTotal: 36
        )

        try spotStore.save(spot: customSpot)

        let viewModel = TrainingViewModel(
            historyStore: ReviewHistoryStore(),
            decisionSpotStore: spotStore
        )

        viewModel.selectedSourceFilter = SpotSourceFilter.custom
        viewModel.applyFilters()

        #expect(viewModel.sessionState.totalSpots == 1)
        #expect(viewModel.spot?.source == .custom)
    }

    @Test
    @MainActor
    func gameModeSourceFilterUsesOnlySavedGameplaySpots() throws {
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("gameplay-decision-spots.json")
        let gameplayStore = GameplaySpotStore(fileURL: fileURL)
        let spot = DecisionSpot(
            heroCards: [
                Card(rank: .queen, suit: .clubs),
                Card(rank: .ten, suit: .clubs)
            ],
            communityCards: [
                Card(rank: .queen, suit: .hearts),
                Card(rank: .seven, suit: .spades),
                Card(rank: .two, suit: .diamonds)
            ],
            potSize: 20,
            effectiveStack: 90,
            heroPosition: .button,
            street: .flop,
            scenarioType: .cBetDecision,
            difficulty: .easy,
            source: .gameMode,
            amountToCall: 0,
            minimumRaiseTotal: 12
        )

        try gameplayStore.save(spot: spot)

        let viewModel = TrainingViewModel(
            historyStore: ReviewHistoryStore(),
            gameplaySpotStore: gameplayStore
        )

        viewModel.selectedSourceFilter = .gameMode
        viewModel.applyFilters()

        #expect(viewModel.sessionState.totalSpots == 1)
        #expect(viewModel.spot?.source == .gameMode)
    }
}
