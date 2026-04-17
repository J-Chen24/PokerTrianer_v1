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

                    filterSection
                    sessionSummary
                    spotSummary
                    actionButtons
                    feedbackSection
                    nextSpotButton
                    summarySection
                }
                .padding()
            }
            .navigationTitle("Training")
        }
    }

    private var filterSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Filters")
                .font(.headline)

            Picker("Street", selection: $viewModel.selectedStreetFilter) {
                ForEach(StreetFilter.allCases, id: \.self) { filter in
                    Text(filter.title).tag(filter)
                }
            }
            .pickerStyle(.segmented)

            Picker("Difficulty", selection: $viewModel.selectedDifficultyFilter) {
                ForEach(DifficultyFilter.allCases, id: \.self) { filter in
                    Text(filter.title).tag(filter)
                }
            }
            .pickerStyle(.segmented)

            Button("Apply Filters") {
                viewModel.applyFilters()
            }
            .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var sessionSummary: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Session")
                .font(.headline)

            Text("Spot \(viewModel.sessionState.currentSpotNumber) of \(viewModel.sessionState.totalSpots)")
            Text("Completed: \(viewModel.sessionState.completedSpotCount)")
            Text("Reasonable decisions: \(viewModel.sessionState.reasonableDecisionCount)")
                .foregroundStyle(.secondary)

            if viewModel.hasActiveFilters {
                Text("Training with active spot filters.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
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
            Text("Scenario: \(viewModel.spot.scenarioType.title)")
            Text("Difficulty: \(viewModel.spot.difficulty.title)")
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
                detailRow(label: "Your action", value: viewModel.selectedAction.map(actionSummary(for:)) ?? "-")
                detailRow(label: "Recommendation", value: feedback.recommendedAction.title)
                detailRow(label: "Pot odds", value: "\(Int((feedback.potOdds * 100).rounded()))%")
                detailRow(label: "Strength proxy", value: feedback.handStrength.title)
                detailRow(
                    label: "Broadly reasonable",
                    value: feedback.isBroadlyReasonable ? "Yes" : "No"
                )
                Text("Educational note")
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(feedback.educationalNote)
                    .font(.body)
                    .foregroundStyle(.secondary)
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

    private var summarySection: some View {
        Group {
            if let summary = viewModel.sessionSummary {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Session Summary")
                        .font(.headline)
                    Text("Completed spots: \(summary.completedSpotCount)")
                    Text("Broadly reasonable decisions: \(summary.reasonableDecisionCount)")
                    ForEach(summary.streetPerformance, id: \.street) { performance in
                        Text("\(performance.street.title): \(performance.reasonableCount)/\(performance.completedCount) reasonable")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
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

    private func actionSummary(for action: PlayerAction) -> String {
        switch action.type {
        case .fold, .check:
            return action.type.title
        case .call, .raise:
            return "\(action.type.title) \(action.amount)"
        }
    }
}

#Preview {
    TrainingView(viewModel: TrainingViewModel())
}
