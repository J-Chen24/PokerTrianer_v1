import {
  boolean,
  index,
  integer,
  jsonb,
  pgTable,
  primaryKey,
  real,
  serial,
  text,
  timestamp,
  uuid,
} from 'drizzle-orm/pg-core';

/** Accounts. clerk_id may be null for anonymous/guest sessions. */
export const users = pgTable('users', {
  id: uuid('id').primaryKey().defaultRandom(),
  clerkId: text('clerk_id').unique(),
  displayName: text('display_name').notNull(),
  mmr: integer('mmr').notNull().default(1500),
  rd: integer('rd').notNull().default(350),
  rankTier: text('rank_tier').notNull().default('calibrating'),
  matchesPlayed: integer('matches_played').notNull().default(0),
  calibrating: boolean('calibrating').notNull().default(true),
  settings: jsonb('settings').$type<Record<string, unknown>>().default({}).notNull(),
  createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
});

export const matches = pgTable('matches', {
  id: uuid('id').primaryKey().defaultRandom(),
  mode: text('mode').notNull(), // hyper|turbo|standard
  seed: text('seed').notNull(),
  startedAt: timestamp('started_at', { withTimezone: true }).notNull().defaultNow(),
  endedAt: timestamp('ended_at', { withTimezone: true }),
  finalized: boolean('finalized').notNull().default(false),
});

export const matchPlayers = pgTable(
  'match_players',
  {
    matchId: uuid('match_id').notNull().references(() => matches.id),
    userId: uuid('user_id').notNull().references(() => users.id),
    seat: integer('seat').notNull(),
    startingStack: integer('starting_stack').notNull(),
    finalPlacement: integer('final_placement'),
    mmrBefore: integer('mmr_before').notNull(),
    mmrAfter: integer('mmr_after'),
    rdBefore: integer('rd_before').notNull(),
    rdAfter: integer('rd_after'),
    dqs: real('dqs'),
    surrendered: boolean('surrendered').notNull().default(false),
  },
  (t) => ({
    pk: primaryKey({ columns: [t.matchId, t.userId] }),
    matchIdx: index('match_players_match_idx').on(t.matchId),
    userIdx: index('match_players_user_idx').on(t.userId),
  }),
);

export const hands = pgTable(
  'hands',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    matchId: uuid('match_id').references(() => matches.id),
    handNumber: integer('hand_number').notNull(),
    boardRunout: jsonb('board_runout').$type<unknown[]>().notNull().default([]),
    potResult: jsonb('pot_result').$type<Record<string, unknown>>().notNull().default({}),
    seed: text('seed').notNull(),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (t) => ({
    matchIdx: index('hands_match_idx').on(t.matchId),
  }),
);

