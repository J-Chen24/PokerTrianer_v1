import Foundation

enum StreetFilter: String, CaseIterable {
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

enum DifficultyFilter: String, CaseIterable {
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
