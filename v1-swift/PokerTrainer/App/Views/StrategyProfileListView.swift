import SwiftUI

struct StrategyProfileListView: View {
    @ObservedObject var viewModel: StrategyProfileListViewModel

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Custom heuristic profiles are local-only and feed the rule-based simulation agents. They do not represent solver output or trained models.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                if viewModel.profiles.isEmpty {
                    Section("Profiles") {
                        Text("No custom strategy profiles yet.")
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Section("Profiles") {
                        ForEach(viewModel.profiles) { profile in
                            NavigationLink {
                                StrategyProfileEditorView(
                                    viewModel: viewModel.makeEditorViewModel(for: profile)
                                )
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(profile.name)
                                    Text(profile.shortDescription)
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }

                if let errorMessage = viewModel.errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Strategy Profiles")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink("New") {
                        StrategyProfileEditorView(
                            viewModel: viewModel.makeCreateViewModel()
                        )
                    }
                }
            }
            .onAppear {
                viewModel.loadProfiles()
            }
        }
    }
}

#Preview {
    StrategyProfileListView(viewModel: StrategyProfileListViewModel())
}
