import Foundation
import Testing
@testable import PokerTrainer

struct BenchmarkResultStoreTests {
    private func makeTempURL() -> URL {
        FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("benchmark-results.json")
    }

    private func makeRecord(id: UUID = UUID(), timestamp: Date = Date()) -> BenchmarkResultRecord {
        BenchmarkResultRecord(
            id: id,
            timestamp: timestamp,
            strategyA: StrategyProfileReferenceDescriptor(reference: .builtIn(.baselineHeuristic)),
            strategyB: StrategyProfileReferenceDescriptor(reference: .builtIn(.tightAggressive)),
            sampleSize: 20,
            totalTrials: 20,
            matchedSpotCount: 6,
            sourceFilter: .all,
            streetFilter: .all,
            difficultyFilter: .all,
            scenarioFilter: .all,
            spotPackID: nil,
            spotPackName: nil,
            metricsA: BenchmarkResultRecord.Metrics(
                reasonableDecisionCount: 12,
                heuristicScoreProxy: 12,
                actionCounts: ["fold": 5, "call": 10, "raise": 5]
            ),
            metricsB: BenchmarkResultRecord.Metrics(
                reasonableDecisionCount: 14,
                heuristicScoreProxy: 14,
                actionCounts: ["fold": 4, "call": 8, "raise": 8]
            ),
            comparison: BenchmarkResultRecord.Comparison(
                strategyAProxyWins: 4,
                strategyBProxyWins: 6,
                tieCount: 10
            ),
            breakdowns: [
                BenchmarkBreakdown(
                    dimension: .street,
                    segments: [
                        BenchmarkBreakdown.Segment(
                            key: Street.flop.rawValue,
                            label: Street.flop.title,
                            sampleCount: 10,
                            strategyA: BenchmarkStrategyBreakdownMetrics(
                                reasonableDecisionCount: 6,
                                heuristicScoreProxy: 6,
                                actionCounts: ["call": 4, "raise": 3, "fold": 3]
                            ),
                            strategyB: BenchmarkStrategyBreakdownMetrics(
                                reasonableDecisionCount: 5,
                                heuristicScoreProxy: 5,
                                actionCounts: ["call": 5, "raise": 1, "fold": 4]
                            ),
                            comparison: BenchmarkBreakdownSegmentComparison(
                                strategyAProxyWins: 3,
                                strategyBProxyWins: 2,
                                tieCount: 5
                            )
                        )
                    ]
                )
            ],
            interpretations: [
                BenchmarkInterpretation(
                    id: "street-flop",
                    summary: "Baseline Heuristic is more aggressive in flop spots in this rough sample."
                )
            ],
            note: "Proxy comparison is a heuristic."
        )
    }

    @Test
    func benchmarkStoreRoundTripsRecord() throws {
        let store = BenchmarkResultStore(fileURL: makeTempURL())
        let record = makeRecord(timestamp: Date(timeIntervalSince1970: 100))

        try store.save(record: record)
        let loaded = try store.loadResults()

        #expect(loaded.count == 1)
        #expect(loaded.first?.id == record.id)
        #expect(loaded.first?.metricsB.reasonableDecisionCount == 14)
        #expect(loaded.first?.comparison.tieCount == 10)
        #expect(loaded.first?.breakdowns.first?.dimension == .street)
        #expect(loaded.first?.interpretations.first?.summary.isEmpty == false)
    }

    @Test
    func benchmarkStoreSortsNewestFirst() throws {
        let store = BenchmarkResultStore(fileURL: makeTempURL())
        let older = makeRecord(timestamp: Date(timeIntervalSince1970: 100))
        let newer = makeRecord(timestamp: Date(timeIntervalSince1970: 500))

        try store.save(record: older)
        try store.save(record: newer)

        let loaded = try store.loadResults()
        #expect(loaded.first?.id == newer.id)
        #expect(loaded.last?.id == older.id)
    }

