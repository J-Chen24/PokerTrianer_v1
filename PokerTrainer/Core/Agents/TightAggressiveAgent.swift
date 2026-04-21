import Foundation

struct TightAggressiveAgent: StrategyAgent {
    let profileReference: StrategyProfileReference = .builtIn(.tightAggressive)
    private let support = StrategyDecisionSupport()

    func decide(for spot: DecisionSpot) -> PlayerAction {
        let legal = support.legalActions(for: spot)
        let strength = support.handStrength(for: spot)
        let potOdds = support.potOdds(for: spot)

        switch strength {
        case .premium:
            if legal.canRaise {
                return support.action(for: .raise, spot: spot)
            }
            return support.action(for: legal.canCall ? .call : .check, spot: spot)
        case .strong:
            if legal.canRaise && spot.amountToCall <= max(spot.potSize / 3, 1) {
                return support.action(for: .raise, spot: spot)
            }
            return support.action(for: legal.canCall ? .call : .check, spot: spot)
        case .medium:
            if legal.canCheck {
                return support.action(for: .check, spot: spot)
            }
            return support.action(for: (legal.canCall && potOdds <= 0.25) ? .call : .fold, spot: spot)
        case .weak:
            return support.action(for: legal.canCheck ? .check : .fold, spot: spot)
        }
    }
}
