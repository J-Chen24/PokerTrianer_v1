import { analyzeSpot } from '@pokertrainer/poker-engine';
import type { DecisionSpot, PlayerAction, TrainingFeedback } from '@pokertrainer/shared';

export interface TrainingDecisionRecord {
  spotId: string;
  spot: DecisionSpot;
  action: PlayerAction;
  feedback: TrainingFeedback;
  timestamp: string;
}

export interface TrainingSessionState {
  spots: DecisionSpot[];
  currentIndex: number;
  decisions: TrainingDecisionRecord[];
  complete: boolean;
}

export function startSession(spots: DecisionSpot[]): TrainingSessionState {
  return {
    spots,
    currentIndex: 0,
    decisions: [],
    complete: spots.length === 0,
  };
}

export function currentSpot(state: TrainingSessionState): DecisionSpot | null {
  return state.spots[state.currentIndex] ?? null;
}

export function recordDecision(
  state: TrainingSessionState,
  action: PlayerAction,
): { state: TrainingSessionState; record: TrainingDecisionRecord } | null {
  const spot = currentSpot(state);
  if (!spot) return null;
  const feedback = analyzeSpot(spot, action);
  const record: TrainingDecisionRecord = {
    spotId: spot.id,
    spot,
    action,
    feedback,
    timestamp: new Date().toISOString(),
  };
  return {
    state: {
      ...state,
      decisions: [...state.decisions, record],
    },
    record,
  };
}

export function advance(state: TrainingSessionState): TrainingSessionState {
  const nextIndex = state.currentIndex + 1;
  const complete = nextIndex >= state.spots.length;
  return {
    ...state,
    currentIndex: Math.min(nextIndex, state.spots.length),
    complete,
  };
}

export function restart(spots: DecisionSpot[]): TrainingSessionState {
  return startSession(spots);
}
