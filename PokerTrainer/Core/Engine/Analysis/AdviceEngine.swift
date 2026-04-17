import Foundation

struct AdviceEngine {
    private let validator = ActionValidator()
    private let potOddsCalculator = PotOddsCalculator()
    private let handStrengthEstimator = HandStrengthEstimator()

    func feedback(for spot: DecisionSpot, action: PlayerAction? = nil) -> TrainingFeedback {
        let potOdds = potOddsCalculator.calculate(
            amountToCall: spot.amountToCall,
            potSize: spot.potSize
        )
        let handStrength = handStrengthEstimator.estimate(for: spot)
        let legalActions = validator.legalActions(for: spot)
        let recommendedAction = recommendAction(
            potOdds: potOdds,
            handStrength: handStrength,
            legalActions: legalActions
        )
        let reasoning = buildReasoning(
            handStrength: handStrength,
            potOdds: potOdds,
            recommendedAction: recommendedAction,
            userAction: action
        )

        return TrainingFeedback(
            potOdds: potOdds,
            handStrength: handStrength,
            recommendedAction: recommendedAction,
            reasoning: reasoning
        )
    }

    private func recommendAction(
        potOdds: Double,
        handStrength: HandStrengthTier,
        legalActions: LegalActions
    ) -> ActionType {
        switch handStrength {
        case .premium:
            if legalActions.canRaise {
                return .raise
            }
            if legalActions.canCall {
                return .call
            }
            return .check
        case .strong:
            if legalActions.canCall && potOdds <= 0.40 {
                return .call
            }
            return legalActions.canCheck ? .check : .fold
        case .medium:
            if legalActions.canCheck {
                return .check
            }
            if legalActions.canCall && potOdds <= 0.25 {
                return .call
            }
            return .fold
        case .weak:
            return legalActions.canCheck ? .check : .fold
        }
    }

    private func buildReasoning(
        handStrength: HandStrengthTier,
        potOdds: Double,
        recommendedAction: ActionType,
        userAction: PlayerAction?
    ) -> String {
        let percentage = Int((potOdds * 100).rounded())
        let base = "Hand strength looks \(handStrength.rawValue) and the call needs about \(percentage)% equity."

        guard let userAction else {
            return "\(base) Best default action is \(recommendedAction.rawValue)."
        }

        if userAction.type == recommendedAction {
            return "\(base) Your choice matches the current heuristic recommendation."
        }

        return "\(base) The heuristic prefers \(recommendedAction.rawValue) over \(userAction.type.rawValue) in this spot."
    }
}
