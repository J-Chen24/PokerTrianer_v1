import { describe, expect, it } from 'vitest';

import type { DecisionSpot } from '@pokertrainer/shared';

import { applyIdleDecay, DEFAULT_DECAY_CONFIG } from './decay';
import { aggregateDqs, scoreDecision } from './decisionQuality';
import {
  DEFAULT_RATING,
  updateGlicko,
  updateMultiplayer,
  type GlickoRating,
} from './glicko2';
import { updateHybrid } from './hybridMmr';
import { rankForMmr } from './ranks';

describe('Glicko-2', () => {
  it('raises a 1500/350 rating after beating a similar-rated opponent', () => {
    const r: GlickoRating = { ...DEFAULT_RATING };
    const after = updateGlicko(r, [{ opponent: { ...DEFAULT_RATING }, score: 1 }]);
    expect(after.mmr).toBeGreaterThan(1500);
    expect(after.rd).toBeLessThan(350);
  });

  it('lowers a 1500/350 rating after losing', () => {
    const r: GlickoRating = { ...DEFAULT_RATING };
    const after = updateGlicko(r, [{ opponent: { ...DEFAULT_RATING }, score: 0 }]);
    expect(after.mmr).toBeLessThan(1500);
    expect(after.rd).toBeLessThan(350);
  });

  it('updateMultiplayer in a 4-player SNG gives the winner the biggest gain', () => {
    const players = [1, 2, 3, 4].map((p) => ({
      rating: { ...DEFAULT_RATING },
      placement: p,
    }));
    const updated = updateMultiplayer(players);
    expect(updated[0]!.mmr).toBeGreaterThan(updated[1]!.mmr);
    expect(updated[1]!.mmr).toBeGreaterThan(updated[2]!.mmr);
    expect(updated[2]!.mmr).toBeGreaterThan(updated[3]!.mmr);
  });
});

describe('rankForMmr', () => {
  it('returns Calibrating for players with < 10 matches', () => {
    const r = rankForMmr(1800, 3);
    expect(r.label).toBe('Calibrating');
  });

  it('returns Bronze III for very low MMR', () => {
    const r = rankForMmr(600, 50);
    expect(r.label.startsWith('Bronze')).toBe(true);
  });

  it('returns a tier with MMR in range', () => {
    const r = rankForMmr(1500, 50);
    expect(r.floor).toBeLessThanOrEqual(1500);
    expect(r.ceiling).toBeGreaterThan(1500);
  });

  it('returns Grandmaster I for extremely high MMR', () => {
    const r = rankForMmr(9999, 100);
    expect(r.label).toBe('Grandmaster I');
  });
});

const aaSpot = (): DecisionSpot => ({
  id: 't',
  heroCards: [
    { rank: 14, suit: 's' },
    { rank: 14, suit: 'h' },
  ],
  communityCards: [],
  potSize: 15,
  effectiveStack: 180,
  heroPosition: 'BTN',
  street: 'preflop',
  scenarioType: 'preflopFacingRaise',
  difficulty: 'easy',
  source: 'builtIn',
  amountToCall: 9,
  minimumRaiseTotal: 24,
});

describe('decisionQuality.scoreDecision', () => {
  it('gives 100 when hero matches the heuristic recommendation', () => {
    const res = scoreDecision({ spot: aaSpot(), heroAction: { type: 'raise', amount: 24 } });
    expect(res.score).toBe(100);
  });

  it('penalizes folding a premium bucket', () => {
    const res = scoreDecision({ spot: aaSpot(), heroAction: { type: 'fold', amount: 0 } });
    expect(res.score).toBeLessThanOrEqual(20);
  });

  it('aggregates with a trimmed mean', () => {
    expect(aggregateDqs([0, 100, 100, 100, 100])).toBeGreaterThan(90);
    expect(aggregateDqs([])).toBe(0);
  });
});

describe('hybridMmr', () => {
  it('produces more gain for winning with high DQS than with low DQS', () => {
    const baseInputs = (dqs: number) => [
      {
        userId: 'hero',
        rating: { ...DEFAULT_RATING },
        placement: 1,
        dqs,
        matchesPlayed: 50,
      },
      {
        userId: 'v1',
        rating: { ...DEFAULT_RATING },
        placement: 2,
        dqs: 50,
        matchesPlayed: 50,
      },
      {
        userId: 'v2',
        rating: { ...DEFAULT_RATING },
        placement: 3,
        dqs: 50,
        matchesPlayed: 50,
      },
    ];
    const goodPlay = updateHybrid(baseInputs(95));
    const badPlay = updateHybrid(baseInputs(25));
    expect(goodPlay[0]!.combinedDelta).toBeGreaterThan(badPlay[0]!.combinedDelta);
  });

  it('reports calibrating until 10 matches played', () => {
    const result = updateHybrid([
      {
        userId: 'hero',
        rating: { ...DEFAULT_RATING },
        placement: 1,
        dqs: 70,
        matchesPlayed: 5,
      },
      {
        userId: 'v',
        rating: { ...DEFAULT_RATING },
        placement: 2,
        dqs: 50,
        matchesPlayed: 5,
      },
    ]);
    expect(result[0]!.calibrating).toBe(true);
    expect(result[0]!.rankBefore).toBe('Calibrating');
  });
});

describe('applyIdleDecay', () => {
  it('does nothing within the grace period', () => {
    const r: GlickoRating = { mmr: 2500, rd: 100, volatility: 0.06 };
    const unchanged = applyIdleDecay(
      r,
      new Date('2026-01-10'),
      new Date('2026-01-05'),
    );
    expect(unchanged.rd).toBe(100);
    expect(unchanged.mmr).toBe(2500);
  });

  it('inflates RD after the grace period', () => {
    const r: GlickoRating = { mmr: 1500, rd: 80, volatility: 0.06 };
    const after = applyIdleDecay(
      r,
      new Date('2026-02-01'),
      new Date('2026-01-01'),
      DEFAULT_DECAY_CONFIG,
    );
    expect(after.rd).toBeGreaterThan(80);
    expect(after.rd).toBeLessThanOrEqual(350);
  });

  it('nudges MMR down only above the decay threshold', () => {
    const config = { ...DEFAULT_DECAY_CONFIG };
    const high: GlickoRating = { mmr: 2700, rd: 80, volatility: 0.06 };
    const low: GlickoRating = { mmr: 1600, rd: 80, volatility: 0.06 };
    const highAfter = applyIdleDecay(
      high,
      new Date('2026-02-01'),
      new Date('2026-01-01'),
      config,
    );
    const lowAfter = applyIdleDecay(
      low,
      new Date('2026-02-01'),
      new Date('2026-01-01'),
      config,
    );
    expect(highAfter.mmr).toBeLessThan(high.mmr);
    expect(lowAfter.mmr).toBe(low.mmr);
  });
});
