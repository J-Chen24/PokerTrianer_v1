import { nanoid } from 'nanoid';

import {
  aggregateDqs,
  DEFAULT_RATING,
  rankForMmr,
  scoreDecision,
  updateHybrid,
  type GlickoRating,
} from '@pokertrainer/rating';
import type {
  MatchMode,
  PlayerAction,
  PublicHandState,
  SeatState,
  ServerMessage,
} from '@pokertrainer/shared';


import { blindLevelAt, blindLevelSeconds, MAX_SEATS, STARTING_STACK } from './blinds';
import { buildDecisionSpotForSeat } from './buildDecisionSpot';
import { seededRng, shuffledDeck } from './deck';
import { HandState, type HandSeatState } from './handState';

import type { Session } from '../sessionRegistry';

export interface MatchSeatState {
  seat: number;
  userId: string;
  displayName: string;
  stack: number;
  session: Session | null;
  connected: boolean;
  timeBankMs: number;
  eliminated: boolean;
  finalPlacement: number | null;
  surrendered: boolean;
  decisionScores: number[];
  rating: GlickoRating;
  matchesPlayedBefore: number;
}

export interface MatchOptions {
  mode: MatchMode;
  seed?: string;
  actionTimeoutMs?: number;
  initialTimeBankMs?: number;
  /** Per-user starting rating & match count. Defaults to guest (1500/350, 0 matches). */
  ratingLookup?: (userId: string) => { rating: GlickoRating; matchesPlayed: number };
  /** Called when the match finishes (for MatchHub cleanup). */
  onEnd?: (match: SngMatch) => void;
  /** Called every time we emit, for logging. */
  logger?: (label: string, data?: Record<string, unknown>) => void;
}

const DEFAULT_ACTION_TIMEOUT_MS = 15_000;
const DEFAULT_TIME_BANK_MS = 30_000;

/**
 * Six-max Sit-and-Go match. Drives blind escalation, hand orchestration,
 * placements, timers, surrender, and disconnect handling.
 */
export class SngMatch {
  readonly id = nanoid();
  readonly mode: MatchMode;
  readonly seed: string;
  readonly seats: MatchSeatState[] = [];
  private hand: HandState | null = null;
  private handConfig: { buttonSeat: number; handNumber: number } = {
    buttonSeat: 0,
    handNumber: 0,
  };
  private blindLevelIndex = 0;
  private blindLevelStartedAt = 0;
  private actionDeadlineAt: number | null = null;
  private timer: NodeJS.Timeout | null = null;
  private ended = false;
  private readonly onEnd: ((match: SngMatch) => void) | undefined;
  private readonly logger: MatchOptions['logger'];
  private readonly actionTimeoutMs: number;
  private readonly initialTimeBankMs: number;

  constructor(sessions: Session[], options: MatchOptions) {
    if (sessions.length < 2 || sessions.length > MAX_SEATS) {
      throw new Error('SngMatch requires 2-6 sessions');
    }
    this.mode = options.mode;
    this.seed = options.seed ?? nanoid();
    this.onEnd = options.onEnd;
    this.logger = options.logger;
    this.actionTimeoutMs = options.actionTimeoutMs ?? DEFAULT_ACTION_TIMEOUT_MS;
    this.initialTimeBankMs = options.initialTimeBankMs ?? DEFAULT_TIME_BANK_MS;

    for (let i = 0; i < sessions.length; i += 1) {
      const s = sessions[i]!;
      const rl = options.ratingLookup?.(s.userId) ?? {
        rating: { ...DEFAULT_RATING },
        matchesPlayed: 0,
      };
      this.seats.push({
        seat: i,
        userId: s.userId,
        displayName: s.displayName,
        stack: STARTING_STACK,
        session: s,
        connected: true,
        timeBankMs: this.initialTimeBankMs,
        eliminated: false,
        finalPlacement: null,
        surrendered: false,
        decisionScores: [],
        rating: rl.rating,
        matchesPlayedBefore: rl.matchesPlayed,
      });
      s.currentMatchId = this.id;
    }
  }

  /** Start the match: send matchFound and deal the first hand. */
  start(): void {
    this.blindLevelStartedAt = Date.now();
    // matchFound is per-session with its own seat
    for (const seat of this.seats) {
      seat.session?.send({
        type: 'matchFound',
        matchId: this.id,
        mode: this.mode,
        seat: seat.seat,
        seats: this.publicSeats(),
      });
    }
    this.dealNextHand();
  }

