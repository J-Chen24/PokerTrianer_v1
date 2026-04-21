import Foundation

struct UserConfigurableStrategyAgent: StrategyAgent {
    let profileReference: StrategyProfileReference

    private let mappedProfile: MappedUserStrategyProfile
    private let support = StrategyDecisionSupport()
    private let boardTextureClassifier = BoardTextureClassifier()

    init(profile: UserStrategyProfile, mapper: StrategyProfileMapper = StrategyProfileMapper()) {
        self.profileReference = .custom(profile)
        self.mappedProfile = mapper.map(profile: profile)
    }

    func decide(for spot: DecisionSpot) -> PlayerAction {
        let legal = support.legalActions(for: spot)
        let strengthScore = strengthScore(for: support.handStrength(for: spot))
        let potOdds = support.potOdds(for: spot)
        let boardTexture = boardTextureClassifier.profile(forBoard: spot.communityCards)

        if legal.canRaise {
            if shouldRaiseForValue(
                strengthScore: strengthScore,
                spot: spot,
                boardTexture: boardTexture
            ) {
                return support.action(
                    for: .raise,
                    spot: spot,
                    raiseSizingStyle: mappedProfile.profile.parameters.raiseSizingStyle
                )
            }

            if shouldRaiseAsPressure(
                strengthScore: strengthScore,
                potOdds: potOdds,
                spot: spot,
                boardTexture: boardTexture
            ) {
                return support.action(
                    for: .raise,
                    spot: spot,
                    raiseSizingStyle: mappedProfile.profile.parameters.raiseSizingStyle
                )
            }
        }

        if legal.canCheck {
            return support.action(for: .check, spot: spot)
        }

        let continueThreshold = continueThreshold(for: spot, boardTexture: boardTexture)

        if strengthScore >= continueThreshold {
            return support.action(for: .call, spot: spot)
        }

        if legal.canCall && potOdds <= callThreshold(for: spot, boardTexture: boardTexture) {
            return support.action(for: .call, spot: spot)
        }

        return support.action(for: .fold, spot: spot)
    }

    private func shouldRaiseForValue(
        strengthScore: Double,
        spot: DecisionSpot,
        boardTexture: BoardTextureProfile
    ) -> Bool {
        let scenarioBonus: Double

        switch spot.scenarioType {
        case .valueBet:
            scenarioBonus = 0.1
        case .preflopFacingRaise:
            scenarioBonus = 0.04
        default:
            scenarioBonus = 0
        }

        let wetBoardPenalty = boardTexture.category == .wet ? mappedProfile.wetBoardCautionPenalty * 0.35 : 0
        let positionBonus = spot.heroPosition.isLatePosition && spot.street != .preflop ? 0.03 : 0
        let threshold = mappedProfile.valueRaiseThreshold(for: spot.street) - scenarioBonus - positionBonus + wetBoardPenalty
        return strengthScore >= threshold
    }

    private func shouldRaiseAsPressure(
        strengthScore: Double,
        potOdds: Double,
        spot: DecisionSpot,
        boardTexture: BoardTextureProfile
    ) -> Bool {
        let dryBoardBonus = boardTexture.category == .dry ? 0.06 : 0
        let cBetBonus = spot.scenarioType == .cBetDecision ? 0.08 : 0
        let latePositionBonus = spot.heroPosition.isLatePosition ? 0.04 : 0
        let wetBoardPenalty = boardTexture.category == .wet ? mappedProfile.wetBoardCautionPenalty : 0
        let bluffEligible = strengthScore <= mappedProfile.bluffRaiseThreshold

        if spot.amountToCall == 0 {
            let threshold = mappedProfile.pressureRaiseThreshold(for: spot.street)
                - dryBoardBonus
                - cBetBonus
                - latePositionBonus
                + wetBoardPenalty
            return strengthScore >= threshold || (bluffEligible && boardTexture.category != .wet)
        }

        let pressure = Double(spot.amountToCall) / Double(max(spot.potSize, 1))
        let cheapContinue = potOdds <= (callThreshold(for: spot, boardTexture: boardTexture) * 0.72)
        let pressurePenalty = pressure >= 0.45 ? 0.05 : 0
        return cheapContinue && bluffEligible && boardTexture.category == .dry
            && mappedProfile.pressureRaiseThreshold(for: spot.street) <= (0.56 + pressurePenalty)
    }

    private func continueThreshold(for spot: DecisionSpot, boardTexture: BoardTextureProfile) -> Double {
        var threshold = spot.street == .preflop
            ? mappedProfile.preflopContinueThreshold
            : mappedProfile.postflopContinueThreshold

        if spot.heroPosition.isLatePosition, spot.street != .preflop {
            threshold -= 0.03
        }

        if boardTexture.category == .wet {
            threshold += mappedProfile.wetBoardCautionPenalty
        } else if boardTexture.category == .dry, spot.street != .preflop {
            threshold -= 0.02
        }

        if spot.scenarioType == .bluffCatch {
            threshold -= mappedProfile.bluffCatchPotOddsBonus * 0.35
        }

        if spot.amountToCall > 0 {
            let pressure = Double(spot.amountToCall) / Double(max(spot.potSize, 1))
            if pressure >= 0.55 {
                threshold += 0.06
            } else if pressure <= 0.2 {
                threshold -= 0.03
            }
        }

        return threshold
    }

    private func callThreshold(for spot: DecisionSpot, boardTexture: BoardTextureProfile) -> Double {
        var threshold = mappedProfile.callPotOddsThreshold

        if boardTexture.category == .wet {
            threshold -= mappedProfile.wetBoardCautionPenalty * 0.5
        }

        if spot.scenarioType == .bluffCatch || spot.street == .river {
            threshold += mappedProfile.bluffCatchPotOddsBonus
        }

        if spot.heroPosition.isLatePosition, spot.street != .preflop {
            threshold += 0.03
        }

        if spot.street == .turn {
            threshold -= 0.01
        } else if spot.street == .river {
            threshold -= 0.02
        }

        return threshold
    }

    private func strengthScore(for tier: HandStrengthTier) -> Double {
        switch tier {
        case .premium:
            return 1
        case .strong:
            return 0.72
        case .medium:
            return 0.44
        case .weak:
            return 0.14
        }
    }
}
