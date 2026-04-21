import SwiftUI

struct StrategyProfileEditorView: View {
    @StateObject var viewModel: StrategyProfileEditorViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Form {
            Section("Profile") {
                TextField("Name", text: $viewModel.name)
            }

            Section("Parameters") {
                sliderRow(
                    title: "Preflop Tightness",
                    value: $viewModel.preflopTightness
                )
                sliderRow(
                    title: "Flop Aggression",
                    value: $viewModel.flopAggression
                )
                sliderRow(
                    title: "Turn Aggression",
                    value: $viewModel.turnAggression
                )
                sliderRow(
                    title: "River Aggression",
                    value: $viewModel.riverAggression
                )
                sliderRow(
                    title: "Bluff Tendency",
                    value: $viewModel.bluffTendency
                )
                sliderRow(
                    title: "Call-Down Tendency",
                    value: $viewModel.callDownTendency
                )
                sliderRow(
                    title: "Wet-Board Caution",
                    value: $viewModel.wetBoardCaution
                )
                sliderRow(
                    title: "Bluff-Catch Tendency",
                    value: $viewModel.bluffCatchTendency
                )

                Picker("Raise Sizing Style", selection: $viewModel.raiseSizingStyle) {
                    ForEach(RaiseSizingStyle.allCases, id: \.self) { style in
                        Text(style.title).tag(style)
                    }
                }

                Text(viewModel.raiseSizingStyle.shortDescription)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            if let errorMessage = viewModel.errorMessage {
                Section {
                    Text(errorMessage)
                        .foregroundStyle(.red)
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

    private func sliderRow(title: String, value: Binding<Double>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                Spacer()
                Text("\(Int((value.wrappedValue * 100).rounded()))")
                    .foregroundStyle(.secondary)
            }

            Slider(value: value, in: 0...1)
        }
    }
}

#Preview {
    NavigationStack {
        StrategyProfileEditorView(viewModel: StrategyProfileEditorViewModel())
    }
}
