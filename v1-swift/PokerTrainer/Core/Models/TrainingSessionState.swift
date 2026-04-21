import Foundation

struct TrainingSessionState: Equatable {
    let currentSpotIndex: Int
    let totalSpots: Int
    let completedSpotCount: Int
    let reasonableDecisionCount: Int

    var currentSpotNumber: Int {
        guard totalSpots > 0 else {
            return 0
        }

        return currentSpotIndex + 1
    }
}
