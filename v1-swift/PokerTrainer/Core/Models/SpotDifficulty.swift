import Foundation

enum SpotDifficulty: String, CaseIterable, Codable {
    case easy
    case medium
    case hard

    nonisolated var title: String {
        rawValue.capitalized
    }
}
