import Combine
import Foundation

@MainActor
final class StrategyProfileListViewModel: ObservableObject {
    @Published private(set) var profiles: [UserStrategyProfile] = []
    @Published private(set) var errorMessage: String?

    private let store: StrategyProfileStoring

    init(store: StrategyProfileStoring = StrategyProfileStore()) {
        self.store = store
    }

    func loadProfiles() {
        do {
            profiles = try store.loadProfiles()
            errorMessage = nil
        } catch {
            profiles = []
            errorMessage = "Strategy profiles could not be loaded."
        }
    }

    func makeCreateViewModel() -> StrategyProfileEditorViewModel {
        StrategyProfileEditorViewModel(store: store)
    }

    func makeEditorViewModel(for profile: UserStrategyProfile) -> StrategyProfileEditorViewModel {
        StrategyProfileEditorViewModel(store: store, profile: profile)
    }
}
