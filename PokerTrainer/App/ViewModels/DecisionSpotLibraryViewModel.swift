import Combine
import Foundation

@MainActor
final class DecisionSpotLibraryViewModel: ObservableObject {
    @Published private(set) var spots: [DecisionSpot] = []
    @Published private(set) var errorMessage: String?

    private let store: DecisionSpotStoring

    init(store: DecisionSpotStoring = DecisionSpotStore()) {
        self.store = store
    }

    func loadSpots() {
        do {
            spots = try store.loadSpots()
            errorMessage = nil
        } catch {
            spots = []
            errorMessage = "Custom spots could not be loaded."
        }
    }

    func deleteSpots(at offsets: IndexSet) {
        let ids = offsets.map { spots[$0].id }

        do {
            for id in ids {
                try store.deleteSpot(id: id)
            }
            loadSpots()
        } catch {
            errorMessage = "Custom spot could not be deleted."
        }
    }

    func makeCreateViewModel() -> DecisionSpotEditorViewModel {
        DecisionSpotEditorViewModel(store: store)
    }

    func makeEditorViewModel(for spot: DecisionSpot) -> DecisionSpotEditorViewModel {
        DecisionSpotEditorViewModel(store: store, spot: spot)
    }
}
