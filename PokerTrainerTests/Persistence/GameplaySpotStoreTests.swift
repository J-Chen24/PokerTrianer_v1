import Foundation
import Testing
@testable import PokerTrainer

struct GameplaySpotStoreTests {
    @Test
    func gameplaySpotStoreRoundTripsWithGameModeSource() throws {
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("gameplay-decision-spots.json")
        let store = GameplaySpotStore(fileURL: fileURL)
        let spot = DecisionSpot(
            heroCards: [
                Card(rank: .ace, suit: .spades),
                Card(rank: .jack, suit: .spades)
            ],
            communityCards: [
                Card(rank: .king, suit: .clubs),
                Card(rank: .seven, suit: .diamonds),
                Card(rank: .two, suit: .spades)
            ],
            potSize: 18,
            effectiveStack: 96,
            heroPosition: .button,
            street: .flop,
            scenarioType: .cBetDecision,
            difficulty: .easy,
            source: .gameMode,
            amountToCall: 0,
            minimumRaiseTotal: 10
        )

        try store.save(spot: spot)

        let loaded = try store.loadSpots()

        #expect(loaded.count == 1)
        #expect(loaded.first?.source == .gameMode)
    }
}
