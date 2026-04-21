import Combine
import Foundation

@MainActor
final class OfflineSandboxViewModel: ObservableObject {
    @Published var selectedOpponentStyle: SandboxAgentStyle = .balanced
    @Published private(set) var sessionState: GameSessionState
    @Published private(set) var queueCount: Int = 0
    @Published private(set) var statusMessage: String?
    @Published var recap: GameModeRecap?

    private let engine: OfflineSandboxEngine
    private let queueStore: OfflineAnalysisQueueStoring
    private let historyStore: ReviewHistoryStoring
    private let gameplaySpotStore: GameplaySpotStoring
    private let coachService: CoachAnalyzing
    private var lastProcessedHandID: UUID?

    convenience init() {
        self.init(
            engine: OfflineSandboxEngine(),
            queueStore: OfflineAnalysisQueueStore(),
            historyStore: ReviewHistoryStore(),
            gameplaySpotStore: GameplaySpotStore(),
            coachService: LocalHeuristicCoachService()
        )
    }

    init(
        engine: OfflineSandboxEngine,
        queueStore: OfflineAnalysisQueueStoring,
        historyStore: ReviewHistoryStoring,
        gameplaySpotStore: GameplaySpotStoring,
        coachService: CoachAnalyzing
    ) {
        self.engine = engine
        self.queueStore = queueStore
        self.historyStore = historyStore
        self.gameplaySpotStore = gameplaySpotStore
        self.coachService = coachService
        self.sessionState = engine.startSession(opponentStyle: .balanced)
        loadQueueCount()
        processCompletedHandIfNeeded()
    }

    var handState: GameHandState {
        sessionState.currentHandState
    }

    func startNextHand() {
        recap = nil
        statusMessage = nil
        sessionState = engine.startNextHand(from: sessionState, opponentStyle: selectedOpponentStyle)
        processCompletedHandIfNeeded()
    }

    func resetSession() {
        recap = nil
        statusMessage = nil
        lastProcessedHandID = nil
        sessionState = engine.resetSession(opponentStyle: selectedOpponentStyle)
        processCompletedHandIfNeeded()
    }

    func submit(actionType: ActionType) {
        guard handState.canAct else {
            return
        }

        statusMessage = nil
        sessionState = engine.applyHeroAction(actionType, to: sessionState)
        processCompletedHandIfNeeded()
    }

    func clearStatusMessage() {
        statusMessage = nil
    }

    private func processCompletedHandIfNeeded() {
        guard handState.isComplete,
              let recordedHand = handState.asRecordedHand(),
              recordedHand.id != lastProcessedHandID else {
            return
        }

        do {
            try queueStore.save(item: OfflineAnalysisQueueItem(hand: recordedHand))
            loadQueueCount()

            var recapDecisions: [GameModeRecapDecision] = []
            var gameplaySpots: [DecisionSpot] = []

            for decisionPoint in recordedHand.heroDecisionPoints {
                let response = coachService.analyze(
                    CoachSpotAnalysisRequest(
                        spot: decisionPoint.spot,
                        selectedAction: decisionPoint.selectedAction
                    )
                )

                let reviewEntry = ReviewEntry(
                    spot: decisionPoint.spot,
                    selectedAction: decisionPoint.selectedAction,
                    feedback: response.feedback,
                    recordedHandID: recordedHand.id,
                    decisionIndex: decisionPoint.decisionIndex
                )
                try historyStore.save(entry: reviewEntry)

                gameplaySpots.append(decisionPoint.spot.withSource(.gameMode))
                recapDecisions.append(
                    GameModeRecapDecision(
                        decisionIndex: decisionPoint.decisionIndex,
                        spot: decisionPoint.spot,
                        selectedAction: decisionPoint.selectedAction,
                        feedback: response.feedback
                    )
                )
            }

            if !gameplaySpots.isEmpty {
                try gameplaySpotStore.save(spots: gameplaySpots)
            }

            recap = GameModeRecap(
                handNumber: sessionState.handNumber,
                resultSummary: recordedHand.resultSummary,
                heroStackDelta: handState.heroStack - recordedHand.startingStack,
                decisions: recapDecisions
            )
            statusMessage = "Game Mode hand captured, reviewed locally, and queued for deeper analysis."
            lastProcessedHandID = recordedHand.id
        } catch {
            statusMessage = "Game Mode hand finished, but local review or queue persistence failed."
        }
    }

    private func loadQueueCount() {
        do {
            queueCount = try queueStore.loadItems().count
        } catch {
            queueCount = 0
        }
    }
}
