import Foundation

/// Adds simple poker-language concepts on top of the existing heuristic engine.
/// This remains deterministic and educational rather than solver-derived.
struct CoachingConceptEngine {
    func snapshot(
        spot: DecisionSpot,
        handStrength: HandStrengthTier,
        drawPotential: DrawPotential,
        boardTexture: BoardTextureProfile,
        potOdds: Double,
        recommendedAction: ActionType
    ) -> CoachingConceptSnapshot {
        let handRole = classifyHandRole(
            spot: spot,
            handStrength: handStrength,
            drawPotential: drawPotential
        )
        let decisionTheme = classifyDecisionTheme(
            spot: spot,
            handRole: handRole,
            recommendedAction: recommendedAction
        )

        return CoachingConceptSnapshot(
            handRole: handRole,
            decisionTheme: decisionTheme,
            planHint: buildPlanHint(
                spot: spot,
                boardTexture: boardTexture,
                handRole: handRole,
                decisionTheme: decisionTheme
            ),
            caution: buildCaution(
                spot: spot,
                handStrength: handStrength,
                boardTexture: boardTexture,
                potOdds: potOdds,
                decisionTheme: decisionTheme
            )
        )
    }

    private func classifyHandRole(
        spot: DecisionSpot,
        handStrength: HandStrengthTier,
        drawPotential: DrawPotential
    ) -> CoachingHandRole {
        if spot.scenarioType == .bluffCatch, spot.street != .preflop, handStrength != .weak {
            return .bluffCatcher
        }

        switch handStrength {
        case .premium:
            return .premiumValue
        case .strong:
            return .strongValue
        case .medium:
            if drawPotential == .solid {
                return .drawDrivenContinue
            }
            if spot.street == .preflop || drawPotential == .weak {
                return .speculativeContinue
            }
            return .marginalShowdown
        case .weak:
            switch drawPotential {
            case .solid:
                return .drawDrivenContinue
            case .weak:
                return .speculativeContinue
            case .none:
                return .air
            }
        }
    }

    private func classifyDecisionTheme(
        spot: DecisionSpot,
        handRole: CoachingHandRole,
        recommendedAction: ActionType
    ) -> CoachingDecisionTheme {
        if spot.scenarioType == .bluffCatch {
            return recommendedAction == .fold ? .disciplinedRelease : .bluffCatchDiscipline
        }

        if spot.street == .preflop, spot.scenarioType == .preflopFacingRaise, recommendedAction == .call {
            return .preflopDefense
        }

        switch recommendedAction {
        case .raise:
            switch handRole {
            case .premiumValue, .strongValue:
                return .valuePressure
            case .drawDrivenContinue, .speculativeContinue, .marginalShowdown, .bluffCatcher, .air:
                return .leveragePressure
            }
        case .call:
            return .priceDrivenContinue
        case .check:
            return .potControl
        case .fold:
            return .disciplinedRelease
        }
    }

    private func buildPlanHint(
        spot: DecisionSpot,
        boardTexture: BoardTextureProfile,
        handRole: CoachingHandRole,
        decisionTheme: CoachingDecisionTheme
    ) -> String {
        let texture = boardTexture.category == .preflop
            ? "preflop"
            : boardTexture.category.title.lowercased()

        switch decisionTheme {
        case .valuePressure:
            return "Treat this as a value hand and keep weaker continues in. On \(texture) texture, pressure matters more than trapping in this training model."
        case .leveragePressure:
            return "If you apply pressure, the story is fold equity and leverage rather than pure showdown value. Do not confuse that with exact solver aggression."
        case .priceDrivenContinue:
            return "Continue because the price and hand role line up, then stay disciplined on later streets instead of auto-escalating the pot."
        case .potControl:
            return "Realize equity without inflating the pot. This hand class wants cleaner future cards more than immediate maximum pressure."
        case .bluffCatchDiscipline:
            return "Think of this as a bluff-catch decision, not a value spot. Call when the price makes sense and avoid inventing thin raises."
        case .preflopDefense:
            return "This is a continue candidate against preflop pressure, but not a mandatory stack-off hand in this trainer."
        case .disciplinedRelease:
            if handRole == .air {
                return "With little showdown value and no strong draw story, preserving chips is the cleaner line."
            }
            return "The current heuristic does not see enough strength or price to continue profitably, so discipline matters more than curiosity."
        }
    }

    private func buildCaution(
        spot: DecisionSpot,
        handStrength: HandStrengthTier,
        boardTexture: BoardTextureProfile,
        potOdds: Double,
        decisionTheme: CoachingDecisionTheme
    ) -> String? {
        if spot.scenarioType == .bluffCatch, potOdds > 0.30 {
            return "This bluff-catch is not cheap, so over-calling becomes an easy leak."
        }

        if boardTexture.category == .wet, handStrength == .medium || handStrength == .weak {
            return "Wet boards increase volatility, so medium-strength continues carry more downside than they first appear."
        }

        if spot.street != .preflop, potOdds >= 0.40, decisionTheme != .disciplinedRelease {
            return "The price is steep here, so even a continue-approved line is thinner than a standard cheap peel."
        }

        if spot.street == .preflop, !spot.heroPosition.isLatePosition, decisionTheme == .preflopDefense {
            return "Out-of-position preflop continues realize equity worse, so defend with more discipline than the cards alone suggest."
        }

        return nil
    }
}
