import Foundation
import Testing
@testable import PokerTrainer

struct SpotPackStoreTests {
    private func makeTempURL() -> URL {
        FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("spot-packs.json")
    }

    @Test
    func spotPackStoreRoundTripsPack() throws {
        let store = SpotPackStore(fileURL: makeTempURL())
        let pack = SpotPack(
            name: "River Practice",
            spotIDs: [UUID(), UUID()],
            createdAt: Date(timeIntervalSince1970: 100),
            updatedAt: Date(timeIntervalSince1970: 200)
        )

        try store.save(pack: pack)
        let loaded = try store.loadPacks()

        #expect(loaded.count == 1)
        #expect(loaded.first?.id == pack.id)
        #expect(loaded.first?.name == "River Practice")
        #expect(loaded.first?.spotIDs == pack.spotIDs)
    }

    @Test
    func spotPackStoreDeletesPack() throws {
        let store = SpotPackStore(fileURL: makeTempURL())
        let pack = SpotPack(name: "Temp")

        try store.save(pack: pack)
        try store.deletePack(id: pack.id)

        let loaded = try store.loadPacks()
        #expect(loaded.isEmpty)
    }

    @Test
    func spotPackDecodesWithMissingOptionalFieldsUsingDefaults() throws {
        let json = """
        {
            "id": "00000000-0000-0000-0000-000000000001",
            "name": "Legacy Pack"
        }
        """

        let pack = try JSONDecoder().decode(SpotPack.self, from: Data(json.utf8))

        #expect(pack.name == "Legacy Pack")
        #expect(pack.spotIDs.isEmpty)
    }
}