  shutdown(): void {
    if (this.ended) return;
    this.ended = true;
    if (this.timer) clearTimeout(this.timer);
    this.timer = null;
    for (const seat of this.seats) {
      if (seat.session) seat.session.currentMatchId = null;
    }
    this.onEnd?.(this);
  }

  applyAction(session: Session, action: PlayerAction): void {
    const seat = this.seatForSession(session);
    if (!seat) return;
    const hand = this.hand;
    if (!hand) return;
    // Score the hero decision BEFORE mutating state so we see the pre-action spot.
    const spot = buildDecisionSpotForSeat(
      hand,
      seat.seat,
      `${hand.config.handId}:${seat.seat}:${hand.street}`,
    );
    if (spot) {
      try {
        const result = scoreDecision({ spot, heroAction: action });
        seat.decisionScores.push(result.score);
      } catch {
        /* scoring failure must not block play */
      }
    }

    try {
      hand.applyAction(seat.seat, action);
    } catch (err) {
      session.send({ type: 'error', code: 'illegal_action', message: String(err) });
      return;
    }
    this.broadcast({
      type: 'actionApplied',
      matchId: this.id,
      handId: hand.config.handId,
      seat: seat.seat,
      action,
      resultingPot: this.totalPot(),
    });

    if (hand.status === 'complete') {
      this.finishHand();
    } else {
      this.broadcastPublicState();
      this.scheduleActionTimer();
    }
  }

  surrender(session: Session): void {
    const seat = this.seatForSession(session);
    if (!seat || seat.eliminated) return;
    seat.surrendered = true;
    seat.eliminated = true;
    seat.finalPlacement = this.nextPlacementForStack(seat.stack);
    const hand = this.hand;
    if (hand && hand.status === 'playing') {
      try {
        hand.applyAction(seat.seat, { type: 'fold', amount: 0 });
      } catch {
        /* ignore */
      }
      if ((hand.status as string) === 'complete') {
        this.finishHand();
        return;
      }
    }
    this.broadcastPublicState();
    if (this.tryEndMatch()) return;
    if (this.hand?.status === 'playing') this.scheduleActionTimer();
  }

  disconnect(session: Session): void {
    const seat = this.seatForSession(session);
    if (!seat) return;
    seat.connected = false;
    seat.session = null;
    // auto-fold if they owe action this hand
    const hand = this.hand;
    if (hand && hand.status === 'playing' && hand.currentToAct === seat.seat) {
      try {
        hand.applyAction(seat.seat, { type: 'fold', amount: 0 });
        this.broadcast({
          type: 'actionApplied',
          matchId: this.id,
          handId: hand.config.handId,
          seat: seat.seat,
          action: { type: 'fold', amount: 0 },
          resultingPot: this.totalPot(),
        });
        if ((hand.status as string) === 'complete') return this.finishHand();
      } catch {
        /* ignore */
      }
    }
    this.broadcastPublicState();
  }

  reattach(session: Session): void {
    const seat = this.seats.find((s) => s.userId === session.userId);
    if (!seat) return;
    seat.connected = true;
    seat.session = session;
    session.currentMatchId = this.id;
    if (this.hand) {
      const hole = this.hand.seats.find((hs) => hs.seat === seat.seat)?.holeCards ?? null;
      if (hole) {
        session.send({
          type: 'privateState',
          matchId: this.id,
          privateCards: { handId: this.hand.config.handId, seat: seat.seat, cards: hole },
        });
      }
      session.send({
        type: 'publicState',
        matchId: this.id,
        hand: this.buildPublicHandState(),
      });
    }
  }

  // ---- internals ----

  private seatForSession(session: Session): MatchSeatState | null {
    return this.seats.find((s) => s.userId === session.userId) ?? null;
  }

  private activeSeats(): MatchSeatState[] {
    return this.seats.filter((s) => !s.eliminated);
  }

  private totalPot(): number {
    if (!this.hand) return 0;
    return this.hand.seats.reduce((acc, s) => acc + s.committedTotal, 0);
  }

