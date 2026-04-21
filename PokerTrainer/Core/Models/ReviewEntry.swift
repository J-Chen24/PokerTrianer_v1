import Foundation

struct ReviewEntry: Identifiable, Codable, Equatable {
    let id: UUID
    let spot: DecisionSpot
    let selectedAction: PlayerAction
    let feedback: TrainingFeedback
    let timestamp: Date
    let recordedHandID: UUID?
    let decisionIndex: Int?

    init(
        id: UUID = UUID(),
        spot: DecisionSpot,
        selectedAction: PlayerAction,
        feedback: TrainingFeedback,
        timestamp: Date = Date(),
        recordedHandID: UUID? = nil,
        decisionIndex: Int? = nil
    ) {
        self.id = id
        self.spot = spot
        self.selectedAction = selectedAction
        self.feedback = feedback
        self.timestamp = timestamp
        self.recordedHandID = recordedHandID
        self.decisionIndex = decisionIndex
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case spot
        case selectedAction
        case feedback
        case timestamp
        case recordedHandID
        case decisionIndex
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        spot = try container.decode(DecisionSpot.self, forKey: .spot)
        selectedAction = try container.decode(PlayerAction.self, forKey: .selectedAction)
        feedback = try container.decode(TrainingFeedback.self, forKey: .feedback)
        timestamp = try container.decode(Date.self, forKey: .timestamp)
        recordedHandID = try container.decodeIfPresent(UUID.self, forKey: .recordedHandID)
        decisionIndex = try container.decodeIfPresent(Int.self, forKey: .decisionIndex)
    }

    var spotSummary: String {
        let heroCards = spot.heroCards.map(\.displayText).joined(separator: " ")
        return "\(spot.street.title) \(spot.heroPosition.title) \(heroCards)"
    }

    var boardSummary: String {
        if spot.communityCards.isEmpty {
            return "Board: -"
        }

        let cards = spot.communityCards.map(\.displayText).joined(separator: " ")
        return "Board: \(cards)"
    }

    var actionSummary: String {
        switch selectedAction.type {
        case .fold, .check:
            return selectedAction.type.title
        case .call, .raise:
            return "\(selectedAction.type.title) \(selectedAction.amount)"
        }
    }

    var categorySummary: String {
        "\(spot.scenarioType.title) • \(spot.difficulty.title)"
    }

    var sourceSummary: String {
        spot.source.title
    }
}
