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

        #expect(viewModel.spot.street == .river)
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
}
