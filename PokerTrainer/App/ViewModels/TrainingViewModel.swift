import Combine
import Foundation

@MainActor
final class TrainingViewModel: ObservableObject {
    @Published private(set) var spot: DecisionSpot
    @Published private(set) var legalActions: LegalActions
    @Published private(set) var feedback: TrainingFeedback?
    @Published private(set) var validationMessage: String?

    private let validator = ActionValidator()
    private let adviceEngine = AdviceEngine()
    private let historyStore: ReviewHistoryStoring

    convenience init() {
        self.init(spot: SampleSpots.defaultSpot, historyStore: ReviewHistoryStore())
    }

    init(spot: DecisionSpot, historyStore: ReviewHistoryStoring = ReviewHistoryStore()) {
        self.spot = spot
        self.historyStore = historyStore
        self.legalActions = validator.legalActions(for: spot)
    }

    func submit(actionType: ActionType) {
        let action = makeAction(for: actionType)

        do {
            try validator.validate(action, for: spot)
            let generatedFeedback = adviceEngine.feedback(for: spot, action: action)
            feedback = generatedFeedback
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
            validationMessage = message(for: error)
        } catch {
            validationMessage = "Decision was analyzed, but review history could not be saved."
        }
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
}

enum SampleSpots {
    static let defaultSpot = DecisionSpot(
        heroCards: [
            Card(rank: .ace, suit: .spades),
            Card(rank: .queen, suit: .spades)
        ],
        communityCards: [
            Card(rank: .queen, suit: .hearts),
            Card(rank: .ten, suit: .spades),
            Card(rank: .four, suit: .clubs)
        ],
        potSize: 120,
        effectiveStack: 480,
        heroPosition: .button,
        street: .flop,
        amountToCall: 40,
        minimumRaiseTotal: 120
    )
}
