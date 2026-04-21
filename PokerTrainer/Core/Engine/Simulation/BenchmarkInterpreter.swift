import Foundation

struct BenchmarkInterpreter {
    func interpretations(
        strategyAName: String,
        strategyBName: String,
        breakdowns: [BenchmarkBreakdown]
    ) -> [BenchmarkInterpretation] {
        var notes: [BenchmarkInterpretation] = []

        if let streetNote = strongestAggressionNote(
            dimension: .street,
            strategyAName: strategyAName,
            strategyBName: strategyBName,
            breakdowns: breakdowns
        ) {
            notes.append(streetNote)
        }

        if let wetBoardNote = wetBoardContinueNote(
            strategyAName: strategyAName,
            strategyBName: strategyBName,
            breakdowns: breakdowns
        ) {
            notes.append(wetBoardNote)
        }

        if let scenarioNote = strongestReasonableRateNote(
            dimension: .scenario,
            strategyAName: strategyAName,
            strategyBName: strategyBName,
            breakdowns: breakdowns
        ) {
            notes.append(scenarioNote)
        }

        if let sourceNote = strongestReasonableRateNote(
            dimension: .source,
            strategyAName: strategyAName,
            strategyBName: strategyBName,
            breakdowns: breakdowns
        ) {
            notes.append(sourceNote)
        }

        return Array(notes.prefix(3))
    }

    private func strongestAggressionNote(
        dimension: BenchmarkBreakdownDimension,
        strategyAName: String,
        strategyBName: String,
        breakdowns: [BenchmarkBreakdown]
    ) -> BenchmarkInterpretation? {
        guard let segment = strongestSegment(for: dimension, in: breakdowns, comparator: { segment in
            abs(segment.strategyA.aggressionRate - segment.strategyB.aggressionRate)
        }) else {
            return nil
        }

        let delta = segment.strategyA.aggressionRate - segment.strategyB.aggressionRate
        guard abs(delta) >= 0.12, segment.sampleCount >= 2 else {
            return nil
        }

        let leader = delta > 0 ? strategyAName : strategyBName
        return BenchmarkInterpretation(
            id: "aggression-\(dimension.rawValue)-\(segment.key)",
            summary: "\(leader) is more aggressive in \(segment.label.lowercased()) spots in this rough sample."
        )
    }

    private func wetBoardContinueNote(
        strategyAName: String,
        strategyBName: String,
        breakdowns: [BenchmarkBreakdown]
    ) -> BenchmarkInterpretation? {
        guard
            let textureBreakdown = breakdowns.first(where: { $0.dimension == .boardTexture }),
            let wetSegment = textureBreakdown.segments.first(where: { $0.key == BoardTextureCategory.wet.rawValue })
        else {
            return nil
        }

        let delta = wetSegment.strategyA.continueRate - wetSegment.strategyB.continueRate
        guard abs(delta) >= 0.14, wetSegment.sampleCount >= 2 else {
            return nil
        }

        let leader = delta > 0 ? strategyAName : strategyBName
        return BenchmarkInterpretation(
            id: "continue-wet",
            summary: "\(leader) continues more often on wet boards in this heuristic comparison."
        )
    }

    private func strongestReasonableRateNote(
        dimension: BenchmarkBreakdownDimension,
        strategyAName: String,
        strategyBName: String,
        breakdowns: [BenchmarkBreakdown]
    ) -> BenchmarkInterpretation? {
        guard let segment = strongestSegment(for: dimension, in: breakdowns, comparator: { segment in
            abs(segment.strategyA.reasonableDecisionRate - segment.strategyB.reasonableDecisionRate)
        }) else {
            return nil
        }

        let delta = segment.strategyA.reasonableDecisionRate - segment.strategyB.reasonableDecisionRate
        guard abs(delta) >= 0.15, segment.sampleCount >= 2 else {
            return nil
        }

        let leader = delta > 0 ? strategyAName : strategyBName
        return BenchmarkInterpretation(
            id: "rate-\(dimension.rawValue)-\(segment.key)",
            summary: "\(leader) posts a better reasonable-rate proxy in \(segment.label.lowercased()) spots here."
        )
    }

    private func strongestSegment(
        for dimension: BenchmarkBreakdownDimension,
        in breakdowns: [BenchmarkBreakdown],
        comparator: (BenchmarkBreakdown.Segment) -> Double
    ) -> BenchmarkBreakdown.Segment? {
        breakdowns
            .first(where: { $0.dimension == dimension })?
            .segments
            .max { comparator($0) < comparator($1) }
    }
}
