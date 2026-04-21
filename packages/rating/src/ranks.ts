export const RANK_NAMES = [
  'Bronze',
  'Silver',
  'Gold',
  'Platinum',
  'Diamond',
  'Master',
  'Grandmaster',
] as const;
export type RankName = (typeof RANK_NAMES)[number];

export const DIVISIONS = ['III', 'II', 'I'] as const;
export type Division = (typeof DIVISIONS)[number];

export interface RankTier {
  tier: RankName | 'Calibrating';
  division: Division | null;
  label: string;
  floor: number;
  ceiling: number;
}

export const CALIBRATING_LABEL = 'Calibrating';
export const CALIBRATION_MATCHES = 10;

/**
 * Simple linear MMR -> rank mapping. 1500 start, rank bands 200 MMR wide each,
 * 3 divisions per rank.
 *   Bronze III:     < 800
 *   Bronze II:      800-900
 *   Bronze I:       900-1000
 *   Silver III:     1000-1100
 *   ... up to Grandmaster I: >= 2800
 */
const BAND = 100;
const FIRST_RANK_FLOOR = 800;

const TIERS: RankTier[] = (() => {
  const out: RankTier[] = [];
  let floor = FIRST_RANK_FLOOR;
  for (const rank of RANK_NAMES) {
    for (let d = 0; d < DIVISIONS.length; d += 1) {
      const division = DIVISIONS[d]!;
      const ceiling = floor + BAND;
      out.push({
        tier: rank,
        division,
        label: `${rank} ${division}`,
        floor,
        ceiling,
      });
      floor = ceiling;
    }
  }
  return out;
})();

export function rankForMmr(mmr: number, matchesPlayed: number): RankTier {
  if (matchesPlayed < CALIBRATION_MATCHES) {
    return {
      tier: 'Calibrating',
      division: null,
      label: CALIBRATING_LABEL,
      floor: 0,
      ceiling: Number.POSITIVE_INFINITY,
    };
  }
  if (mmr < FIRST_RANK_FLOOR) {
    return TIERS[0]!;
  }
  for (const t of TIERS) {
    if (mmr >= t.floor && mmr < t.ceiling) return t;
  }
  return TIERS[TIERS.length - 1]!;
}

export function allRankTiers(): RankTier[] {
  return TIERS.slice();
}
