import Combine
import Foundation

@MainActor
final class OfflineAnalysisQueueViewModel: ObservableObject {
    @Published private(set) var items: [OfflineAnalysisQueueItem] = []
    @Published private(set) var loadErrorMessage: String?

    private let queueStore: OfflineAnalysisQueueStoring

    convenience init() {
        self.init(queueStore: OfflineAnalysisQueueStore())
    }

    init(queueStore: OfflineAnalysisQueueStoring) {
        self.queueStore = queueStore
    }

    func loadItems() {
        do {
            items = try queueStore.loadItems()
            loadErrorMessage = nil
        } catch {
            items = []
            loadErrorMessage = "Offline analysis queue could not be loaded."
        }
    }

    func delete(_ item: OfflineAnalysisQueueItem) {
        do {
            try queueStore.deleteItem(id: item.id)
            loadItems()
        } catch {
            loadErrorMessage = "Queued hand could not be deleted."
        }
    }
}
