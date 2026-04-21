import Foundation

struct SpotPack: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    var name: String
    var spotIDs: [UUID]
    let createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        spotIDs: [UUID] = [],
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.spotIDs = spotIDs
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        spotIDs = try container.decodeIfPresent([UUID].self, forKey: .spotIDs) ?? []
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
        updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt) ?? createdAt
    }

    var spotCount: Int { spotIDs.count }

    func contains(spotID: UUID) -> Bool {
        spotIDs.contains(spotID)
    }
}
