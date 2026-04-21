import Testing
@testable import PokerTrainer

struct DecisionSpotValidatorTests {
    @Test
    func validatorRejectsDuplicateCardsAndStreetBoardMismatch() {
        let validator = DecisionSpotValidator()
        let invalidSpot = DecisionSpot(
            heroCards: [
                Card(rank: .ace, suit: .spades),
                Card(rank: .ace, suit: .spades)
            ],
            communityCards: [
                Card(rank: .queen, suit: .clubs),
                Card(rank: .seven, suit: .diamonds),
                Card(rank: .two, suit: .hearts)
            ],
            potSize: 40,
            effectiveStack: 100,
            heroPosition: .button,
            street: .turn,
            scenarioType: .cBetDecision,
            difficulty: .easy,
            source: .custom,
            amountToCall: 10,
            minimumRaiseTotal: 30
        )

        let issues = validator.validate(invalidSpot)

        #expect(issues.contains(where: { $0.id == "duplicate-cards" }))
        #expect(issues.contains(where: { $0.id == "board-count" }))
    }

    @Test
    func validatorRejectsInvalidBetSizingRelationships() {
        let validator = DecisionSpotValidator()
        let invalidSpot = DecisionSpot(
            heroCards: [
                Card(rank: .king, suit: .spades),
                Card(rank: .queen, suit: .spades)
            ],
            communityCards: [],
            potSize: 20,
            effectiveStack: 40,
            heroPosition: .button,
            street: .preflop,
            scenarioType: .preflopFacingRaise,
            difficulty: .medium,
            source: .custom,
            amountToCall: 45,
            minimumRaiseTotal: 30
        )

        let issues = validator.validate(invalidSpot)

        #expect(issues.contains(where: { $0.id == "amount-to-call-stack" }))
        #expect(issues.contains(where: { $0.id == "minimum-raise-call-relationship" }))
    }
}
