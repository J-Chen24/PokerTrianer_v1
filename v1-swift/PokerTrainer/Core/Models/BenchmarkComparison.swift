import Foundation

/// Simple, honest heuristic comparison between two saved benchmark runs.
/// This is a rough proxy comparison: it only diffs the heuristic metrics
/// already produced by the simulation layer. It is not solver output.
struct BenchmarkComparison: Equatable {
    struct MetricRow: Equatable, Identifiable {
        let id: String
        let label: String
        let valueA: String
        let valueB: String
        let deltaDescription: String?

        init(id: String, label: String, valueA: String, valueB: String, deltaDescription: String? = nil) {
            self.id = id
            self.label = label
            self.valueA = valueA
            self.valueB = valueB
            self.deltaDescription = deltaDescription
        }
    }

    struct BreakdownSection: Equatable, Identifiable {
        let id: String
        let title: String
        let rows: [MetricRow]
    }

    let baseline: BenchmarkResultRecord
    let candidate: BenchmarkResultRecord
    let rows: [MetricRow]
    let breakdownSections: [BreakdownSection]
    let interpretationNotes: [String]
    let note: String

    init(baseline: BenchmarkResultRecord, candidate: BenchmarkResultRecord) {
        self.baseline = baseline
        self.candidate = candidate
        self.rows = BenchmarkComparison.buildRows(baseline: baseline, candidate: candidate)
        self.breakdownSections = BenchmarkComparison.buildBreakdownSections(baseline: baseline, candidate: candidate)
        self.interpretationNotes = BenchmarkComparison.buildInterpretationNotes(
            baseline: baseline,
            candidate: candidate
        )
        self.note = "Rough proxy comparison. Numbers reflect the app's heuristic feedback, not exact equity or solver output."
    }

    private static func buildRows(
        baseline: BenchmarkResultRecord,
        candidate: BenchmarkResultRecord
    ) -> [MetricRow] {
        var rows: [MetricRow] = []

        rows.append(
            MetricRow(
                id: "sampleSize",
                label: "Sample size",
                valueA: "\(baseline.sampleSize)",
                valueB: "\(candidate.sampleSize)",
                deltaDescription: signedInt(candidate.sampleSize - baseline.sampleSize)
            )
        )
        rows.append(
            MetricRow(
                id: "totalTrials",
                label: "Total trials",
                valueA: "\(baseline.totalTrials)",
                valueB: "\(candidate.totalTrials)",
                deltaDescription: signedInt(candidate.totalTrials - baseline.totalTrials)
            )
        )
        rows.append(
            MetricRow(
                id: "matchedSpots",
                label: "Matched spots",
                valueA: "\(baseline.matchedSpotCount)",
                valueB: "\(candidate.matchedSpotCount)",
                deltaDescription: signedInt(candidate.matchedSpotCount - baseline.matchedSpotCount)
            )
        )

        rows.append(
            MetricRow(
                id: "strategyA_rate",
                label: "Strategy A reasonable-rate proxy",
                valueA: percent(baseline.metricsA.reasonableDecisionRate),
                valueB: percent(candidate.metricsA.reasonableDecisionRate),
                deltaDescription: signedPercent(candidate.metricsA.reasonableDecisionRate - baseline.metricsA.reasonableDecisionRate)
            )
        )
        rows.append(
            MetricRow(
                id: "strategyB_rate",
                label: "Strategy B reasonable-rate proxy",
                valueA: percent(baseline.metricsB.reasonableDecisionRate),
                valueB: percent(candidate.metricsB.reasonableDecisionRate),
                deltaDescription: signedPercent(candidate.metricsB.reasonableDecisionRate - baseline.metricsB.reasonableDecisionRate)
            )
        )

        rows.append(
            MetricRow(
                id: "strategyA_score",
                label: "Strategy A heuristic score proxy",
                valueA: "\(baseline.metricsA.heuristicScoreProxy)",
                valueB: "\(candidate.metricsA.heuristicScoreProxy)",
                deltaDescription: signedInt(candidate.metricsA.heuristicScoreProxy - baseline.metricsA.heuristicScoreProxy)
            )
        )
        rows.append(
            MetricRow(
                id: "strategyB_score",
                label: "Strategy B heuristic score proxy",
                valueA: "\(baseline.metricsB.heuristicScoreProxy)",
                valueB: "\(candidate.metricsB.heuristicScoreProxy)",
                deltaDescription: signedInt(candidate.metricsB.heuristicScoreProxy - baseline.metricsB.heuristicScoreProxy)
            )
        )

        rows.append(
            MetricRow(
                id: "aWins",
                label: "Proxy wins: A",
                valueA: "\(baseline.comparison.strategyAProxyWins)",
                valueB: "\(candidate.comparison.strategyAProxyWins)",
                deltaDescription: signedInt(candidate.comparison.strategyAProxyWins - baseline.comparison.strategyAProxyWins)
            )
        )
        rows.append(
            MetricRow(
                id: "bWins",
                label: "Proxy wins: B",
                valueA: "\(baseline.comparison.strategyBProxyWins)",
                valueB: "\(candidate.comparison.strategyBProxyWins)",
                deltaDescription: signedInt(candidate.comparison.strategyBProxyWins - baseline.comparison.strategyBProxyWins)
            )
        )
        rows.append(
            MetricRow(
                id: "ties",
                label: "Ties",
                valueA: "\(baseline.comparison.tieCount)",
                valueB: "\(candidate.comparison.tieCount)",
                deltaDescription: signedInt(candidate.comparison.tieCount - baseline.comparison.tieCount)
            )
        )

        return rows
    }

