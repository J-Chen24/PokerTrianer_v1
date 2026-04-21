import { evaluateBestHand, computeSidePots } from '@pokertrainer/poker-engine';
import type { Card, PlayerAction, Street } from '@pokertrainer/shared';

export interface HandSeatState {
  seat: number;
  userId: string;
  stack: number;
  hasFolded: boolean;
  isAllIn: boolean;
  committedThisStreet: number;
  committedTotal: number;
  holeCards: [Card, Card] | null;
  active: boolean; // true if still in the hand this match (not eliminated)
}

export interface HandConfig {
  handId: string;
  handNumber: number;
  buttonSeat: number;
  smallBlind: number;
  bigBlind: number;
  ante: number;
}

export type HandStatus = 'pending' | 'playing' | 'complete';

export interface HandResult {
  winners: Array<{ seat: number; amount: number; cards?: Card[] }>;
  revealedHoleCards: Record<number, Card[]>;
  showdown: boolean;
}

/**
 * Server-authoritative hand state machine for a 6-max no-limit Hold'em hand.
 *
 * Rules enforced:
 *  - blinds posted by small/big-blind seats before preflop action.
 *  - action rotates; preflop starts UTG (left of BB), postflop starts left of button.
 *  - fold / check / call / raise (raise amount is the *total* committed this street).
 *  - minimum raise = last raise delta; cannot open below BB preflop.
 *  - all-in short of call is legal (split contribution); all-in short of minimum raise
 *    does NOT re-open the action unless it equals or exceeds last raise delta.
 *  - street advances when all active seats have matched the current bet or are all-in.
 *  - side pots computed from per-seat total contributions.
 *  - showdown: best 5-card hand wins eligible pot; ties split chips evenly, extras
 *    go to the earliest eligible seat (left of button).
 */
export class HandState {
  readonly config: HandConfig;
  readonly deck: Card[];
  readonly board: Card[] = [];
  readonly seats: HandSeatState[];

  street: Street = 'preflop';
  status: HandStatus = 'pending';
  currentToAct: number | null = null;
  private lastRaiseSize: number;
  private currentBet: number;
  private lastAggressor: number | null = null;
  private streetStart: number; // seat index that started action this street

  constructor(config: HandConfig, activeSeats: HandSeatState[], deck: Card[]) {
    this.config = config;
    this.deck = deck;
    this.seats = activeSeats;
    this.currentBet = config.bigBlind;
    this.lastRaiseSize = config.bigBlind;
    this.streetStart = this.firstPreflopActor();
    this.postBlindsAndAntes();
    this.dealHoleCards();
    this.currentToAct = this.streetStart;
    this.status = 'playing';
  }

  private isHeadsUp(): boolean {
    return this.seats.length === 2;
  }

  private postBlindsAndAntes(): void {
    if (this.config.ante > 0) {
      for (const s of this.seats) {
        const amt = Math.min(this.config.ante, s.stack);
        s.stack -= amt;
        s.committedTotal += amt;
      }
    }
    // In heads-up, the button posts the small blind. With 3+ players the button
    // is before SB, SB is before BB, and BB is before UTG.
    const sbSeat = this.isHeadsUp()
      ? this.config.buttonSeat
      : this.nextActiveSeatFrom(this.config.buttonSeat);
    const bbSeat = this.nextActiveSeatFrom(sbSeat);
    this.post(sbSeat, this.config.smallBlind);
    this.post(bbSeat, this.config.bigBlind);
  }

  private post(seat: number, amount: number): void {
    const s = this.seats.find((x) => x.seat === seat);
    if (!s) return;
    const paid = Math.min(amount, s.stack);
    s.stack -= paid;
    s.committedThisStreet += paid;
    s.committedTotal += paid;
    if (s.stack === 0) s.isAllIn = true;
  }

  private dealHoleCards(): void {
    for (const s of this.seats) {
      const a = this.deck.shift();
      const b = this.deck.shift();
      if (!a || !b) throw new Error('deck underflow');
      s.holeCards = [a, b];
    }
  }

  private firstPreflopActor(): number {
    if (this.isHeadsUp()) {
      // HU: button (SB) acts first preflop.
      return this.config.buttonSeat;
    }
    // 3+: UTG = left of BB.
    const sb = this.nextActiveSeatFrom(this.config.buttonSeat);
    const bb = this.nextActiveSeatFrom(sb);
    return this.nextActiveSeatFrom(bb);
  }

