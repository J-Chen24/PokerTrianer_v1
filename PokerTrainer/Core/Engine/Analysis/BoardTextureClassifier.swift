import Foundation

/// Lightweight, deterministic board tags for coaching — not solver-grade texture analysis.
struct BoardTextureClassifier {
    func profile(forBoard board: [Card]) -> BoardTextureProfile {
        guard board.count >= 3 else {
            return .preflopDefault
        }

        let rankBuckets = Dictionary(grouping: board, by: \.rank).mapValues(\.count)
        let isPaired = rankBuckets.values.contains { $0 >= 2 }

        let suitBuckets = Dictionary(grouping: board, by: \.suit).mapValues(\.count)
        let isMonotone = suitBuckets.values.contains { $0 == board.count }

        let uniqueRankValues = Set(board.map(\.rank.rawValue)).sorted()
        var minAdjacentGap = Int.max
        if uniqueRankValues.count >= 2 {
            for index in 0..<(uniqueRankValues.count - 1) {
                minAdjacentGap = min(minAdjacentGap, uniqueRankValues[index + 1] - uniqueRankValues[index])
            }
        }

        let hasCloseRanks = minAdjacentGap <= 3
        let maxSuitRepeats = suitBuckets.values.max() ?? 0
        let twoToneOrHeavy = maxSuitRepeats >= 2

        let isCoordinated = isMonotone || (hasCloseRanks && twoToneOrHeavy) || (hasCloseRanks && minAdjacentGap <= 2)

        let category = categorize(
            isMonotone: isMonotone,
            isPaired: isPaired,
            isCoordinated: isCoordinated,
            hasCloseRanks: hasCloseRanks,
            twoToneOrHeavy: twoToneOrHeavy
        )

        return BoardTextureProfile(
            category: category,
            isPaired: isPaired,
            isMonotone: isMonotone,
            isCoordinated: isCoordinated
        )
    }

    private func categorize(
        isMonotone: Bool,
        isPaired: Bool,
        isCoordinated: Bool,
        hasCloseRanks: Bool,
        twoToneOrHeavy: Bool
    ) -> BoardTextureCategory {
        if isMonotone {
            return .wet
        }

        if isCoordinated && twoToneOrHeavy && hasCloseRanks {
            return .wet
        }

        if isCoordinated || twoToneOrHeavy {
            return .semiWet
        }

        if isPaired && !hasCloseRanks {
            return .dry
        }

        if hasCloseRanks {
            return .semiWet
        }

        return .dry
    }
}
