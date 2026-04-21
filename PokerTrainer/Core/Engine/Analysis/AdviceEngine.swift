import Foundation

struct AdviceEngine {
    private let validator = ActionValidator()
    private let potOddsCalculator = PotOddsCalculator()
    private let handStrengthEstimator = HandStrengthEstimator()
    private let boardTextureClassifier = BoardTextureClassifier()
    private let conceptEngine = CoachingConceptEngine()

    func feedback(for spot: DecisionSpot, action: PlayerAction? = nil) -> TrainingFeedback {
        let potOdds = potOddsCalculator.calculate(
            amountToCall: spot.amountToCall,
            potSize: spot.potSize
        )
        let handStrength = handStrengthEstimator.estimate(for: spot)
        let drawPotential = handStrengthEstimator.drawPotential(for: spot)
        let boardTexture = boardTextureClassifier.profile(forBoard: spot.communityCards)
        let legalActions = validator.legalActions(for: spot)

        let recommendedAction = recommendAction(
            spot: spot,
            potOdds: potOdds,
            handStrength: handStrength,
            drawPotential: drawPotential,
            boardTexture: boardTexture,
            legalActions: legalActions
        )

        let confidence = recommendationConfidence(
            spot: spot,
            potOdds: potOdds,
            handStrength: handStrength,
            drawPotential: drawPotential,
            boardTexture: boardTexture,
            recommendedAction: recommendedAction
        )
        let coachingConcept = conceptEngine.snapshot(
            spot: spot,
            handStrength: handStrength,
            drawPotential: drawPotential,
            boardTexture: boardTexture,
            potOdds: potOdds,
            recommendedAction: recommendedAction
        )

        let keyReasons = buildKeyReasons(
            spot: spot,
            potOdds: potOdds,
            handStrength: handStrength,
            drawPotential: drawPotential,
            boardTexture: boardTexture,
            recommendedAction: recommendedAction,
            coachingConcept: coachingConcept
        )

        let coachingSummary = buildCoachingSummary(
            spot: spot,
            recommendedAction: recommendedAction,
            handStrength: handStrength,
            boardTexture: boardTexture,
            potOdds: potOdds,
            drawPotential: drawPotential,
            coachingConcept: coachingConcept
        )

        let isBroadlyReasonable = evaluateBroadlyReasonable(
            userAction: action?.type,
            recommendedAction: recommendedAction,
            spot: spot,
            potOdds: potOdds,
            handStrength: handStrength,
            drawPotential: drawPotential,
            boardTexture: boardTexture
        )

        let reasoning = buildReasoning(
            spot: spot,
            handStrength: handStrength,
            potOdds: potOdds,
            recommendedAction: recommendedAction,
            boardTexture: boardTexture,
            drawPotential: drawPotential,
            coachingConcept: coachingConcept,
            userAction: action
        )

        let educationalNote = buildEducationalNote(
            spot: spot,
            handStrength: handStrength,
            potOdds: potOdds,
            recommendedAction: recommendedAction,
            boardTexture: boardTexture,
            drawPotential: drawPotential,
            coachingConcept: coachingConcept
        )

        return TrainingFeedback(
            potOdds: potOdds,
            handStrength: handStrength,
            recommendedAction: recommendedAction,
            isBroadlyReasonable: isBroadlyReasonable,
            educationalNote: educationalNote,
            reasoning: reasoning,
            boardTexture: boardTexture,
            drawPotential: drawPotential,
            recommendationConfidence: confidence,
            keyReasons: keyReasons,
            coachingSummary: coachingSummary,
            coachingConcept: coachingConcept
        )
    }

