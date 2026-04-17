import Combine
import Foundation

@MainActor
final class SimulationViewModel: ObservableObject {
    @Published var strategyA: StrategyProfile = .baselineHeuristic
    @Published var strategyB: StrategyProfile = .tightAggressive
    @Published var sampleSize: Int = 25
    @Published var selectedStreetFilter: StreetFilter = .all
    @Published var selectedDifficultyFilter: DifficultyFilter = .all
    @Published var selectedScenarioFilter: SimulationScenarioFilter = .all
    @Published private(set) var result: SimulationResult?

    private let runner = SimulationRunner()

    func runSimulation() {
        let config = SimulationConfig(
            strategyA: strategyA,
            strategyB: strategyB,
            sampleSize: sampleSize,
            streetFilter: selectedStreetFilter,
            difficultyFilter: selectedDifficultyFilter,
            scenarioFilter: selectedScenarioFilter
        )

        result = runner.run(config: config)
    }
}
