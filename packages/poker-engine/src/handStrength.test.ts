import { describe, expect, it } from 'vitest';

import type { Card, DecisionSpot } from '@pokertrainer/shared';

import { estimateDrawPotential, estimateHandStrength } from './handStrength';

const spot = (partial: Partial<DecisionSpot>): DecisionSpot => ({
  id: 't',
  heroCards: [
    { rank: 14, suit: 's' },
    { rank: 14, suit: 'h' },
  ],
  communityCards: [],
  potSize: 10,
  effectiveStack: 100,
  heroPosition: 'BTN',
  street: 'preflop',
  scenarioType: 'preflopFacingRaise',
  difficulty: 'easy',
  source: 'builtIn',
  amountToCall: 0,
  minimumRaiseTotal: null,
  ...partial,
});

const c = (r: number, s: 'c' | 'd' | 'h' | 's'): Card => ({ rank: r, suit: s }) as Card;

describe('estimateHandStrength - preflop', () => {
  it('treats pocket aces as premium', () => {
    expect(estimateHandStrength(spot({}))).toBe('premium');
  });

  it('treats AKs as premium', () => {
    const s = spot({ heroCards: [c(14, 's'), c(13, 's')] });
    expect(estimateHandStrength(s)).toBe('premium');
  });

  it('treats AKo as strong', () => {
    const s = spot({ heroCards: [c(14, 's'), c(13, 'h')] });
    expect(estimateHandStrength(s)).toBe('strong');
  });

  it('treats 72o as weak', () => {
    const s = spot({ heroCards: [c(7, 's'), c(2, 'h')] });
    expect(estimateHandStrength(s)).toBe('weak');
  });
});

describe('estimateHandStrength - postflop', () => {
  it('top pair on flop reads strong', () => {
    const s = spot({
      street: 'flop',
      heroCards: [c(14, 's'), c(9, 's')],
      communityCards: [c(14, 'h'), c(5, 'd'), c(2, 'c')],
    });
    expect(estimateHandStrength(s)).toBe('strong');
  });

  it('set reads premium', () => {
    const s = spot({
      street: 'flop',
      heroCards: [c(9, 's'), c(9, 'h')],
      communityCards: [c(9, 'd'), c(5, 'c'), c(2, 's')],
    });
    expect(estimateHandStrength(s)).toBe('premium');
  });

  it('air reads weak', () => {
    const s = spot({
      street: 'flop',
      heroCards: [c(6, 's'), c(2, 'h')],
      communityCards: [c(12, 'c'), c(9, 'd'), c(3, 's')],
    });
    expect(estimateHandStrength(s)).toBe('weak');
  });
});

describe('estimateDrawPotential', () => {
  it('detects four-flush as solid draw', () => {
    const s = spot({
      street: 'flop',
      heroCards: [c(14, 'h'), c(5, 'h')],
      communityCards: [c(13, 'h'), c(9, 'h'), c(2, 'c')],
    });
    expect(estimateDrawPotential(s)).toBe('solid');
  });

  it('detects open-ended straight draw as solid', () => {
    const s = spot({
      street: 'flop',
      heroCards: [c(10, 's'), c(9, 'h')],
      communityCards: [c(8, 'c'), c(7, 'd'), c(2, 's')],
    });
    expect(estimateDrawPotential(s)).toBe('solid');
  });

  it('returns none preflop', () => {
    const s = spot({ heroCards: [c(14, 'h'), c(5, 'h')] });
    expect(estimateDrawPotential(s)).toBe('none');
  });
});
