import Foundation

/// Heuristic strength-of-suggestion only — not solver confidence or exact EV.
enum RecommendationConfidence: String, Codable {
    case low
    case moderate
    case high

    var displayLabel: String {
        switch self {
        case .low:
            return "Low — rough read, several factors conflict"
        case .moderate:
            return "Moderate — simple training heuristic fits okay"
        case .high:
            return "High — clear spot for this crude model"
        }
    }
}
