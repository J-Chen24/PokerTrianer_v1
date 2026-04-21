import { describe, expect, it } from 'vitest';

import type { DecisionSpot } from '@pokertrainer/shared';

import { summarizeRun, compareSummaries } from './aggregator';
import { runSimulation } from './runner';

const spots: DecisionSpot[] = [
  {
    id: 's1',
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
  },
  {
    id: 's2',
    heroCards: [
      { rank: 7, suit: 's' },
      { rank: 2, suit: 'h' },
    ],
    communityCards: [
      { rank: 14, suit: 'c' },
      { rank: 13, suit: 'h' },
      { rank: 11, suit: 'd' },
    ],
    potSize: 40,
    effectiveStack: 100,
    heroPosition: 'BB',
    street: 'flop',
    scenarioType: 'facingBet',
    difficulty: 'medium',
    source: 'builtIn',
    amountToCall: 40,
    minimumRaiseTotal: 80,
  },
  {
    id: 's3',
    heroCards: [
      { rank: 13, suit: 's' },
      { rank: 12, suit: 's' },
    ],
    communityCards: [
      { rank: 12, suit: 'c' },
      { rank: 7, suit: 's' },
      { rank: 2, suit: 'd' },
    ],
    potSize: 55,
    effectiveStack: 160,
    heroPosition: 'BTN',
    street: 'flop',
    scenarioType: 'cBetDecision',
    difficulty: 'easy',
    source: 'builtIn',
    amountToCall: 18,
    minimumRaiseTotal: 54,
  },
];

describe('runSimulation', () => {
  it('emits one decision per spot', () => {
    const run = runSimulation({ profile: 'baselineHeuristic', spots });
    expect(run.decisions.length).toBe(spots.length);
    const first = run.decisions[0];
    expect(first).toBeTruthy();
    expect(['fold', 'check', 'call', 'raise']).toContain(first?.agentAction.type);
  });

  it('tight-passive has lower or equal aggression than loose-aggressive', () => {
    const tp = summarizeRun(runSimulation({ profile: 'tightPassive', spots }));
    const lag = summarizeRun(runSimulation({ profile: 'looseAggressive', spots }));
    expect(tp.aggressionFactor).toBeLessThanOrEqual(lag.aggressionFactor);
  });

  it('summarizes and compares two runs without error', () => {
    const a = summarizeRun(runSimulation({ profile: 'tightAggressive', spots }));
    const b = summarizeRun(runSimulation({ profile: 'loosePassive', spots }));
    const diff = compareSummaries(a, b);
    expect(Object.keys(diff.byStreet).length).toBeGreaterThan(0);
    expect(a.totalDecisions).toBe(spots.length);
  });
});
