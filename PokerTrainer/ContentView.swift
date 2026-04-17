//
//  ContentView.swift
//  PokerTrainer
//
//  Created by aiden on 17/4/2026.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TrainingView(viewModel: TrainingViewModel())
    }
}

#Preview {
    ContentView()
}
