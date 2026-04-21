import type { DecisionSpot, PlayerAction } from '@pokertrainer/shared';

import {
  actionOfType,
  handStrengthFor,
  legalFor,
  potOddsFor,
  type StrategyAgent,
} from './support';

import type { StrategyProfileReference } from './profiles';

export class LooseAggressiveAgent implements StrategyAgent {
  readonly profileReference: StrategyProfileReference = {
    kind: 'builtIn',
    profile: 'looseAggressive',
  };

  decide(spot: DecisionSpot): PlayerAction {
    const legal = legalFor(spot);
    const strength = handStrengthFor(spot);
    const potOdds = potOddsFor(spot);
    const quarterPot = Math.max(Math.floor(spot.potSize / 4), 1);

    switch (strength) {
      case 'premium':
      case 'strong':
        if (legal.canRaise) return actionOfType('raise', spot);
        return actionOfType(legal.canCall ? 'call' : 'check', spot);
      case 'medium':
        if (legal.canRaise && spot.amountToCall <= quarterPot) {
          return actionOfType('raise', spot);
        }
        if (legal.canCheck) return actionOfType('check', spot);
        return actionOfType(legal.canCall && potOdds <= 0.33 ? 'call' : 'fold', spot);
      case 'weak':
        if (legal.canCheck) return actionOfType('check', spot);
        return actionOfType(legal.canCall && potOdds <= 0.14 ? 'call' : 'fold', spot);
    }
  }
}
