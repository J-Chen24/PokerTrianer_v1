import Foundation

struct ReviewEntry: Identifiable, Codable, Equatable {
    let id: UUID
    let spot: DecisionSpot
    let selectedAction: PlayerAction
    let feedback: TrainingFeedback
    let timestamp: Date

    init(
        id: UUID = UUID(),
        spot: DecisionSpot,
        selectedAction: PlayerAction,
        feedback: TrainingFeedback,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.spot = spot
        self.selectedAction = selectedAction
        self.feedback = feedback
        self.timestamp = timestamp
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
}
