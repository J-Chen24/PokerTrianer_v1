import Foundation

enum BenchmarkBreakdownDimension: String, Codable, CaseIterable, Hashable {
    case street
    case scenario
    case source
    case difficulty
    case boardTexture

    var title: String {
        switch self {
        case .street:
            return "Street"
        case .scenario:
            return "Scenario"
        case .source:
            return "Source"
        case .difficulty:
            return "Difficulty"
        case .boardTexture:
            return "Board Texture"
        }
    }
}

struct BenchmarkStrategyBreakdownMetrics: Codable, Equatable, Hashable {
    let reasonableDecisionCount: Int
    let heuristicScoreProxy: Int
    let actionCounts: [String: Int]

    init(reasonableDecisionCount: Int, heuristicScoreProxy: Int, actionCounts: [String: Int]) {
        self.reasonableDecisionCount = reasonableDecisionCount
        self.heuristicScoreProxy = heuristicScoreProxy
        self.actionCounts = actionCounts
    }

    func count(for action: ActionType) -> Int {
        actionCounts[action.rawValue, default: 0]
    }

    var totalActionCount: Int {
        actionCounts.values.reduce(0, +)
    }

    var reasonableDecisionRate: Double {
        let total = totalActionCount
        guard total > 0 else { return 0 }
        return Double(reasonableDecisionCount) / Double(total)
    }

    var continueRate: Double {
        let total = totalActionCount
        guard total > 0 else { return 0 }
        let continues = count(for: .call) + count(for: .raise)
        return Double(continues) / Double(total)
    }

    var aggressionRate: Double {
        let total = totalActionCount
        guard total > 0 else { return 0 }
        return Double(count(for: .raise)) / Double(total)
    }
}

struct BenchmarkBreakdownSegmentComparison: Codable, Equatable, Hashable {
    let strategyAProxyWins: Int
    let strategyBProxyWins: Int
    let tieCount: Int
}

struct BenchmarkBreakdown: Codable, Equatable, Hashable, Identifiable {
    struct Segment: Codable, Equatable, Hashable, Identifiable {
        let key: String
        let label: String
        let sampleCount: Int
        let strategyA: BenchmarkStrategyBreakdownMetrics
        let strategyB: BenchmarkStrategyBreakdownMetrics
        let comparison: BenchmarkBreakdownSegmentComparison

        var id: String { key }
    }

    let dimension: BenchmarkBreakdownDimension
    let segments: [Segment]

    var id: String { dimension.rawValue }
}
