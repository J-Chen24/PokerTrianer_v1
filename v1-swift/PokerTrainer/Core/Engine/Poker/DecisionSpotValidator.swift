import Foundation

struct DecisionSpotValidationIssue: Identifiable, Equatable {
    let id: String
    let message: String

    init(id: String, message: String) {
        self.id = id
        self.message = message
    }
}

struct DecisionSpotValidator {
    func validate(_ spot: DecisionSpot) -> [DecisionSpotValidationIssue] {
        var issues: [DecisionSpotValidationIssue] = []

        if spot.heroCards.count != 2 {
            issues.append(
                DecisionSpotValidationIssue(
                    id: "hero-count",
                    message: "Hero hole cards must contain exactly two cards."
                )
            )
        }

        let expectedBoardCardCount = boardCardCount(for: spot.street)
        if spot.communityCards.count != expectedBoardCardCount {
            issues.append(
                DecisionSpotValidationIssue(
                    id: "board-count",
                    message: "\(spot.street.title) spots must contain exactly \(expectedBoardCardCount) community cards."
                )
            )
        }

        let allCards = spot.heroCards + spot.communityCards
        if Set(allCards).count != allCards.count {
            issues.append(
                DecisionSpotValidationIssue(
                    id: "duplicate-cards",
                    message: "Duplicate cards are not allowed."
                )
            )
        }

        if spot.potSize <= 0 {
            issues.append(
                DecisionSpotValidationIssue(
                    id: "pot-size",
                    message: "Pot size must be greater than zero."
                )
            )
        }

        if spot.effectiveStack <= 0 {
            issues.append(
                DecisionSpotValidationIssue(
                    id: "effective-stack",
                    message: "Effective stack must be greater than zero."
                )
            )
        }

        if spot.amountToCall < 0 {
            issues.append(
                DecisionSpotValidationIssue(
                    id: "amount-to-call-negative",
                    message: "Amount to call cannot be negative."
                )
            )
        } else if spot.amountToCall > spot.effectiveStack {
            issues.append(
                DecisionSpotValidationIssue(
                    id: "amount-to-call-stack",
                    message: "Amount to call cannot exceed the effective stack."
                )
            )
        }

        if let minimumRaiseTotal = spot.minimumRaiseTotal {
            if minimumRaiseTotal <= 0 {
                issues.append(
                    DecisionSpotValidationIssue(
                        id: "minimum-raise-positive",
                        message: "Minimum raise total must be greater than zero when present."
                    )
                )
            }

            if minimumRaiseTotal <= spot.amountToCall {
                issues.append(
                    DecisionSpotValidationIssue(
                        id: "minimum-raise-call-relationship",
                        message: "Minimum raise total must be greater than the amount to call."
                    )
                )
            }

            if minimumRaiseTotal > spot.effectiveStack {
                issues.append(
                    DecisionSpotValidationIssue(
                        id: "minimum-raise-stack",
                        message: "Minimum raise total cannot exceed the effective stack."
                    )
                )
            }

            if spot.amountToCall >= spot.effectiveStack {
                issues.append(
                    DecisionSpotValidationIssue(
                        id: "minimum-raise-no-chips-behind",
                        message: "Minimum raise total must be empty when there are no chips left to raise."
                    )
                )
            }
        }

        if spot.scenarioType == .preflopFacingRaise, spot.street != .preflop {
            issues.append(
                DecisionSpotValidationIssue(
                    id: "scenario-preflop-street",
                    message: "Preflop Facing Raise spots must use the preflop street."
                )
            )
        }

        if spot.street == .preflop, spot.scenarioType != .preflopFacingRaise {
            issues.append(
                DecisionSpotValidationIssue(
                    id: "street-preflop-scenario",
                    message: "Preflop spots must use the Preflop Facing Raise scenario."
                )
            )
        }

        return issues
    }

    func boardCardCount(for street: Street) -> Int {
        switch street {
        case .preflop:
            return 0
        case .flop:
            return 3
        case .turn:
            return 4
        case .river:
            return 5
        }
    }
}
