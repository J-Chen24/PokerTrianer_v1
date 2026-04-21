import { describe, expect, it } from 'vitest';

import type { Card } from '@pokertrainer/shared';

import { HandState, type HandSeatState } from './handState';

function seat(i: number, stack = 1500): HandSeatState {
  return {
    seat: i,
    userId: `u${i}`,
    stack,
    hasFolded: false,
    isAllIn: false,
    committedThisStreet: 0,
    committedTotal: 0,
    holeCards: null,
    active: true,
  };
}

const c = (rank: number, suit: 'c' | 'd' | 'h' | 's'): Card =>
  ({ rank: rank as Card['rank'], suit });

function deckOf(n: number): Card[] {
  const suits: Array<'c' | 'd' | 'h' | 's'> = ['c', 'd', 'h', 's'];
  const cards: Card[] = [];
  for (let r = 2; r <= 14; r += 1) {
    for (const s of suits) cards.push({ rank: r as Card['rank'], suit: s });
  }
  return cards.slice(0, n);
}

describe('HandState', () => {
  it('posts blinds and starts preflop action left of BB', () => {
    const h = new HandState(
      {
        handId: 'h1',
        handNumber: 1,
        buttonSeat: 0,
        smallBlind: 10,
        bigBlind: 20,
        ante: 0,
      },
      [seat(0), seat(1), seat(2), seat(3), seat(4), seat(5)],
      deckOf(52),
    );
    // With button=0: seat 1 = SB, seat 2 = BB, seat 3 acts first preflop.
    expect(h.currentToAct).toBe(3);
    expect(h.currentBetAmount()).toBe(20);
    expect(h.amountToCallFor(3)).toBe(20);
  });

  it('advances to flop when everyone calls/checks', () => {
    const h = new HandState(
      {
        handId: 'h2',
        handNumber: 1,
        buttonSeat: 0,
        smallBlind: 10,
        bigBlind: 20,
        ante: 0,
      },
      [seat(0), seat(1), seat(2)],
      deckOf(52),
    );
    // seat 1 = SB, 2 = BB, 0 acts first (HU-ish but 3 seats: 0 then 1)
    // preflop order: after BB, UTG = seat 0
    expect(h.currentToAct).toBe(0);
    h.applyAction(0, { type: 'call', amount: 20 });
    h.applyAction(1, { type: 'call', amount: 20 });
    h.applyAction(2, { type: 'check', amount: 0 });
    expect(h.street).toBe('flop');
    expect(h.board.length).toBe(3);
  });

  it('ends immediately when everyone folds to one contender', () => {
    const h = new HandState(
      {
        handId: 'h3',
        handNumber: 1,
        buttonSeat: 0,
        smallBlind: 10,
        bigBlind: 20,
        ante: 0,
      },
      [seat(0), seat(1), seat(2)],
      deckOf(52),
    );
    h.applyAction(0, { type: 'fold', amount: 0 });
    h.applyAction(1, { type: 'fold', amount: 0 });
    expect(h.status).toBe('complete');
    const result = h.resolve();
    expect(result.winners).toEqual([{ seat: 2, amount: 30 }]);
    expect(result.showdown).toBe(false);
  });

  it('rejects illegal check when bet is outstanding', () => {
    const h = new HandState(
      {
        handId: 'h4',
        handNumber: 1,
        buttonSeat: 0,
        smallBlind: 10,
        bigBlind: 20,
        ante: 0,
      },
      [seat(0), seat(1), seat(2)],
      deckOf(52),
    );
    expect(() => h.applyAction(0, { type: 'check', amount: 0 })).toThrow();
  });

  it('requires minimum raise to match prior raise size', () => {
    const h = new HandState(
      {
        handId: 'h5',
        handNumber: 1,
        buttonSeat: 0,
        smallBlind: 10,
        bigBlind: 20,
        ante: 0,
      },
      [seat(0), seat(1), seat(2)],
      deckOf(52),
    );
    // seat 0 raises to 60 (delta = 40, vs BB=20)
    h.applyAction(0, { type: 'raise', amount: 60 });
    // Minimum re-raise total from seat 1 perspective: currentBet(60) + lastRaiseSize(40) = 100
    expect(() => h.applyAction(1, { type: 'raise', amount: 70 })).toThrow();
    h.applyAction(1, { type: 'raise', amount: 100 });
    expect(h.currentBetAmount()).toBe(100);
  });
});

describe('HandState showdown', () => {
  it('awards pot to best 5-card hand among contenders', () => {
    // Deal order is seat-sequential: seat 0 takes deck[0..1], seat 1 takes deck[2..3].
    // Seat 0 gets AA (pair of aces), seat 1 gets 23o. Board is Qs Js Ts 7h 8c.
    const deck: Card[] = [
      c(14, 'c'), c(14, 'h'),
      c(2, 'c'), c(3, 'd'),
      c(12, 's'), c(11, 's'), c(10, 's'),
      c(7, 'h'),
      c(8, 'c'),
    ];
    const h = new HandState(
      {
        handId: 'h6',
        handNumber: 1,
        buttonSeat: 0,
        smallBlind: 10,
        bigBlind: 20,
        ante: 0,
      },
      [seat(0), seat(1)],
      deck,
    );
    // HU: seat 0 = button = SB, seat 1 = BB. Preflop: SB (0) acts first.
    expect(h.currentToAct).toBe(0);
    h.applyAction(0, { type: 'call', amount: 20 });
    h.applyAction(1, { type: 'check', amount: 0 });
    // Postflop: BB (1) acts first, button (0) last.
    expect(h.street).toBe('flop');
    expect(h.currentToAct).toBe(1);
    h.applyAction(1, { type: 'check', amount: 0 });
    h.applyAction(0, { type: 'check', amount: 0 });
    h.applyAction(1, { type: 'check', amount: 0 });
    h.applyAction(0, { type: 'check', amount: 0 });
    h.applyAction(1, { type: 'check', amount: 0 });
    h.applyAction(0, { type: 'check', amount: 0 });
    expect(h.status).toBe('complete');
    const r = h.resolve();
    expect(r.showdown).toBe(true);
    expect(r.winners[0]?.seat).toBe(0);
  });
});
