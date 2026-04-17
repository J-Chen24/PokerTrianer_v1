import Foundation

enum SampleSpotLibrary {
    static let spots: [DecisionSpot] = [
        DecisionSpot(
            heroCards: [
                Card(rank: .ace, suit: .spades),
                Card(rank: .queen, suit: .hearts)
            ],
            communityCards: [],
            potSize: 15,
            effectiveStack: 180,
            heroPosition: .button,
            street: .preflop,
            amountToCall: 9,
            minimumRaiseTotal: 24
        ),
        DecisionSpot(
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
            amountToCall: 18,
            minimumRaiseTotal: 54
        ),
        DecisionSpot(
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
            amountToCall: 42,
            minimumRaiseTotal: 110
        ),
        DecisionSpot(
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
            amountToCall: 48,
            minimumRaiseTotal: nil
        )
    ]
}
