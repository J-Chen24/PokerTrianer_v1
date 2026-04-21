import Foundation

protocol BenchmarkResultStoring {
    nonisolated func loadResults() throws -> [BenchmarkResultRecord]
    nonisolated func save(record: BenchmarkResultRecord) throws
    nonisolated func deleteResult(id: UUID) throws
}

struct BenchmarkResultStore: BenchmarkResultStoring {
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

    nonisolated func loadResults() throws -> [BenchmarkResultRecord] {
        let fileManager = FileManager.default
        guard fileManager.fileExists(atPath: fileURL.path) else {
            return []
        }

        let data = try Data(contentsOf: fileURL)
        let records = try decoder.decode([BenchmarkResultRecord].self, from: data)
        return sorted(records)
    }

    nonisolated func save(record: BenchmarkResultRecord) throws {
        try ensureDirectory()

        var records = try loadResults()
        if let index = records.firstIndex(where: { $0.id == record.id }) {
            records[index] = record
        } else {
            records.append(record)
        }

        let data = try encoder.encode(sorted(records))
        try data.write(to: fileURL, options: [.atomic])
    }

    nonisolated func deleteResult(id: UUID) throws {
        var records = try loadResults()
        records.removeAll { $0.id == id }

        try ensureDirectory()
        let data = try encoder.encode(sorted(records))
        try data.write(to: fileURL, options: [.atomic])
    }

    private nonisolated func ensureDirectory() throws {
        let fileManager = FileManager.default
        let directoryURL = fileURL.deletingLastPathComponent()
        if !fileManager.fileExists(atPath: directoryURL.path) {
            try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        }
    }

    private nonisolated func sorted(_ records: [BenchmarkResultRecord]) -> [BenchmarkResultRecord] {
        records.sorted { $0.timestamp > $1.timestamp }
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
                .appendingPathComponent("benchmark-results.json")
        }

        return fileManager.temporaryDirectory.appendingPathComponent("benchmark-results.json")
    }
}
