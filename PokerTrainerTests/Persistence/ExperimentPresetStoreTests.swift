import Foundation
import Testing
@testable import PokerTrainer

struct ExperimentPresetStoreTests {
    private func makeTempURL() -> URL {
        FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("experiment-presets.json")
    }

    @Test
    func presetStoreRoundTripsPreset() throws {
        let store = ExperimentPresetStore(fileURL: makeTempURL())
        let preset = ExperimentPreset(
            name: "Baseline vs TAG",
            strategyA: StrategyProfileReferenceDescriptor(reference: .builtIn(.baselineHeuristic)),
            strategyB: StrategyProfileReferenceDescriptor(reference: .builtIn(.tightAggressive)),
            sampleSize: 42,
            sourceFilter: .builtIn,
            streetFilter: .flop,
            difficultyFilter: .medium,
            scenarioFilter: .cBetDecision,
            spotPackID: UUID(),
            createdAt: Date(timeIntervalSince1970: 100),
            updatedAt: Date(timeIntervalSince1970: 200)
        )

        try store.save(preset: preset)
        let loaded = try store.loadPresets()

        #expect(loaded.count == 1)
        #expect(loaded.first?.name == "Baseline vs TAG")
        #expect(loaded.first?.sampleSize == 42)
        #expect(loaded.first?.sourceFilter == .builtIn)
        #expect(loaded.first?.streetFilter == .flop)
        #expect(loaded.first?.difficultyFilter == .medium)
        #expect(loaded.first?.scenarioFilter == .cBetDecision)
        #expect(loaded.first?.spotPackID == preset.spotPackID)
    }

    @Test
    func presetDecodesWithMissingOptionalFieldsUsingDefaults() throws {
        let json = """
        {
            "id": "00000000-0000-0000-0000-000000000001",
            "name": "Legacy",
            "strategyA": { "kind": "builtIn", "builtInID": "baselineHeuristic", "displayName": "Baseline Heuristic" },
            "strategyB": { "kind": "builtIn", "builtInID": "tightAggressive", "displayName": "Tight Aggressive" }
        }
        """

        let preset = try JSONDecoder().decode(ExperimentPreset.self, from: Data(json.utf8))

        #expect(preset.sampleSize == 25)
        #expect(preset.sourceFilter == .all)
        #expect(preset.streetFilter == .all)
        #expect(preset.difficultyFilter == .all)
        #expect(preset.scenarioFilter == .all)
        #expect(preset.spotPackID == nil)
    }

    @Test
    func presetStoreDeletesPreset() throws {
        let store = ExperimentPresetStore(fileURL: makeTempURL())
        let preset = ExperimentPreset(
            name: "To Delete",
            strategyA: StrategyProfileReferenceDescriptor(reference: .builtIn(.baselineHeuristic)),
            strategyB: StrategyProfileReferenceDescriptor(reference: .builtIn(.tightAggressive)),
            sampleSize: 10
        )

        try store.save(preset: preset)
        try store.deletePreset(id: preset.id)

        #expect(try store.loadPresets().isEmpty)
    }
}
