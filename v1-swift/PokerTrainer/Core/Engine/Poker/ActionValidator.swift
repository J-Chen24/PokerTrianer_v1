import Foundation

enum ActionValidationError: Error, Equatable {
    case actionNotAllowed
    case invalidRaiseAmount
    case raiseExceedsEffectiveStack
}

struct ActionValidator {
    func legalActions(for spot: DecisionSpot) -> LegalActions {
        let canCheck = spot.amountToCall == 0
        let canCall = spot.amountToCall > 0 && spot.amountToCall <= spot.effectiveStack
        let canFold = spot.amountToCall > 0

        let remainingAfterCall = max(spot.effectiveStack - spot.amountToCall, 0)
        let minimumRaiseTotal = spot.minimumRaiseTotal
        let canRaise: Bool

        if let minimumRaiseTotal, remainingAfterCall > 0 {
            canRaise = minimumRaiseTotal > spot.amountToCall && minimumRaiseTotal <= spot.effectiveStack
        } else {
            canRaise = false
        }

        return LegalActions(
            canFold: canFold,
            canCheck: canCheck,
            canCall: canCall,
            canRaise: canRaise,
            minimumRaiseTotal: canRaise ? minimumRaiseTotal : nil
        )
    }

    func validate(_ action: PlayerAction, for spot: DecisionSpot) throws {
        let legalActions = legalActions(for: spot)

        switch action.type {
        case .fold:
            guard legalActions.canFold else {
                throw ActionValidationError.actionNotAllowed
            }
        case .check:
            guard legalActions.canCheck else {
                throw ActionValidationError.actionNotAllowed
            }
        case .call:
            guard legalActions.canCall, action.amount == spot.amountToCall else {
                throw ActionValidationError.actionNotAllowed
            }
        case .raise:
            guard legalActions.canRaise else {
                throw ActionValidationError.actionNotAllowed
            }

            guard let minimumRaiseTotal = legalActions.minimumRaiseTotal,
                  action.amount >= minimumRaiseTotal else {
                throw ActionValidationError.invalidRaiseAmount
            }

            guard action.amount <= spot.effectiveStack else {
                throw ActionValidationError.raiseExceedsEffectiveStack
            }
        }
    }
}
