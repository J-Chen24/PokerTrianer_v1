import { describe, expect, it } from 'vitest';

import type { DecisionSpot } from '@pokertrainer/shared';

import { ActionValidationError, legalActionsFor, validateAction } from './actionValidator';

const baseSpot = (): DecisionSpot => ({
  id: 'test',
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
});

describe('legalActionsFor', () => {
  it('returns fold/call/raise legal when facing a bet', () => {
    const la = legalActionsFor(baseSpot());
    expect(la.canFold).toBe(true);
    expect(la.canCheck).toBe(false);
    expect(la.canCall).toBe(true);
    expect(la.canRaise).toBe(true);
    expect(la.minimumRaiseTotal).toBe(24);
  });

  it('returns check legal when no bet', () => {
    const spot = { ...baseSpot(), amountToCall: 0, minimumRaiseTotal: 12 };
    const la = legalActionsFor(spot);
    expect(la.canCheck).toBe(true);
    expect(la.canFold).toBe(false);
  });

  it('marks raise illegal when minimum raise exceeds stack', () => {
    const spot = { ...baseSpot(), effectiveStack: 20, minimumRaiseTotal: 50 };
    const la = legalActionsFor(spot);
    expect(la.canRaise).toBe(false);
  });
});

describe('validateAction', () => {
  it('rejects check when there is a bet', () => {
    expect(() => validateAction({ type: 'check', amount: 0 }, baseSpot())).toThrow(
      ActionValidationError,
    );
  });

  it('rejects call of wrong amount', () => {
    expect(() => validateAction({ type: 'call', amount: 8 }, baseSpot())).toThrow(
      ActionValidationError,
    );
  });

  it('accepts correctly sized call', () => {
    expect(() => validateAction({ type: 'call', amount: 9 }, baseSpot())).not.toThrow();
  });

  it('rejects raise below minimum', () => {
    expect(() => validateAction({ type: 'raise', amount: 20 }, baseSpot())).toThrow();
  });

  it('accepts minimum raise', () => {
    expect(() => validateAction({ type: 'raise', amount: 24 }, baseSpot())).not.toThrow();
  });

  it('rejects raise above effective stack', () => {
    expect(() => validateAction({ type: 'raise', amount: 500 }, baseSpot())).toThrow();
  });
});
