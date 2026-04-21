import Foundation

struct LooseAggressiveAgent: StrategyAgent {
    let profileReference: StrategyProfileReference = .builtIn(.looseAggressive)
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
            if legal.canRaise {
                return support.action(for: .raise, spot: spot)
            }
            return support.action(for: legal.canCall ? .call : .check, spot: spot)
        case .medium:
            if legal.canRaise && spot.amountToCall <= max(spot.potSize / 4, 1) {
                return support.action(for: .raise, spot: spot)
            }
            if legal.canCheck {
                return support.action(for: .check, spot: spot)
            }
            return support.action(for: (legal.canCall && potOdds <= 0.33) ? .call : .fold, spot: spot)
        case .weak:
            if legal.canCheck {
                return support.action(for: .check, spot: spot)
            }
            return support.action(for: (legal.canCall && potOdds <= 0.14) ? .call : .fold, spot: spot)
        }
    }
}
