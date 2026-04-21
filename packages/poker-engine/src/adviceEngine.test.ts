import { describe, expect, it } from 'vitest';

import type { DecisionSpot } from '@pokertrainer/shared';

import { analyzeSpot } from './adviceEngine';

const spot = (partial: Partial<DecisionSpot>): DecisionSpot => ({
  id: 't',
  heroCards: [
    { rank: 14, suit: 's' },
    { rank: 12, suit: 'h' },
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

describe('analyzeSpot', () => {
  it('returns a structured feedback with all coaching fields populated', () => {
    const fb = analyzeSpot(spot({}));
    expect(fb.potOdds).toBeGreaterThan(0);
    expect(fb.handStrength).toBeTruthy();
    expect(['fold', 'check', 'call', 'raise']).toContain(fb.recommendedAction);
    expect(fb.reasoning.length).toBeGreaterThan(0);
    expect(fb.boardTexture.category).toBe('preflop');
    expect(fb.coachingConcept.handRole).toBeTruthy();
  });

  it('marks exact match as broadly reasonable', () => {
    const aces = spot({
      heroCards: [
        { rank: 14, suit: 's' },
        { rank: 14, suit: 'c' },
      ],
    });
    const fb = analyzeSpot(aces, { type: 'raise', amount: 24 });
    expect(fb.isBroadlyReasonable).toBe(true);
  });

  it('leans fold when weak hand faces big bet', () => {
    const s = spot({
      street: 'flop',
      heroCards: [
        { rank: 2, suit: 's' },
        { rank: 7, suit: 'd' },
      ],
      communityCards: [
        { rank: 14, suit: 'c' },
        { rank: 13, suit: 'h' },
        { rank: 11, suit: 'd' },
      ],
      potSize: 40,
      amountToCall: 40,
      minimumRaiseTotal: 80,
    });
    const fb = analyzeSpot(s);
    expect(['fold', 'check']).toContain(fb.recommendedAction);
  });

  it('treats AA in late position as a raise in preflop facing raise', () => {
    const s = spot({
      heroCards: [
        { rank: 14, suit: 's' },
        { rank: 14, suit: 'c' },
      ],
    });
    const fb = analyzeSpot(s);
    expect(fb.recommendedAction).toBe('raise');
  });
});
