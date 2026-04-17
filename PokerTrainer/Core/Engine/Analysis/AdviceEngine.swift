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
            spot: spot,
            handStrength: handStrength,
            potOdds: potOdds,
            recommendedAction: recommendedAction,
            userAction: action
        )
        let isBroadlyReasonable = action.map { $0.type == recommendedAction } ?? false
        let educationalNote = buildEducationalNote(
            spot: spot,
            handStrength: handStrength,
            potOdds: potOdds,
            recommendedAction: recommendedAction
        )

        return TrainingFeedback(
            potOdds: potOdds,
            handStrength: handStrength,
            recommendedAction: recommendedAction,
            isBroadlyReasonable: isBroadlyReasonable,
            educationalNote: educationalNote,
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
        spot: DecisionSpot,
        handStrength: HandStrengthTier,
        potOdds: Double,
        recommendedAction: ActionType,
        userAction: PlayerAction?
    ) -> String {
        let percentage = Int((potOdds * 100).rounded())
        let base = "\(spot.scenarioType.title) spot. Hand strength looks \(handStrength.rawValue) and the call needs about \(percentage)% equity."

        guard let userAction else {
            return "\(base) Best default action is \(recommendedAction.rawValue)."
        }

        if userAction.type == recommendedAction {
            return "\(base) Your choice matches the current heuristic recommendation."
        }

        return "\(base) The heuristic prefers \(recommendedAction.rawValue) over \(userAction.type.rawValue) in this spot."
    }

    private func buildEducationalNote(
        spot: DecisionSpot,
        handStrength: HandStrengthTier,
        potOdds: Double,
        recommendedAction: ActionType
    ) -> String {
        switch spot.scenarioType {
        case .bluffCatch:
            return "This is a bluff-catching spot, so the decision is mainly about whether the price is good enough to continue."
        case .cBetDecision:
            return "This is a c-bet decision spot, so strong top-pair hands often continue while weaker hands stay cautious."
        case .preflopFacingRaise:
            return "This is a preflop facing-raise spot, so broadway strength and position matter more than exact hand-solving detail."
        case .facingBet, .valueBet:
            break
        }

        if recommendedAction == .call && potOdds <= 0.30 {
            return "Pot odds are favorable enough that continuing can be reasonable with this strength proxy."
        }

        if recommendedAction == .check && handStrength == .medium {
            return "This hand is strong enough to continue carefully, but not strong enough to build a large pot."
        }

        if recommendedAction == .raise {
            return "The current heuristic treats this hand as strong enough to apply pressure rather than just continue."
        }

        return "Use this note as a training heuristic, not exact solver output."
    }
}
