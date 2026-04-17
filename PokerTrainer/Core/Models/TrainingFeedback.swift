import Foundation

enum HandStrengthTier: String, Codable {
    case weak
    case medium
    case strong
    case premium

    var title: String {
        rawValue.capitalized
    }
}

struct TrainingFeedback: Equatable, Codable {
    let potOdds: Double
    let handStrength: HandStrengthTier
    let recommendedAction: ActionType
    let isBroadlyReasonable: Bool
    let educationalNote: String
    let reasoning: String
}
