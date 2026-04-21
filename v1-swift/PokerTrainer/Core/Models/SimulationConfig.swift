import Foundation

struct SimulationConfig: Equatable {
    let strategyA: StrategyProfileReference
    let strategyB: StrategyProfileReference
    let sampleSize: Int
    let sourceFilter: SpotSourceFilter
    let streetFilter: StreetFilter
    let difficultyFilter: DifficultyFilter
    let scenarioFilter: ScenarioFilter
}
