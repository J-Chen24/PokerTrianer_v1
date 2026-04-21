import Foundation

enum SampleSpotLibrary {
    static let spots: [DecisionSpot] = [
        DecisionSpot(
            id: stableID("00000001"),
            heroCards: [
                Card(rank: .ace, suit: .spades),
                Card(rank: .queen, suit: .hearts)
            ],
            communityCards: [],
            potSize: 15,
            effectiveStack: 180,
            heroPosition: .button,
            street: .preflop,
            scenarioType: .preflopFacingRaise,
            difficulty: .easy,
            amountToCall: 9,
            minimumRaiseTotal: 24
        ),
        DecisionSpot(
            id: stableID("00000002"),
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
        ),
        DecisionSpot(
            id: stableID("00000003"),
            heroCards: [
                Card(rank: .jack, suit: .hearts),
                Card(rank: .ten, suit: .hearts)
            ],
            communityCards: [
                Card(rank: .queen, suit: .hearts),
                Card(rank: .nine, suit: .clubs),
                Card(rank: .three, suit: .spades),
                Card(rank: .two, suit: .hearts)
            ],
            potSize: 96,
            effectiveStack: 120,
            heroPosition: .cutoff,
            street: .turn,
            scenarioType: .facingBet,
            difficulty: .medium,
            amountToCall: 42,
            minimumRaiseTotal: 110
        ),
        DecisionSpot(
            id: stableID("00000004"),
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
            amountToCall: 48,
            minimumRaiseTotal: nil
        ),
        DecisionSpot(
            id: stableID("00000005"),
            heroCards: [
                Card(rank: .ace, suit: .diamonds),
                Card(rank: .jack, suit: .diamonds)
            ],
            communityCards: [
                Card(rank: .jack, suit: .clubs),
                Card(rank: .six, suit: .diamonds),
                Card(rank: .three, suit: .hearts),
                Card(rank: .three, suit: .diamonds)
            ],
            potSize: 112,
            effectiveStack: 150,
            heroPosition: .button,
            street: .turn,
            scenarioType: .valueBet,
            difficulty: .medium,
            amountToCall: 0,
            minimumRaiseTotal: 36
        ),
        DecisionSpot(
            id: stableID("00000006"),
            heroCards: [
                Card(rank: .queen, suit: .spades),
                Card(rank: .ten, suit: .spades)
            ],
            communityCards: [
                Card(rank: .ace, suit: .clubs),
                Card(rank: .eight, suit: .spades),
                Card(rank: .two, suit: .clubs),
                Card(rank: .two, suit: .spades),
                Card(rank: .seven, suit: .hearts)
            ],
            potSize: 150,
            effectiveStack: 180,
            heroPosition: .cutoff,
            street: .river,
            scenarioType: .bluffCatch,
            difficulty: .medium,
            amountToCall: 36,
            minimumRaiseTotal: nil
        )
    ]

    /// Returns a deterministic UUID for a built-in spot slot so spot packs
    /// can reference these spots persistently across launches.
    private static func stableID(_ suffix: String) -> UUID {
        UUID(uuidString: "00000000-0000-0000-0000-0000\(suffix)") ?? UUID()
    }
}
