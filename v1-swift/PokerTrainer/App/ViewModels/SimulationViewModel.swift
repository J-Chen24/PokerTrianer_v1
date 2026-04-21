import Combine
import Foundation

@MainActor
final class SimulationViewModel: ObservableObject {
    @Published var strategyA: StrategyProfileReference = .builtIn(.baselineHeuristic)
    @Published var strategyB: StrategyProfileReference = .builtIn(.tightAggressive)
    @Published var sampleSize: Int = 25
    @Published var selectedSourceFilter: SpotSourceFilter = .all
    @Published var selectedStreetFilter: StreetFilter = .all
    @Published var selectedDifficultyFilter: DifficultyFilter = .all
    @Published var selectedScenarioFilter: ScenarioFilter = .all
    @Published var selectedPackID: UUID?
    @Published private(set) var availableProfiles: [StrategyProfileReference]
    @Published private(set) var availableSpots: [DecisionSpot]
    @Published private(set) var availablePacks: [SpotPack] = []
    @Published private(set) var availablePresets: [ExperimentPreset] = []
    @Published private(set) var result: SimulationResult?
    @Published private(set) var lastSavedRecord: BenchmarkResultRecord?
    @Published private(set) var loadErrorMessage: String?
    @Published private(set) var statusMessage: String?

    private let runner = SimulationRunner()
    private let strategyProfileStore: StrategyProfileStoring
    private let decisionSpotStore: DecisionSpotStoring
    private let spotPackStore: SpotPackStoring
    private let experimentPresetStore: ExperimentPresetStoring
    private let benchmarkResultStore: BenchmarkResultStoring

    init(
        strategyProfileStore: StrategyProfileStoring = StrategyProfileStore(),
        decisionSpotStore: DecisionSpotStoring = DecisionSpotStore(),
        spotPackStore: SpotPackStoring = SpotPackStore(),
        experimentPresetStore: ExperimentPresetStoring = ExperimentPresetStore(),
        benchmarkResultStore: BenchmarkResultStoring = BenchmarkResultStore()
    ) {
        self.strategyProfileStore = strategyProfileStore
        self.decisionSpotStore = decisionSpotStore
        self.spotPackStore = spotPackStore
        self.experimentPresetStore = experimentPresetStore
        self.benchmarkResultStore = benchmarkResultStore
        self.availableProfiles = StrategyProfile.allCases.map(StrategyProfileReference.builtIn)
        self.availableSpots = SampleSpotLibrary.spots.map { $0.withSource(.builtIn) }
    }

    func loadContent() {
        var loadErrors: [String] = []

        do {
            let customProfiles = try strategyProfileStore.loadProfiles().map(StrategyProfileReference.custom)
            let profiles = StrategyProfile.allCases.map(StrategyProfileReference.builtIn) + customProfiles
            availableProfiles = profiles
            strategyA = resolvedSelection(current: strategyA, availableProfiles: profiles, fallback: .builtIn(.baselineHeuristic))
            strategyB = resolvedSelection(current: strategyB, availableProfiles: profiles, fallback: .builtIn(.tightAggressive))
        } catch {
            availableProfiles = StrategyProfile.allCases.map(StrategyProfileReference.builtIn)
            strategyA = resolvedSelection(current: strategyA, availableProfiles: availableProfiles, fallback: .builtIn(.baselineHeuristic))
            strategyB = resolvedSelection(current: strategyB, availableProfiles: availableProfiles, fallback: .builtIn(.tightAggressive))
            loadErrors.append("Custom strategy profiles could not be loaded.")
        }

        do {
            availableSpots = SampleSpotLibrary.spots.map { $0.withSource(.builtIn) } + (try decisionSpotStore.loadSpots())
        } catch {
            availableSpots = SampleSpotLibrary.spots.map { $0.withSource(.builtIn) }
            loadErrors.append("Custom spots could not be loaded.")
        }

        do {
            availablePacks = try spotPackStore.loadPacks()
            if let selected = selectedPackID, !availablePacks.contains(where: { $0.id == selected }) {
                selectedPackID = nil
            }
        } catch {
            availablePacks = []
            loadErrors.append("Spot packs could not be loaded.")
        }

        do {
            availablePresets = try experimentPresetStore.loadPresets()
        } catch {
            availablePresets = []
            loadErrors.append("Experiment presets could not be loaded.")
        }

        loadErrorMessage = loadErrors.isEmpty ? nil : loadErrors.joined(separator: " ")
    }

