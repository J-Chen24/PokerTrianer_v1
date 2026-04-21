import Combine
import Foundation

@MainActor
final class SpotPackLibraryViewModel: ObservableObject {
    @Published private(set) var packs: [SpotPack] = []
    @Published private(set) var availableSpots: [DecisionSpot] = []
    @Published private(set) var errorMessage: String?

    private let packStore: SpotPackStoring
    private let decisionSpotStore: DecisionSpotStoring

    init(
        packStore: SpotPackStoring = SpotPackStore(),
        decisionSpotStore: DecisionSpotStoring = DecisionSpotStore()
    ) {
        self.packStore = packStore
        self.decisionSpotStore = decisionSpotStore
    }

    func loadAll() {
        var errors: [String] = []

        do {
            packs = try packStore.loadPacks()
        } catch {
            packs = []
            errors.append("Spot packs could not be loaded.")
        }

        do {
            let customSpots = try decisionSpotStore.loadSpots()
            availableSpots = SampleSpotLibrary.spots.map { $0.withSource(.builtIn) } + customSpots
        } catch {
            availableSpots = SampleSpotLibrary.spots.map { $0.withSource(.builtIn) }
            errors.append("Custom spots could not be loaded.")
        }

        errorMessage = errors.isEmpty ? nil : errors.joined(separator: " ")
    }

    func createPack(name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            errorMessage = "Pack name cannot be empty."
            return
        }

        let pack = SpotPack(name: trimmed)
        do {
            try packStore.save(pack: pack)
            loadAll()
        } catch {
            errorMessage = "Pack could not be created."
        }
    }

    func rename(pack: SpotPack, newName: String) {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            errorMessage = "Pack name cannot be empty."
            return
        }

        var updated = pack
        updated.name = trimmed
        updated.updatedAt = Date()

        do {
            try packStore.save(pack: updated)
            loadAll()
        } catch {
            errorMessage = "Pack could not be renamed."
        }
    }

    func delete(pack: SpotPack) {
        do {
            try packStore.deletePack(id: pack.id)
            loadAll()
        } catch {
            errorMessage = "Pack could not be deleted."
        }
    }

    func deletePacks(at offsets: IndexSet) {
        for index in offsets {
            delete(pack: packs[index])
        }
    }

    func toggle(spot: DecisionSpot, in pack: SpotPack) {
        var updated = pack
        if updated.spotIDs.contains(spot.id) {
            updated.spotIDs.removeAll { $0 == spot.id }
        } else {
            updated.spotIDs.append(spot.id)
        }
        updated.updatedAt = Date()

        do {
            try packStore.save(pack: updated)
            loadAll()
        } catch {
            errorMessage = "Pack could not be updated."
        }
    }

    func spots(in pack: SpotPack) -> [DecisionSpot] {
        let lookup = Dictionary(uniqueKeysWithValues: availableSpots.map { ($0.id, $0) })
        return pack.spotIDs.compactMap { lookup[$0] }
    }
}
