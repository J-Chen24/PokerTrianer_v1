import Foundation

struct BenchmarkInterpretation: Codable, Equatable, Hashable, Identifiable {
    let id: String
    let summary: String

    init(id: String, summary: String) {
        self.id = id
        self.summary = summary
    }
}
