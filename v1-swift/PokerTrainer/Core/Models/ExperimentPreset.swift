import Foundation

struct ExperimentPreset: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    var name: String
    var strategyA: StrategyProfileReferenceDescriptor
    var strategyB: StrategyProfileReferenceDescriptor
    var sampleSize: Int
    var sourceFilter: SpotSourceFilter
    var streetFilter: StreetFilter
    var difficultyFilter: DifficultyFilter
    var scenarioFilter: ScenarioFilter
    var spotPackID: UUID?
    let createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        strategyA: StrategyProfileReferenceDescriptor,
        strategyB: StrategyProfileReferenceDescriptor,
        sampleSize: Int,
        sourceFilter: SpotSourceFilter = .all,
        streetFilter: StreetFilter = .all,
        difficultyFilter: DifficultyFilter = .all,
        scenarioFilter: ScenarioFilter = .all,
        spotPackID: UUID? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.strategyA = strategyA
        self.strategyB = strategyB
        self.sampleSize = sampleSize
        self.sourceFilter = sourceFilter
        self.streetFilter = streetFilter
        self.difficultyFilter = difficultyFilter
        self.scenarioFilter = scenarioFilter
        self.spotPackID = spotPackID
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        strategyA = try container.decode(StrategyProfileReferenceDescriptor.self, forKey: .strategyA)
        strategyB = try container.decode(StrategyProfileReferenceDescriptor.self, forKey: .strategyB)
        sampleSize = try container.decodeIfPresent(Int.self, forKey: .sampleSize) ?? 25
        sourceFilter = ExperimentPreset.decode(container, key: .sourceFilter) ?? .all
        streetFilter = ExperimentPreset.decode(container, key: .streetFilter) ?? .all
        difficultyFilter = ExperimentPreset.decode(container, key: .difficultyFilter) ?? .all
        scenarioFilter = ExperimentPreset.decode(container, key: .scenarioFilter) ?? .all
        spotPackID = try container.decodeIfPresent(UUID.self, forKey: .spotPackID)
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
        updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt) ?? createdAt
    }

    private static func decode<K: CodingKey, T: RawRepresentable>(
        _ container: KeyedDecodingContainer<K>,
        key: K
    ) -> T? where T.RawValue == String {
        guard let raw = try? container.decodeIfPresent(String.self, forKey: key) else {
            return nil
        }
        return T(rawValue: raw)
    }
}

/// Serializable descriptor of a strategy choice so presets can survive the
/// underlying custom profile being renamed or removed.
struct StrategyProfileReferenceDescriptor: Codable, Equatable, Hashable {
    enum Kind: String, Codable {
        case builtIn
        case custom
    }

    let kind: Kind
    let builtInID: String?
    let customID: UUID?
    let displayName: String

    init(kind: Kind, builtInID: String?, customID: UUID?, displayName: String) {
        self.kind = kind
        self.builtInID = builtInID
        self.customID = customID
        self.displayName = displayName
    }

    init(reference: StrategyProfileReference) {
        switch reference {
        case let .builtIn(profile):
            self.kind = .builtIn
            self.builtInID = profile.rawValue
            self.customID = nil
            self.displayName = profile.title
        case let .custom(profile):
            self.kind = .custom
            self.builtInID = nil
            self.customID = profile.id
            self.displayName = profile.name
        }
    }

    func resolve(customProfiles: [UserStrategyProfile]) -> StrategyProfileReference? {
        switch kind {
        case .builtIn:
            guard let raw = builtInID, let profile = StrategyProfile(rawValue: raw) else {
                return nil
            }
            return .builtIn(profile)
        case .custom:
            guard let id = customID, let profile = customProfiles.first(where: { $0.id == id }) else {
                return nil
            }
            return .custom(profile)
        }
    }
}
