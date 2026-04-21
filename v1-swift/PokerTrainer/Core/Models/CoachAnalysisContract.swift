import Foundation

enum CoachAnalysisSource: String, Codable, Equatable {
    case localHeuristic
    case remoteBackend
    case queuedForRemote

    var title: String {
        switch self {
        case .localHeuristic:
            return "Local heuristic"
        case .remoteBackend:
            return "Remote backend"
        case .queuedForRemote:
            return "Queued for remote analysis"
        }
    }
}

struct CoachAnalysisMetadata: Codable, Equatable {
    let source: CoachAnalysisSource
    let engineVersion: String
    let analyzedAt: Date
}

struct CoachAnalysisResponse: Codable, Equatable {
    let feedback: TrainingFeedback
    let metadata: CoachAnalysisMetadata
}

struct CoachSpotAnalysisRequest: Codable, Equatable {
    let id: UUID
    let createdAt: Date
    let spot: DecisionSpot
    let selectedAction: PlayerAction?

    init(
        id: UUID = UUID(),
        createdAt: Date = Date(),
        spot: DecisionSpot,
        selectedAction: PlayerAction?
    ) {
        self.id = id
        self.createdAt = createdAt
        self.spot = spot
        self.selectedAction = selectedAction
    }
}

struct CoachHandUploadRequest: Codable, Equatable {
    let id: UUID
    let payloadVersion: String
    let createdAt: Date
    let hand: RecordedHand

    init(
        id: UUID = UUID(),
        payloadVersion: String = "coach-hand-v1",
        createdAt: Date = Date(),
        hand: RecordedHand
    ) {
        self.id = id
        self.payloadVersion = payloadVersion
        self.createdAt = createdAt
        self.hand = hand
    }
}
