import Combine
import Foundation

@MainActor
final class TrainingViewModel: ObservableObject {
    @Published private(set) var spot: DecisionSpot
    @Published private(set) var legalActions: LegalActions
    @Published private(set) var feedback: TrainingFeedback?
    @Published private(set) var selectedAction: PlayerAction?
    @Published private(set) var sessionState: TrainingSessionState
    @Published private(set) var validationMessage: String?

    private let validator = ActionValidator()
    private let adviceEngine = AdviceEngine()
    private let historyStore: ReviewHistoryStoring
    private let spots: [DecisionSpot]
    private var currentSpotIndex: Int
    private var completedSpotCount = 0
    private var reasonableDecisionCount = 0

    convenience init() {
        self.init(spots: SampleSpotLibrary.spots, historyStore: ReviewHistoryStore())
    }

    init(
        spots: [DecisionSpot],
        historyStore: ReviewHistoryStoring = ReviewHistoryStore()
    ) {
        let resolvedSpots = spots.isEmpty ? SampleSpotLibrary.spots : spots
        self.spots = resolvedSpots
        self.currentSpotIndex = 0
        self.spot = resolvedSpots[0]
        self.historyStore = historyStore
        self.legalActions = validator.legalActions(for: resolvedSpots[0])
        self.sessionState = TrainingSessionState(
            currentSpotIndex: 0,
            totalSpots: resolvedSpots.count,
            completedSpotCount: 0,
            reasonableDecisionCount: 0
        )
    }

    var canMoveToNextSpot: Bool {
        feedback != nil
    }

    func submit(actionType: ActionType) {
        guard feedback == nil else {
            return
        }

        let action = makeAction(for: actionType)

        do {
            try validator.validate(action, for: spot)
            let generatedFeedback = adviceEngine.feedback(for: spot, action: action)
            feedback = generatedFeedback
            selectedAction = action
            completedSpotCount += 1
            if generatedFeedback.recommendedAction == action.type {
                reasonableDecisionCount += 1
            }
            refreshSessionState()
            try historyStore.save(
                entry: ReviewEntry(
                    spot: spot,
                    selectedAction: action,
                    feedback: generatedFeedback
                )
            )
            validationMessage = nil
        } catch let error as ActionValidationError {
            feedback = nil
            selectedAction = nil
            validationMessage = message(for: error)
        } catch {
            validationMessage = "Decision was analyzed, but review history could not be saved."
        }
    }

    func loadNextSpot() {
        guard !spots.isEmpty else {
            return
        }

        currentSpotIndex = (currentSpotIndex + 1) % spots.count
        spot = spots[currentSpotIndex]
        legalActions = validator.legalActions(for: spot)
        feedback = nil
        selectedAction = nil
        validationMessage = nil
        refreshSessionState()
    }

    private func makeAction(for actionType: ActionType) -> PlayerAction {
        switch actionType {
        case .fold:
            return .fold
        case .check:
            return .check
        case .call:
            return PlayerAction(type: .call, amount: spot.amountToCall)
        case .raise:
            let amount = spot.minimumRaiseTotal ?? spot.effectiveStack
            return PlayerAction(type: .raise, amount: amount)
        }
    }

    private func message(for error: ActionValidationError) -> String {
        switch error {
        case .actionNotAllowed:
            return "That action is not legal in this spot."
        case .invalidRaiseAmount:
            return "Raise size is below the minimum legal amount."
        case .raiseExceedsEffectiveStack:
            return "Raise size cannot exceed the effective stack."
        }
    }

    private func refreshSessionState() {
        sessionState = TrainingSessionState(
            currentSpotIndex: currentSpotIndex,
            totalSpots: spots.count,
            completedSpotCount: completedSpotCount,
            reasonableDecisionCount: reasonableDecisionCount
        )
    }
}
