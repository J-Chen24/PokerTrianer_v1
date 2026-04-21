import SwiftUI

struct OfflineSandboxView: View {
    @ObservedObject var viewModel: OfflineSandboxViewModel
    let isOnline: Bool
    let openReview: (() -> Void)?

    init(
        viewModel: OfflineSandboxViewModel,
        isOnline: Bool,
        openReview: (() -> Void)? = nil
    ) {
        self.viewModel = viewModel
        self.isOnline = isOnline
        self.openReview = openReview
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Heads-Up Game Mode")
                        .font(.title2)
                        .fontWeight(.semibold)

                    Text(
                        isOnline
                        ? "Play a live local session. Each completed hand is reviewed immediately and also queued for future backend analysis."
                        : "Game Mode still works offline. Hands are reviewed locally now and queued for upload or deeper analysis later."
                    )
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                    Picker("Opponent", selection: $viewModel.selectedOpponentStyle) {
                        ForEach(SandboxAgentStyle.allCases, id: \.self) { style in
                            Text(style.title).tag(style)
                        }
                    }
                    .pickerStyle(.segmented)

                    if let statusMessage = viewModel.statusMessage {
                        Text(statusMessage)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                    sessionSection
                    handSection
                    actionSection

                    HStack {
                        Button("Next Hand") {
                            viewModel.startNextHand()
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(!viewModel.handState.isComplete)

                        Button("Reset Session") {
                            viewModel.resetSession()
                        }
                        .buttonStyle(.bordered)
                    }

                    Text("Queued hands: \(viewModel.queueCount)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding()
            }
            .navigationTitle("Game Mode")
            .onAppear {
                viewModel.clearStatusMessage()
            }
            .sheet(item: $viewModel.recap) { recap in
                recapSheet(recap)
            }
        }
    }

    private var sessionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Session")
                .font(.headline)

            Text("Hand: \(viewModel.sessionState.handNumber)")
            Text("Blinds: \(viewModel.sessionState.blindsSummary)")
            Text("Hero stack: \(viewModel.sessionState.heroStack)")
            Text("Villain stack: \(viewModel.sessionState.villainStack)")
            Text("Hero position: \(viewModel.sessionState.heroPosition.title)")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var handSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Hand")
                .font(.headline)

            Text("Hero cards: \(cardList(viewModel.handState.heroCards))")
            Text("Board: \(cardList(viewModel.handState.visibleBoard))")
            Text("Street: \(viewModel.handState.street.title)")
            Text("Pot: \(viewModel.handState.potSize)")
            if viewModel.handState.amountToCall > 0 {
                Text("To call: \(viewModel.handState.amountToCall)")
            } else {
                Text("To call: 0")
            }
            Text(viewModel.handState.prompt)
                .foregroundStyle(.secondary)

            if let resultSummary = viewModel.handState.resultSummary {
                Text(resultSummary)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var actionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Actions")
                .font(.headline)

            HStack {
                actionButton(.fold, enabled: viewModel.handState.legalActions.canFold)
                actionButton(.check, enabled: viewModel.handState.legalActions.canCheck)
                actionButton(.call, enabled: viewModel.handState.legalActions.canCall)
                actionButton(.raise, enabled: viewModel.handState.legalActions.canRaise)
            }

            if !viewModel.handState.actions.isEmpty {
                Text("Action log")
                    .font(.subheadline)
                    .fontWeight(.medium)

                VStack(alignment: .leading, spacing: 4) {
                    ForEach(viewModel.handState.actions) { event in
                        let actor = event.actor == .system ? "Table" : event.actor.title
                        let amount = event.action.amount > 0 ? " \(event.action.amount)" : ""
                        Text("\(event.street.title) • \(actor): \(event.action.type.title)\(amount)")
                            .font(.footnote)
                        if let note = event.note {
                            Text(note)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func recapSheet(_ recap: GameModeRecap) -> some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Hand \(recap.handNumber) Recap")
                        .font(.title3)
                        .fontWeight(.semibold)

                    Text(recap.resultSummary)
                    Text("Stack delta: \(signedAmount(recap.heroStackDelta))")
                        .foregroundStyle(recap.heroStackDelta >= 0 ? .green : .secondary)

                    if recap.decisions.isEmpty {
                        Text("No hero decision points were captured in this hand.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(recap.decisions) { decision in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(decision.spot.summaryTitle)
                                    .font(.headline)
                                Text(decision.spot.summarySubtitle)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                Text("Chosen: \(actionSummary(decision.selectedAction))")
                                Text("Recommended: \(decision.feedback.recommendedAction.title)")
                                Text(decision.feedback.isBroadlyReasonable ? "Broadly reasonable" : "Not broadly reasonable")
                                    .foregroundStyle(decision.feedback.isBroadlyReasonable ? .green : .secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 4)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Post-Hand Recap")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("End Session") {
                        viewModel.resetSession()
                    }
                }
                ToolbarItemGroup(placement: .confirmationAction) {
                    Button("Open Review") {
                        openReview?()
                        viewModel.recap = nil
                    }
                    Button("Continue Session") {
                        viewModel.startNextHand()
                    }
                }
            }
        }
    }

    private func actionButton(_ actionType: ActionType, enabled: Bool) -> some View {
        Button(actionType.title) {
            viewModel.submit(actionType: actionType)
        }
        .buttonStyle(.bordered)
        .disabled(!enabled || !viewModel.handState.canAct)
    }

    private func cardList(_ cards: [Card]) -> String {
        if cards.isEmpty {
            return "-"
        }

        return cards.map(\.displayText).joined(separator: " ")
    }

    private func signedAmount(_ amount: Int) -> String {
        amount >= 0 ? "+\(amount)" : "\(amount)"
    }

    private func actionSummary(_ action: PlayerAction) -> String {
        switch action.type {
        case .fold, .check:
            return action.type.title
        case .call:
            return "Call \(action.amount)"
        case .raise:
            return "Raise to \(action.amount)"
        }
    }
}

#Preview {
    OfflineSandboxView(viewModel: OfflineSandboxViewModel(), isOnline: false)
}
