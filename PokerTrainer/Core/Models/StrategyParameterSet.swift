import Foundation

enum RaiseSizingStyle: String, CaseIterable, Codable, Hashable {
    case smaller
    case balanced
    case larger

    var title: String {
        switch self {
        case .smaller:
            return "Smaller"
        case .balanced:
            return "Balanced"
        case .larger:
            return "Larger"
        }
    }

    var shortDescription: String {
        switch self {
        case .smaller:
            return "Leans toward lower legal raise sizes."
        case .balanced:
            return "Uses middle-of-the-road raise sizes."
        case .larger:
            return "Leans toward bigger pressure and value raises."
        }
    }
}

struct StrategyParameterSet: Codable, Equatable, Hashable {
    var preflopTightness: Double
    var flopAggression: Double
    var turnAggression: Double
    var riverAggression: Double
    var bluffTendency: Double
    var callDownTendency: Double
    var wetBoardCaution: Double
    var bluffCatchTendency: Double
    var raiseSizingStyle: RaiseSizingStyle

    static let `default` = StrategyParameterSet(
        preflopTightness: 0.5,
        flopAggression: 0.55,
        turnAggression: 0.48,
        riverAggression: 0.42,
        bluffTendency: 0.35,
        callDownTendency: 0.45,
        wetBoardCaution: 0.55,
        bluffCatchTendency: 0.45,
        raiseSizingStyle: .balanced
    )

    enum CodingKeys: String, CodingKey {
        case preflopTightness
        case flopAggression
        case turnAggression
        case riverAggression
        case bluffTendency
        case callDownTendency
        case wetBoardCaution
        case bluffCatchTendency
        case raiseSizingStyle
        case aggressionLevel
        case continuationBetTendency
    }

    init(
        preflopTightness: Double,
        flopAggression: Double,
        turnAggression: Double,
        riverAggression: Double,
        bluffTendency: Double,
        callDownTendency: Double,
        wetBoardCaution: Double,
        bluffCatchTendency: Double,
        raiseSizingStyle: RaiseSizingStyle
    ) {
        self.preflopTightness = preflopTightness
        self.flopAggression = flopAggression
        self.turnAggression = turnAggression
        self.riverAggression = riverAggression
        self.bluffTendency = bluffTendency
        self.callDownTendency = callDownTendency
        self.wetBoardCaution = wetBoardCaution
        self.bluffCatchTendency = bluffCatchTendency
        self.raiseSizingStyle = raiseSizingStyle
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        preflopTightness = try container.decodeIfPresent(Double.self, forKey: .preflopTightness)
            ?? StrategyParameterSet.default.preflopTightness

        let legacyAggression = try container.decodeIfPresent(Double.self, forKey: .aggressionLevel)
            ?? StrategyParameterSet.default.flopAggression
        let legacyContinuation = try container.decodeIfPresent(Double.self, forKey: .continuationBetTendency)
            ?? legacyAggression

        flopAggression = try container.decodeIfPresent(Double.self, forKey: .flopAggression)
            ?? legacyContinuation
        turnAggression = try container.decodeIfPresent(Double.self, forKey: .turnAggression)
            ?? max(0, legacyAggression - 0.04)
        riverAggression = try container.decodeIfPresent(Double.self, forKey: .riverAggression)
            ?? max(0, legacyAggression - 0.08)

        bluffTendency = try container.decodeIfPresent(Double.self, forKey: .bluffTendency)
            ?? StrategyParameterSet.default.bluffTendency
        callDownTendency = try container.decodeIfPresent(Double.self, forKey: .callDownTendency)
            ?? StrategyParameterSet.default.callDownTendency
        wetBoardCaution = try container.decodeIfPresent(Double.self, forKey: .wetBoardCaution)
            ?? StrategyParameterSet.default.wetBoardCaution
        bluffCatchTendency = try container.decodeIfPresent(Double.self, forKey: .bluffCatchTendency)
            ?? callDownTendency
        raiseSizingStyle = try container.decodeIfPresent(RaiseSizingStyle.self, forKey: .raiseSizingStyle)
            ?? StrategyParameterSet.default.raiseSizingStyle
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(preflopTightness, forKey: .preflopTightness)
        try container.encode(flopAggression, forKey: .flopAggression)
        try container.encode(turnAggression, forKey: .turnAggression)
        try container.encode(riverAggression, forKey: .riverAggression)
        try container.encode(bluffTendency, forKey: .bluffTendency)
        try container.encode(callDownTendency, forKey: .callDownTendency)
        try container.encode(wetBoardCaution, forKey: .wetBoardCaution)
        try container.encode(bluffCatchTendency, forKey: .bluffCatchTendency)
        try container.encode(raiseSizingStyle, forKey: .raiseSizingStyle)
    }
}
