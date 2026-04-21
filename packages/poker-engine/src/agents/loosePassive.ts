import type { DecisionSpot, PlayerAction } from '@pokertrainer/shared';

import {
  actionOfType,
  handStrengthFor,
  legalFor,
  potOddsFor,
  type StrategyAgent,
} from './support';

import type { StrategyProfileReference } from './profiles';

export class LoosePassiveAgent implements StrategyAgent {
  readonly profileReference: StrategyProfileReference = {
    kind: 'builtIn',
    profile: 'loosePassive',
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
        return actionOfType(legal.canCall && potOdds <= 0.38 ? 'call' : 'fold', spot);
      case 'weak':
        return actionOfType(legal.canCall && potOdds <= 0.18 ? 'call' : 'fold', spot);
    }
  }
}
