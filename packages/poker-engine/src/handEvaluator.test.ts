import { describe, expect, it } from 'vitest';

import type { Card } from '@pokertrainer/shared';

import { evaluateBestHand } from './handEvaluator';

const c = (rank: number, suit: 'c' | 'd' | 'h' | 's'): Card =>
  ({ rank, suit }) as Card;

describe('evaluateBestHand', () => {
  it('detects royal/straight flush as strongest', () => {
    const hand = evaluateBestHand([
      c(14, 's'),
      c(13, 's'),
      c(12, 's'),
      c(11, 's'),
      c(10, 's'),
      c(2, 'c'),
      c(3, 'd'),
    ]);
    expect(hand.category).toBe('straightFlush');
    expect(hand.kickers[0]).toBe(14);
  });

  it('detects four of a kind', () => {
    const hand = evaluateBestHand([
      c(9, 's'),
      c(9, 'h'),
      c(9, 'd'),
      c(9, 'c'),
      c(2, 'c'),
      c(3, 'd'),
      c(4, 'h'),
    ]);
    expect(hand.category).toBe('fourKind');
    expect(hand.kickers[0]).toBe(9);
  });

  it('detects full house', () => {
    const hand = evaluateBestHand([
      c(8, 's'),
      c(8, 'h'),
      c(8, 'd'),
      c(5, 'c'),
      c(5, 'd'),
      c(2, 'h'),
      c(3, 's'),
    ]);
    expect(hand.category).toBe('fullHouse');
    expect(hand.kickers[0]).toBe(8);
    expect(hand.kickers[1]).toBe(5);
  });

  it('detects flush over straight when both are possible', () => {
    const hand = evaluateBestHand([
      c(14, 'h'),
      c(13, 'h'),
      c(7, 'h'),
      c(5, 'h'),
      c(2, 'h'),
      c(11, 'c'),
      c(10, 'd'),
    ]);
    expect(hand.category).toBe('flush');
  });

  it('detects straight including wheel (A-2-3-4-5)', () => {
    const hand = evaluateBestHand([
      c(14, 's'),
      c(2, 'h'),
      c(3, 'd'),
      c(4, 'c'),
      c(5, 's'),
      c(10, 'h'),
      c(11, 'c'),
    ]);
    expect(hand.category).toBe('straight');
    expect(hand.kickers[0]).toBe(5);
  });

  it('compares two pair vs pair correctly', () => {
    const twoPair = evaluateBestHand([
      c(14, 's'),
      c(14, 'h'),
      c(13, 'd'),
      c(13, 'c'),
      c(2, 'c'),
      c(3, 'd'),
      c(4, 's'),
    ]);
    const onePair = evaluateBestHand([
      c(14, 's'),
      c(14, 'h'),
      c(12, 'd'),
      c(11, 'c'),
      c(2, 'c'),
      c(3, 'd'),
      c(4, 's'),
    ]);
    expect(twoPair.score).toBeGreaterThan(onePair.score);
  });

  it('ranks high card by kickers', () => {
    const better = evaluateBestHand([
      c(14, 's'),
      c(11, 'h'),
      c(9, 'd'),
      c(7, 'c'),
      c(5, 'c'),
      c(3, 'd'),
      c(2, 's'),
    ]);
    const worse = evaluateBestHand([
      c(13, 's'),
      c(11, 'h'),
      c(9, 'd'),
      c(7, 'c'),
      c(5, 'c'),
      c(3, 'd'),
      c(2, 's'),
    ]);
    expect(better.score).toBeGreaterThan(worse.score);
  });

  it('evaluates from only 5 cards', () => {
    const hand = evaluateBestHand([c(14, 'c'), c(14, 'd'), c(2, 'h'), c(5, 's'), c(9, 'c')]);
    expect(hand.category).toBe('pair');
  });
});
