import Foundation

struct TightPassiveAgent: StrategyAgent {
    let profileReference: StrategyProfileReference = .builtIn(.tightPassive)
    private let support = StrategyDecisionSupport()

    func decide(for spot: DecisionSpot) -> PlayerAction {
        let legal = support.legalActions(for: spot)
        let strength = support.handStrength(for: spot)
        let potOdds = support.potOdds(for: spot)

        if legal.canCheck {
            return support.action(for: strength == .weak ? .check : .check, spot: spot)
        }

        switch strength {
        case .premium:
            return support.action(for: legal.canCall ? .call : .fold, spot: spot)
        case .strong:
            return support.action(for: legal.canCall ? .call : .fold, spot: spot)
        case .medium:
            return support.action(for: (legal.canCall && potOdds <= 0.22) ? .call : .fold, spot: spot)
        case .weak:
            return support.action(for: .fold, spot: spot)
        }
    }
}
