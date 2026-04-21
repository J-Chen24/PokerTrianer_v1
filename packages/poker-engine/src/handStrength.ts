import type { Card, DecisionSpot, DrawPotential, HandStrengthTier } from '@pokertrainer/shared';

export function estimateHandStrength(spot: DecisionSpot): HandStrengthTier {
  if (spot.street === 'preflop') return preflopStrength(spot.heroCards);
  return postflopStrength(spot.heroCards, spot.communityCards);
}

export function estimateDrawPotential(spot: DecisionSpot): DrawPotential {
  if (spot.street === 'preflop' || spot.communityCards.length < 3) return 'none';
  const fourToFlush = hasFourToFlushDraw(spot.heroCards, spot.communityCards);
  const straightKind = straightDrawKind(spot.heroCards, spot.communityCards);
  if (fourToFlush || straightKind === 'openEnded') return 'solid';
  if (straightKind === 'gutshot') return 'weak';
  return 'none';
}

function hasFourToFlushDraw(hero: Card[], board: Card[]): boolean {
  for (const suit of ['c', 'd', 'h', 's'] as const) {
    let count = 0;
    for (const c of hero) if (c.suit === suit) count += 1;
    for (const c of board) if (c.suit === suit) count += 1;
    if (count >= 4 && hero.some((c) => c.suit === suit)) return true;
  }
  return false;
}

type StraightDrawKind = 'none' | 'gutshot' | 'openEnded';

function straightDrawKind(hero: Card[], board: Card[]): StraightDrawKind {
  const all = [...hero, ...board];
  const values = new Set(all.map((c) => c.rank as number));
  if (values.has(14)) values.add(1);
  const sorted = Array.from(values).sort((a, b) => a - b);
  if (sorted.length < 4) return 'none';

  for (let i = 0; i < sorted.length - 3; i += 1) {
    const s0 = sorted[i];
    const s3 = sorted[i + 3];
    if (s0 == null || s3 == null) continue;
    if (s3 - s0 === 3) return 'openEnded';
  }

  for (let low = 2; low <= 11; low += 1) {
    const window = [low, low + 1, low + 2, low + 3, low + 4];
    const present = window.filter((v) => values.has(v));
    if (present.length === 4) return 'gutshot';
  }

  return 'none';
}

function preflopStrength(heroCards: Card[]): HandStrengthTier {
  if (heroCards.length !== 2) return 'weak';
  const [a, b] = heroCards;
  if (!a || !b) return 'weak';
  const sorted = [a.rank, b.rank].sort((x, y) => y - x) as [number, number];
  const [hi, lo] = sorted;
  const isPair = hi === lo;
  const isSuited = a.suit === b.suit;
  const gap = Math.abs(hi - lo);
  const highCardCount = sorted.filter((r) => r >= 11).length;

  if (isPair && hi >= 12) return 'premium';
  if (hi === 14 && lo >= 12) return isSuited ? 'premium' : 'strong';
  if (isPair && hi >= 8) return 'strong';
  if (highCardCount === 2 && gap <= 2) return isSuited ? 'strong' : 'medium';
  if (isSuited && gap <= 2) return 'medium';
  return 'weak';
}

function postflopStrength(hero: Card[], board: Card[]): HandStrengthTier {
  const all = [...hero, ...board];
  const rankCounts = new Map<number, number>();
  for (const c of all) rankCounts.set(c.rank, (rankCounts.get(c.rank) ?? 0) + 1);
  const suitCounts = new Map<string, number>();
  for (const c of all) suitCounts.set(c.suit, (suitCounts.get(c.suit) ?? 0) + 1);

  if (Array.from(rankCounts.values()).some((v) => v >= 3)) return 'premium';

  const pairCount = Array.from(rankCounts.values()).filter((v) => v >= 2).length;
  if (pairCount >= 2) return 'strong';

  const heroPairsBoard = hero.some((h) => board.some((b) => b.rank === h.rank));
  const hasFlushDraw = Array.from(suitCounts.values()).some((v) => v === 4);

  if (heroPairsBoard) {
    const topBoardRank = board.reduce((acc, c) => Math.max(acc, c.rank), 0);
    const heroTopPair = hero.some((h) => h.rank === topBoardRank);
    return heroTopPair ? 'strong' : 'medium';
  }

  if (hasFlushDraw) return 'medium';

  const highestHeroRank = hero.reduce((acc, c) => Math.max(acc, c.rank), 0);
  return highestHeroRank === 14 ? 'medium' : 'weak';
}
