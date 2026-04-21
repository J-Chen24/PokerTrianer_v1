import Foundation

enum StrategyProfile: String, CaseIterable, Codable {
    case tightPassive
    case tightAggressive
    case loosePassive
    case looseAggressive
    case baselineHeuristic

    var title: String {
        switch self {
        case .tightPassive:
            return "Tight Passive"
        case .tightAggressive:
            return "Tight Aggressive"
        case .loosePassive:
            return "Loose Passive"
        case .looseAggressive:
            return "Loose Aggressive"
        case .baselineHeuristic:
            return "Baseline Heuristic"
        }
    }

    var shortDescription: String {
        switch self {
        case .tightPassive:
            return "Folds weaker hands and avoids raising often."
        case .tightAggressive:
            return "Continues selectively but pushes stronger hands harder."
        case .loosePassive:
            return "Continues wide and prefers calling to raising."
        case .looseAggressive:
            return "Continues wide and applies pressure often."
        case .baselineHeuristic:
            return "Uses the app's default training heuristic recommendation."
        }
    }
}
