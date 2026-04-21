import Combine
import Foundation

@MainActor
final class TrainingViewModel: ObservableObject {
    @Published private(set) var spot: DecisionSpot?
    @Published private(set) var legalActions: LegalActions
    @Published private(set) var feedback: TrainingFeedback?
    @Published private(set) var selectedAction: PlayerAction?
    @Published private(set) var sessionState: TrainingSessionState
    @Published private(set) var sessionSummary: TrainingSessionSummary?
    @Published var selectedSourceFilter: SpotSourceFilter = .all
    @Published var selectedStreetFilter: StreetFilter = .all
    @Published var selectedDifficultyFilter: DifficultyFilter = .all
    @Published private(set) var validationMessage: String?
    @Published private(set) var loadErrorMessage: String?

    private let validator = ActionValidator()
    private let coachService: CoachAnalyzing
    private let historyStore: ReviewHistoryStoring
    private let decisionSpotStore: DecisionSpotStoring
    private let gameplaySpotStore: GameplaySpotStoring
    private let explicitSpots: [DecisionSpot]?
    private var allSpots: [DecisionSpot]
    private var filteredSpots: [DecisionSpot]
    private var currentSpotIndex: Int
    private var completedSpotCount = 0
    private var reasonableDecisionCount = 0
    private var completedSpotIDsInSession: Set<UUID> = []
    private var streetCompletedCounts: [Street: Int] = [:]
    private var streetReasonableCounts: [Street: Int] = [:]

    convenience init() {
        self.init(
            historyStore: ReviewHistoryStore(),
            decisionSpotStore: DecisionSpotStore(),
            gameplaySpotStore: GameplaySpotStore(),
            coachService: LocalHeuristicCoachService()
        )
    }

    convenience init(
        spots: [DecisionSpot]? = nil,
        historyStore: ReviewHistoryStoring = ReviewHistoryStore(),
        decisionSpotStore: DecisionSpotStoring = DecisionSpotStore(),
        gameplaySpotStore: GameplaySpotStoring = GameplaySpotStore()
    ) {
        self.init(
            spots: spots,
            historyStore: historyStore,
            decisionSpotStore: decisionSpotStore,
            gameplaySpotStore: gameplaySpotStore,
            coachService: LocalHeuristicCoachService()
        )
    }

    init(
        spots: [DecisionSpot]? = nil,
        historyStore: ReviewHistoryStoring = ReviewHistoryStore(),
        decisionSpotStore: DecisionSpotStoring = DecisionSpotStore(),
        gameplaySpotStore: GameplaySpotStoring = GameplaySpotStore(),
        coachService: CoachAnalyzing
    ) {
        self.explicitSpots = spots?.isEmpty == false ? spots : nil
        self.allSpots = []
        self.filteredSpots = []
        self.currentSpotIndex = 0
        self.spot = nil
        self.coachService = coachService
        self.historyStore = historyStore
        self.decisionSpotStore = decisionSpotStore
        self.gameplaySpotStore = gameplaySpotStore
        self.legalActions = Self.emptyLegalActions
        self.sessionState = TrainingSessionState(
            currentSpotIndex: 0,
            totalSpots: 0,
            completedSpotCount: 0,
            reasonableDecisionCount: 0
        )

        reloadSpots()
    }

    var canMoveToNextSpot: Bool {
        feedback != nil && spot != nil
    }

    var hasActiveFilters: Bool {
        selectedSourceFilter != .all || selectedStreetFilter != .all || selectedDifficultyFilter != .all
    }

    var emptyStateMessage: String? {
        guard filteredSpots.isEmpty else {
            return nil
        }

        return "No spots matched the current training filters."
    }

    func reloadSpots() {
        do {
            allSpots = try resolvedSpotPool()
            loadErrorMessage = nil
        } catch {
            allSpots = explicitSpots ?? SampleSpotLibrary.spots.map { $0.withSource(.builtIn) }
            loadErrorMessage = "Some local spots could not be loaded."
        }

        applyFilters()
    }

    func applyFilters() {
        let matching = allSpots.filter { spot in
            let sourceMatches = selectedSourceFilter.matches(spot.source)
            let streetMatches = selectedStreetFilter.street.map { spot.street == $0 } ?? true
            let difficultyMatches = selectedDifficultyFilter.difficulty.map { spot.difficulty == $0 } ?? true
            return sourceMatches && streetMatches && difficultyMatches
        }
        filteredSpots = explicitSpots == nil ? matching.shuffled() : matching

        currentSpotIndex = 0
        spot = filteredSpots.first
        legalActions = spot.map { validator.legalActions(for: $0) } ?? Self.emptyLegalActions
        feedback = nil
        selectedAction = nil
        validationMessage = nil
        completedSpotCount = 0
        reasonableDecisionCount = 0
        completedSpotIDsInSession = []
        streetCompletedCounts = [:]
        streetReasonableCounts = [:]
        sessionSummary = nil
        refreshSessionState()
    }

