import type { DecisionSpot, PlayerAction } from '@pokertrainer/shared';

import {
  actionOfType,
  handStrengthFor,
  legalFor,
  potOddsFor,
  type StrategyAgent,
} from './support';

import type { StrategyProfileReference } from './profiles';

export class TightPassiveAgent implements StrategyAgent {
  readonly profileReference: StrategyProfileReference = {
    kind: 'builtIn',
    profile: 'tightPassive',
  };

  decide(spot: DecisionSpot): PlayerAction {
    const legal = legalFor(spot);
    const strength = handStrengthFor(spot);
    const potOdds = potOddsFor(spot);

    if (legal.canCheck) return actionOfType('check', spot);

    switch (strength) {
      case 'premium':
      case 'strong':
        return actionOfType(legal.canCall ? 'call' : 'fold', spot);
      case 'medium':
        return actionOfType(legal.canCall && potOdds <= 0.22 ? 'call' : 'fold', spot);
      case 'weak':
        return actionOfType('fold', spot);
    }
  }
}
