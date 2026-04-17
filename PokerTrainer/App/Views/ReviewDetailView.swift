import SwiftUI

struct ReviewDetailView: View {
    let entry: ReviewEntry

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                section("Spot") {
                    detailRow(label: "Hero", value: cardList(entry.spot.heroCards))
                    detailRow(label: "Board", value: cardList(entry.spot.communityCards))
                    detailRow(label: "Street", value: entry.spot.street.title)
                    detailRow(label: "Scenario", value: entry.spot.scenarioType.title)
                    detailRow(label: "Difficulty", value: entry.spot.difficulty.title)
                    detailRow(label: "Position", value: entry.spot.heroPosition.title)
                    detailRow(label: "Pot", value: "\(entry.spot.potSize)")
                    detailRow(label: "Effective stack", value: "\(entry.spot.effectiveStack)")
                    detailRow(label: "To call", value: "\(entry.spot.amountToCall)")
                }

                section("Decision") {
                    detailRow(label: "Selected action", value: entry.actionSummary)
                    detailRow(label: "Recommendation", value: entry.feedback.recommendedAction.title)
                    detailRow(label: "Pot odds", value: "\(Int((entry.feedback.potOdds * 100).rounded()))%")
                    detailRow(label: "Strength", value: entry.feedback.handStrength.title)
                    detailRow(label: "Broadly reasonable", value: entry.feedback.isBroadlyReasonable ? "Yes" : "No")
                    detailRow(label: "Saved", value: entry.timestamp.formatted(date: .abbreviated, time: .shortened))
                }

                section("Educational Note") {
                    Text(entry.feedback.educationalNote)
                        .foregroundStyle(.secondary)
                }

                section("Reasoning") {
                    Text(entry.feedback.reasoning)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .navigationTitle("Review Entry")
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)

            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func detailRow(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
        }
    }

    private func cardList(_ cards: [Card]) -> String {
        if cards.isEmpty {
            return "-"
        }

        return cards.map(\.displayText).joined(separator: " ")
    }
}

#Preview {
    ReviewDetailView(
        entry: ReviewEntry(
            spot: SampleSpotLibrary.spots[0],
            selectedAction: PlayerAction(type: .call, amount: 9),
            feedback: AdviceEngine().feedback(for: SampleSpotLibrary.spots[0], action: PlayerAction(type: .call, amount: 9))
        )
    )
}
