import Foundation

protocol SpotPackStoring {
    nonisolated func loadPacks() throws -> [SpotPack]
    nonisolated func save(pack: SpotPack) throws
    nonisolated func deletePack(id: UUID) throws
}

struct SpotPackStore: SpotPackStoring {
    private let fileURL: URL
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    nonisolated init(fileURL: URL? = nil) {
        self.fileURL = fileURL ?? Self.defaultFileURL()

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        self.encoder = encoder

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        self.decoder = decoder
    }

    nonisolated func loadPacks() throws -> [SpotPack] {
        let fileManager = FileManager.default
        guard fileManager.fileExists(atPath: fileURL.path) else {
            return []
        }

        let data = try Data(contentsOf: fileURL)
        let packs = try decoder.decode([SpotPack].self, from: data)
        return sorted(packs)
    }

    nonisolated func save(pack: SpotPack) throws {
        try ensureDirectory()

        var packs = try loadPacks()
        if let index = packs.firstIndex(where: { $0.id == pack.id }) {
            packs[index] = pack
        } else {
            packs.append(pack)
        }

        let data = try encoder.encode(sorted(packs))
        try data.write(to: fileURL, options: [.atomic])
    }

    nonisolated func deletePack(id: UUID) throws {
        var packs = try loadPacks()
        packs.removeAll { $0.id == id }

        try ensureDirectory()
        let data = try encoder.encode(sorted(packs))
        try data.write(to: fileURL, options: [.atomic])
    }

    private nonisolated func ensureDirectory() throws {
        let fileManager = FileManager.default
        let directoryURL = fileURL.deletingLastPathComponent()
        if !fileManager.fileExists(atPath: directoryURL.path) {
            try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        }
    }

    private nonisolated func sorted(_ packs: [SpotPack]) -> [SpotPack] {
        packs.sorted { lhs, rhs in
            if lhs.updatedAt == rhs.updatedAt {
                return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
            }
            return lhs.updatedAt > rhs.updatedAt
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
                .appendingPathComponent("spot-packs.json")
        }

        return fileManager.temporaryDirectory.appendingPathComponent("spot-packs.json")
    }
}
