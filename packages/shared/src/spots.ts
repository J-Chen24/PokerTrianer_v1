import { z } from 'zod';

import { cardSchema } from './cards';
import { positionSchema, streetSchema } from './positions';

export const SPOT_SCENARIOS = [
  'preflopFacingRaise',
  'cBetDecision',
  'facingBet',
  'bluffCatch',
  'valueBet',
] as const;
export type SpotScenarioType = (typeof SPOT_SCENARIOS)[number];

export function spotScenarioTitle(s: SpotScenarioType): string {
  switch (s) {
    case 'preflopFacingRaise':
      return 'Preflop Facing Raise';
    case 'cBetDecision':
      return 'C-Bet Decision';
    case 'facingBet':
      return 'Facing Bet';
    case 'bluffCatch':
      return 'Bluff Catch';
    case 'valueBet':
      return 'Value Bet';
  }
}

export const SPOT_DIFFICULTIES = ['easy', 'medium', 'hard'] as const;
export type SpotDifficulty = (typeof SPOT_DIFFICULTIES)[number];

export function spotDifficultyTitle(d: SpotDifficulty): string {
  return d.charAt(0).toUpperCase() + d.slice(1);
}

export const SPOT_SOURCES = ['builtIn', 'custom', 'gameMode'] as const;
export type SpotSource = (typeof SPOT_SOURCES)[number];

export function spotSourceTitle(s: SpotSource): string {
  switch (s) {
    case 'builtIn':
      return 'Built-In';
    case 'custom':
      return 'Custom';
    case 'gameMode':
      return 'Game Mode';
  }
}

export const SPOT_SOURCE_FILTERS = ['all', 'builtIn', 'custom', 'gameMode'] as const;
export type SpotSourceFilter = (typeof SPOT_SOURCE_FILTERS)[number];

export function spotSourceFilterTitle(f: SpotSourceFilter): string {
  if (f === 'all') return 'All';
  return spotSourceTitle(f);
}

export function filterMatches(filter: SpotSourceFilter, src: SpotSource): boolean {
  if (filter === 'all') return true;
  return filter === src;
}

export const decisionSpotSchema = z.object({
  id: z.string(),
  heroCards: z.array(cardSchema).length(2),
  communityCards: z.array(cardSchema).max(5),
  potSize: z.number().int().nonnegative(),
  effectiveStack: z.number().int().nonnegative(),
  heroPosition: positionSchema,
  street: streetSchema,
  scenarioType: z.enum(SPOT_SCENARIOS),
  difficulty: z.enum(SPOT_DIFFICULTIES),
  source: z.enum(SPOT_SOURCES).default('builtIn'),
  amountToCall: z.number().int().nonnegative(),
  minimumRaiseTotal: z.number().int().positive().nullable().default(null),
});

export type DecisionSpot = z.infer<typeof decisionSpotSchema>;

export function spotSummaryTitle(spot: DecisionSpot): string {
  const cards = spot.heroCards.map((c) => `${c.rank}${c.suit}`).join(' ');
  return `${spot.street} ${spot.heroPosition} ${cards}`;
}
