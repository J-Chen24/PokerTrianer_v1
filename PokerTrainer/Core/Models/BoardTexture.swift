import Foundation

enum BoardTextureCategory: String, Codable {
    case preflop
    case dry
    case semiWet
    case wet

    var title: String {
        switch self {
        case .preflop:
            return "Preflop (no board texture)"
        case .dry:
            return "Dry"
        case .semiWet:
            return "Semi-wet"
        case .wet:
            return "Wet"
        }
    }
}

struct BoardTextureProfile: Equatable, Codable {
    let category: BoardTextureCategory
    let isPaired: Bool
    let isMonotone: Bool
    let isCoordinated: Bool

    static let preflopDefault = BoardTextureProfile(
        category: .preflop,
        isPaired: false,
        isMonotone: false,
        isCoordinated: false
    )

    /// Short, human-readable label for UI and review (rough heuristic labels only).
    var summaryLine: String {
        if category == .preflop {
            return category.title
        }

        var tags: [String] = [category.title.lowercased()]
        if isPaired { tags.append("paired board") }
        if isMonotone { tags.append("monotone") }
        if isCoordinated { tags.append("coordinated") }
        return tags.joined(separator: " • ")
    }
}
