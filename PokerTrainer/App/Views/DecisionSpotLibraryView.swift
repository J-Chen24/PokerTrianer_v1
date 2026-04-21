import SwiftUI

struct DecisionSpotLibraryView: View {
    @StateObject var viewModel: DecisionSpotLibraryViewModel

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Custom spots stay on this device. Training and simulation can include built-in spots, custom spots, or both.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                if viewModel.spots.isEmpty {
                    Section("Custom Spots") {
                        Text("No custom spots saved yet.")
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Section("Custom Spots") {
                        ForEach(viewModel.spots) { spot in
                            NavigationLink {
                                DecisionSpotEditorView(
                                    viewModel: viewModel.makeEditorViewModel(for: spot)
                                )
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(spot.summaryTitle)
                                    Text(spot.summarySubtitle)
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .onDelete(perform: viewModel.deleteSpots)
                    }
                }

                if let errorMessage = viewModel.errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Spot Library")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink("New") {
                        DecisionSpotEditorView(
                            viewModel: viewModel.makeCreateViewModel()
                        )
                    }
                }
            }
            .onAppear {
                viewModel.loadSpots()
            }
        }
    }
}

#Preview {
    DecisionSpotLibraryView(viewModel: DecisionSpotLibraryViewModel())
}
