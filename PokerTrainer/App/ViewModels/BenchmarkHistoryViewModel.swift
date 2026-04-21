import Combine
import Foundation

@MainActor
final class BenchmarkHistoryViewModel: ObservableObject {
    @Published private(set) var records: [BenchmarkResultRecord] = []
    @Published private(set) var errorMessage: String?

    private let store: BenchmarkResultStoring

    init(store: BenchmarkResultStoring = BenchmarkResultStore()) {
        self.store = store
    }

    func loadRecords() {
        do {
            records = try store.loadResults()
            errorMessage = nil
        } catch {
            records = []
            errorMessage = "Benchmark history could not be loaded."
        }
    }

    func delete(record: BenchmarkResultRecord) {
        do {
            try store.deleteResult(id: record.id)
            loadRecords()
        } catch {
            errorMessage = "Benchmark record could not be deleted."
        }
    }

    func deleteRecords(at offsets: IndexSet) {
        for index in offsets {
            delete(record: records[index])
        }
    }
}
