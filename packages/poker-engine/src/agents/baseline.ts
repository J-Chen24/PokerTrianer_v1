import type { DecisionSpot, PlayerAction } from '@pokertrainer/shared';

import { analyzeSpot } from '../adviceEngine';
import { actionOfType, type StrategyAgent } from './support';

import type { StrategyProfileReference } from './profiles';

export class BaselineHeuristicAgent implements StrategyAgent {
  readonly profileReference: StrategyProfileReference = {
    kind: 'builtIn',
    profile: 'baselineHeuristic',
  };

  decide(spot: DecisionSpot): PlayerAction {
    const rec = analyzeSpot(spot).recommendedAction;
    return actionOfType(rec, spot);
  }
}
