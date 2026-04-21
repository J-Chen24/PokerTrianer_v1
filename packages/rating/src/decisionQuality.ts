import { analyzeSpot } from '@pokertrainer/poker-engine';
import type {
  ActionType,
  DecisionSpot,
  PlayerAction,
  TrainingFeedback,
} from '@pokertrainer/shared';

export interface DecisionQualityInput {
  spot: DecisionSpot;
  heroAction: PlayerAction;
}

export interface DecisionQualityResult {
  score: number; // 0-100
  reasonable: boolean;
  feedback: TrainingFeedback;
}

/**
 * Score a single decision on a 0-100 scale. 100 if the action matches the
 * heuristic recommendation; degraded for action-type mismatch and sizing
 * distance. Heuristic only \u2014 not solver output.
 */
export function scoreDecision(input: DecisionQualityInput): DecisionQualityResult {
  const feedback = analyzeSpot(input.spot, input.heroAction);
  const score = gradeAction(input.spot, input.heroAction, feedback);
  return { score, reasonable: feedback.isBroadlyReasonable, feedback };
}

function gradeAction(
  spot: DecisionSpot,
  taken: PlayerAction,
  feedback: TrainingFeedback,
): number {
  const rec = feedback.recommendedAction;
  if (taken.type === rec) {
    return 100 - sizingPenalty(spot, taken, rec);
  }
  if (feedback.isBroadlyReasonable) {
    return 80 - sizingPenalty(spot, taken, rec);
  }
  // Adjacent-action partial credit. Calling vs checking is near-free when
  // amountToCall is 0, etc. Folding when recommended raise is the steepest.
  const partial = adjacencyScore(taken.type, rec);
  return Math.max(0, partial - sizingPenalty(spot, taken, rec));
}

function adjacencyScore(taken: ActionType, rec: ActionType): number {
  if (taken === rec) return 100;
  const ordering: ActionType[] = ['fold', 'check', 'call', 'raise'];
  const ti = ordering.indexOf(taken);
  const ri = ordering.indexOf(rec);
  if (ti === -1 || ri === -1) return 40;
  const distance = Math.abs(ti - ri);
  return Math.max(0, 70 - distance * 25);
}

function sizingPenalty(
  spot: DecisionSpot,
  taken: PlayerAction,
  rec: ActionType,
): number {
  if (taken.type !== 'raise' || rec !== 'raise') return 0;
  const min = spot.minimumRaiseTotal ?? 0;
  if (min <= 0 || spot.effectiveStack <= 0) return 0;
  const clamped = Math.max(min, Math.min(taken.amount, spot.effectiveStack));
  const reasonableHigh = Math.min(spot.effectiveStack, Math.max(min, spot.potSize + spot.amountToCall));
  if (clamped <= reasonableHigh) return 0;
  const overshoot = clamped - reasonableHigh;
  const scale = Math.max(1, reasonableHigh);
  return Math.min(20, (overshoot / scale) * 20);
}

export function aggregateDqs(scores: number[]): number {
  if (scores.length === 0) return 0;
  // Trimmed mean: drop the worst ~20% to reduce single-blunder sensitivity.
  const sorted = [...scores].sort((a, b) => a - b);
  const drop = Math.floor(sorted.length * 0.2);
  const kept = sorted.slice(drop);
  const sum = kept.reduce((acc, n) => acc + n, 0);
  return sum / kept.length;
}
