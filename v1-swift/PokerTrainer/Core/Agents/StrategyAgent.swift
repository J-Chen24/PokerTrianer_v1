import Foundation

protocol StrategyAgent {
    var profileReference: StrategyProfileReference { get }
    func decide(for spot: DecisionSpot) -> PlayerAction
}

enum StrategyAgentFactory {
    static func makeAgent(for profile: StrategyProfileReference) -> any StrategyAgent {
        switch profile {
        case let .builtIn(profile):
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
        case let .custom(profile):
            return UserConfigurableStrategyAgent(profile: profile)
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

    func action(
        for type: ActionType,
        spot: DecisionSpot,
        raiseSizingStyle: RaiseSizingStyle = .balanced
    ) -> PlayerAction {
        switch type {
        case .fold:
            return .fold
        case .check:
            return .check
        case .call:
            return PlayerAction(type: .call, amount: spot.amountToCall)
        case .raise:
            let minimumRaiseTotal = spot.minimumRaiseTotal ?? spot.effectiveStack
            let targetAmount: Int

            switch raiseSizingStyle {
            case .smaller:
                targetAmount = spot.amountToCall + max(spot.potSize / 3, 1)
            case .balanced:
                targetAmount = spot.amountToCall + max(spot.potSize / 2, 1)
            case .larger:
                targetAmount = spot.amountToCall + max((spot.potSize * 2) / 3, 1)
            }

            let amount = min(spot.effectiveStack, max(minimumRaiseTotal, targetAmount))
            return PlayerAction(type: .raise, amount: amount)
        }
    }
}
