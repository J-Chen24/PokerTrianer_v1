import Foundation

enum SimulationScenarioFilter: String, CaseIterable {
    case all
    case preflopFacingRaise
    case cBetDecision
    case facingBet
    case bluffCatch
    case valueBet

    var title: String {
        switch self {
        case .all:
            return "All"
        case .preflopFacingRaise:
            return SpotScenarioType.preflopFacingRaise.title
        case .cBetDecision:
            return SpotScenarioType.cBetDecision.title
        case .facingBet:
            return SpotScenarioType.facingBet.title
        case .bluffCatch:
            return SpotScenarioType.bluffCatch.title
        case .valueBet:
            return SpotScenarioType.valueBet.title
        }
    }

    var scenarioType: SpotScenarioType? {
        switch self {
        case .all:
            return nil
        case .preflopFacingRaise:
            return .preflopFacingRaise
        case .cBetDecision:
            return .cBetDecision
        case .facingBet:
            return .facingBet
        case .bluffCatch:
            return .bluffCatch
        case .valueBet:
            return .valueBet
        }
    }
}

struct SimulationConfig: Equatable {
    let strategyA: StrategyProfile
    let strategyB: StrategyProfile
    let sampleSize: Int
    let streetFilter: StreetFilter
    let difficultyFilter: DifficultyFilter
    let scenarioFilter: SimulationScenarioFilter
}
