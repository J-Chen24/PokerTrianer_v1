import SwiftUI

struct TrainingView: View {
    @StateObject var viewModel: TrainingViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Texas Hold'em Trainer")
                        .font(.title2)
                        .fontWeight(.semibold)

                    sessionSummary
                    spotSummary
                    actionButtons
                    feedbackSection
                    nextSpotButton
                }
                .padding()
            }
            .navigationTitle("Training")
        }
    }

    private var sessionSummary: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Session")
                .font(.headline)

            Text("Spot \(viewModel.sessionState.currentSpotNumber) of \(viewModel.sessionState.totalSpots)")
            Text("Completed: \(viewModel.sessionState.completedSpotCount)")
            Text("Reasonable decisions: \(viewModel.sessionState.reasonableDecisionCount)")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var spotSummary: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Spot")
                .font(.headline)

            Text("Hero: \(cardList(viewModel.spot.heroCards))")
            Text("Board: \(cardList(viewModel.spot.communityCards))")
            Text("Street: \(viewModel.spot.street.title)")
            Text("Position: \(viewModel.spot.heroPosition.title)")
            Text("Pot: \(viewModel.spot.potSize)")
            Text("Effective stack: \(viewModel.spot.effectiveStack)")
            Text("To call: \(viewModel.spot.amountToCall)")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var actionButtons: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Actions")
                .font(.headline)

            HStack {
                actionButton(.fold, enabled: viewModel.legalActions.canFold && viewModel.feedback == nil)
                actionButton(.check, enabled: viewModel.legalActions.canCheck && viewModel.feedback == nil)
                actionButton(.call, enabled: viewModel.legalActions.canCall && viewModel.feedback == nil)
                actionButton(.raise, enabled: viewModel.legalActions.canRaise && viewModel.feedback == nil)
            }

            if let validationMessage = viewModel.validationMessage {
                Text(validationMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        }
    }

    private var feedbackSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Feedback")
                .font(.headline)

            if let feedback = viewModel.feedback {
                detailRow(label: "Your action", value: viewModel.selectedAction?.type.title ?? "-")
                detailRow(label: "Recommendation", value: feedback.recommendedAction.title)
                detailRow(label: "Pot odds", value: "\(Int((feedback.potOdds * 100).rounded()))%")
                detailRow(label: "Strength proxy", value: feedback.handStrength.title)
                Text("Explanation")
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(feedback.reasoning)
                    .font(.body)
                    .foregroundStyle(.secondary)
            } else {
                Text("Choose an action to see the heuristic analysis.")
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var nextSpotButton: some View {
        Button("Next Spot") {
            viewModel.loadNextSpot()
        }
        .buttonStyle(.bordered)
        .disabled(!viewModel.canMoveToNextSpot)
    }

    private func actionButton(_ action: ActionType, enabled: Bool) -> some View {
        Button(action.title) {
            viewModel.submit(actionType: action)
        }
        .buttonStyle(.borderedProminent)
        .disabled(!enabled)
    }

    private func cardList(_ cards: [Card]) -> String {
        if cards.isEmpty {
            return "-"
        }

        return cards.map(\.displayText).joined(separator: " ")
    }

    private func detailRow(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
        }
    }
}

#Preview {
    TrainingView(viewModel: TrainingViewModel())
}
