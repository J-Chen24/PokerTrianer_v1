import Foundation
import Testing
@testable import PokerTrainer

struct StrategyProfileStoreTests {
    @Test
    func strategyProfileStoreRoundTripsProfiles() throws {
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("strategy-profiles.json")
        let store = StrategyProfileStore(fileURL: fileURL)
        let profile = UserStrategyProfile(
            name: "Balanced Learner",
            parameters: StrategyParameterSet(
                preflopTightness: 0.55,
                flopAggression: 0.5,
                turnAggression: 0.45,
                riverAggression: 0.4,
                bluffTendency: 0.25,
                callDownTendency: 0.35,
                wetBoardCaution: 0.6,
                bluffCatchTendency: 0.4,
                raiseSizingStyle: .balanced
            ),
            createdAt: Date(timeIntervalSince1970: 100),
            updatedAt: Date(timeIntervalSince1970: 200)
        )

        try store.save(profile: profile)

        let loadedProfiles = try store.loadProfiles()

        #expect(loadedProfiles == [profile])
    }

    @Test
    func strategyProfileStoreUpdatesExistingProfile() throws {
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("strategy-profiles.json")
        let store = StrategyProfileStore(fileURL: fileURL)
        let profileID = UUID()

        try store.save(
            profile: UserStrategyProfile(
                id: profileID,
                name: "First Pass",
                parameters: .default,
                createdAt: Date(timeIntervalSince1970: 100),
                updatedAt: Date(timeIntervalSince1970: 100)
            )
        )
        try store.save(
            profile: UserStrategyProfile(
                id: profileID,
                name: "Updated Pass",
                parameters: StrategyParameterSet(
                    preflopTightness: 0.8,
                    flopAggression: 0.25,
                    turnAggression: 0.2,
                    riverAggression: 0.15,
                    bluffTendency: 0.1,
                    callDownTendency: 0.2,
                    wetBoardCaution: 0.7,
                    bluffCatchTendency: 0.2,
                    raiseSizingStyle: .smaller
                ),
                createdAt: Date(timeIntervalSince1970: 100),
                updatedAt: Date(timeIntervalSince1970: 200)
            )
        )

        let loadedProfiles = try store.loadProfiles()

        #expect(loadedProfiles.count == 1)
        #expect(loadedProfiles.first?.name == "Updated Pass")
        #expect(loadedProfiles.first?.parameters.raiseSizingStyle == .smaller)
    }

    @Test
    func strategyParameterSetDecodesLegacyAggressionFields() throws {
        let json = """
        {
          "preflopTightness": 0.6,
          "aggressionLevel": 0.4,
          "bluffTendency": 0.2,
          "callDownTendency": 0.5,
          "continuationBetTendency": 0.7,
          "raiseSizingStyle": "balanced"
        }
        """

        let decoded = try JSONDecoder().decode(StrategyParameterSet.self, from: Data(json.utf8))

        #expect(abs(decoded.flopAggression - 0.7) < 0.0001)
        #expect(abs(decoded.turnAggression - 0.36) < 0.0001)
        #expect(abs(decoded.riverAggression - 0.32) < 0.0001)
        #expect(abs(decoded.bluffCatchTendency - 0.5) < 0.0001)
    }
}
