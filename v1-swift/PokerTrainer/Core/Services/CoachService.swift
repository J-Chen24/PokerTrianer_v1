import Foundation

protocol CoachAnalyzing {
    func analyze(_ request: CoachSpotAnalysisRequest) -> CoachAnalysisResponse
}

struct LocalHeuristicCoachService: CoachAnalyzing {
    private let adviceEngine: AdviceEngine
    private let engineVersion: String

    init(
        adviceEngine: AdviceEngine = AdviceEngine(),
        engineVersion: String = "local-heuristic-v1"
    ) {
        self.adviceEngine = adviceEngine
        self.engineVersion = engineVersion
    }

    func analyze(_ request: CoachSpotAnalysisRequest) -> CoachAnalysisResponse {
        CoachAnalysisResponse(
            feedback: adviceEngine.feedback(for: request.spot, action: request.selectedAction),
            metadata: CoachAnalysisMetadata(
                source: .localHeuristic,
                engineVersion: engineVersion,
                analyzedAt: Date()
            )
        )
    }
}
