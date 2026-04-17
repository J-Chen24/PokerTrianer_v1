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
    let amountToCall: Int
    let minimumRaiseTotal: Int?

    init(
        id: UUID = UUID(),
        heroCards: [Card],
        communityCards: [Card],
        potSize: Int,
        effectiveStack: Int,
        heroPosition: Position,
        street: Street,
        scenarioType: SpotScenarioType,
        difficulty: SpotDifficulty,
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
        self.amountToCall = amountToCall
        self.minimumRaiseTotal = minimumRaiseTotal
    }
}
