import Combine
import Foundation

@MainActor
final class BenchmarkComparisonViewModel: ObservableObject {
    @Published var baseline: BenchmarkResultRecord
    @Published var candidate: BenchmarkResultRecord?
    @Published private(set) var availableRecords: [BenchmarkResultRecord] = []
    @Published private(set) var errorMessage: String?

    private let store: BenchmarkResultStoring

    init(
        baseline: BenchmarkResultRecord,
        store: BenchmarkResultStoring = BenchmarkResultStore()
    ) {
        self.baseline = baseline
        self.store = store
    }

    func loadCandidates() {
        do {
            let all = try store.loadResults()
            availableRecords = all.filter { $0.id != baseline.id }
            errorMessage = nil
        } catch {
            availableRecords = []
            errorMessage = "Benchmark history could not be loaded."
        }
    }

    var comparison: BenchmarkComparison? {
        guard let candidate else { return nil }
        return BenchmarkComparison(baseline: baseline, candidate: candidate)
    }
}
