import SwiftUI

struct DecisionSpotEditorView: View {
    @StateObject var viewModel: DecisionSpotEditorViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Form {
            Section("Spot") {
                Picker("Street", selection: $viewModel.street) {
                    ForEach(Street.allCases, id: \.self) { street in
                        Text(street.title).tag(street)
                    }
                }

                Picker("Scenario", selection: $viewModel.scenarioType) {
                    ForEach(SpotScenarioType.allCases, id: \.self) { scenario in
                        Text(scenario.title).tag(scenario)
                    }
                }

                Picker("Difficulty", selection: $viewModel.difficulty) {
                    ForEach(SpotDifficulty.allCases, id: \.self) { difficulty in
                        Text(difficulty.title).tag(difficulty)
                    }
                }

                Picker("Hero Position", selection: $viewModel.heroPosition) {
                    ForEach(Position.allCases, id: \.self) { position in
                        Text(position.title).tag(position)
                    }
                }

                LabeledContent("Source", value: viewModel.sourceTitle)
            }

            Section("Hero Cards") {
                ForEach(Array(viewModel.heroCards.indices), id: \.self) { index in
                    cardRow(
                        title: "Hero Card \(index + 1)",
                        card: $viewModel.heroCards[index]
                    )
                }
            }

            Section("Board") {
                if viewModel.boardCardCount == 0 {
                    Text("Preflop spots do not use community cards.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(0..<viewModel.boardCardCount, id: \.self) { index in
                        cardRow(
                            title: "Board Card \(index + 1)",
                            card: $viewModel.boardCards[index]
                        )
                    }
                }
            }

            Section("Betting") {
                TextField("Pot Size", text: $viewModel.potSizeText)
                    .keyboardType(.numberPad)
                TextField("Effective Stack", text: $viewModel.effectiveStackText)
                    .keyboardType(.numberPad)
                TextField("Amount to Call", text: $viewModel.amountToCallText)
                    .keyboardType(.numberPad)
                TextField("Minimum Raise Total", text: $viewModel.minimumRaiseTotalText)
                    .keyboardType(.numberPad)
            }

            if !viewModel.validationMessages.isEmpty {
                Section("Validation") {
                    ForEach(Array(viewModel.validationMessages.enumerated()), id: \.offset) { _, message in
                        Text(message)
                            .foregroundStyle(.red)
                    }
                }
            }
        }
        .navigationTitle(viewModel.screenTitle)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Save") {
                    if viewModel.save() {
                        dismiss()
                    }
                }
            }
        }
    }

    private func cardRow(title: String, card: Binding<EditableCard>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
            HStack {
                Picker("Rank", selection: card.rank) {
                    ForEach(Rank.allCases.sorted(by: >), id: \.self) { rank in
                        Text(rank.shortName).tag(rank)
                    }
                }

                Picker("Suit", selection: card.suit) {
                    ForEach(Suit.allCases, id: \.self) { suit in
                        Text(suit.symbol).tag(suit)
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        DecisionSpotEditorView(viewModel: DecisionSpotEditorViewModel())
    }
}
