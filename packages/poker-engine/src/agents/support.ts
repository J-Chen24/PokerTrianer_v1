import type {
  ActionType,
  DecisionSpot,
  LegalActions,
  PlayerAction,
} from '@pokertrainer/shared';
import { CHECK, FOLD } from '@pokertrainer/shared';

import { legalActionsFor } from '../actionValidator';
import { estimateHandStrength } from '../handStrength';
import { potOddsToCall } from '../potOdds';

import type { RaiseSizingStyle, StrategyProfileReference } from './profiles';

export interface StrategyAgent {
  readonly profileReference: StrategyProfileReference;
  decide(spot: DecisionSpot): PlayerAction;
}

export function handStrengthFor(spot: DecisionSpot) {
  return estimateHandStrength(spot);
}

export function potOddsFor(spot: DecisionSpot) {
  return potOddsToCall(spot.amountToCall, spot.potSize);
}

export function legalFor(spot: DecisionSpot): LegalActions {
  return legalActionsFor(spot);
}

export function actionOfType(
  type: ActionType,
  spot: DecisionSpot,
  raiseSizingStyle: RaiseSizingStyle = 'balanced',
): PlayerAction {
  switch (type) {
    case 'fold':
      return FOLD;
    case 'check':
      return CHECK;
    case 'call':
      return { type: 'call', amount: spot.amountToCall };
    case 'raise': {
      const minTotal = spot.minimumRaiseTotal ?? spot.effectiveStack;
      let target: number;
      switch (raiseSizingStyle) {
        case 'smaller':
          target = spot.amountToCall + Math.max(Math.floor(spot.potSize / 3), 1);
          break;
        case 'balanced':
          target = spot.amountToCall + Math.max(Math.floor(spot.potSize / 2), 1);
          break;
        case 'larger':
          target = spot.amountToCall + Math.max(Math.floor((spot.potSize * 2) / 3), 1);
          break;
      }
      const amount = Math.min(spot.effectiveStack, Math.max(minTotal, target));
      return { type: 'raise', amount };
    }
  }
}
