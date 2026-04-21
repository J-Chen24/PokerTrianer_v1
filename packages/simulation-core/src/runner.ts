import type { BuiltInStrategyProfile } from '@pokertrainer/poker-engine';
import { analyzeSpot, makeBuiltInAgent } from '@pokertrainer/poker-engine';
import type {
  ActionType,
  DecisionSpot,
  HandStrengthTier,
  PlayerAction,
  TrainingFeedback,
} from '@pokertrainer/shared';

export interface SimulationRequest {
  profile: BuiltInStrategyProfile;
  spots: DecisionSpot[];
}

export interface SimulationDecision {
  spotId: string;
  spotStreet: DecisionSpot['street'];
  spotScenario: DecisionSpot['scenarioType'];
  spotDifficulty: DecisionSpot['difficulty'];
  handStrength: HandStrengthTier;
  agentAction: PlayerAction;
  recommendedAction: ActionType;
  potOddsPct: number;
  reasonable: boolean;
  feedback: TrainingFeedback;
}

export interface SimulationRunResult {
  profile: BuiltInStrategyProfile;
  decisions: SimulationDecision[];
}

export function runSimulation(request: SimulationRequest): SimulationRunResult {
  const agent = makeBuiltInAgent(request.profile);
  const decisions: SimulationDecision[] = [];
  for (const spot of request.spots) {
    const action = agent.decide(spot);
    const feedback = analyzeSpot(spot, action);
    decisions.push({
      spotId: spot.id,
      spotStreet: spot.street,
      spotScenario: spot.scenarioType,
      spotDifficulty: spot.difficulty,
      handStrength: feedback.handStrength,
      agentAction: action,
      recommendedAction: feedback.recommendedAction,
      potOddsPct: Math.round(feedback.potOdds * 100),
      reasonable: feedback.isBroadlyReasonable,
      feedback,
    });
  }
  return { profile: request.profile, decisions };
}
