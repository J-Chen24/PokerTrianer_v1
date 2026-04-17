import Foundation

protocol ReviewHistoryStoring {
    nonisolated func loadEntries() throws -> [ReviewEntry]
    nonisolated func save(entry: ReviewEntry) throws
}

struct ReviewHistoryStore: ReviewHistoryStoring {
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

    nonisolated func loadEntries() throws -> [ReviewEntry] {
        let fileManager = FileManager.default
        guard fileManager.fileExists(atPath: fileURL.path) else {
            return []
        }

        let data = try Data(contentsOf: fileURL)
        return try decoder.decode([ReviewEntry].self, from: data)
    }

    nonisolated func save(entry: ReviewEntry) throws {
        let fileManager = FileManager.default
        let directoryURL = fileURL.deletingLastPathComponent()

        if !fileManager.fileExists(atPath: directoryURL.path) {
            try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        }

        var entries = try loadEntries()
        entries.insert(entry, at: 0)

        let data = try encoder.encode(entries)
        try data.write(to: fileURL, options: [.atomic])
    }

    private nonisolated static func defaultFileURL() -> URL {
        let fileManager = FileManager.default

        if let documentsURL = try? fileManager.url(
            for: .documentDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        ) {
            return documentsURL.appendingPathComponent("review-history.json")
        }

        return fileManager.temporaryDirectory.appendingPathComponent("review-history.json")
    }
}
