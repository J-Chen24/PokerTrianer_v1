import { describe, expect, it } from 'vitest';

import type { DecisionSpot } from '@pokertrainer/shared';

import { makeBuiltInAgent } from './factory';
import { BUILT_IN_STRATEGY_PROFILES } from './profiles';

const spot = (partial: Partial<DecisionSpot> = {}): DecisionSpot => ({
  id: 't',
  heroCards: [
    { rank: 14, suit: 's' },
    { rank: 14, suit: 'h' },
  ],
  communityCards: [],
  potSize: 15,
  effectiveStack: 180,
  heroPosition: 'BTN',
  street: 'preflop',
  scenarioType: 'preflopFacingRaise',
  difficulty: 'easy',
  source: 'builtIn',
  amountToCall: 9,
  minimumRaiseTotal: 24,
  ...partial,
});

describe('built-in strategy agents', () => {
  it.each(BUILT_IN_STRATEGY_PROFILES)('agent %s returns a legal action shape', (profile) => {
    const agent = makeBuiltInAgent(profile);
    const action = agent.decide(spot());
    expect(['fold', 'check', 'call', 'raise']).toContain(action.type);
    expect(action.amount).toBeGreaterThanOrEqual(0);
  });

  it('TAG and LAG raise pocket aces preflop', () => {
    for (const profile of ['tightAggressive', 'looseAggressive'] as const) {
      const action = makeBuiltInAgent(profile).decide(spot());
      expect(action.type).toBe('raise');
    }
  });

  it('Tight-Passive folds weak hand in preflop facing raise', () => {
    const weak = spot({
      heroCards: [
        { rank: 7, suit: 's' },
        { rank: 2, suit: 'd' },
      ],
    });
    const action = makeBuiltInAgent('tightPassive').decide(weak);
    expect(action.type).toBe('fold');
  });

  it('Baseline heuristic agent matches the AdviceEngine recommendation for AA', () => {
    const action = makeBuiltInAgent('baselineHeuristic').decide(spot());
    expect(action.type).toBe('raise');
  });
});
