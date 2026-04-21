import Foundation
import Testing
@testable import PokerTrainer

struct OfflineAnalysisQueueStoreTests {
    @Test
    func offlineAnalysisQueueRoundTripsItems() throws {
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("offline-analysis-queue.json")
        let store = OfflineAnalysisQueueStore(fileURL: fileURL)
        let hand = RecordedHand(
            createdAt: Date(timeIntervalSince1970: 10),
            completedAt: Date(timeIntervalSince1970: 20),
            heroCards: [
                Card(rank: .ace, suit: .spades),
                Card(rank: .king, suit: .spades)
            ],
            villainCards: [
                Card(rank: .queen, suit: .clubs),
                Card(rank: .jack, suit: .clubs)
            ],
            boardRunout: [
                Card(rank: .ace, suit: .hearts),
                Card(rank: .seven, suit: .diamonds),
                Card(rank: .three, suit: .spades),
                Card(rank: .two, suit: .clubs),
                Card(rank: .two, suit: .hearts)
            ],
            heroPosition: .button,
            opponentStyle: .balanced,
            startingStack: 100,
            finalPotSize: 42,
            endReason: .showdown,
            resultSummary: "Hero won the showdown.",
            actions: [
                RecordedHandActionEvent(
                    actor: .villain,
                    street: .preflop,
                    action: PlayerAction(type: .raise, amount: 6),
                    potSizeAfterAction: 9
                ),
                RecordedHandActionEvent(
                    actor: .hero,
                    street: .preflop,
                    action: PlayerAction(type: .call, amount: 6),
                    potSizeAfterAction: 15
                )
            ]
        )
        let item = OfflineAnalysisQueueItem(hand: hand)

        try store.save(item: item)

        let loaded = try store.loadItems()

        #expect(loaded.count == 1)
        #expect(loaded.first == item)
        #expect(loaded.first?.hand.coachUploadRequest.payloadVersion == "coach-hand-v1")
    }
}
