import Foundation

protocol OfflineAnalysisQueueStoring {
    nonisolated func loadItems() throws -> [OfflineAnalysisQueueItem]
    nonisolated func save(item: OfflineAnalysisQueueItem) throws
    nonisolated func deleteItem(id: UUID) throws
}

struct OfflineAnalysisQueueStore: OfflineAnalysisQueueStoring {
    private let fileURL: URL
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    nonisolated init(fileURL: URL? = nil) {
        self.fileURL = fileURL ?? Self.defaultFileURL()

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .millisecondsSince1970
        self.encoder = encoder

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom(Self.decodeDate)
        self.decoder = decoder
    }

    nonisolated func loadItems() throws -> [OfflineAnalysisQueueItem] {
        let fileManager = FileManager.default
        guard fileManager.fileExists(atPath: fileURL.path) else {
            return []
        }

        let data = try Data(contentsOf: fileURL)
        let items = try decoder.decode([OfflineAnalysisQueueItem].self, from: data)
        return sorted(items)
    }

    nonisolated func save(item: OfflineAnalysisQueueItem) throws {
        try ensureDirectory()

        var items = try loadItems()
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index] = item
        } else {
            items.append(item)
        }

        let data = try encoder.encode(sorted(items))
        try data.write(to: fileURL, options: [.atomic])
    }

    nonisolated func deleteItem(id: UUID) throws {
        var items = try loadItems()
        items.removeAll { $0.id == id }

        try ensureDirectory()
        let data = try encoder.encode(sorted(items))
        try data.write(to: fileURL, options: [.atomic])
    }

    private nonisolated func ensureDirectory() throws {
        let fileManager = FileManager.default
        let directoryURL = fileURL.deletingLastPathComponent()
        if !fileManager.fileExists(atPath: directoryURL.path) {
            try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        }
    }

    private nonisolated func sorted(_ items: [OfflineAnalysisQueueItem]) -> [OfflineAnalysisQueueItem] {
        items.sorted { lhs, rhs in
            if lhs.createdAt == rhs.createdAt {
                return lhs.hand.completedAt > rhs.hand.completedAt
            }
            return lhs.createdAt > rhs.createdAt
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
                .appendingPathComponent("offline-analysis-queue.json")
        }

        return fileManager.temporaryDirectory.appendingPathComponent("offline-analysis-queue.json")
    }

    private nonisolated static func decodeDate(_ decoder: Decoder) throws -> Date {
        let container = try decoder.singleValueContainer()

        if let milliseconds = try? container.decode(Double.self) {
            return Date(timeIntervalSince1970: milliseconds / 1000)
        }

        if let milliseconds = try? container.decode(Int.self) {
            return Date(timeIntervalSince1970: Double(milliseconds) / 1000)
        }

        let value = try container.decode(String.self)
        if let date = fractionalISO8601Formatter.date(from: value) ?? ISO8601DateFormatter().date(from: value) {
            return date
        }

        throw DecodingError.dataCorruptedError(
            in: container,
            debugDescription: "Unsupported offline queue date value: \(value)"
        )
    }

    private nonisolated static var fractionalISO8601Formatter: ISO8601DateFormatter {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }
}
