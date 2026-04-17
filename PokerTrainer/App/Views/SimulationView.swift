import SwiftUI

struct SimulationView: View {
    @StateObject var viewModel: SimulationViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Spot-Based Simulation")
                        .font(.title2)
                        .fontWeight(.semibold)

                    configSection

                    Button("Run Simulation") {
                        viewModel.runSimulation()
                    }
                    .buttonStyle(.borderedProminent)

                    if let result = viewModel.result {
                        SimulationResultView(result: result)
                    }
                }
                .padding()
            }
            .navigationTitle("Simulation")
        }
    }

    private var configSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Configuration")
                .font(.headline)

            Picker("Strategy A", selection: $viewModel.strategyA) {
                ForEach(StrategyProfile.allCases, id: \.self) { profile in
                    Text(profile.title).tag(profile)
                }
            }

            Picker("Strategy B", selection: $viewModel.strategyB) {
                ForEach(StrategyProfile.allCases, id: \.self) { profile in
                    Text(profile.title).tag(profile)
                }
            }

            Stepper("Sample size: \(viewModel.sampleSize)", value: $viewModel.sampleSize, in: 1...250)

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
                ForEach(SimulationScenarioFilter.allCases, id: \.self) { filter in
                    Text(filter.title).tag(filter)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    SimulationView(viewModel: SimulationViewModel())
}
