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

                    spotSummary
                    actionButtons
                    feedbackSection
                }
                .padding()
            }
            .navigationTitle("Training")
        }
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
                actionButton(.fold, enabled: viewModel.legalActions.canFold)
                actionButton(.check, enabled: viewModel.legalActions.canCheck)
                actionButton(.call, enabled: viewModel.legalActions.canCall)
                actionButton(.raise, enabled: viewModel.legalActions.canRaise)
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
                Text("Pot odds: \(Int((feedback.potOdds * 100).rounded()))%")
                Text("Strength: \(feedback.handStrength.title)")
                Text("Recommendation: \(feedback.recommendedAction.title)")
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
}

#Preview {
    TrainingView(viewModel: TrainingViewModel())
}
