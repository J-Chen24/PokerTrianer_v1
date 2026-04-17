import Foundation

enum SpotDifficulty: String, CaseIterable, Codable {
    case easy
    case medium
    case hard

    var title: String {
        rawValue.capitalized
    }
}
