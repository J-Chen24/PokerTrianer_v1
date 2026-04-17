import Foundation

struct HandStrengthEstimator {
    func estimate(for spot: DecisionSpot) -> HandStrengthTier {
        if spot.street == .preflop {
            return estimatePreflopStrength(for: spot.heroCards)
        }

        return estimatePostflopStrength(heroCards: spot.heroCards, board: spot.communityCards)
    }

    private func estimatePreflopStrength(for heroCards: [Card]) -> HandStrengthTier {
        guard heroCards.count == 2 else {
            return .weak
        }

        let sortedRanks = heroCards.map(\.rank).sorted(by: >)
        let isPair = sortedRanks[0] == sortedRanks[1]
        let isSuited = heroCards[0].suit == heroCards[1].suit
        let highCardCount = sortedRanks.filter { $0.rawValue >= Rank.jack.rawValue }.count
        let gap = abs(sortedRanks[0].rawValue - sortedRanks[1].rawValue)

        if isPair && sortedRanks[0].rawValue >= Rank.queen.rawValue {
            return .premium
        }

        if sortedRanks[0] == .ace && sortedRanks[1].rawValue >= Rank.queen.rawValue {
            return isSuited ? .premium : .strong
        }

        if isPair && sortedRanks[0].rawValue >= Rank.eight.rawValue {
            return .strong
        }

        if highCardCount == 2 && gap <= 2 {
            return isSuited ? .strong : .medium
        }

        if isSuited && gap <= 2 {
            return .medium
        }

        return .weak
    }

    private func estimatePostflopStrength(heroCards: [Card], board: [Card]) -> HandStrengthTier {
        let allCards = heroCards + board
        let rankCounts = Dictionary(grouping: allCards, by: \.rank).mapValues(\.count)
        let suitCounts = Dictionary(grouping: allCards, by: \.suit).mapValues(\.count)

        if rankCounts.values.contains(where: { $0 >= 3 }) {
            return .premium
        }

        let pairCount = rankCounts.values.filter { $0 >= 2 }.count
        if pairCount >= 2 {
            return .strong
        }

        let heroPairsBoardTopPair = heroCards.contains { hero in
            board.contains(where: { $0.rank == hero.rank })
        }
        let hasFlushDraw = suitCounts.values.contains(4)

        if heroPairsBoardTopPair {
            let topBoardRank = board.map(\.rank).max() ?? .two
            let heroTopPair = heroCards.contains { $0.rank == topBoardRank }
            return heroTopPair ? .strong : .medium
        }

        if hasFlushDraw {
            return .medium
        }

        let highestHeroRank = heroCards.map(\.rank).max() ?? .two
        return highestHeroRank.rawValue >= Rank.ace.rawValue ? .medium : .weak
    }
}
