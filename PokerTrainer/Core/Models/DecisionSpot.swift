import Foundation

struct DecisionSpot: Identifiable, Codable, Equatable {
    let id: UUID
    let heroCards: [Card]
    let communityCards: [Card]
    let potSize: Int
    let effectiveStack: Int
    let heroPosition: Position
    let street: Street
    let scenarioType: SpotScenarioType
    let difficulty: SpotDifficulty
    let source: SpotSource
    let amountToCall: Int
    let minimumRaiseTotal: Int?

    nonisolated init(
        id: UUID = UUID(),
        heroCards: [Card],
        communityCards: [Card],
        potSize: Int,
        effectiveStack: Int,
        heroPosition: Position,
        street: Street,
        scenarioType: SpotScenarioType,
        difficulty: SpotDifficulty,
        source: SpotSource = .builtIn,
        amountToCall: Int,
        minimumRaiseTotal: Int? = nil
    ) {
        self.id = id
        self.heroCards = heroCards
        self.communityCards = communityCards
        self.potSize = potSize
        self.effectiveStack = effectiveStack
        self.heroPosition = heroPosition
        self.street = street
        self.scenarioType = scenarioType
        self.difficulty = difficulty
        self.source = source
        self.amountToCall = amountToCall
        self.minimumRaiseTotal = minimumRaiseTotal
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        heroCards = try container.decode([Card].self, forKey: .heroCards)
        communityCards = try container.decode([Card].self, forKey: .communityCards)
        potSize = try container.decode(Int.self, forKey: .potSize)
        effectiveStack = try container.decode(Int.self, forKey: .effectiveStack)
        heroPosition = try container.decode(Position.self, forKey: .heroPosition)
        street = try container.decode(Street.self, forKey: .street)
        scenarioType = try container.decode(SpotScenarioType.self, forKey: .scenarioType)
        difficulty = try container.decode(SpotDifficulty.self, forKey: .difficulty)
        source = try container.decodeIfPresent(SpotSource.self, forKey: .source) ?? .builtIn
        amountToCall = try container.decode(Int.self, forKey: .amountToCall)
        minimumRaiseTotal = try container.decodeIfPresent(Int.self, forKey: .minimumRaiseTotal)
    }

    nonisolated var summaryTitle: String {
        let cards = heroCards.map(\.displayText).joined(separator: " ")
        return "\(street.title) \(heroPosition.title) \(cards)"
    }

    nonisolated var summarySubtitle: String {
        let boardSummary = communityCards.isEmpty ? "Board -" : communityCards.map(\.displayText).joined(separator: " ")
        return "\(scenarioType.title) • \(difficulty.title) • \(boardSummary)"
    }

    nonisolated func withSource(_ source: SpotSource) -> DecisionSpot {
        DecisionSpot(
            id: id,
            heroCards: heroCards,
            communityCards: communityCards,
            potSize: potSize,
            effectiveStack: effectiveStack,
            heroPosition: heroPosition,
            street: street,
            scenarioType: scenarioType,
            difficulty: difficulty,
            source: source,
            amountToCall: amountToCall,
            minimumRaiseTotal: minimumRaiseTotal
        )
    }
}
