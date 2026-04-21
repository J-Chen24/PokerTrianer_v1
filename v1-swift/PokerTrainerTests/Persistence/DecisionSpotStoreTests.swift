import Foundation
import Testing
@testable import PokerTrainer

struct DecisionSpotStoreTests {
    @Test
    func decisionSpotStoreRoundTripsCustomSpots() throws {
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("custom-decision-spots.json")
        let store = DecisionSpotStore(fileURL: fileURL)
        let spot = DecisionSpot(
            heroCards: [
                Card(rank: .ace, suit: .hearts),
                Card(rank: .ten, suit: .hearts)
            ],
            communityCards: [
                Card(rank: .queen, suit: .clubs),
                Card(rank: .seven, suit: .hearts),
                Card(rank: .two, suit: .diamonds)
            ],
            potSize: 55,
            effectiveStack: 130,
            heroPosition: .button,
            street: .flop,
            scenarioType: .cBetDecision,
            difficulty: .medium,
            source: .custom,
            amountToCall: 15,
            minimumRaiseTotal: 45
        )

        try store.save(spot: spot)

        let loadedSpots = try store.loadSpots()

        #expect(loadedSpots == [spot.withSource(.custom)])
        #expect(loadedSpots.first?.source == .custom)
    }

    @Test
    func decisionSpotDefaultsMissingSourceToBuiltInWhenDecoding() throws {
        let json = """
        {
          "id": "00000000-0000-0000-0000-000000000001",
          "heroCards": [
            { "rank": 14, "suit": "s" },
            { "rank": 13, "suit": "h" }
          ],
          "communityCards": [],
          "potSize": 15,
          "effectiveStack": 100,
          "heroPosition": "BTN",
          "street": "preflop",
          "scenarioType": "preflopFacingRaise",
          "difficulty": "easy",
          "amountToCall": 5,
          "minimumRaiseTotal": 15
        }
        """

        let spot = try JSONDecoder().decode(DecisionSpot.self, from: Data(json.utf8))

        #expect(spot.source == .builtIn)
    }
}
