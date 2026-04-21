import Foundation

enum OfflineAnalysisQueueStatus: String, Codable, Equatable {
    case pending
    case uploaded
    case failed

    var title: String {
        switch self {
        case .pending:
            return "Pending"
        case .uploaded:
            return "Uploaded"
        case .failed:
            return "Failed"
        }
    }
}

struct OfflineAnalysisQueueItem: Identifiable, Codable, Equatable {
    let id: UUID
    let hand: RecordedHand
    let createdAt: Date
    let updatedAt: Date
    let status: OfflineAnalysisQueueStatus
    let failureReason: String?

    init(
        id: UUID = UUID(),
        hand: RecordedHand,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        status: OfflineAnalysisQueueStatus = .pending,
        failureReason: String? = nil
    ) {
        self.id = id
        self.hand = hand
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.status = status
        self.failureReason = failureReason
    }
}
