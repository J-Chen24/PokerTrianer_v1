import Foundation

struct LoosePassiveAgent: StrategyAgent {
    let profileReference: StrategyProfileReference = .builtIn(.loosePassive)
    private let support = StrategyDecisionSupport()

    func decide(for spot: DecisionSpot) -> PlayerAction {
        let legal = support.legalActions(for: spot)
        let strength = support.handStrength(for: spot)
        let potOdds = support.potOdds(for: spot)

        if legal.canCheck {
            return support.action(for: .check, spot: spot)
        }

        switch strength {
        case .premium, .strong:
            return support.action(for: legal.canCall ? .call : .fold, spot: spot)
        case .medium:
            return support.action(for: (legal.canCall && potOdds <= 0.38) ? .call : .fold, spot: spot)
        case .weak:
            return support.action(for: (legal.canCall && potOdds <= 0.18) ? .call : .fold, spot: spot)
        }
    }
}