    @Test
    func benchmarkComparisonComputesDeltas() {
        let baseline = makeRecord(timestamp: Date(timeIntervalSince1970: 100))
        let candidate = BenchmarkResultRecord(
            id: UUID(),
            timestamp: Date(timeIntervalSince1970: 200),
            strategyA: baseline.strategyA,
            strategyB: baseline.strategyB,
            sampleSize: 40,
            totalTrials: 40,
            matchedSpotCount: 6,
            sourceFilter: .all,
            streetFilter: .all,
            difficultyFilter: .all,
            scenarioFilter: .all,
            spotPackID: nil,
            spotPackName: nil,
            metricsA: BenchmarkResultRecord.Metrics(
                reasonableDecisionCount: 30,
                heuristicScoreProxy: 30,
                actionCounts: ["fold": 10, "call": 20, "raise": 10]
            ),
            metricsB: BenchmarkResultRecord.Metrics(
                reasonableDecisionCount: 28,
                heuristicScoreProxy: 28,
                actionCounts: ["fold": 8, "call": 20, "raise": 12]
            ),
            comparison: BenchmarkResultRecord.Comparison(
                strategyAProxyWins: 10,
                strategyBProxyWins: 8,
                tieCount: 22
            ),
            breakdowns: [
                BenchmarkBreakdown(
                    dimension: .street,
                    segments: [
                        BenchmarkBreakdown.Segment(
                            key: Street.flop.rawValue,
                            label: Street.flop.title,
                            sampleCount: 20,
                            strategyA: BenchmarkStrategyBreakdownMetrics(
                                reasonableDecisionCount: 16,
                                heuristicScoreProxy: 16,
                                actionCounts: ["call": 6, "raise": 10, "fold": 4]
                            ),
                            strategyB: BenchmarkStrategyBreakdownMetrics(
                                reasonableDecisionCount: 12,
                                heuristicScoreProxy: 12,
                                actionCounts: ["call": 10, "raise": 2, "fold": 8]
                            ),
                            comparison: BenchmarkBreakdownSegmentComparison(
                                strategyAProxyWins: 7,
                                strategyBProxyWins: 3,
                                tieCount: 10
                            )
                        )
                    ]
                ),
                BenchmarkBreakdown(
                    dimension: .boardTexture,
                    segments: [
                        BenchmarkBreakdown.Segment(
                            key: BoardTextureCategory.wet.rawValue,
                            label: BoardTextureCategory.wet.title,
                            sampleCount: 8,
                            strategyA: BenchmarkStrategyBreakdownMetrics(
                                reasonableDecisionCount: 5,
                                heuristicScoreProxy: 5,
                                actionCounts: ["call": 5, "raise": 1, "fold": 2]
                            ),
                            strategyB: BenchmarkStrategyBreakdownMetrics(
                                reasonableDecisionCount: 4,
                                heuristicScoreProxy: 4,
                                actionCounts: ["call": 2, "raise": 0, "fold": 6]
                            ),
                            comparison: BenchmarkBreakdownSegmentComparison(
                                strategyAProxyWins: 3,
                                strategyBProxyWins: 1,
                                tieCount: 4
                            )
                        )
                    ]
                )
            ],
            interpretations: [],
            note: nil
        )

        let comparison = BenchmarkComparison(baseline: baseline, candidate: candidate)

        let sampleRow = comparison.rows.first { $0.id == "sampleSize" }
        #expect(sampleRow?.deltaDescription == "+20")

        let scoreRow = comparison.rows.first { $0.id == "strategyA_score" }
        #expect(scoreRow?.deltaDescription == "+18")

        let aWinsRow = comparison.rows.first { $0.id == "aWins" }
        #expect(aWinsRow?.deltaDescription == "+6")
        #expect(comparison.breakdownSections.isEmpty == false)
        #expect(comparison.interpretationNotes.isEmpty == false)
    }

    @Test
    func benchmarkInterpreterGeneratesEducationalNotes() {
        let breakdowns = [
            BenchmarkBreakdown(
                dimension: .street,
                segments: [
                    BenchmarkBreakdown.Segment(
                        key: Street.flop.rawValue,
                        label: Street.flop.title,
                        sampleCount: 8,
                        strategyA: BenchmarkStrategyBreakdownMetrics(
                            reasonableDecisionCount: 5,
                            heuristicScoreProxy: 5,
                            actionCounts: ["raise": 4, "call": 2, "fold": 2]
                        ),
                        strategyB: BenchmarkStrategyBreakdownMetrics(
                            reasonableDecisionCount: 4,
                            heuristicScoreProxy: 4,
                            actionCounts: ["raise": 0, "call": 4, "fold": 4]
                        ),
                        comparison: BenchmarkBreakdownSegmentComparison(
                            strategyAProxyWins: 3,
                            strategyBProxyWins: 2,
                            tieCount: 3
                        )
                    )
                ]
            ),
            BenchmarkBreakdown(
                dimension: .boardTexture,
                segments: [
                    BenchmarkBreakdown.Segment(
                        key: BoardTextureCategory.wet.rawValue,
                        label: BoardTextureCategory.wet.title,
                        sampleCount: 6,
                        strategyA: BenchmarkStrategyBreakdownMetrics(
                            reasonableDecisionCount: 3,
                            heuristicScoreProxy: 3,
                            actionCounts: ["raise": 1, "call": 4, "fold": 1]
                        ),
                        strategyB: BenchmarkStrategyBreakdownMetrics(
                            reasonableDecisionCount: 2,
                            heuristicScoreProxy: 2,
                            actionCounts: ["raise": 0, "call": 1, "fold": 5]
                        ),
                        comparison: BenchmarkBreakdownSegmentComparison(
                            strategyAProxyWins: 2,
                            strategyBProxyWins: 1,
                            tieCount: 3
                        )
                    )
                ]
            )
        ]

        let notes = BenchmarkInterpreter().interpretations(
            strategyAName: "Alpha",
            strategyBName: "Beta",
            breakdowns: breakdowns
        )

        #expect(notes.isEmpty == false)
    }
}
