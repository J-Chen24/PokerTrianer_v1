import Foundation

enum SpotSource: String, CaseIterable, Codable {
    case builtIn
    case custom
    case gameMode

    var title: String {
        switch self {
        case .builtIn:
            return "Built-In"
        case .custom:
            return "Custom"
        case .gameMode:
            return "Game Mode"
        }
    }
}

enum SpotSourceFilter: String, CaseIterable, Codable {
    case all
    case builtIn
    case custom
    case gameMode

    var title: String {
        switch self {
        case .all:
            return "All"
        case .builtIn:
            return SpotSource.builtIn.title
        case .custom:
            return SpotSource.custom.title
        case .gameMode:
            return SpotSource.gameMode.title
        }
    }

    func matches(_ source: SpotSource) -> Bool {
        switch self {
        case .all:
            return true
        case .builtIn:
            return source == .builtIn
        case .custom:
            return source == .custom
        case .gameMode:
            return source == .gameMode
        }
    }

    static var simulationCases: [SpotSourceFilter] {
        [.all, .builtIn, .custom]
    }
}
