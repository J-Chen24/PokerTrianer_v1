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
            spot: SampleSpotLibrary.spots[0],
            selectedAction: PlayerAction(type: .call, amount: 40),
            feedback: AdviceEngine().feedback(for: SampleSpotLibrary.spots[0]),
            timestamp: Date(timeIntervalSince1970: 1_000)
        )

        try store.save(entry: entry)

        let loadedEntries = try store.loadEntries()

        #expect(loadedEntries.count == 1)
        #expect(loadedEntries.first == entry)
        #expect(loadedEntries.first?.spot.difficulty == .easy)
    }

    @Test
    func reviewEntryBackwardsCompatibleDecodeDefaultsLinkageToNil() throws {
        let entry = ReviewEntry(
            spot: SampleSpotLibrary.spots[0],
            selectedAction: PlayerAction(type: .call, amount: 9),
            feedback: AdviceEngine().feedback(for: SampleSpotLibrary.spots[0]),
            timestamp: Date(timeIntervalSince1970: 1_000),
            recordedHandID: UUID(),
            decisionIndex: 2
        )
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let encoded = try encoder.encode(entry)
        var payload = try JSONSerialization.jsonObject(with: encoded) as? [String: Any]
        payload?.removeValue(forKey: "recordedHandID")
        payload?.removeValue(forKey: "decisionIndex")
        let legacyData = try JSONSerialization.data(withJSONObject: payload ?? [:], options: [])

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let decoded = try decoder.decode(ReviewEntry.self, from: legacyData)

        #expect(decoded.recordedHandID == nil)
        #expect(decoded.decisionIndex == nil)
    }

    @Test
    @MainActor
    func trainingViewModelSavesReviewEntryAfterValidAction() throws {
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("review-history.json")
        let store = ReviewHistoryStore(fileURL: fileURL)
        let viewModel = TrainingViewModel(
            spots: [SampleSpotLibrary.spots[0]],
            historyStore: store
        )

        viewModel.submit(actionType: .call)

        let loadedEntries = try store.loadEntries()

        #expect(loadedEntries.count == 1)
        #expect(loadedEntries.first?.selectedAction == PlayerAction(type: .call, amount: 9))
        #expect(loadedEntries.first?.feedback.recommendedAction == .call)
    }
}
