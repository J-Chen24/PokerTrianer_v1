import Foundation

struct BaselineHeuristicAgent: StrategyAgent {
    let profile: StrategyProfile = .baselineHeuristic
    private let adviceEngine = AdviceEngine()
    private let support = StrategyDecisionSupport()

    func decide(for spot: DecisionSpot) -> PlayerAction {
        let recommendation = adviceEngine.feedback(for: spot).recommendedAction
        return support.action(for: recommendation, spot: spot)
    }
}
