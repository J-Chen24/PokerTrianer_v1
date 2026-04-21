import Foundation

protocol GameplaySpotStoring {
    nonisolated func loadSpots() throws -> [DecisionSpot]
    nonisolated func save(spot: DecisionSpot) throws
    nonisolated func save(spots: [DecisionSpot]) throws
}

struct GameplaySpotStore: GameplaySpotStoring {
    private let fileURL: URL
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    nonisolated init(fileURL: URL? = nil) {
        self.fileURL = fileURL ?? Self.defaultFileURL()

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        self.encoder = encoder

        self.decoder = JSONDecoder()
    }

    nonisolated func loadSpots() throws -> [DecisionSpot] {
        let fileManager = FileManager.default
        guard fileManager.fileExists(atPath: fileURL.path) else {
            return []
        }

        let data = try Data(contentsOf: fileURL)
        let decodedSpots = try decoder.decode([DecisionSpot].self, from: data)
        return sortedSpots(decodedSpots.map { $0.withSource(.gameMode) })
    }

    nonisolated func save(spot: DecisionSpot) throws {
        try save(spots: [spot])
    }

    nonisolated func save(spots: [DecisionSpot]) throws {
        let normalized = spots.map { $0.withSource(.gameMode) }
        let fileManager = FileManager.default
        let directoryURL = fileURL.deletingLastPathComponent()

        if !fileManager.fileExists(atPath: directoryURL.path) {
            try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        }

        var existing = try loadSpots()
        for spot in normalized {
            if let index = existing.firstIndex(where: { $0.id == spot.id }) {
                existing[index] = spot
            } else {
                existing.append(spot)
            }
        }

        let data = try encoder.encode(sortedSpots(existing))
        try data.write(to: fileURL, options: [.atomic])
    }

    private nonisolated func sortedSpots(_ spots: [DecisionSpot]) -> [DecisionSpot] {
        spots.sorted { lhs, rhs in
            if lhs.street == rhs.street {
                return lhs.summaryTitle.localizedCaseInsensitiveCompare(rhs.summaryTitle) == .orderedAscending
            }

            let streetOrder: [Street] = [.preflop, .flop, .turn, .river]
            let lhsIndex = streetOrder.firstIndex(of: lhs.street) ?? 0
            let rhsIndex = streetOrder.firstIndex(of: rhs.street) ?? 0
            return lhsIndex < rhsIndex
        }
    }

    private nonisolated static func defaultFileURL() -> URL {
        let fileManager = FileManager.default

        if let documentsURL = try? fileManager.url(
            for: .documentDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        ) {
            return documentsURL
                .appendingPathComponent("PokerTrainer", isDirectory: true)
                .appendingPathComponent("gameplay-decision-spots.json")
        }

        return fileManager.temporaryDirectory.appendingPathComponent("gameplay-decision-spots.json")
    }
}
