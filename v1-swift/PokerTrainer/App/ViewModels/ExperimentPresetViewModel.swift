import Combine
import Foundation

@MainActor
final class ExperimentPresetViewModel: ObservableObject {
    @Published private(set) var presets: [ExperimentPreset] = []
    @Published private(set) var errorMessage: String?

    private let store: ExperimentPresetStoring

    init(store: ExperimentPresetStoring = ExperimentPresetStore()) {
        self.store = store
    }

    func loadPresets() {
        do {
            presets = try store.loadPresets()
            errorMessage = nil
        } catch {
            presets = []
            errorMessage = "Presets could not be loaded."
        }
    }

    func delete(preset: ExperimentPreset) {
        do {
            try store.deletePreset(id: preset.id)
            loadPresets()
        } catch {
            errorMessage = "Preset could not be deleted."
        }
    }

    func deletePresets(at offsets: IndexSet) {
        for index in offsets {
            delete(preset: presets[index])
        }
    }
}
