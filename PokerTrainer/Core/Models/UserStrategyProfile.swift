import Foundation

struct UserStrategyProfile: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    var name: String
    var parameters: StrategyParameterSet
    let createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        parameters: StrategyParameterSet,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.parameters = parameters
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    var shortDescription: String {
        let style = parameters.raiseSizingStyle.title.lowercased()
        let tightness = UserStrategyProfile.levelLabel(for: parameters.preflopTightness)
        let flop = UserStrategyProfile.levelLabel(for: parameters.flopAggression)
        let river = UserStrategyProfile.levelLabel(for: parameters.riverAggression)
        return "\(tightness) preflop, \(flop) flop, \(river) river, \(style) raises."
    }

    private static func levelLabel(for value: Double) -> String {
        switch value {
        case ..<0.34:
            return "looser"
        case ..<0.67:
            return "balanced"
        default:
            return "tighter"
        }
    }
}
