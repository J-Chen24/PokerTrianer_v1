import Foundation

enum ActionType: String, CaseIterable, Codable {
    case fold
    case check
    case call
    case raise

    var title: String {
        rawValue.capitalized
    }
}

struct PlayerAction: Equatable, Codable {
    let type: ActionType
    let amount: Int

    static let fold = PlayerAction(type: .fold, amount: 0)
    static let check = PlayerAction(type: .check, amount: 0)
}

struct LegalActions: Equatable {
    let canFold: Bool
    let canCheck: Bool
    let canCall: Bool
    let canRaise: Bool
    let minimumRaiseTotal: Int?
}
