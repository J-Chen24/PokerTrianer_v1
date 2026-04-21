//
//  ContentView.swift
//  PokerTrainer
//
//  Created by aiden on 17/4/2026.
//

import SwiftUI

private enum RootTab: Hashable {
    case training
    case review
    case simulation
    case spots
    case profiles
    case research
    case gameMode
    case queue
}

struct ContentView: View {
    @StateObject private var connectivityMonitor = ConnectivityMonitor()
    @StateObject private var trainingViewModel = TrainingViewModel()
    @StateObject private var reviewListViewModel = ReviewListViewModel()
    @StateObject private var simulationViewModel = SimulationViewModel()
    @StateObject private var decisionSpotLibraryViewModel = DecisionSpotLibraryViewModel()
    @StateObject private var strategyProfileListViewModel = StrategyProfileListViewModel()
    @StateObject private var spotPackLibraryViewModel = SpotPackLibraryViewModel()
    @StateObject private var experimentPresetViewModel = ExperimentPresetViewModel()
    @StateObject private var benchmarkHistoryViewModel = BenchmarkHistoryViewModel()
    @StateObject private var offlineSandboxViewModel = OfflineSandboxViewModel()
    @StateObject private var offlineAnalysisQueueViewModel = OfflineAnalysisQueueViewModel()
    @State private var selectedTab: RootTab = .gameMode

    var body: some View {
        Group {
            if connectivityMonitor.isOnline {
                onlineTabView
            } else {
                offlineTabView
            }
        }
    }

    private var onlineTabView: some View {
        TabView(selection: $selectedTab) {
            TrainingView(viewModel: trainingViewModel)
                .tag(RootTab.training)
                .tabItem {
                    Label("Training", systemImage: "suit.spade")
                }

            ReviewListView(viewModel: reviewListViewModel)
                .tag(RootTab.review)
                .tabItem {
                    Label("Review", systemImage: "list.bullet")
                }

            SimulationView(viewModel: simulationViewModel)
                .tag(RootTab.simulation)
                .tabItem {
                    Label("Simulation", systemImage: "chart.bar")
                }

            DecisionSpotLibraryView(viewModel: decisionSpotLibraryViewModel)
                .tag(RootTab.spots)
                .tabItem {
                    Label("Spots", systemImage: "square.stack")
                }

            StrategyProfileListView(viewModel: strategyProfileListViewModel)
                .tag(RootTab.profiles)
                .tabItem {
                    Label("Profiles", systemImage: "slider.horizontal.3")
                }

            ResearchTabView(
                spotPackViewModel: spotPackLibraryViewModel,
                presetViewModel: experimentPresetViewModel,
                historyViewModel: benchmarkHistoryViewModel
            )
            .tag(RootTab.research)
            .tabItem {
                Label("Research", systemImage: "flask")
            }

            OfflineSandboxView(
                viewModel: offlineSandboxViewModel,
                isOnline: true,
                openReview: { selectedTab = .review }
            )
            .tag(RootTab.gameMode)
            .tabItem {
                Label("Game Mode", systemImage: "gamecontroller")
            }

            OfflineAnalysisQueueView(viewModel: offlineAnalysisQueueViewModel)
                .tag(RootTab.queue)
                .tabItem {
                    Label("Queue", systemImage: "tray.full")
                }
        }
    }

    private var offlineTabView: some View {
        VStack(spacing: 0) {
            Text("Internet is unavailable. Smart coaching is paused, but Game Mode still records hands, creates local recaps, and queues full hands for later analysis.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding(.horizontal)
                .padding(.top, 8)

            TabView(selection: $selectedTab) {
                OfflineSandboxView(
                    viewModel: offlineSandboxViewModel,
                    isOnline: false,
                    openReview: { selectedTab = .review }
                )
                .tag(RootTab.gameMode)
                .tabItem {
                    Label("Game Mode", systemImage: "gamecontroller")
                }

                ReviewListView(viewModel: reviewListViewModel)
                    .tag(RootTab.review)
                    .tabItem {
                        Label("Review", systemImage: "list.bullet")
                }

                OfflineAnalysisQueueView(viewModel: offlineAnalysisQueueViewModel)
                    .tag(RootTab.queue)
                    .tabItem {
                        Label("Queue", systemImage: "tray.full")
                    }
            }
        }
    }
}

private struct ResearchTabView: View {
    @ObservedObject var spotPackViewModel: SpotPackLibraryViewModel
    @ObservedObject var presetViewModel: ExperimentPresetViewModel
    @ObservedObject var historyViewModel: BenchmarkHistoryViewModel

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Local research tools. Spot packs, experiment presets, and benchmark history stay on this device.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Organization") {
                    NavigationLink("Spot Packs") {
                        SpotPackLibraryView(viewModel: spotPackViewModel)
                    }
                    NavigationLink("Experiment Presets") {
                        ExperimentPresetListView(viewModel: presetViewModel)
                    }
                }

                Section("Benchmarks") {
                    NavigationLink("Benchmark History") {
                        BenchmarkHistoryView(viewModel: historyViewModel)
                    }
                }
            }
            .navigationTitle("Research")
        }
    }
}

#Preview {
    ContentView()
}
