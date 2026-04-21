import { describe, expect, it } from 'vitest';

import type { DecisionSpot } from '@pokertrainer/shared';

import { parseCardList, validateDecisionSpot } from './customSpots';

const validSpot: DecisionSpot = {
  id: 'c1',
  heroCards: [
    { rank: 14, suit: 's' },
    { rank: 13, suit: 'h' },
  ],
  communityCards: [
    { rank: 12, suit: 'c' },
    { rank: 7, suit: 's' },
    { rank: 2, suit: 'd' },
  ],
  potSize: 50,
  effectiveStack: 200,
  heroPosition: 'BTN',
  street: 'flop',
  scenarioType: 'cBetDecision',
  difficulty: 'easy',
  source: 'custom',
  amountToCall: 20,
  minimumRaiseTotal: 60,
};

describe('validateDecisionSpot', () => {
  it('accepts a well-formed spot', () => {
    expect(validateDecisionSpot(validSpot)).toEqual([]);
  });

  it('flags duplicate cards', () => {
    const dup: DecisionSpot = {
      ...validSpot,
      communityCards: [
        { rank: 14, suit: 's' },
        { rank: 7, suit: 's' },
        { rank: 2, suit: 'd' },
      ],
    };
    const issues = validateDecisionSpot(dup);
    expect(issues.some((i) => i.id === 'duplicate-cards')).toBe(true);
  });

  it('flags wrong board count for street', () => {
    const wrong: DecisionSpot = { ...validSpot, street: 'turn' };
    const issues = validateDecisionSpot(wrong);
    expect(issues.some((i) => i.id === 'board-count')).toBe(true);
  });

  it('flags preflop spots with non-preflop scenarios', () => {
    const pf: DecisionSpot = {
      ...validSpot,
      street: 'preflop',
      communityCards: [],
      scenarioType: 'cBetDecision',
    };
    const issues = validateDecisionSpot(pf);
    expect(issues.some((i) => i.id === 'street-preflop-scenario')).toBe(true);
  });

  it('flags invalid minimum raise relationship', () => {
    const bad: DecisionSpot = { ...validSpot, amountToCall: 60, minimumRaiseTotal: 30 };
    const issues = validateDecisionSpot(bad);
    expect(issues.some((i) => i.id === 'minimum-raise-call-relationship')).toBe(true);
  });
});

describe('parseCardList', () => {
  it('parses As Kh 2c', () => {
    expect(parseCardList('As Kh 2c')).toEqual([
      { rank: 14, suit: 's' },
      { rank: 13, suit: 'h' },
      { rank: 2, suit: 'c' },
    ]);
  });
  it('parses comma-separated and Ten', () => {
    expect(parseCardList('Th, Jd')).toEqual([
      { rank: 10, suit: 'h' },
      { rank: 11, suit: 'd' },
    ]);
  });
  it('drops garbage tokens', () => {
    expect(parseCardList('As xy 9d')).toEqual([
      { rank: 14, suit: 's' },
      { rank: 9, suit: 'd' },
    ]);
  });
});
