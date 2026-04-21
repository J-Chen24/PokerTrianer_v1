import Foundation

struct MappedUserStrategyProfile: Equatable {
    let profile: UserStrategyProfile
    let preflopContinueThreshold: Double
    let postflopContinueThreshold: Double
    let preflopValueRaiseThreshold: Double
    let flopValueRaiseThreshold: Double
    let turnValueRaiseThreshold: Double
    let riverValueRaiseThreshold: Double
    let preflopPressureRaiseThreshold: Double
    let flopPressureRaiseThreshold: Double
    let turnPressureRaiseThreshold: Double
    let riverPressureRaiseThreshold: Double
    let callPotOddsThreshold: Double
    let bluffRaiseThreshold: Double
    let wetBoardCautionPenalty: Double
    let bluffCatchPotOddsBonus: Double

    func valueRaiseThreshold(for street: Street) -> Double {
        switch street {
        case .preflop:
            return preflopValueRaiseThreshold
        case .flop:
            return flopValueRaiseThreshold
        case .turn:
            return turnValueRaiseThreshold
        case .river:
            return riverValueRaiseThreshold
        }
    }

    func pressureRaiseThreshold(for street: Street) -> Double {
        switch street {
        case .preflop:
            return preflopPressureRaiseThreshold
        case .flop:
            return flopPressureRaiseThreshold
        case .turn:
            return turnPressureRaiseThreshold
        case .river:
            return riverPressureRaiseThreshold
        }
    }
}

struct StrategyProfileMapper {
    func map(profile: UserStrategyProfile) -> MappedUserStrategyProfile {
        let parameters = profile.parameters

        return MappedUserStrategyProfile(
            profile: profile,
            preflopContinueThreshold: interpolate(
                value: parameters.preflopTightness,
                min: 0.28,
                max: 0.7
            ),
            postflopContinueThreshold: interpolate(
                value: parameters.preflopTightness,
                min: 0.2,
                max: 0.48
            ),
            preflopValueRaiseThreshold: interpolate(
                value: 1 - ((parameters.flopAggression * 0.5) + ((1 - parameters.preflopTightness) * 0.5)),
                min: 0.56,
                max: 0.82
            ),
            flopValueRaiseThreshold: interpolate(
                value: 1 - parameters.flopAggression,
                min: 0.58,
                max: 0.82
            ),
            turnValueRaiseThreshold: interpolate(
                value: 1 - parameters.turnAggression,
                min: 0.6,
                max: 0.85
            ),
            riverValueRaiseThreshold: interpolate(
                value: 1 - parameters.riverAggression,
                min: 0.62,
                max: 0.88
            ),
            preflopPressureRaiseThreshold: interpolate(
                value: 1 - (((1 - parameters.preflopTightness) * 0.45) + (parameters.bluffTendency * 0.55)),
                min: 0.26,
                max: 0.6
            ),
            flopPressureRaiseThreshold: interpolate(
                value: 1 - ((parameters.flopAggression * 0.7) + (parameters.bluffTendency * 0.3)),
                min: 0.34,
                max: 0.62
            ),
            turnPressureRaiseThreshold: interpolate(
                value: 1 - ((parameters.turnAggression * 0.72) + (parameters.bluffTendency * 0.28)),
                min: 0.36,
                max: 0.66
            ),
            riverPressureRaiseThreshold: interpolate(
                value: 1 - ((parameters.riverAggression * 0.6) + (parameters.bluffTendency * 0.4)),
                min: 0.4,
                max: 0.72
            ),
            callPotOddsThreshold: interpolate(
                value: (parameters.callDownTendency * 0.8) + ((1 - parameters.preflopTightness) * 0.2),
                min: 0.16,
                max: 0.42
            ),
            bluffRaiseThreshold: interpolate(
                value: parameters.bluffTendency,
                min: 0.08,
                max: 0.24
            ),
            wetBoardCautionPenalty: interpolate(
                value: parameters.wetBoardCaution,
                min: 0.02,
                max: 0.12
            ),
            bluffCatchPotOddsBonus: interpolate(
                value: parameters.bluffCatchTendency,
                min: 0.02,
                max: 0.14
            )
        )
    }

    private func interpolate(value: Double, min: Double, max: Double) -> Double {
        let clamped = value.clamped(to: 0...1)
        return min + ((max - min) * clamped)
    }
}

private extension Double {
    func clamped(to range: ClosedRange<Double>) -> Double {
        Swift.min(Swift.max(self, range.lowerBound), range.upperBound)
    }
}
