import SwiftUI

struct SimulationView: View {
    @ObservedObject var viewModel: SimulationViewModel
    @State private var showingSavePresetSheet = false
    @State private var showingLoadPresetSheet = false
    @State private var presetName: String = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Spot-Based Simulation")
                        .font(.title2)
                        .fontWeight(.semibold)

                    configSection

                    HStack {
                        Button("Run Simulation") {
                            viewModel.runSimulation()
                        }
                        .buttonStyle(.borderedProminent)

                        Spacer()

                        Button("Save Preset") {
                            presetName = ""
                            showingSavePresetSheet = true
                        }
                        .buttonStyle(.bordered)

                        Button("Load Preset") {
                            showingLoadPresetSheet = true
                        }
                        .buttonStyle(.bordered)
                        .disabled(viewModel.availablePresets.isEmpty)
                    }

                    if let statusMessage = viewModel.statusMessage {
                        Text(statusMessage)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                    if let loadErrorMessage = viewModel.loadErrorMessage {
                        Text(loadErrorMessage)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }

                    if let result = viewModel.result {
                        SimulationResultView(result: result)

                        if viewModel.lastSavedRecord != nil {
                            Text("Saved to benchmark history.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Simulation")
            .onAppear {
                viewModel.loadContent()
            }
            .sheet(isPresented: $showingSavePresetSheet) {
                savePresetSheet
            }
            .sheet(isPresented: $showingLoadPresetSheet) {
                loadPresetSheet
            }
        }
    }

    private var configSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Configuration")
                .font(.headline)

            Picker("Strategy A", selection: $viewModel.strategyA) {
                ForEach(viewModel.availableProfiles, id: \.self) { profile in
                    Text("\(profile.title) (\(profile.sourceLabel))").tag(profile)
                }
            }

            Picker("Strategy B", selection: $viewModel.strategyB) {
                ForEach(viewModel.availableProfiles, id: \.self) { profile in
                    Text("\(profile.title) (\(profile.sourceLabel))").tag(profile)
                }
            }

            Stepper("Sample size: \(viewModel.sampleSize)", value: $viewModel.sampleSize, in: 1...250)

            Picker("Spot Pack", selection: $viewModel.selectedPackID) {
                Text("None").tag(UUID?.none)
                ForEach(viewModel.availablePacks) { pack in
                    Text("\(pack.name) (\(pack.spotCount))").tag(Optional(pack.id))
                }
            }

            Picker("Spot Source", selection: $viewModel.selectedSourceFilter) {
                ForEach(SpotSourceFilter.simulationCases, id: \.self) { filter in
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

            Picker("Scenario", selection: $viewModel.selectedScenarioFilter) {
                ForEach(ScenarioFilter.allCases, id: \.self) { filter in
                    Text(filter.title).tag(filter)
                }
            }

            Text("Simulation remains a heuristic proxy over the current local spot library, not solver output.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var savePresetSheet: some View {
        NavigationStack {
            Form {
                Section("Save Preset") {
                    TextField("Name", text: $presetName)
                }
            }
            .navigationTitle("Save Preset")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showingSavePresetSheet = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        viewModel.savePreset(name: presetName)
                        showingSavePresetSheet = false
                    }
                    .disabled(presetName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private var loadPresetSheet: some View {
        NavigationStack {
            List {
                if viewModel.availablePresets.isEmpty {
                    Text("No presets saved yet.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(viewModel.availablePresets) { preset in
                        Button {
                            viewModel.apply(preset: preset)
                            showingLoadPresetSheet = false
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(preset.name)
                                Text("A: \(preset.strategyA.displayName) • B: \(preset.strategyB.displayName) • n=\(preset.sampleSize)")
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .navigationTitle("Load Preset")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showingLoadPresetSheet = false }
                }
            }
        }
    }
}

#Preview {
    SimulationView(viewModel: SimulationViewModel())
}