  private firstPostflopActor(): number {
    if (this.isHeadsUp()) {
      // HU: BB (non-button) acts first postflop.
      return this.nextActiveSeatFrom(this.config.buttonSeat);
    }
    // 3+: left of button.
    return this.nextActiveSeatFrom(this.config.buttonSeat);
  }

  nextActiveSeatFrom(start: number): number {
    // seats are 0..5 but we may only have a subset. Walk in seat-order.
    const seatIds = this.seats.map((s) => s.seat).sort((a, b) => a - b);
    const idx = seatIds.indexOf(start);
    const n = seatIds.length;
    for (let offset = 1; offset <= n; offset += 1) {
      const candidate = seatIds[(idx + offset) % n];
      if (candidate == null) continue;
      const seat = this.seats.find((s) => s.seat === candidate);
      if (seat && !seat.hasFolded && !seat.isAllIn) return candidate;
    }
    return start;
  }

  /** Everyone who hasn't folded (all-in counts as contending). */
  contendingSeats(): HandSeatState[] {
    return this.seats.filter((s) => !s.hasFolded);
  }

  /** Actable seats: not folded, not all-in. */
  actionableSeats(): HandSeatState[] {
    return this.seats.filter((s) => !s.hasFolded && !s.isAllIn);
  }

  amountToCallFor(seat: number): number {
    const s = this.seats.find((x) => x.seat === seat);
    if (!s) return 0;
    return Math.max(0, this.currentBet - s.committedThisStreet);
  }

  minimumRaiseTotalFor(seat: number): number | null {
    const s = this.seats.find((x) => x.seat === seat);
    if (!s) return null;
    const minDelta = this.lastRaiseSize || this.config.bigBlind;
    const needed = this.currentBet + minDelta - s.committedThisStreet;
    if (needed <= 0) return null;
    if (needed > s.stack) return s.stack + s.committedThisStreet; // shove
    return s.committedThisStreet + needed;
  }

  currentBetAmount(): number {
    return this.currentBet;
  }

  applyAction(seatId: number, action: PlayerAction): void {
    if (this.status !== 'playing') throw new Error('hand not in play');
    if (this.currentToAct !== seatId) throw new Error('not your turn');
    const seat = this.seats.find((s) => s.seat === seatId);
    if (!seat || seat.hasFolded || seat.isAllIn) throw new Error('cannot act');
    const toCall = this.amountToCallFor(seatId);

    switch (action.type) {
      case 'fold':
        seat.hasFolded = true;
        break;
      case 'check':
        if (toCall !== 0) throw new Error('cannot check, call required');
        break;
      case 'call': {
        const paid = Math.min(toCall, seat.stack);
        seat.stack -= paid;
        seat.committedThisStreet += paid;
        seat.committedTotal += paid;
        if (seat.stack === 0) seat.isAllIn = true;
        break;
      }
      case 'raise': {
        const targetThisStreet = action.amount;
        if (targetThisStreet <= seat.committedThisStreet) {
          throw new Error('raise must exceed committed');
        }
        const minTotal = this.minimumRaiseTotalFor(seatId);
        if (minTotal != null && targetThisStreet < minTotal && targetThisStreet < seat.stack + seat.committedThisStreet) {
          throw new Error('raise below minimum');
        }
        const addition = targetThisStreet - seat.committedThisStreet;
        const paid = Math.min(addition, seat.stack);
        seat.stack -= paid;
        seat.committedThisStreet += paid;
        seat.committedTotal += paid;
        if (seat.stack === 0) seat.isAllIn = true;
        const newBet = seat.committedThisStreet;
        const raiseDelta = newBet - this.currentBet;
        const isFullRaise = raiseDelta >= this.lastRaiseSize;
        if (newBet > this.currentBet) {
          this.currentBet = newBet;
          if (isFullRaise) {
            this.lastRaiseSize = raiseDelta;
            this.lastAggressor = seatId;
          }
        }
        break;
      }
    }

    this.advanceAfterAction(seatId);
  }

  private advanceAfterAction(lastActor: number): void {
    // only one contender left => hand ends with uncontested win
    if (this.contendingSeats().length === 1) {
      this.status = 'complete';
      this.currentToAct = null;
      return;
    }
    // all actionable seats have matched currentBet
    const actionable = this.actionableSeats();
    const allMatched =
      actionable.length === 0 ||
      actionable.every((s) => s.committedThisStreet === this.currentBet);
    const everyoneActed = this.hasEveryoneActedThisRound(lastActor);
    if (allMatched && everyoneActed) {
      this.completeStreet();
      return;
    }
    this.currentToAct = this.nextActiveSeatFrom(lastActor);
  }

