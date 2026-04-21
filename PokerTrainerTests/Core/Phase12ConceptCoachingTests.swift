import Foundation
import Testing
@testable import PokerTrainer

struct Phase12ConceptCoachingTests {
    @Test
    func premiumPreflopSpotGetsValuePressureConcept() {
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

        let feedback = AdviceEngine().feedback(for: spot)

        #expect(feedback.coachingConcept.handRole == .premiumValue)
        #expect(feedback.coachingConcept.decisionTheme == .valuePressure)
        #expect(!feedback.coachingConcept.planHint.isEmpty)
    }

    @Test
    func riverBluffCatchGetsBluffCatchConcept() {
        let spot = DecisionSpot(
            heroCards: [
                Card(rank: .ace, suit: .clubs),
                Card(rank: .nine, suit: .spades)
            ],
            communityCards: [
                Card(rank: .king, suit: .diamonds),
                Card(rank: .nine, suit: .diamonds),
                Card(rank: .five, suit: .clubs),
                Card(rank: .five, suit: .hearts),
                Card(rank: .two, suit: .spades)
            ],
            potSize: 140,
            effectiveStack: 210,
            heroPosition: .bigBlind,
            street: .river,
            scenarioType: .bluffCatch,
            difficulty: .hard,
            amountToCall: 64,
            minimumRaiseTotal: nil
        )

        let feedback = AdviceEngine().feedback(for: spot)

        #expect(feedback.coachingConcept.handRole == .bluffCatcher)
        #expect(feedback.coachingConcept.decisionTheme == .bluffCatchDiscipline)
        #expect(feedback.coachingConcept.caution != nil)
    }

    @Test
    func drawDrivenContinueGetsPriceDrivenTheme() {
        let spot = DecisionSpot(
            heroCards: [
                Card(rank: .ace, suit: .hearts),
                Card(rank: .five, suit: .hearts)
            ],
            communityCards: [
                Card(rank: .queen, suit: .hearts),
                Card(rank: .nine, suit: .clubs),
                Card(rank: .three, suit: .hearts),
                Card(rank: .two, suit: .spades)
            ],
            potSize: 90,
            effectiveStack: 130,
            heroPosition: .button,
            street: .turn,
            scenarioType: .facingBet,
            difficulty: .medium,
            amountToCall: 22,
            minimumRaiseTotal: 70
        )

        let feedback = AdviceEngine().feedback(for: spot)

        #expect(feedback.coachingConcept.handRole == .drawDrivenContinue)
        #expect(feedback.coachingConcept.decisionTheme == .priceDrivenContinue)
        #expect(feedback.recommendedAction == .call)
    }
}
