import Foundation

protocol DecisionSpotStoring {
    nonisolated func loadSpots() throws -> [DecisionSpot]
    nonisolated func save(spot: DecisionSpot) throws
    nonisolated func deleteSpot(id: UUID) throws
}

struct DecisionSpotStore: DecisionSpotStoring {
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
        return sortedSpots(decodedSpots.map { $0.withSource(.custom) })
    }

    nonisolated func save(spot: DecisionSpot) throws {
        let fileManager = FileManager.default
        let directoryURL = fileURL.deletingLastPathComponent()

        if !fileManager.fileExists(atPath: directoryURL.path) {
            try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        }

        var spots = try loadSpots()
        let customSpot = spot.withSource(.custom)

        if let existingIndex = spots.firstIndex(where: { $0.id == customSpot.id }) {
            spots[existingIndex] = customSpot
        } else {
            spots.append(customSpot)
        }

        let data = try encoder.encode(sortedSpots(spots))
        try data.write(to: fileURL, options: [.atomic])
    }

    nonisolated func deleteSpot(id: UUID) throws {
        var spots = try loadSpots()
        spots.removeAll { $0.id == id }

        let fileManager = FileManager.default
        let directoryURL = fileURL.deletingLastPathComponent()

        if !fileManager.fileExists(atPath: directoryURL.path) {
            try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        }

        let data = try encoder.encode(sortedSpots(spots))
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
                .appendingPathComponent("custom-decision-spots.json")
        }

        return fileManager.temporaryDirectory.appendingPathComponent("custom-decision-spots.json")
    }
}