export const actions = pgTable(
  'actions',
  {
    id: serial('id').primaryKey(),
    handId: uuid('hand_id').notNull().references(() => hands.id),
    seq: integer('seq').notNull(),
    userId: uuid('user_id').notNull().references(() => users.id),
    street: text('street').notNull(),
    action: text('action').notNull(),
    amount: integer('amount').notNull().default(0),
    timeMs: integer('time_ms').notNull().default(0),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (t) => ({
    handIdx: index('actions_hand_idx').on(t.handId, t.seq),
  }),
);

/** Hole cards stored server-side; never sent to non-owners in live API responses. */
export const holeCards = pgTable(
  'hole_cards',
  {
    handId: uuid('hand_id').notNull().references(() => hands.id),
    userId: uuid('user_id').notNull().references(() => users.id),
    cards: jsonb('cards').$type<unknown[]>().notNull(),
  },
  (t) => ({
    pk: primaryKey({ columns: [t.handId, t.userId] }),
  }),
);

export const heroDecisions = pgTable(
  'hero_decisions',
  {
    id: serial('id').primaryKey(),
    actionId: integer('action_id').notNull().references(() => actions.id),
    userId: uuid('user_id').notNull().references(() => users.id),
    dqs: real('dqs').notNull(),
    reasonable: boolean('reasonable').notNull(),
    heuristicNotes: jsonb('heuristic_notes').$type<Record<string, unknown>>().notNull(),
  },
  (t) => ({
    userIdx: index('hero_decisions_user_idx').on(t.userId),
  }),
);

export const reviewEntries = pgTable(
  'review_entries',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    userId: uuid('user_id').notNull().references(() => users.id),
    spotId: text('spot_id').notNull(),
    spot: jsonb('spot').$type<Record<string, unknown>>().notNull(),
    action: jsonb('action').$type<Record<string, unknown>>().notNull(),
    feedback: jsonb('feedback').$type<Record<string, unknown>>().notNull(),
    handId: uuid('hand_id').references(() => hands.id),
    source: text('source').notNull().default('training'), // training|ranked
    tags: jsonb('tags').$type<string[]>().notNull().default([]),
    note: text('note'),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (t) => ({
    userIdx: index('review_entries_user_idx').on(t.userId, t.createdAt),
  }),
);

export const trainingSessions = pgTable('training_sessions', {
  id: uuid('id').primaryKey().defaultRandom(),
  userId: uuid('user_id').notNull().references(() => users.id),
  filter: jsonb('filter').$type<Record<string, unknown>>().notNull(),
  summary: jsonb('summary').$type<Record<string, unknown>>(),
  createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
});

export const trainingDecisions = pgTable(
  'training_decisions',
  {
    id: serial('id').primaryKey(),
    sessionId: uuid('session_id').notNull().references(() => trainingSessions.id),
    userId: uuid('user_id').notNull().references(() => users.id),
    spotId: text('spot_id').notNull(),
    action: jsonb('action').$type<Record<string, unknown>>().notNull(),
    feedback: jsonb('feedback').$type<Record<string, unknown>>().notNull(),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (t) => ({
    sessionIdx: index('training_decisions_session_idx').on(t.sessionId),
  }),
);

export const customSpots = pgTable(
  'custom_spots',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    userId: uuid('user_id').notNull().references(() => users.id),
    spec: jsonb('spec').$type<Record<string, unknown>>().notNull(),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (t) => ({
    userIdx: index('custom_spots_user_idx').on(t.userId),
  }),
);

/** Stub tables for Phase 10/11 research surfaces. Shapes are open JSON for later. */
export const spotPacks = pgTable('spot_packs', {
  id: uuid('id').primaryKey().defaultRandom(),
  userId: uuid('user_id').notNull().references(() => users.id),
  spec: jsonb('spec').$type<Record<string, unknown>>().notNull(),
  createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
});

export const benchmarkRuns = pgTable('benchmark_runs', {
  id: uuid('id').primaryKey().defaultRandom(),
  userId: uuid('user_id').notNull().references(() => users.id),
  summary: jsonb('summary').$type<Record<string, unknown>>().notNull(),
  createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
});

export const experimentPresets = pgTable('experiment_presets', {
  id: uuid('id').primaryKey().defaultRandom(),
  userId: uuid('user_id').notNull().references(() => users.id),
  spec: jsonb('spec').$type<Record<string, unknown>>().notNull(),
  createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
});

export const strategyProfiles = pgTable('strategy_profiles', {
  id: uuid('id').primaryKey().defaultRandom(),
  userId: uuid('user_id').notNull().references(() => users.id),
  spec: jsonb('spec').$type<Record<string, unknown>>().notNull(),
  createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
});

export const offlineAnalysisQueue = pgTable('offline_analysis_queue', {
  id: uuid('id').primaryKey().defaultRandom(),
  userId: uuid('user_id').notNull().references(() => users.id),
  hand: jsonb('hand').$type<Record<string, unknown>>().notNull(),
  state: text('state').notNull().default('pending'),
  lastAttemptAt: timestamp('last_attempt_at', { withTimezone: true }),
  failureCount: integer('failure_count').notNull().default(0),
  createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
});
