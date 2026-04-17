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

    init() {
        self.init(spot: SampleSpots.defaultSpot)
    }

    init(spot: DecisionSpot) {
        self.spot = spot
        self.legalActions = validator.legalActions(for: spot)
    }

    func submit(actionType: ActionType) {
        let action = makeAction(for: actionType)

        do {
            try validator.validate(action, for: spot)
            feedback = adviceEngine.feedback(for: spot, action: action)
            validationMessage = nil
        } catch {
            feedback = nil
            validationMessage = message(for: error)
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

    private func message(for error: Error) -> String {
        guard let validationError = error as? ActionValidationError else {
            return "Action could not be validated."
        }

        switch validationError {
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
