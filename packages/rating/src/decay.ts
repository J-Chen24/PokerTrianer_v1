import type { GlickoRating } from './glicko2';

export interface DecayConfig {
  /** Days of inactivity before RD starts climbing. */
  graceDays: number;
  /** Daily RD inflation after grace period. */
  rdPerDay: number;
  /** Maximum RD cap (never inflate beyond the starting 350). */
  maxRd: number;
  /** Weekly MMR decay above a threshold (for rank-decay). */
  weeklyDecayMmrThreshold: number;
  /** Daily decay amount above the threshold, applied at the end of each idle day above the threshold. */
  decayPerDay: number;
}

export const DEFAULT_DECAY_CONFIG: DecayConfig = {
  graceDays: 7,
  rdPerDay: 10,
  maxRd: 350,
  weeklyDecayMmrThreshold: 2400, // Master+ tiers decay weekly
  decayPerDay: 4,
};

/**
 * Idle-period decay: inflates RD after a grace period and nudges very-high
 * ratings down slightly. Pure function.
 */
export function applyIdleDecay(
  rating: GlickoRating,
  now: Date,
  lastActiveAt: Date,
  config: DecayConfig = DEFAULT_DECAY_CONFIG,
): GlickoRating {
  const daysIdle = Math.max(0, (now.getTime() - lastActiveAt.getTime()) / 86_400_000);
  const daysPastGrace = Math.max(0, daysIdle - config.graceDays);
  const newRd = Math.min(config.maxRd, rating.rd + config.rdPerDay * daysPastGrace);
  const mmrDecay =
    rating.mmr > config.weeklyDecayMmrThreshold
      ? Math.min(rating.mmr - config.weeklyDecayMmrThreshold, config.decayPerDay * daysPastGrace)
      : 0;
  return {
    mmr: rating.mmr - mmrDecay,
    rd: newRd,
    volatility: rating.volatility,
  };
}
