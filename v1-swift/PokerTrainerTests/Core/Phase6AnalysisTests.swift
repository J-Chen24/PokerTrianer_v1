import Foundation
import Testing
@testable import PokerTrainer

struct Phase6AnalysisTests {
    @Test
    func boardTextureClassifierDetectsMonotoneWet() {
        let classifier = BoardTextureClassifier()
        let board = [
            Card(rank: .nine, suit: .hearts),
            Card(rank: .seven, suit: .hearts),
            Card(rank: .two, suit: .hearts)
        ]

        let profile = classifier.profile(forBoard: board)

        #expect(profile.isMonotone)
        #expect(profile.category == .wet)
    }

    @Test
    func boardTextureClassifierRainbowDisconnectedTrendsDry() {
        let classifier = BoardTextureClassifier()
        let board = [
            Card(rank: .king, suit: .spades),
            Card(rank: .seven, suit: .diamonds),
            Card(rank: .two, suit: .clubs)
        ]

        let profile = classifier.profile(forBoard: board)

        #expect(!profile.isMonotone)
        #expect(profile.category == .dry)
    }

    @Test
    func boardTexturePreflopPlaceholderForShortBoard() {
        let classifier = BoardTextureClassifier()
        let profile = classifier.profile(forBoard: [
            Card(rank: .ace, suit: .spades),
            Card(rank: .king, suit: .hearts)
        ])

        #expect(profile.category == .preflop)
    }

    @Test
    func recommendationConfidenceHighForPremiumRaiseLine() {
        let spot = DecisionSpot(
            heroCards: [
                Card(rank: .ace, suit: .spades),
                Card(rank: .ace, suit: .hearts)
            ],
            communityCards: [],
            potSize: 30,
            effectiveStack: 200,
            heroPosition: .button,
            street: .preflop,
            scenarioType: .preflopFacingRaise,
            difficulty: .easy,
            amountToCall: 10,
            minimumRaiseTotal: 30
        )
        let engine = AdviceEngine()

        let feedback = engine.feedback(for: spot)

        #expect(feedback.recommendedAction == .raise)
        #expect(feedback.recommendationConfidence == .high)
        #expect(!feedback.keyReasons.isEmpty)
        #expect(!feedback.coachingSummary.isEmpty)
    }

    @Test
    func feedbackIncludesTextureAndReasonsOnFlop() {
        let spot = DecisionSpot(
            heroCards: [
                Card(rank: .king, suit: .spades),
                Card(rank: .queen, suit: .spades)
            ],
            communityCards: [
                Card(rank: .queen, suit: .clubs),
                Card(rank: .seven, suit: .spades),
                Card(rank: .two, suit: .diamonds)
            ],
            potSize: 55,
            effectiveStack: 160,
            heroPosition: .button,
            street: .flop,
            scenarioType: .cBetDecision,
            difficulty: .easy,
            amountToCall: 18,
            minimumRaiseTotal: 54
        )
        let engine = AdviceEngine()

        let feedback = engine.feedback(for: spot, action: PlayerAction(type: .call, amount: 18))

        #expect(feedback.boardTexture.category != .preflop)
        #expect(!feedback.boardTexture.summaryLine.isEmpty)
        #expect(!feedback.reasoning.isEmpty)
        #expect(!feedback.coachingSummary.isEmpty)
    }

    @Test
    func trainingFeedbackDecoderFillsDefaultsForLegacyPayload() throws {
        let json = """
        {
          "potOdds" : 0.25,
          "handStrength" : "medium",
          "recommendedAction" : "fold",
          "isBroadlyReasonable" : false,
          "educationalNote" : "Legacy note.",
          "reasoning" : "Legacy reasoning."
        }
        """.data(using: .utf8)!

        let decoded = try JSONDecoder().decode(TrainingFeedback.self, from: json)

        #expect(decoded.boardTexture == BoardTextureProfile.preflopDefault)
        #expect(decoded.drawPotential == DrawPotential.none)
        #expect(decoded.recommendationConfidence == RecommendationConfidence.moderate)
        #expect(decoded.keyReasons.isEmpty)
        #expect(decoded.coachingSummary.isEmpty)
        #expect(decoded.coachingConcept == CoachingConceptSnapshot.legacyDefault)
    }

    @Test
    func drawPotentialHandlesPairedBoardsWithoutCrashing() {
        let estimator = HandStrengthEstimator()
        let spot = DecisionSpot(
            heroCards: [
                Card(rank: .ace, suit: .spades),
                Card(rank: .ace, suit: .hearts)
            ],
            communityCards: [
                Card(rank: .ace, suit: .clubs),
                Card(rank: .king, suit: .diamonds),
                Card(rank: .king, suit: .spades)
            ],
            potSize: 40,
            effectiveStack: 120,
            heroPosition: .button,
            street: .flop,
            scenarioType: .cBetDecision,
            difficulty: .easy,
            amountToCall: 12,
            minimumRaiseTotal: 36
        )

        let draw = estimator.drawPotential(for: spot)

        #expect(draw == .none)
    }
}
