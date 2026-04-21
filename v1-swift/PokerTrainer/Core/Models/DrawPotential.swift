import Foundation

/// Rough draw bucket for coaching heuristics (not exact outs or combo counts).
enum DrawPotential: String, Codable {
    case none
    case weak
    case solid

    var title: String {
        switch self {
        case .none:
            return "No notable draw"
        case .weak:
            return "Some draw (rough)"
        case .solid:
            return "Solid draw (rough)"
        }
    }
}
