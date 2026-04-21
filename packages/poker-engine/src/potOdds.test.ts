import { describe, expect, it } from 'vitest';

import { computeSidePots, potOddsToCall } from './potOdds';

describe('potOddsToCall', () => {
  it('is zero when no call is required', () => {
    expect(potOddsToCall(0, 100)).toBe(0);
  });

  it('matches amount / (pot + amount)', () => {
    expect(potOddsToCall(10, 30)).toBeCloseTo(0.25, 5);
    expect(potOddsToCall(50, 50)).toBeCloseTo(0.5, 5);
  });

  it('guards against zero pot', () => {
    expect(potOddsToCall(10, 0)).toBeCloseTo(1, 5);
    expect(potOddsToCall(-5, 100)).toBe(0);
  });
});

describe('computeSidePots', () => {
  it('returns a single pot when everyone contributes equally', () => {
    const pots = computeSidePots([
      { seat: 0, contribution: 20, folded: false },
      { seat: 1, contribution: 20, folded: false },
      { seat: 2, contribution: 20, folded: false },
    ]);
    expect(pots).toHaveLength(1);
    expect(pots[0]?.amount).toBe(60);
    expect(pots[0]?.eligibleSeats).toEqual([0, 1, 2]);
  });

  it('splits into main + side pot when one is all-in for less', () => {
    const pots = computeSidePots([
      { seat: 0, contribution: 10, folded: false },
      { seat: 1, contribution: 50, folded: false },
      { seat: 2, contribution: 50, folded: false },
    ]);
    expect(pots).toHaveLength(2);
    expect(pots[0]?.amount).toBe(30);
    expect(pots[0]?.eligibleSeats).toEqual([0, 1, 2]);
    expect(pots[1]?.amount).toBe(80);
    expect(pots[1]?.eligibleSeats).toEqual([1, 2]);
  });

  it('removes folded players from eligibility', () => {
    const pots = computeSidePots([
      { seat: 0, contribution: 20, folded: true },
      { seat: 1, contribution: 20, folded: false },
      { seat: 2, contribution: 20, folded: false },
    ]);
    expect(pots).toHaveLength(1);
    expect(pots[0]?.eligibleSeats).toEqual([1, 2]);
  });
});
