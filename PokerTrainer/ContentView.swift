//
//  ContentView.swift
//  PokerTrainer
//
//  Created by aiden on 17/4/2026.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            TrainingView(viewModel: TrainingViewModel())
                .tabItem {
                    Label("Training", systemImage: "suit.spade")
                }

            ReviewListView(viewModel: ReviewListViewModel())
                .tabItem {
                    Label("Review", systemImage: "list.bullet")
                }

            SimulationView(viewModel: SimulationViewModel())
                .tabItem {
                    Label("Simulation", systemImage: "chart.bar")
                }
        }
    }
}

#Preview {
    ContentView()
}