    private func recommendAction(
        spot: DecisionSpot,
        potOdds: Double,
        handStrength: HandStrengthTier,
        drawPotential: DrawPotential,
        boardTexture: BoardTextureProfile,
        legalActions: LegalActions
    ) -> ActionType {
        let latePosition = spot.heroPosition.isLatePosition
        var mediumCallLine = 0.25
        var strongCallLine = 0.40

        switch boardTexture.category {
        case .wet:
            mediumCallLine -= 0.06
            strongCallLine -= 0.04
        case .semiWet:
            mediumCallLine -= 0.03
            strongCallLine -= 0.02
        case .dry, .preflop:
            break
        }

        if boardTexture.isPaired, spot.street != .preflop {
            mediumCallLine -= 0.03
        }

        if latePosition, spot.street != .preflop {
            mediumCallLine += 0.03
            strongCallLine += 0.02
        }

        if spot.street != .preflop, spot.amountToCall > 0 {
            let pressure = Double(spot.amountToCall) / Double(max(spot.potSize, 1))
            if pressure >= 0.55 {
                mediumCallLine -= 0.04
                strongCallLine -= 0.03
            }
        }

        if drawPotential == .solid, legalActions.canCall, potOdds <= 0.34 {
            if handStrength == .weak || handStrength == .medium {
                return .call
            }
        }

        if drawPotential == .weak, legalActions.canCall, potOdds <= 0.22, handStrength == .medium {
            return .call
        }

        switch handStrength {
        case .premium:
            if legalActions.canRaise {
                return .raise
            }
            if legalActions.canCall {
                return .call
            }
            return .check
        case .strong:
            if legalActions.canCall, potOdds <= strongCallLine {
                return .call
            }
            return legalActions.canCheck ? .check : .fold
        case .medium:
            if legalActions.canCheck {
                return .check
            }
            if legalActions.canCall, potOdds <= mediumCallLine {
                return .call
            }
            return .fold
        case .weak:
            return legalActions.canCheck ? .check : .fold
        }
    }

    private func recommendationConfidence(
        spot: DecisionSpot,
        potOdds: Double,
        handStrength: HandStrengthTier,
        drawPotential: DrawPotential,
        boardTexture: BoardTextureProfile,
        recommendedAction: ActionType
    ) -> RecommendationConfidence {
        if boardTexture.category == .wet, handStrength == .medium || handStrength == .weak {
            return .low
        }

        if spot.amountToCall > 0 {
            let pressure = Double(spot.amountToCall) / Double(max(spot.potSize, 1))
            if pressure >= 0.5, handStrength != .premium {
                return .low
            }
        }

        if handStrength == .premium, recommendedAction == .raise || recommendedAction == .call {
            return .high
        }

        if handStrength == .strong, boardTexture.category == .dry, recommendedAction != .fold {
            return .high
        }

        if drawPotential == .solid, recommendedAction == .call, potOdds <= 0.30 {
            return .moderate
        }

        if abs(potOdds - 0.25) < 0.02, handStrength == .medium {
            return .low
        }

        return .moderate
    }

    private func buildKeyReasons(
        spot: DecisionSpot,
        potOdds: Double,
        handStrength: HandStrengthTier,
        drawPotential: DrawPotential,
        boardTexture: BoardTextureProfile,
        recommendedAction: ActionType,
        coachingConcept: CoachingConceptSnapshot
    ) -> [String] {
        var reasons: [String] = []
        let potPct = Int((potOdds * 100).rounded())

        reasons.append("Street: \(spot.street.title) — simple heuristic, not solver output.")
        reasons.append("Hand role (rough): \(coachingConcept.handRole.title.lowercased()).")
        reasons.append("Decision theme (rough): \(coachingConcept.decisionTheme.title.lowercased()).")

        if spot.heroPosition.isLatePosition, spot.street != .preflop {
            reasons.append("Position: \(spot.heroPosition.title) is relatively favorable for a training model.")
        }

        if spot.communityCards.count >= 3 {
            reasons.append("Board texture (rough): \(boardTexture.summaryLine).")
        }

        reasons.append("Strength proxy: \(handStrength.title) hand bucket.")

        if potOdds <= 0.22, spot.amountToCall > 0 {
            reasons.append("Pot odds to call are about \(potPct)% — often a good price in this toy model.")
        } else if potOdds >= 0.38, spot.amountToCall > 0 {
            reasons.append("Pot odds to call are about \(potPct)% — a steep price without a strong hand or solid draw.")
        }

        switch drawPotential {
        case .solid:
            reasons.append("Draw potential (rough): solid combo or flush/straight draw.")
        case .weak:
            reasons.append("Draw potential (rough): some outs, but thinner than an open-ender or four-flush.")
        case .none:
            break
        }

        switch recommendedAction {
        case .raise:
            reasons.append("Action lean: pressure with a premium bucket when raising is allowed.")
        case .call:
            reasons.append("Action lean: continue when the price and hand/draw story line up.")
        case .check:
            reasons.append("Action lean: keep the pot small without a clear edge.")
        case .fold:
            reasons.append("Action lean: avoid paying a bad price with a weak bucket.")
        }

        if let caution = coachingConcept.caution {
            reasons.append("Caution: \(caution)")
        }

        return Array(reasons.prefix(6))
    }

