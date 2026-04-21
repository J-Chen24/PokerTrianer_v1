import Foundation

struct GameModeRecapDecision: Identifiable, Equatable {
    let id: UUID
    let decisionIndex: Int
    let spot: DecisionSpot
    let selectedAction: PlayerAction
    let feedback: TrainingFeedback

    init(
        id: UUID = UUID(),
        decisionIndex: Int,
        spot: DecisionSpot,
        selectedAction: PlayerAction,
        feedback: TrainingFeedback
    ) {
        self.id = id
        self.decisionIndex = decisionIndex
        self.spot = spot
        self.selectedAction = selectedAction
        self.feedback = feedback
    }
}

struct GameModeRecap: Identifiable, Equatable {
    let id: UUID
    let handNumber: Int
    let resultSummary: String
    let heroStackDelta: Int
    let decisions: [GameModeRecapDecision]

    init(
        id: UUID = UUID(),
        handNumber: Int,
        resultSummary: String,
        heroStackDelta: Int,
        decisions: [GameModeRecapDecision]
    ) {
        self.id = id
        self.handNumber = handNumber
        self.resultSummary = resultSummary
        self.heroStackDelta = heroStackDelta
        self.decisions = decisions
    }
}