  private hasEveryoneActedThisRound(lastActor: number): boolean {
    // action closes when we return to `streetStart` and everyone between has
    // either folded or matched. We track lastAggressor: action closes when
    // we'd next act on the last aggressor. If nobody raised this street,
    // action closes when we'd wrap back to streetStart after the last actor.
    const nextSeat = this.nextActiveSeatFrom(lastActor);
    const closeTarget = this.lastAggressor ?? this.streetStart;
    return nextSeat === closeTarget || this.actionableSeats().length <= 1;
  }

  private completeStreet(): void {
    // sweep committedThisStreet into committedTotal is already done per action
    for (const s of this.seats) s.committedThisStreet = 0;
    this.lastAggressor = null;

    switch (this.street) {
      case 'preflop':
        this.street = 'flop';
        this.dealBoard(3);
        break;
      case 'flop':
        this.street = 'turn';
        this.dealBoard(1);
        break;
      case 'turn':
        this.street = 'river';
        this.dealBoard(1);
        break;
      case 'river':
        this.status = 'complete';
        this.currentToAct = null;
        return;
    }

    this.currentBet = 0;
    this.lastRaiseSize = this.config.bigBlind;
    // first to act: post-flop = first active left of button. If only one
    // actionable seat remains, we skip straight to the next street until showdown.
    if (this.actionableSeats().length <= 1) {
      this.completeStreet();
      return;
    }
    this.streetStart = this.firstPostflopActor();
    this.currentToAct = this.firstPostflopActionable();
  }

  private firstPostflopActionable(): number {
    const seatIds = this.seats.map((s) => s.seat).sort((a, b) => a - b);
    const startIdx = seatIds.indexOf(this.firstPostflopActor());
    for (let offset = 0; offset < seatIds.length; offset += 1) {
      const id = seatIds[(startIdx + offset) % seatIds.length];
      if (id == null) continue;
      const s = this.seats.find((x) => x.seat === id);
      if (s && !s.hasFolded && !s.isAllIn) return id;
    }
    return this.firstPostflopActor();
  }

  private dealBoard(n: number): void {
    for (let i = 0; i < n; i += 1) {
      const c = this.deck.shift();
      if (!c) throw new Error('deck underflow');
      this.board.push(c);
    }
  }

  resolve(): HandResult {
    if (this.status !== 'complete') throw new Error('hand not complete');
    const contributions = this.seats.map((s) => ({
      seat: s.seat,
      contribution: s.committedTotal,
      folded: s.hasFolded,
    }));
    const pots = computeSidePots(contributions);
    const contenders = this.contendingSeats();

    // uncontested: one contender takes everything
    if (contenders.length === 1) {
      const winner = contenders[0]!;
      const totalPot = pots.reduce((acc, p) => acc + p.amount, 0);
      return {
        winners: [{ seat: winner.seat, amount: totalPot }],
        revealedHoleCards: {},
        showdown: false,
      };
    }

    // showdown: evaluate best 5 of each contender against this.board
    const evaluated = new Map(
      contenders.map((s) => [
        s.seat,
        evaluateBestHand([...(s.holeCards ?? []), ...this.board] as Card[]),
      ]),
    );

    const winnerSeats: Map<number, number> = new Map(); // seat -> amount won
    for (const pot of pots) {
      const eligible = pot.eligibleSeats.filter((seat) =>
        contenders.some((c) => c.seat === seat),
      );
      if (eligible.length === 0) continue;
      let bestScore = -Infinity;
      let winners: number[] = [];
      for (const seat of eligible) {
        const e = evaluated.get(seat);
        if (!e) continue;
        if (e.score > bestScore) {
          bestScore = e.score;
          winners = [seat];
        } else if (e.score === bestScore) {
          winners.push(seat);
        }
      }
      if (winners.length === 0) continue;
      const share = Math.floor(pot.amount / winners.length);
      const remainder = pot.amount - share * winners.length;
      winners.sort((a, b) => a - b); // deterministic leftover assignment
      for (let i = 0; i < winners.length; i += 1) {
        const seat = winners[i]!;
        const amt = share + (i < remainder ? 1 : 0);
        winnerSeats.set(seat, (winnerSeats.get(seat) ?? 0) + amt);
      }
    }

    const revealed: Record<number, Card[]> = {};
    for (const s of contenders) {
      if (s.holeCards) revealed[s.seat] = s.holeCards as Card[];
    }

    return {
      winners: Array.from(winnerSeats.entries()).map(([seat, amount]) => ({ seat, amount })),
      revealedHoleCards: revealed,
      showdown: true,
    };
  }
}
