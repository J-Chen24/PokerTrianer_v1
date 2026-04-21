import Foundation

enum StrategyProfileReference: Identifiable {
    case builtIn(StrategyProfile)
    case custom(UserStrategyProfile)

    var id: String {
        switch self {
        case let .builtIn(profile):
            return "built-in:\(profile.rawValue)"
        case let .custom(profile):
            return "custom:\(profile.id.uuidString)"
        }
    }

    var title: String {
        switch self {
        case let .builtIn(profile):
            return profile.title
        case let .custom(profile):
            return profile.name
        }
    }

    var shortDescription: String {
        switch self {
        case let .builtIn(profile):
            return profile.shortDescription
        case let .custom(profile):
            return profile.shortDescription
        }
    }

    var sourceLabel: String {
        switch self {
        case .builtIn:
            return "Built-in"
        case .custom:
            return "Custom"
        }
    }
}

extension StrategyProfileReference: Equatable {
    static func == (lhs: StrategyProfileReference, rhs: StrategyProfileReference) -> Bool {
        lhs.id == rhs.id
    }
}

extension StrategyProfileReference: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
