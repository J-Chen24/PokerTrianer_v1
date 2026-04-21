import type { DecisionSpot, PlayerAction } from '@pokertrainer/shared';

import {
  actionOfType,
  handStrengthFor,
  legalFor,
  potOddsFor,
  type StrategyAgent,
} from './support';

import type { StrategyProfileReference } from './profiles';

export class TightAggressiveAgent implements StrategyAgent {
  readonly profileReference: StrategyProfileReference = {
    kind: 'builtIn',
    profile: 'tightAggressive',
  };

  decide(spot: DecisionSpot): PlayerAction {
    const legal = legalFor(spot);
    const strength = handStrengthFor(spot);
    const potOdds = potOddsFor(spot);
    const smallCall = Math.max(Math.floor(spot.potSize / 3), 1);

    switch (strength) {
      case 'premium':
        if (legal.canRaise) return actionOfType('raise', spot);
        return actionOfType(legal.canCall ? 'call' : 'check', spot);
      case 'strong':
        if (legal.canRaise && spot.amountToCall <= smallCall) {
          return actionOfType('raise', spot);
        }
        return actionOfType(legal.canCall ? 'call' : 'check', spot);
      case 'medium':
        if (legal.canCheck) return actionOfType('check', spot);
        return actionOfType(legal.canCall && potOdds <= 0.25 ? 'call' : 'fold', spot);
      case 'weak':
        return actionOfType(legal.canCheck ? 'check' : 'fold', spot);
    }
  }
}
