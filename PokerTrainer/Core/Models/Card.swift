import Foundation

enum Suit: String, CaseIterable, Codable {
    case clubs = "c"
    case diamonds = "d"
    case hearts = "h"
    case spades = "s"

    nonisolated var symbol: String {
        switch self {
        case .clubs:
            return "♣"
        case .diamonds:
            return "♦"
        case .hearts:
            return "♥"
        case .spades:
            return "♠"
        }
    }
}

enum Rank: Int, CaseIterable, Codable, Comparable {
    case two = 2
    case three = 3
    case four = 4
    case five = 5
    case six = 6
    case seven = 7
    case eight = 8
    case nine = 9
    case ten = 10
    case jack = 11
    case queen = 12
    case king = 13
    case ace = 14

    nonisolated var shortName: String {
        switch self {
        case .ten:
            return "T"
        case .jack:
            return "J"
        case .queen:
            return "Q"
        case .king:
            return "K"
        case .ace:
            return "A"
        default:
            return String(rawValue)
        }
    }

    static func < (lhs: Rank, rhs: Rank) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

struct Card: Identifiable, Hashable, Codable {
    let rank: Rank
    let suit: Suit

    nonisolated var id: String {
        "\(rank.shortName)\(suit.rawValue)"
    }

    nonisolated var displayText: String {
        "\(rank.shortName)\(suit.symbol)"
    }
}
