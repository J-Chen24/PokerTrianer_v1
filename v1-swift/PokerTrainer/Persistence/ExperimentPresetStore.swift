import Foundation

protocol ExperimentPresetStoring {
    nonisolated func loadPresets() throws -> [ExperimentPreset]
    nonisolated func save(preset: ExperimentPreset) throws
    nonisolated func deletePreset(id: UUID) throws
}

struct ExperimentPresetStore: ExperimentPresetStoring {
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

    nonisolated func loadPresets() throws -> [ExperimentPreset] {
        let fileManager = FileManager.default
        guard fileManager.fileExists(atPath: fileURL.path) else {
            return []
        }

        let data = try Data(contentsOf: fileURL)
        let presets = try decoder.decode([ExperimentPreset].self, from: data)
        return sorted(presets)
    }

    nonisolated func save(preset: ExperimentPreset) throws {
        try ensureDirectory()

        var presets = try loadPresets()
        if let index = presets.firstIndex(where: { $0.id == preset.id }) {
            presets[index] = preset
        } else {
            presets.append(preset)
        }

        let data = try encoder.encode(sorted(presets))
        try data.write(to: fileURL, options: [.atomic])
    }

    nonisolated func deletePreset(id: UUID) throws {
        var presets = try loadPresets()
        presets.removeAll { $0.id == id }

        try ensureDirectory()
        let data = try encoder.encode(sorted(presets))
        try data.write(to: fileURL, options: [.atomic])
    }

    private nonisolated func ensureDirectory() throws {
        let fileManager = FileManager.default
        let directoryURL = fileURL.deletingLastPathComponent()
        if !fileManager.fileExists(atPath: directoryURL.path) {
            try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        }
    }

    private nonisolated func sorted(_ presets: [ExperimentPreset]) -> [ExperimentPreset] {
        presets.sorted { lhs, rhs in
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
                .appendingPathComponent("experiment-presets.json")
        }

        return fileManager.temporaryDirectory.appendingPathComponent("experiment-presets.json")
    }
}
