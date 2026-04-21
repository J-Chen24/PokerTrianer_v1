import { z } from 'zod';

import { playerActionSchema } from './actions';
import { cardSchema } from './cards';
import { positionSchema, streetSchema } from './positions';

// Match modes correspond to rank queues. Hyper / Turbo / Standard differ in
// blind level duration. Starting stacks and player counts are the same.
export const MATCH_MODES = ['hyper', 'turbo', 'standard'] as const;
export type MatchMode = (typeof MATCH_MODES)[number];

export function matchModeTitle(m: MatchMode): string {
  switch (m) {
    case 'hyper':
      return 'Hyper';
    case 'turbo':
      return 'Turbo';
    case 'standard':
      return 'Standard';
  }
}

export function matchModeLevelSeconds(m: MatchMode): number {
  switch (m) {
    case 'hyper':
      return 90;
    case 'turbo':
      return 120;
    case 'standard':
      return 180;
  }
}

export function matchModeAllowsSurrender(m: MatchMode): boolean {
  return m !== 'hyper';
}

export const seatStateSchema = z.object({
  seat: z.number().int().min(0).max(5),
  userId: z.string(),
  displayName: z.string(),
  stack: z.number().int().nonnegative(),
  hasFolded: z.boolean(),
  isAllIn: z.boolean(),
  committedThisStreet: z.number().int().nonnegative(),
  committedTotal: z.number().int().nonnegative(),
  isActive: z.boolean(),
  connected: z.boolean(),
  timeBankMs: z.number().int().nonnegative(),
  rankTier: z.string().nullable().default(null),
  mmr: z.number().int().nullable().default(null),
});
export type SeatState = z.infer<typeof seatStateSchema>;

export const publicHandStateSchema = z.object({
  handId: z.string(),
  handNumber: z.number().int().nonnegative(),
  buttonSeat: z.number().int().min(0).max(5),
  smallBlind: z.number().int().nonnegative(),
  bigBlind: z.number().int().nonnegative(),
  board: z.array(cardSchema).max(5),
  street: streetSchema,
  pot: z.number().int().nonnegative(),
  sidePots: z.array(z.number().int().nonnegative()).default([]),
  currentToAct: z.number().int().min(0).max(5).nullable(),
  amountToCall: z.number().int().nonnegative(),
  minimumRaiseTotal: z.number().int().nullable(),
  seats: z.array(seatStateSchema),
  actionDeadlineMs: z.number().int().nullable(),
});
export type PublicHandState = z.infer<typeof publicHandStateSchema>;

export const privateCardsSchema = z.object({
  handId: z.string(),
  seat: z.number().int(),
  cards: z.array(cardSchema).length(2),
});
export type PrivateCards = z.infer<typeof privateCardsSchema>;

// Client -> server
export const clientMessageSchema = z.discriminatedUnion('type', [
  z.object({
    type: z.literal('joinQueue'),
    mode: z.enum(MATCH_MODES),
  }),
  z.object({
    type: z.literal('leaveQueue'),
  }),
  z.object({
    type: z.literal('action'),
    handId: z.string(),
    action: playerActionSchema,
  }),
  z.object({
    type: z.literal('surrender'),
  }),
  z.object({
    type: z.literal('rejoin'),
    matchId: z.string(),
  }),
  z.object({
    type: z.literal('pong'),
    ts: z.number().int(),
  }),
]);
export type ClientMessage = z.infer<typeof clientMessageSchema>;

// Server -> client
export const serverMessageSchema = z.discriminatedUnion('type', [
  z.object({
    type: z.literal('queueUpdate'),
    mode: z.enum(MATCH_MODES),
    waiting: z.number().int(),
    waitSeconds: z.number().int(),
    ratingWindow: z.number().int(),
  }),
  z.object({
    type: z.literal('matchFound'),
    matchId: z.string(),
    mode: z.enum(MATCH_MODES),
    seat: z.number().int(),
    seats: z.array(seatStateSchema),
  }),
  z.object({
    type: z.literal('handStart'),
    matchId: z.string(),
    hand: publicHandStateSchema,
  }),
  z.object({
    type: z.literal('publicState'),
    matchId: z.string(),
    hand: publicHandStateSchema,
  }),
  z.object({
    type: z.literal('privateState'),
    matchId: z.string(),
    privateCards: privateCardsSchema,
  }),
  z.object({
    type: z.literal('actionApplied'),
    matchId: z.string(),
    handId: z.string(),
    seat: z.number().int(),
    action: playerActionSchema,
    resultingPot: z.number().int().nonnegative(),
  }),
  z.object({
    type: z.literal('handEnd'),
    matchId: z.string(),
    handId: z.string(),
    winners: z.array(
      z.object({
        seat: z.number().int(),
        amount: z.number().int(),
        cards: z.array(cardSchema).optional(),
      }),
    ),
    revealedHoleCards: z.record(z.string(), z.array(cardSchema)).optional(),
    heroDqsForHand: z.number().nullable().optional(),
  }),
  z.object({
    type: z.literal('matchEnd'),
    matchId: z.string(),
    placements: z.array(
      z.object({
        seat: z.number().int(),
        userId: z.string(),
        placement: z.number().int(),
        mmrBefore: z.number().int(),
        mmrAfter: z.number().int(),
        rankBefore: z.string(),
        rankAfter: z.string(),
        dqs: z.number(),
      }),
    ),
  }),
  z.object({
    type: z.literal('ratingUpdate'),
    mmr: z.number().int(),
    rankTier: z.string(),
    calibrating: z.boolean(),
    matchesPlayed: z.number().int(),
  }),
  z.object({
    type: z.literal('error'),
    code: z.string(),
    message: z.string(),
  }),
  z.object({
    type: z.literal('ping'),
    ts: z.number().int(),
  }),
]);
export type ServerMessage = z.infer<typeof serverMessageSchema>;

export { positionSchema };
