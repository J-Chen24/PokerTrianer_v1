import Foundation

struct StreetPerformance: Equatable {
    let street: Street
    let completedCount: Int
    let reasonableCount: Int
}

struct TrainingSessionSummary: Equatable {
    let completedSpotCount: Int
    let reasonableDecisionCount: Int
    let streetPerformance: [StreetPerformance]
}
