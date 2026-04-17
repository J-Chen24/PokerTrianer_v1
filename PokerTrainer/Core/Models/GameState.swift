import Foundation

enum Street: String, CaseIterable, Codable {
    case preflop
    case flop
    case turn
    case river

    var title: String {
        rawValue.capitalized
    }
}

enum Position: String, Codable {
    case smallBlind = "SB"
    case bigBlind = "BB"
    case underTheGun = "UTG"
    case hijack = "HJ"
    case cutoff = "CO"
    case button = "BTN"

    var title: String {
        rawValue
    }
}
