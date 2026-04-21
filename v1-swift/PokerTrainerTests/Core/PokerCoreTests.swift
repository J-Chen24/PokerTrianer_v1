import Testing
@testable import PokerTrainer

struct PokerCoreTests {
    @Test
    func potOddsUsesCallDividedByFinalPot() {
        let calculator = PotOddsCalculator()

        let result = calculator.calculate(amountToCall: 40, potSize: 120)

        #expect(result == 0.25)
    }

    @Test
    func validatorAllowsCheckWhenNothingToCall() throws {
        let spot = DecisionSpot(
            heroCards: [
                Card(rank: .ace, suit: .spades),
                Card(rank: .king, suit: .spades)
            ],
            communityCards: [],
            potSize: 30,
            effectiveStack: 200,
            heroPosition: .button,
            street: .preflop,
            scenarioType: .preflopFacingRaise,
            difficulty: .easy,
            amountToCall: 0,
            minimumRaiseTotal: 20
        )
        let validator = ActionValidator()

        let legalActions = validator.legalActions(for: spot)

        #expect(legalActions.canCheck)
        try validator.validate(.check, for: spot)
    }

    @Test
    func validatorRejectsRaiseBelowMinimum() {
        let spot = DecisionSpot(
            heroCards: [
                Card(rank: .queen, suit: .spades),
                Card(rank: .queen, suit: .hearts)
            ],
            communityCards: [
                Card(rank: .two, suit: .clubs),
                Card(rank: .seven, suit: .diamonds),
                Card(rank: .jack, suit: .spades)
            ],
            potSize: 100,
            effectiveStack: 300,
            heroPosition: .cutoff,
            street: .flop,
            scenarioType: .facingBet,
            difficulty: .medium,
            amountToCall: 25,
            minimumRaiseTotal: 80
        )
        let validator = ActionValidator()

        #expect(throws: ActionValidationError.invalidRaiseAmount) {
            try validator.validate(PlayerAction(type: .raise, amount: 60), for: spot)
        }
    }

    @Test
    func advicePrefersRaiseWithPremiumHandAndRaiseAvailable() {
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

        #expect(feedback.handStrength == .premium)
        #expect(feedback.recommendedAction == .raise)
        #expect(!feedback.educationalNote.isEmpty)
    }
}
