import SwiftUI

struct TrainingView: View {
    @ObservedObject var viewModel: TrainingViewModel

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
            .onAppear {
                viewModel.reloadSpots()
            }
        }
    }

    private var filterSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Filters")
                .font(.headline)

            Picker("Source", selection: $viewModel.selectedSourceFilter) {
                ForEach(SpotSourceFilter.allCases, id: \.self) { filter in
                    Text(filter.title).tag(filter)
                }
            }
            .pickerStyle(.segmented)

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

            if let loadErrorMessage = viewModel.loadErrorMessage {
                Text(loadErrorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var spotSummary: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Spot")
                .font(.headline)

            if let spot = viewModel.spot {
                Text("Hero: \(cardList(spot.heroCards))")
                Text("Board: \(cardList(spot.communityCards))")
                Text("Street: \(spot.street.title)")
                Text("Scenario: \(spot.scenarioType.title)")
                Text("Difficulty: \(spot.difficulty.title)")
                Text("Source: \(spot.source.title)")
                Text("Position: \(spot.heroPosition.title)")
                Text("Pot: \(spot.potSize)")
                Text("Effective stack: \(spot.effectiveStack)")
                Text("To call: \(spot.amountToCall)")
            } else {
                Text(viewModel.emptyStateMessage ?? "No spot selected.")
                    .foregroundStyle(.secondary)
            }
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

            if let spot = viewModel.spot, let feedback = viewModel.feedback {
                detailRow(label: "Your action", value: viewModel.selectedAction.map(actionSummary(for:)) ?? "-")
                detailRow(label: "Recommendation", value: feedback.recommendedAction.title)
                detailRow(label: "Strength of suggestion (heuristic)", value: feedback.recommendationConfidence.displayLabel)
                detailRow(label: "Pot odds", value: "\(Int((feedback.potOdds * 100).rounded()))%")
                detailRow(label: "Strength proxy", value: feedback.handStrength.title)
                detailRow(label: "Hand role (rough)", value: feedback.coachingConcept.handRole.title)
                detailRow(label: "Decision theme (rough)", value: feedback.coachingConcept.decisionTheme.title)
                if spot.communityCards.count >= 3 {
                    detailRow(label: "Board texture (rough)", value: feedback.boardTexture.summaryLine)
                }
                detailRow(label: "Draw (rough)", value: feedback.drawPotential.title)
                detailRow(
                    label: "Broadly reasonable",
                    value: feedback.isBroadlyReasonable ? "Yes" : "No"
                )
                if !feedback.coachingSummary.isEmpty {
                    Text("Coaching summary")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Text(feedback.coachingSummary)
                        .font(.body)
                }
                if !feedback.coachingConcept.planHint.isEmpty {
                    Text("Plan hint")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Text(feedback.coachingConcept.planHint)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
                if let caution = feedback.coachingConcept.caution {
                    Text("Caution")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Text(caution)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
                if !feedback.keyReasons.isEmpty {
                    Text("Main reasons")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(Array(feedback.keyReasons.enumerated()), id: \.offset) { _, reason in
                            Text("• \(reason)")
                                .font(.body)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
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
            } else if viewModel.spot == nil {
                Text("Adjust the filters or add a custom spot to start a session.")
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
