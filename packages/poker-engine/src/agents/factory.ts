import { BaselineHeuristicAgent } from './baseline';
import { LooseAggressiveAgent } from './looseAggressive';
import { LoosePassiveAgent } from './loosePassive';
import { TightAggressiveAgent } from './tightAggressive';
import { TightPassiveAgent } from './tightPassive';

import type { BuiltInStrategyProfile, StrategyProfileReference } from './profiles';
import type { StrategyAgent } from './support';

export function makeBuiltInAgent(profile: BuiltInStrategyProfile): StrategyAgent {
  switch (profile) {
    case 'baselineHeuristic':
      return new BaselineHeuristicAgent();
    case 'tightAggressive':
      return new TightAggressiveAgent();
    case 'looseAggressive':
      return new LooseAggressiveAgent();
    case 'tightPassive':
      return new TightPassiveAgent();
    case 'loosePassive':
      return new LoosePassiveAgent();
  }
}

export function makeAgent(ref: StrategyProfileReference): StrategyAgent {
  if (ref.kind === 'builtIn') return makeBuiltInAgent(ref.profile);
  throw new Error(`Custom strategy profile ${ref.profileId} not registered`);
}
