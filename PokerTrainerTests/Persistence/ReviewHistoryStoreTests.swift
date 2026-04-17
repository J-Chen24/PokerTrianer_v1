import Foundation
import Testing
@testable import PokerTrainer

struct ReviewHistoryStoreTests {
    @Test
    func reviewHistoryStoreRoundTripsEntries() throws {
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("review-history.json")
        let store = ReviewHistoryStore(fileURL: fileURL)
        let entry = ReviewEntry(
            spot: SampleSpots.defaultSpot,
            selectedAction: PlayerAction(type: .call, amount: 40),
            feedback: AdviceEngine().feedback(for: SampleSpots.defaultSpot),
            timestamp: Date(timeIntervalSince1970: 1_000)
        )

        try store.save(entry: entry)

        let loadedEntries = try store.loadEntries()

        #expect(loadedEntries.count == 1)
        #expect(loadedEntries.first == entry)
    }

    @Test
    @MainActor
    func trainingViewModelSavesReviewEntryAfterValidAction() throws {
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("review-history.json")
        let store = ReviewHistoryStore(fileURL: fileURL)
        let viewModel = TrainingViewModel(
            spot: SampleSpots.defaultSpot,
            historyStore: store
        )

        viewModel.submit(actionType: .call)

        let loadedEntries = try store.loadEntries()

        #expect(loadedEntries.count == 1)
        #expect(loadedEntries.first?.selectedAction == PlayerAction(type: .call, amount: 40))
        #expect(loadedEntries.first?.feedback.recommendedAction == .call)
    }
}
