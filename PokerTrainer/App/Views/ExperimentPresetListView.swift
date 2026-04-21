import SwiftUI

struct ExperimentPresetListView: View {
    @StateObject var viewModel: ExperimentPresetViewModel

    var body: some View {
        List {
            Section {
                Text("Presets store a simulation setup so you can replay it later. Load a preset from the Simulation screen.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            if viewModel.presets.isEmpty {
                Section("Presets") {
                    Text("No presets saved yet.")
                        .foregroundStyle(.secondary)
                }
            } else {
                Section("Presets") {
                    ForEach(viewModel.presets) { preset in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(preset.name)
                            Text(subtitle(for: preset))
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .onDelete(perform: viewModel.deletePresets)
                }
            }

            if let errorMessage = viewModel.errorMessage {
                Section {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }
        }
        .navigationTitle("Presets")
        .onAppear {
            viewModel.loadPresets()
        }
    }

    private func subtitle(for preset: ExperimentPreset) -> String {
        let parts: [String] = [
            "A: \(preset.strategyA.displayName)",
            "B: \(preset.strategyB.displayName)",
            "n=\(preset.sampleSize)",
            "src=\(preset.sourceFilter.title)",
            preset.spotPackID != nil ? "pack" : "no pack"
        ]
        return parts.joined(separator: " • ")
    }
}

#Preview {
    NavigationStack {
        ExperimentPresetListView(viewModel: ExperimentPresetViewModel())
    }
}
