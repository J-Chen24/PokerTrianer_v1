import Foundation

protocol StrategyAgent {
    var profile: StrategyProfile { get }
    func decide(for spot: DecisionSpot) -> PlayerAction
}

enum StrategyAgentFactory {
    static func makeAgent(for profile: StrategyProfile) -> any StrategyAgent {
        switch profile {
        case .tightPassive:
            return TightPassiveAgent()
        case .tightAggressive:
            return TightAggressiveAgent()
        case .loosePassive:
            return LoosePassiveAgent()
        case .looseAggressive:
            return LooseAggressiveAgent()
        case .baselineHeuristic:
            return BaselineHeuristicAgent()
        }
    }
}

struct StrategyDecisionSupport {
    private let estimator = HandStrengthEstimator()
    private let potOddsCalculator = PotOddsCalculator()
    private let validator = ActionValidator()

    func handStrength(for spot: DecisionSpot) -> HandStrengthTier {
        estimator.estimate(for: spot)
    }

    func potOdds(for spot: DecisionSpot) -> Double {
        potOddsCalculator.calculate(amountToCall: spot.amountToCall, potSize: spot.potSize)
    }

    func legalActions(for spot: DecisionSpot) -> LegalActions {
        validator.legalActions(for: spot)
    }

    func action(for type: ActionType, spot: DecisionSpot) -> PlayerAction {
        switch type {
        case .fold:
            return .fold
        case .check:
            return .check
        case .call:
            return PlayerAction(type: .call, amount: spot.amountToCall)
        case .raise:
            return PlayerAction(type: .raise, amount: spot.minimumRaiseTotal ?? spot.effectiveStack)
        }
    }
}