    func submit(actionType: ActionType) {
        guard feedback == nil, let spot else {
            return
        }

        let action = makeAction(for: actionType)

        do {
            try validator.validate(action, for: spot)
            let response = coachService.analyze(
                CoachSpotAnalysisRequest(
                    spot: spot,
                    selectedAction: action
                )
            )
            let generatedFeedback = response.feedback
            feedback = generatedFeedback
            selectedAction = action
            completedSpotCount += 1
            completedSpotIDsInSession.insert(spot.id)
            streetCompletedCounts[spot.street, default: 0] += 1
            if generatedFeedback.isBroadlyReasonable {
                reasonableDecisionCount += 1
                streetReasonableCounts[spot.street, default: 0] += 1
            }
            refreshSessionState()
            refreshSessionSummaryIfNeeded()
            try historyStore.save(
                entry: ReviewEntry(
                    spot: spot,
                    selectedAction: action,
                    feedback: generatedFeedback
                )
            )
            validationMessage = nil
        } catch let error as ActionValidationError {
            feedback = nil
            selectedAction = nil
            validationMessage = message(for: error)
        } catch {
            validationMessage = "Decision was analyzed, but review history could not be saved."
        }
    }

    func loadNextSpot() {
        guard !filteredSpots.isEmpty else {
            return
        }

        currentSpotIndex = (currentSpotIndex + 1) % filteredSpots.count
        spot = filteredSpots[currentSpotIndex]
        legalActions = validator.legalActions(for: filteredSpots[currentSpotIndex])
        feedback = nil
        selectedAction = nil
        validationMessage = nil
        refreshSessionState()
    }

    private func makeAction(for actionType: ActionType) -> PlayerAction {
        guard let spot else {
            return .fold
        }

        switch actionType {
        case .fold:
            return .fold
        case .check:
            return .check
        case .call:
            return PlayerAction(type: .call, amount: spot.amountToCall)
        case .raise:
            let amount = spot.minimumRaiseTotal ?? spot.effectiveStack
            return PlayerAction(type: .raise, amount: amount)
        }
    }

    private func resolvedSpotPool() throws -> [DecisionSpot] {
        if let explicitSpots {
            return explicitSpots
        }

        let builtInSpots = SampleSpotLibrary.spots.map { $0.withSource(.builtIn) }
        let customSpots = try decisionSpotStore.loadSpots()
        let gameplaySpots = try gameplaySpotStore.loadSpots()
        return builtInSpots + customSpots + gameplaySpots
    }

    private static var emptyLegalActions: LegalActions {
        LegalActions(
            canFold: false,
            canCheck: false,
            canCall: false,
            canRaise: false,
            minimumRaiseTotal: nil
        )
    }

    private func message(for error: ActionValidationError) -> String {
        switch error {
        case .actionNotAllowed:
            return "That action is not legal in this spot."
        case .invalidRaiseAmount:
            return "Raise size is below the minimum legal amount."
        case .raiseExceedsEffectiveStack:
            return "Raise size cannot exceed the effective stack."
        }
    }

    private func refreshSessionState() {
        sessionState = TrainingSessionState(
            currentSpotIndex: currentSpotIndex,
            totalSpots: filteredSpots.count,
            completedSpotCount: completedSpotCount,
            reasonableDecisionCount: reasonableDecisionCount
        )
    }

    private func refreshSessionSummaryIfNeeded() {
        guard !filteredSpots.isEmpty, completedSpotIDsInSession.count >= filteredSpots.count else {
            sessionSummary = nil
            return
        }

        let streetPerformance: [StreetPerformance] = Street.allCases.compactMap { street in
            let completed = streetCompletedCounts[street, default: 0]
            guard completed > 0 else {
                return nil
            }

            return StreetPerformance(
                street: street,
                completedCount: completed,
                reasonableCount: streetReasonableCounts[street, default: 0]
            )
        }

        sessionSummary = TrainingSessionSummary(
            completedSpotCount: completedSpotCount,
            reasonableDecisionCount: reasonableDecisionCount,
            streetPerformance: streetPerformance
        )
    }
}