    private func buildCoachingSummary(
        spot: DecisionSpot,
        recommendedAction: ActionType,
        handStrength: HandStrengthTier,
        boardTexture: BoardTextureProfile,
        potOdds: Double,
        drawPotential: DrawPotential,
        coachingConcept: CoachingConceptSnapshot
    ) -> String {
        let actionWord = recommendedAction.title.lowercased()
        let textureHint: String
        if spot.communityCards.count < 3 {
            textureHint = "Preflop rough read."
        } else {
            textureHint = "Board looks \(boardTexture.category.title.lowercased()) for a crude texture tag."
        }

        let drawHint: String
        switch drawPotential {
        case .solid:
            drawHint = "You have a rough solid draw — price matters a lot."
        case .weak:
            drawHint = "Some draw — only continue with a decent price."
        case .none:
            drawHint = "No notable draw — lean on hand strength and pot odds."
        }

        let pct = Int((potOdds * 100).rounded())
        let cautionHint = coachingConcept.caution.map { " \($0)" } ?? ""
        return "Training heuristic: \(textureHint) \(drawHint) Hand role is \(coachingConcept.handRole.title.lowercased()) and the theme is \(coachingConcept.decisionTheme.title.lowercased()). With a \(handStrength.title) proxy and about \(pct)% pot odds, the simple model leans toward \(actionWord).\(cautionHint)"
    }

    private func isMediumOrStronger(_ tier: HandStrengthTier) -> Bool {
        switch tier {
        case .weak:
            return false
        case .medium, .strong, .premium:
            return true
        }
    }

    private func evaluateBroadlyReasonable(
        userAction: ActionType?,
        recommendedAction: ActionType,
        spot: DecisionSpot,
        potOdds: Double,
        handStrength: HandStrengthTier,
        drawPotential: DrawPotential,
        boardTexture: BoardTextureProfile
    ) -> Bool {
        guard let userAction else {
            return false
        }

        if userAction == recommendedAction {
            return true
        }

        if userAction == .call, recommendedAction == .fold {
            if drawPotential == .solid, potOdds <= 0.34 {
                return true
            }
            if drawPotential == .weak, potOdds <= 0.20, handStrength == .medium {
                return true
            }
            if potOdds <= 0.20, isMediumOrStronger(handStrength) {
                return true
            }
            if spot.heroPosition.isLatePosition, handStrength == .medium, potOdds <= 0.28, boardTexture.category != .wet {
                return true
            }
        }

        if userAction == .fold, recommendedAction == .call {
            if handStrength == .weak, drawPotential == .none, potOdds >= 0.40 {
                return true
            }
        }

        if userAction == .check, recommendedAction == .call {
            if handStrength == .medium, spot.amountToCall == 0 {
                return true
            }
        }

        return false
    }

