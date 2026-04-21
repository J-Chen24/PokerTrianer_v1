import Foundation

enum Street: String, CaseIterable, Codable {
    case preflop
    case flop
    case turn
    case river

    nonisolated var title: String {
        rawValue.capitalized
    }
}

enum Position: String, CaseIterable, Codable {
    case smallBlind = "SB"
    case bigBlind = "BB"
    case underTheGun = "UTG"
    case hijack = "HJ"
    case cutoff = "CO"
    case button = "BTN"

    nonisolated var title: String {
        rawValue
    }

    /// Training heuristic: late positions get slightly wider continuing ranges in this app.
    nonisolated var isLatePosition: Bool {
        switch self {
        case .button, .cutoff, .hijack:
            return true
        case .smallBlind, .bigBlind, .underTheGun:
            return false
        }
    }
}
