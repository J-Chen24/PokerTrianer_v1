import Foundation
import Testing
@testable import PokerTrainer

struct SimulationWithPackTests {
    /// Simulating over a pack-constrained spot list should cycle over just the
    /// pack's spots. This mirrors the integration in SimulationViewModel, which
    /// filters spots by pack before handing them to the runner.
    @Test
    func simulationRunnerCyclesThroughPackSpotsOnly() {
        let runner = SimulationRunner()
        let builtInSpots = SampleSpotLibrary.spots.map { $0.withSource(.builtIn) }
        let packSpots = Array(builtInSpots.prefix(2))

        let config = SimulationConfig(
            strategyA: .builtIn(.baselineHeuristic),
            strategyB: .builtIn(.tightAggressive),
            sampleSize: 6,
            sourceFilter: .all,
            streetFilter: .all,
            difficultyFilter: .all,
            scenarioFilter: .all
        )

        let result = runner.run(config: config, availableSpots: packSpots)

        #expect(result.matchedSpotCount == 2)
        #expect(result.totalTrials == 6)
    }

    @Test
    func sampleSpotLibraryExposesStableIDsForPackReferences() {
        let firstA = SampleSpotLibrary.spots.first?.id
        let firstB = SampleSpotLibrary.spots.first?.id
        #expect(firstA != nil)
        #expect(firstA == firstB)
    }
}