    private func buildReasoning(
        spot: DecisionSpot,
        handStrength: HandStrengthTier,
        potOdds: Double,
        recommendedAction: ActionType,
        boardTexture: BoardTextureProfile,
        drawPotential: DrawPotential,
        coachingConcept: CoachingConceptSnapshot,
        userAction: PlayerAction?
    ) -> String {
        let percentage = Int((potOdds * 100).rounded())
        var parts: [String] = []
        parts.append("\(spot.scenarioType.title) spot on \(spot.street.title).")

        if spot.communityCards.count >= 3 {
            parts.append("Board texture tag: \(boardTexture.summaryLine).")
        }

        parts.append(
            "Strength proxy is \(handStrength.rawValue); calling needs about \(percentage)% equity for pot-odds bookkeeping."
        )
        parts.append("Rough hand role: \(coachingConcept.handRole.title.lowercased()).")
        parts.append("Main decision theme: \(coachingConcept.decisionTheme.title.lowercased()).")

        if drawPotential != .none {
            parts.append("Draw bucket (rough): \(drawPotential.title.lowercased()).")
        }

        if spot.heroPosition.isLatePosition {
            parts.append("Position (\(spot.heroPosition.title)) slightly favors wider continues in this heuristic.")
        }

        if !coachingConcept.planHint.isEmpty {
            parts.append("Plan hint: \(coachingConcept.planHint)")
        }

        let base = parts.joined(separator: " ")

        guard let userAction else {
            return "\(base) Simple recommendation: \(recommendedAction.title) — training heuristic only."
        }

        if userAction.type == recommendedAction {
            return "\(base) Your action matches the current rough recommendation."
        }

        return "\(base) The heuristic prefers \(recommendedAction.title) over \(userAction.type.title) here — not an exact solver line."
    }

    private func buildEducationalNote(
        spot: DecisionSpot,
        handStrength: HandStrengthTier,
        potOdds: Double,
        recommendedAction: ActionType,
        boardTexture: BoardTextureProfile,
        drawPotential: DrawPotential,
        coachingConcept: CoachingConceptSnapshot
    ) -> String {
        if !coachingConcept.planHint.isEmpty {
            let cautionSuffix = coachingConcept.caution.map { " \($0)" } ?? ""
            switch coachingConcept.decisionTheme {
            case .bluffCatchDiscipline:
                return "This spot is framed as bluff-catch discipline: \(coachingConcept.planHint)\(cautionSuffix)"
            case .disciplinedRelease:
                return "This spot is mostly about disciplined release: \(coachingConcept.planHint)\(cautionSuffix)"
            case .valuePressure, .leveragePressure, .priceDrivenContinue, .potControl, .preflopDefense:
                break
            }
        }

        switch spot.scenarioType {
        case .bluffCatch:
            return "Bluff-catching is about whether the price and blocker story justify a call — this app only gives a crude pot-odds + strength proxy."
        case .cBetDecision:
            return "C-bet spots mix fold equity and hand strength; the texture tag (\(boardTexture.category.title.lowercased())) is a rough reminder, not a full solver."
        case .preflopFacingRaise:
            return "Preflop facing a raise: broadway strength and position nudge the simple model — not exact ranges."
        case .facingBet, .valueBet:
            break
        }

        if boardTexture.category == .wet, handStrength != .premium {
            return "Wet or coordinated boards hit more hands — the training heuristic leans cautious without a premium bucket."
        }

        if recommendedAction == .call, potOdds <= 0.30 {
            return "Pot odds look reasonable in this toy model — still verify with your own reads; this is not exact EV."
        }

        if recommendedAction == .check, handStrength == .medium {
            return "Medium strength often prefers pot control on dicey textures — a teaching simplification, not GTO."
        }

        if drawPotential == .solid {
            return "A rough solid draw can justify continuing when the price is right — always heuristic, not precise equity."
        }

        if recommendedAction == .raise {
            return "The model treats this bucket as strong enough to take the betting lead when raises are legal."
        }

        return "Use all feedback as a training heuristic — not solver output or exact optimal play."
    }
}
