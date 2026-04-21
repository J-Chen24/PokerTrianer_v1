import Combine
import Foundation

struct EditableCard: Identifiable, Equatable {
    let id: UUID
    var rank: Rank
    var suit: Suit

    init(id: UUID = UUID(), rank: Rank, suit: Suit) {
        self.id = id
        self.rank = rank
        self.suit = suit
    }

    var card: Card {
        Card(rank: rank, suit: suit)
    }
}

private struct DecisionSpotInputError: Error {
    let messages: [String]
}

@MainActor
final class DecisionSpotEditorViewModel: ObservableObject {
    @Published var heroCards: [EditableCard]
    @Published var boardCards: [EditableCard]
    @Published var potSizeText: String
    @Published var effectiveStackText: String
    @Published var amountToCallText: String
    @Published var minimumRaiseTotalText: String
    @Published var heroPosition: Position
    @Published var street: Street
    @Published var scenarioType: SpotScenarioType
    @Published var difficulty: SpotDifficulty
    @Published private(set) var validationMessages: [String] = []

    private let store: DecisionSpotStoring
    private let spotValidator = DecisionSpotValidator()
    private let spotID: UUID

    init(
        store: DecisionSpotStoring = DecisionSpotStore(),
        spot: DecisionSpot? = nil
    ) {
        let existingSpot = spot?.withSource(.custom) ?? DecisionSpotEditorViewModel.defaultSpot()

        self.store = store
        self.spotID = existingSpot.id
        self.heroCards = existingSpot.heroCards.map { EditableCard(rank: $0.rank, suit: $0.suit) }
        self.boardCards = DecisionSpotEditorViewModel.makeBoardCards(from: existingSpot.communityCards)
        self.potSizeText = String(existingSpot.potSize)
        self.effectiveStackText = String(existingSpot.effectiveStack)
        self.amountToCallText = String(existingSpot.amountToCall)
        self.minimumRaiseTotalText = existingSpot.minimumRaiseTotal.map(String.init) ?? ""
        self.heroPosition = existingSpot.heroPosition
        self.street = existingSpot.street
        self.scenarioType = existingSpot.scenarioType
        self.difficulty = existingSpot.difficulty
    }

    var screenTitle: String {
        "Spot Editor"
    }

    var boardCardCount: Int {
        spotValidator.boardCardCount(for: street)
    }

    var sourceTitle: String {
        SpotSource.custom.title
    }

    func save() -> Bool {
        do {
            let spot = try buildSpot()
            let issues = spotValidator.validate(spot)
            guard issues.isEmpty else {
                validationMessages = issues.map { $0.message }
                return false
            }

            try store.save(spot: spot)
            validationMessages = []
            return true
        } catch let error as DecisionSpotInputError {
            validationMessages = error.messages
            return false
        } catch {
            validationMessages = ["Custom spot could not be saved."]
            return false
        }
    }

    private func buildSpot() throws -> DecisionSpot {
        var issues: [String] = []

        guard let potSize = parseRequiredInteger(potSizeText, label: "Pot size", issues: &issues),
              let effectiveStack = parseRequiredInteger(effectiveStackText, label: "Effective stack", issues: &issues),
              let amountToCall = parseRequiredInteger(amountToCallText, label: "Amount to call", issues: &issues) else {
            throw DecisionSpotInputError(messages: issues)
        }

        let minimumRaiseTotal = parseOptionalInteger(minimumRaiseTotalText, label: "Minimum raise total", issues: &issues)

        guard issues.isEmpty else {
            throw DecisionSpotInputError(messages: issues)
        }

        return DecisionSpot(
            id: spotID,
            heroCards: heroCards.map(\.card),
            communityCards: Array(boardCards.prefix(boardCardCount)).map(\.card),
            potSize: potSize,
            effectiveStack: effectiveStack,
            heroPosition: heroPosition,
            street: street,
            scenarioType: scenarioType,
            difficulty: difficulty,
            source: .custom,
            amountToCall: amountToCall,
            minimumRaiseTotal: minimumRaiseTotal
        )
    }

    private func parseRequiredInteger(
        _ value: String,
        label: String,
        issues: inout [String]
    ) -> Int? {
        let trimmedValue = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedValue.isEmpty else {
            issues.append("\(label) is required.")
            return nil
        }

        guard let intValue = Int(trimmedValue) else {
            issues.append("\(label) must be a whole number.")
            return nil
        }

        return intValue
    }

    private func parseOptionalInteger(
        _ value: String,
        label: String,
        issues: inout [String]
    ) -> Int? {
        let trimmedValue = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedValue.isEmpty else {
            return nil
        }

        guard let intValue = Int(trimmedValue) else {
            issues.append("\(label) must be a whole number.")
            return nil
        }

        return intValue
    }

    private static func defaultSpot() -> DecisionSpot {
        DecisionSpot(
            heroCards: [
                Card(rank: .ace, suit: .spades),
                Card(rank: .king, suit: .hearts)
            ],
            communityCards: [],
            potSize: 15,
            effectiveStack: 100,
            heroPosition: .button,
            street: .preflop,
            scenarioType: .preflopFacingRaise,
            difficulty: .medium,
            source: .custom,
            amountToCall: 5,
            minimumRaiseTotal: 15
        )
    }

    private static func makeBoardCards(from communityCards: [Card]) -> [EditableCard] {
        let defaults = [
            EditableCard(rank: .queen, suit: .clubs),
            EditableCard(rank: .seven, suit: .diamonds),
            EditableCard(rank: .two, suit: .spades),
            EditableCard(rank: .nine, suit: .hearts),
            EditableCard(rank: .four, suit: .clubs)
        ]

        return Array(communityCards.map { EditableCard(rank: $0.rank, suit: $0.suit) } + defaults.dropFirst(communityCards.count))
    }
}