    private static func buildBreakdownSections(
        baseline: BenchmarkResultRecord,
        candidate: BenchmarkResultRecord
    ) -> [BreakdownSection] {
        BenchmarkBreakdownDimension.allCases.compactMap { dimension in
            guard
                let baselineBreakdown = baseline.breakdowns.first(where: { $0.dimension == dimension }),
                let candidateBreakdown = candidate.breakdowns.first(where: { $0.dimension == dimension })
            else {
                return nil
            }

            let candidateSegments = Dictionary(uniqueKeysWithValues: candidateBreakdown.segments.map { ($0.key, $0) })
            let rows = baselineBreakdown.segments.compactMap { baselineSegment -> MetricRow? in
                guard let candidateSegment = candidateSegments[baselineSegment.key] else {
                    return nil
                }

                let baselineSummary = "A \(percent(baselineSegment.strategyA.reasonableDecisionRate)) • B \(percent(baselineSegment.strategyB.reasonableDecisionRate))"
                let candidateSummary = "A \(percent(candidateSegment.strategyA.reasonableDecisionRate)) • B \(percent(candidateSegment.strategyB.reasonableDecisionRate))"
                return MetricRow(
                    id: "\(dimension.rawValue)-\(baselineSegment.key)",
                    label: baselineSegment.label,
                    valueA: baselineSummary,
                    valueB: candidateSummary
                )
            }

            guard !rows.isEmpty else {
                return nil
            }

            return BreakdownSection(
                id: dimension.rawValue,
                title: "\(dimension.title) Breakdown",
                rows: rows
            )
        }
    }

    private static func buildInterpretationNotes(
        baseline: BenchmarkResultRecord,
        candidate: BenchmarkResultRecord
    ) -> [String] {
        var notes: [String] = []

        if let flopNote = compareAggression(
            baseline: baseline,
            candidate: candidate,
            dimension: .street,
            segmentKey: Street.flop.rawValue,
            segmentLabel: "flop"
        ) {
            notes.append(flopNote)
        }

        if let wetBoardNote = compareContinueRate(
            baseline: baseline,
            candidate: candidate,
            dimension: .boardTexture,
            segmentKey: BoardTextureCategory.wet.rawValue,
            segmentLabel: "wet-board"
        ) {
            notes.append(wetBoardNote)
        }

        return Array(notes.prefix(2))
    }

    private static func compareAggression(
        baseline: BenchmarkResultRecord,
        candidate: BenchmarkResultRecord,
        dimension: BenchmarkBreakdownDimension,
        segmentKey: String,
        segmentLabel: String
    ) -> String? {
        guard
            let baselineSegment = segment(for: dimension, key: segmentKey, in: baseline),
            let candidateSegment = segment(for: dimension, key: segmentKey, in: candidate)
        else {
            return nil
        }

        let deltaA = candidateSegment.strategyA.aggressionRate - baselineSegment.strategyA.aggressionRate
        let deltaB = candidateSegment.strategyB.aggressionRate - baselineSegment.strategyB.aggressionRate

        if abs(deltaA) >= 0.12 {
            let direction = deltaA > 0 ? "more" : "less"
            return "Candidate run makes Strategy A \(direction) aggressive on \(segmentLabel) spots."
        }

        if abs(deltaB) >= 0.12 {
            let direction = deltaB > 0 ? "more" : "less"
            return "Candidate run makes Strategy B \(direction) aggressive on \(segmentLabel) spots."
        }

        return nil
    }

    private static func compareContinueRate(
        baseline: BenchmarkResultRecord,
        candidate: BenchmarkResultRecord,
        dimension: BenchmarkBreakdownDimension,
        segmentKey: String,
        segmentLabel: String
    ) -> String? {
        guard
            let baselineSegment = segment(for: dimension, key: segmentKey, in: baseline),
            let candidateSegment = segment(for: dimension, key: segmentKey, in: candidate)
        else {
            return nil
        }

        let deltaA = candidateSegment.strategyA.continueRate - baselineSegment.strategyA.continueRate
        let deltaB = candidateSegment.strategyB.continueRate - baselineSegment.strategyB.continueRate

        if abs(deltaA) >= 0.14 {
            let direction = deltaA > 0 ? "continues more often" : "continues less often"
            return "In the candidate run, Strategy A \(direction) in \(segmentLabel) spots."
        }

        if abs(deltaB) >= 0.14 {
            let direction = deltaB > 0 ? "continues more often" : "continues less often"
            return "In the candidate run, Strategy B \(direction) in \(segmentLabel) spots."
        }

        return nil
    }

    private static func segment(
        for dimension: BenchmarkBreakdownDimension,
        key: String,
        in record: BenchmarkResultRecord
    ) -> BenchmarkBreakdown.Segment? {
        record.breakdowns
            .first(where: { $0.dimension == dimension })?
            .segments
            .first(where: { $0.key == key })
    }

    private static func signedInt(_ value: Int) -> String {
        value >= 0 ? "+\(value)" : "\(value)"
    }

    private static func signedPercent(_ value: Double) -> String {
        let pct = (value * 100).rounded()
        let intVal = Int(pct)
        return intVal >= 0 ? "+\(intVal)%" : "\(intVal)%"
    }

    private static func percent(_ value: Double) -> String {
        "\(Int((value * 100).rounded()))%"
    }
}
