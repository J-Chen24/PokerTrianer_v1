import Foundation

enum SpotScenarioType: String, CaseIterable, Codable {
    case preflopFacingRaise
    case cBetDecision
    case facingBet
    case bluffCatch
    case valueBet

    nonisolated var title: String {
        switch self {
        case .preflopFacingRaise:
            return "Preflop Facing Raise"
        case .cBetDecision:
            return "C-Bet Decision"
        case .facingBet:
            return "Facing Bet"
        case .bluffCatch:
            return "Bluff Catch"
        case .valueBet:
            return "Value Bet"
        }
    }
}
