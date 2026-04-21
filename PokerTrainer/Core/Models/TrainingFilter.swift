import Foundation

enum StreetFilter: String, CaseIterable, Codable {
    case all
    case preflop
    case flop
    case turn
    case river

    var title: String {
        rawValue.capitalized
    }

    var street: Street? {
        switch self {
        case .all:
            return nil
        case .preflop:
            return .preflop
        case .flop:
            return .flop
        case .turn:
            return .turn
        case .river:
            return .river
        }
    }
}

enum DifficultyFilter: String, CaseIterable, Codable {
    case all
    case easy
    case medium
    case hard

    var title: String {
        rawValue.capitalized
    }

    var difficulty: SpotDifficulty? {
        switch self {
        case .all:
            return nil
        case .easy:
            return .easy
        case .medium:
            return .medium
        case .hard:
            return .hard
        }
    }
}

enum ScenarioFilter: String, CaseIterable, Codable {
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