  private dealNextHand(): void {
    if (this.activeSeats().length <= 1) {
      this.tryEndMatch();
      return;
    }
    this.handConfig.handNumber += 1;
    this.handConfig.buttonSeat = this.nextButtonSeat();
    const level = this.currentBlindLevel();
    const rng = seededRng(`${this.seed}:${this.handConfig.handNumber}`);
    const deck = shuffledDeck(rng);

    const activeHandSeats: HandSeatState[] = this.activeSeats().map((ms) => ({
      seat: ms.seat,
      userId: ms.userId,
      stack: ms.stack,
      hasFolded: false,
      isAllIn: ms.stack === 0,
      committedThisStreet: 0,
      committedTotal: 0,
      holeCards: null,
      active: true,
    }));

    this.hand = new HandState(
      {
        handId: nanoid(),
        handNumber: this.handConfig.handNumber,
        buttonSeat: this.handConfig.buttonSeat,
        smallBlind: level.smallBlind,
        bigBlind: level.bigBlind,
        ante: level.ante,
      },
      activeHandSeats,
      deck,
    );

    // Send private hole cards to each seat, public handStart to all.
    for (const ms of this.activeSeats()) {
      const hs = this.hand.seats.find((x) => x.seat === ms.seat);
      if (hs?.holeCards && ms.session) {
        ms.session.send({
          type: 'privateState',
          matchId: this.id,
          privateCards: {
            handId: this.hand.config.handId,
            seat: ms.seat,
            cards: hs.holeCards as never,
          },
        });
      }
    }
    this.broadcast({
      type: 'handStart',
      matchId: this.id,
      hand: this.buildPublicHandState(),
    });
    this.scheduleActionTimer();
  }

  private scheduleActionTimer(): void {
    if (this.timer) clearTimeout(this.timer);
    if (!this.hand || this.hand.status !== 'playing' || this.hand.currentToAct == null) {
      this.actionDeadlineAt = null;
      return;
    }
    const seatId = this.hand.currentToAct;
    const seat = this.seats.find((s) => s.seat === seatId);
    const bank = seat?.timeBankMs ?? 0;
    const timeoutMs = this.actionTimeoutMs + bank;
    this.actionDeadlineAt = Date.now() + timeoutMs;
    this.timer = setTimeout(() => this.onActionTimeout(seatId), timeoutMs);
  }

  private onActionTimeout(seatId: number): void {
    if (!this.hand || this.hand.currentToAct !== seatId) return;
    const seat = this.seats.find((s) => s.seat === seatId);
    if (seat) seat.timeBankMs = 0;
    const toCall = this.hand.amountToCallFor(seatId);
    const action: PlayerAction =
      toCall === 0 ? { type: 'check', amount: 0 } : { type: 'fold', amount: 0 };
    try {
      this.hand.applyAction(seatId, action);
    } catch {
      /* ignore */
    }
    this.broadcast({
      type: 'actionApplied',
      matchId: this.id,
      handId: this.hand.config.handId,
      seat: seatId,
      action,
      resultingPot: this.totalPot(),
    });
    if (this.hand.status === 'complete') return this.finishHand();
    this.broadcastPublicState();
    this.scheduleActionTimer();
  }

  private finishHand(): void {
    if (!this.hand) return;
    if (this.timer) clearTimeout(this.timer);
    const result = this.hand.resolve();

    // Reconcile: HandState's seat.stack already reflects mid-hand deductions.
    // Stack at end of hand = post-deduction stack + any winnings for this seat.
    for (const ms of this.activeSeats()) {
      const hs = this.hand.seats.find((x) => x.seat === ms.seat);
      const won = result.winners.find((w) => w.seat === ms.seat)?.amount ?? 0;
      if (hs) ms.stack = hs.stack + won;
    }

    this.broadcast({
      type: 'handEnd',
      matchId: this.id,
      handId: this.hand.config.handId,
      winners: result.winners.map((w) => {
        const cards = result.revealedHoleCards[w.seat];
        return cards ? { seat: w.seat, amount: w.amount, cards } : { seat: w.seat, amount: w.amount };
      }),
      revealedHoleCards: result.showdown
        ? (Object.fromEntries(
            Object.entries(result.revealedHoleCards).map(([k, v]) => [k, v]),
          ) as Record<string, never>)
        : undefined,
    });

    this.eliminateZeroStacks();
    this.hand = null;

    if (this.tryEndMatch()) return;
    this.maybeAdvanceBlinds();
    this.dealNextHand();
  }

  private eliminateZeroStacks(): void {
    for (const s of this.activeSeats()) {
      if (s.stack <= 0) {
        s.eliminated = true;
        s.finalPlacement = this.nextPlacement();
      }
    }
  }

