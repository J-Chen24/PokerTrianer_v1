import { updateMultiplayer, type GlickoRating } from './glicko2';
import { rankForMmr } from './ranks';

export interface MatchPlayerInput {
  userId: string;
  rating: GlickoRating;
  placement: number;
  dqs: number; // 0-100
  matchesPlayed: number;
}

export interface MatchPlayerOutput {
  userId: string;
  ratingBefore: GlickoRating;
  ratingAfter: GlickoRating;
  glickoDelta: number;
  dqsDelta: number;
  combinedDelta: number;
  placement: number;
  dqs: number;
  rankBefore: string;
  rankAfter: string;
  calibrating: boolean;
  matchesPlayedAfter: number;
}

export interface HybridWeights {
  placementWeight: number;
  dqsWeight: number;
}

export const DEFAULT_HYBRID_WEIGHTS: HybridWeights = {
  placementWeight: 0.7,
  dqsWeight: 0.3,
};

/**
 * Applies placement-based Glicko-2 update, then blends a DQS-derived delta so
 * that lucky winners who played badly gain less, and unlucky losers who played
 * well lose less. DQS contribution is scaled to roughly match the variance of
 * a pure placement delta for a mid-MMR player.
 */
export function updateHybrid(
  inputs: MatchPlayerInput[],
  weights: HybridWeights = DEFAULT_HYBRID_WEIGHTS,
): MatchPlayerOutput[] {
  const glickoPlayers = inputs.map((p) => ({
    rating: p.rating,
    placement: p.placement,
  }));
  const updated = updateMultiplayer(glickoPlayers);

  const results: MatchPlayerOutput[] = [];
  for (let i = 0; i < inputs.length; i += 1) {
    const before = inputs[i]!.rating;
    const afterGlicko = updated[i]!;
    const glickoDelta = afterGlicko.mmr - before.mmr;
    // DQS delta: (dqs - 50) maps to a signed nudge. +50 DQS points = +
    // (dqsScale) mmr. Default scale 8 gives ~+/- 400 range at extremes.
    const dqsScale = 8;
    const dqsDelta = ((inputs[i]!.dqs - 50) / 50) * dqsScale * 50;

    const combinedDelta =
      glickoDelta * weights.placementWeight + dqsDelta * weights.dqsWeight;
    const afterMmr = before.mmr + combinedDelta;
    const finalAfter: GlickoRating = {
      mmr: afterMmr,
      rd: afterGlicko.rd,
      volatility: afterGlicko.volatility,
    };
    const matchesPlayedAfter = inputs[i]!.matchesPlayed + 1;
    const calibrating = matchesPlayedAfter < 10;

    results.push({
      userId: inputs[i]!.userId,
      ratingBefore: before,
      ratingAfter: finalAfter,
      glickoDelta,
      dqsDelta,
      combinedDelta,
      placement: inputs[i]!.placement,
      dqs: inputs[i]!.dqs,
      rankBefore: rankForMmr(before.mmr, inputs[i]!.matchesPlayed).label,
      rankAfter: rankForMmr(afterMmr, matchesPlayedAfter).label,
      calibrating,
      matchesPlayedAfter,
    });
  }
  return results;
}
