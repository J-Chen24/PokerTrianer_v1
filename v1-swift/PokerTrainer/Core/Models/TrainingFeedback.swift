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

    let boardTexture: BoardTextureProfile
    let drawPotential: DrawPotential
    let recommendationConfidence: RecommendationConfidence
    let keyReasons: [String]
    let coachingSummary: String
    let coachingConcept: CoachingConceptSnapshot

    enum CodingKeys: String, CodingKey {
        case potOdds
        case handStrength
        case recommendedAction
        case isBroadlyReasonable
        case educationalNote
        case reasoning
        case boardTexture
        case drawPotential
        case recommendationConfidence
        case keyReasons
        case coachingSummary
        case coachingConcept
    }

    init(
        potOdds: Double,
        handStrength: HandStrengthTier,
        recommendedAction: ActionType,
        isBroadlyReasonable: Bool,
        educationalNote: String,
        reasoning: String,
        boardTexture: BoardTextureProfile,
        drawPotential: DrawPotential,
        recommendationConfidence: RecommendationConfidence,
        keyReasons: [String],
        coachingSummary: String,
        coachingConcept: CoachingConceptSnapshot
    ) {
        self.potOdds = potOdds
        self.handStrength = handStrength
        self.recommendedAction = recommendedAction
        self.isBroadlyReasonable = isBroadlyReasonable
        self.educationalNote = educationalNote
        self.reasoning = reasoning
        self.boardTexture = boardTexture
        self.drawPotential = drawPotential
        self.recommendationConfidence = recommendationConfidence
        self.keyReasons = keyReasons
        self.coachingSummary = coachingSummary
        self.coachingConcept = coachingConcept
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        potOdds = try container.decode(Double.self, forKey: .potOdds)
        handStrength = try container.decode(HandStrengthTier.self, forKey: .handStrength)
        recommendedAction = try container.decode(ActionType.self, forKey: .recommendedAction)
        isBroadlyReasonable = try container.decode(Bool.self, forKey: .isBroadlyReasonable)
        educationalNote = try container.decode(String.self, forKey: .educationalNote)
        reasoning = try container.decode(String.self, forKey: .reasoning)

        boardTexture = try container.decodeIfPresent(BoardTextureProfile.self, forKey: .boardTexture) ?? .preflopDefault
        drawPotential = try container.decodeIfPresent(DrawPotential.self, forKey: .drawPotential) ?? .none
        recommendationConfidence = try container.decodeIfPresent(
            RecommendationConfidence.self,
            forKey: .recommendationConfidence
        ) ?? .moderate
        keyReasons = try container.decodeIfPresent([String].self, forKey: .keyReasons) ?? []
        coachingSummary = try container.decodeIfPresent(String.self, forKey: .coachingSummary) ?? ""
        coachingConcept = try container.decodeIfPresent(
            CoachingConceptSnapshot.self,
            forKey: .coachingConcept
        ) ?? .legacyDefault
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(potOdds, forKey: .potOdds)
        try container.encode(handStrength, forKey: .handStrength)
        try container.encode(recommendedAction, forKey: .recommendedAction)
        try container.encode(isBroadlyReasonable, forKey: .isBroadlyReasonable)
        try container.encode(educationalNote, forKey: .educationalNote)
        try container.encode(reasoning, forKey: .reasoning)
        try container.encode(boardTexture, forKey: .boardTexture)
        try container.encode(drawPotential, forKey: .drawPotential)
        try container.encode(recommendationConfidence, forKey: .recommendationConfidence)
        try container.encode(keyReasons, forKey: .keyReasons)
        try container.encode(coachingSummary, forKey: .coachingSummary)
        try container.encode(coachingConcept, forKey: .coachingConcept)
    }
}