  private tryEndMatch(): boolean {
    const active = this.activeSeats();
    if (active.length > 1) return false;
    if (active.length === 1) {
      const winner = active[0]!;
      winner.finalPlacement = 1;
    }

    const hybridInputs = this.seats.map((s) => ({
      userId: s.userId,
      rating: s.rating,
      placement: s.finalPlacement ?? this.seats.length,
      dqs: aggregateDqs(s.decisionScores),
      matchesPlayed: s.matchesPlayedBefore,
    }));
    const hybrid = updateHybrid(hybridInputs);

    const placements = this.seats
      .map((s) => {
        const h = hybrid.find((x) => x.userId === s.userId);
        return {
          seat: s.seat,
          userId: s.userId,
          placement: s.finalPlacement ?? this.seats.length,
          mmrBefore: Math.round(h?.ratingBefore.mmr ?? s.rating.mmr),
          mmrAfter: Math.round(h?.ratingAfter.mmr ?? s.rating.mmr),
          rankBefore: h?.rankBefore ?? rankForMmr(s.rating.mmr, s.matchesPlayedBefore).label,
          rankAfter:
            h?.rankAfter ?? rankForMmr(s.rating.mmr, s.matchesPlayedBefore + 1).label,
          dqs: Math.round(h?.dqs ?? 0),
        };
      })
      .sort((a, b) => a.placement - b.placement);

    // Emit per-seat ratingUpdate so clients can react immediately.
    for (const seat of this.seats) {
      const h = hybrid.find((x) => x.userId === seat.userId);
      if (!h) continue;
      seat.session?.send({
        type: 'ratingUpdate',
        mmr: Math.round(h.ratingAfter.mmr),
        rankTier: h.rankAfter,
        calibrating: h.calibrating,
        matchesPlayed: h.matchesPlayedAfter,
      });
    }

    this.broadcast({ type: 'matchEnd', matchId: this.id, placements });
    this.shutdown();
    return true;
  }

  private nextPlacement(): number {
    const eliminated = this.seats.filter((s) => s.eliminated && s.finalPlacement != null).length;
    return this.seats.length - eliminated;
  }

  private nextPlacementForStack(_stack: number): number {
    return this.nextPlacement();
  }

  private maybeAdvanceBlinds(): void {
    const elapsed = Date.now() - this.blindLevelStartedAt;
    const levelMs = blindLevelSeconds(this.mode) * 1000;
    if (elapsed >= levelMs) {
      this.blindLevelIndex += 1;
      this.blindLevelStartedAt = Date.now();
    }
  }

  private currentBlindLevel() {
    return blindLevelAt(this.blindLevelIndex);
  }

  private nextButtonSeat(): number {
    if (this.handConfig.handNumber === 1) {
      return this.activeSeats()[0]!.seat;
    }
    // move clockwise among active seats
    const activeIds = this.activeSeats().map((s) => s.seat).sort((a, b) => a - b);
    const idx = activeIds.indexOf(this.handConfig.buttonSeat);
    return activeIds[(idx + 1) % activeIds.length] ?? activeIds[0]!;
  }

  private publicSeats(): SeatState[] {
    return this.seats.map((s) => ({
      seat: s.seat,
      userId: s.userId,
      displayName: s.displayName,
      stack: s.stack,
      hasFolded: this.hand?.seats.find((hs) => hs.seat === s.seat)?.hasFolded ?? false,
      isAllIn: this.hand?.seats.find((hs) => hs.seat === s.seat)?.isAllIn ?? false,
      committedThisStreet:
        this.hand?.seats.find((hs) => hs.seat === s.seat)?.committedThisStreet ?? 0,
      committedTotal:
        this.hand?.seats.find((hs) => hs.seat === s.seat)?.committedTotal ?? 0,
      isActive: !s.eliminated,
      connected: s.connected,
      timeBankMs: s.timeBankMs,
      rankTier: null,
      mmr: null,
    }));
  }

  private buildPublicHandState(): PublicHandState {
    if (!this.hand) throw new Error('no hand');
    const seatToAct = this.hand.currentToAct;
    return {
      handId: this.hand.config.handId,
      handNumber: this.hand.config.handNumber,
      buttonSeat: this.hand.config.buttonSeat,
      smallBlind: this.hand.config.smallBlind,
      bigBlind: this.hand.config.bigBlind,
      board: [...this.hand.board],
      street: this.hand.street,
      pot: this.totalPot(),
      sidePots: [],
      currentToAct: seatToAct,
      amountToCall: seatToAct == null ? 0 : this.hand.amountToCallFor(seatToAct),
      minimumRaiseTotal: seatToAct == null ? null : this.hand.minimumRaiseTotalFor(seatToAct),
      seats: this.publicSeats(),
      actionDeadlineMs: this.actionDeadlineAt,
    };
  }

  private broadcastPublicState(): void {
    if (!this.hand) return;
    this.broadcast({
      type: 'publicState',
      matchId: this.id,
      hand: this.buildPublicHandState(),
    });
  }

  private broadcast(msg: ServerMessage): void {
    this.logger?.(msg.type, { matchId: this.id });
    for (const s of this.seats) {
      s.session?.send(msg);
    }
  }
}
