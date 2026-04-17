import Combine
import Foundation

@MainActor
final class ReviewListViewModel: ObservableObject {
    @Published private(set) var entries: [ReviewEntry] = []
    @Published private(set) var loadErrorMessage: String?

    private let historyStore: ReviewHistoryStoring

    init(historyStore: ReviewHistoryStoring = ReviewHistoryStore()) {
        self.historyStore = historyStore
    }

    func loadEntries() {
        do {
            entries = try historyStore.loadEntries()
            loadErrorMessage = nil
        } catch {
            entries = []
            loadErrorMessage = "Review history could not be loaded."
        }
    }
}