    func runSimulation() {
        let config = SimulationConfig(
            strategyA: strategyA,
            strategyB: strategyB,
            sampleSize: sampleSize,
            sourceFilter: selectedSourceFilter,
            streetFilter: selectedStreetFilter,
            difficultyFilter: selectedDifficultyFilter,
            scenarioFilter: selectedScenarioFilter
        )

        let selectedPack = availablePacks.first(where: { $0.id == selectedPackID })
        let spotsForRun: [DecisionSpot]
        if let pack = selectedPack {
            let ids = Set(pack.spotIDs)
            spotsForRun = availableSpots.filter { ids.contains($0.id) }
        } else {
            spotsForRun = availableSpots
        }

        let simulationResult = runner.run(config: config, availableSpots: spotsForRun)
        result = simulationResult

        if simulationResult.totalTrials > 0 {
            saveToHistory(result: simulationResult, pack: selectedPack)
        } else {
            lastSavedRecord = nil
        }
    }

    func savePreset(name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            statusMessage = "Preset name cannot be empty."
            return
        }

        let preset = ExperimentPreset(
            name: trimmed,
            strategyA: StrategyProfileReferenceDescriptor(reference: strategyA),
            strategyB: StrategyProfileReferenceDescriptor(reference: strategyB),
            sampleSize: sampleSize,
            sourceFilter: selectedSourceFilter,
            streetFilter: selectedStreetFilter,
            difficultyFilter: selectedDifficultyFilter,
            scenarioFilter: selectedScenarioFilter,
            spotPackID: selectedPackID
        )

        do {
            try experimentPresetStore.save(preset: preset)
            availablePresets = try experimentPresetStore.loadPresets()
            statusMessage = "Preset saved."
        } catch {
            statusMessage = "Preset could not be saved."
        }
    }

    func apply(preset: ExperimentPreset) {
        let customProfiles: [UserStrategyProfile]
        do {
            customProfiles = try strategyProfileStore.loadProfiles()
        } catch {
            customProfiles = []
        }

        var missingSelections: [String] = []

        if let resolved = preset.strategyA.resolve(customProfiles: customProfiles) {
            strategyA = resolved
        } else if preset.strategyA.kind == .custom {
            missingSelections.append(preset.strategyA.displayName)
        }
        if let resolved = preset.strategyB.resolve(customProfiles: customProfiles) {
            strategyB = resolved
        } else if preset.strategyB.kind == .custom {
            missingSelections.append(preset.strategyB.displayName)
        }
        sampleSize = max(1, preset.sampleSize)
        selectedSourceFilter = preset.sourceFilter
        selectedStreetFilter = preset.streetFilter
        selectedDifficultyFilter = preset.difficultyFilter
        selectedScenarioFilter = preset.scenarioFilter

        if let packID = preset.spotPackID,
           availablePacks.contains(where: { $0.id == packID }) {
            selectedPackID = packID
        } else {
            selectedPackID = nil
        }

        if missingSelections.isEmpty {
            statusMessage = "Preset \(preset.name) applied."
        } else {
            let names = missingSelections.joined(separator: ", ")
            statusMessage = "Preset \(preset.name) partially applied. Missing custom profiles: \(names)."
        }
    }

    func clearStatusMessage() {
        statusMessage = nil
    }

    private func saveToHistory(result: SimulationResult, pack: SpotPack?) {
        let record = BenchmarkResultRecord(
            result: result,
            spotPackID: pack?.id,
            spotPackName: pack?.name
        )

        do {
            try benchmarkResultStore.save(record: record)
            lastSavedRecord = record
        } catch {
            lastSavedRecord = nil
            statusMessage = "Benchmark could not be saved to history."
        }
    }

    private func resolvedSelection(
        current: StrategyProfileReference,
        availableProfiles: [StrategyProfileReference],
        fallback: StrategyProfileReference
    ) -> StrategyProfileReference {
        availableProfiles.contains(current) ? current : fallback
    }
}
