import type { Card } from '@pokertrainer/shared';

export const HAND_CATEGORIES = [
  'highCard',
  'pair',
  'twoPair',
  'threeKind',
  'straight',
  'flush',
  'fullHouse',
  'fourKind',
  'straightFlush',
] as const;
export type HandCategory = (typeof HAND_CATEGORIES)[number];

export interface EvaluatedHand {
  category: HandCategory;
  categoryRank: number;
  kickers: number[];
  score: number;
  bestFive: Card[];
}

const CATEGORY_SCORE: Record<HandCategory, number> = {
  highCard: 0,
  pair: 1,
  twoPair: 2,
  threeKind: 3,
  straight: 4,
  flush: 5,
  fullHouse: 6,
  fourKind: 7,
  straightFlush: 8,
};

/**
 * Evaluates best 5-card hand from 5-7 cards. Returns a comparable score
 * (bigger is better). Handles A-low (wheel) straights. Deterministic.
 */
export function evaluateBestHand(cards: Card[]): EvaluatedHand {
  if (cards.length < 5) {
    throw new Error('evaluateBestHand requires at least 5 cards');
  }
  let best: EvaluatedHand | null = null;
  for (const combo of combinations(cards, 5)) {
    const h = evaluateFive(combo);
    if (!best || h.score > best.score) best = h;
  }
  if (!best) throw new Error('Unreachable');
  return best;
}

function evaluateFive(cards: Card[]): EvaluatedHand {
  const ranks = cards.map((c) => c.rank).sort((a, b) => b - a);
  const suits = cards.map((c) => c.suit);

  const rankCounts = new Map<number, number>();
  for (const r of ranks) rankCounts.set(r, (rankCounts.get(r) ?? 0) + 1);
  const sortedByCount = Array.from(rankCounts.entries()).sort((a, b) => {
    if (b[1] !== a[1]) return b[1] - a[1];
    return b[0] - a[0];
  });

  const isFlush = suits.every((s) => s === suits[0]);

  const uniqueDesc = Array.from(new Set(ranks)).sort((a, b) => b - a);
  const straightHigh = detectStraight(uniqueDesc);

  let category: HandCategory;
  let kickers: number[];

  if (isFlush && straightHigh != null) {
    category = 'straightFlush';
    kickers = [straightHigh];
  } else if (sortedByCount[0]?.[1] === 4) {
    category = 'fourKind';
    const quadRank = sortedByCount[0][0];
    const kicker = ranks.find((r) => r !== quadRank) ?? 0;
    kickers = [quadRank, kicker];
  } else if (sortedByCount[0]?.[1] === 3 && sortedByCount[1]?.[1] === 2) {
    category = 'fullHouse';
    kickers = [sortedByCount[0][0], sortedByCount[1][0]];
  } else if (isFlush) {
    category = 'flush';
    kickers = ranks.slice(0, 5);
  } else if (straightHigh != null) {
    category = 'straight';
    kickers = [straightHigh];
  } else if (sortedByCount[0]?.[1] === 3) {
    category = 'threeKind';
    const trip = sortedByCount[0][0];
    const others = ranks.filter((r) => r !== trip).slice(0, 2);
    kickers = [trip, ...others];
  } else if (sortedByCount[0]?.[1] === 2 && sortedByCount[1]?.[1] === 2) {
    category = 'twoPair';
    const hi = sortedByCount[0][0];
    const lo = sortedByCount[1][0];
    const kicker = ranks.find((r) => r !== hi && r !== lo) ?? 0;
    kickers = [hi, lo, kicker];
  } else if (sortedByCount[0]?.[1] === 2) {
    category = 'pair';
    const pairRank = sortedByCount[0][0];
    const others = ranks.filter((r) => r !== pairRank).slice(0, 3);
    kickers = [pairRank, ...others];
  } else {
    category = 'highCard';
    kickers = ranks.slice(0, 5);
  }

  const score = scoreOf(category, kickers);
  return {
    category,
    categoryRank: CATEGORY_SCORE[category],
    kickers,
    score,
    bestFive: [...cards],
  };
}

function detectStraight(uniqueDesc: number[]): number | null {
  if (uniqueDesc.length < 5) return null;
  for (let i = 0; i <= uniqueDesc.length - 5; i += 1) {
    const top = uniqueDesc[i];
    const bot = uniqueDesc[i + 4];
    if (top == null || bot == null) continue;
    if (top - bot === 4) return top;
  }
  if (
    uniqueDesc.includes(14) &&
    uniqueDesc.includes(5) &&
    uniqueDesc.includes(4) &&
    uniqueDesc.includes(3) &&
    uniqueDesc.includes(2)
  ) {
    return 5;
  }
  return null;
}

function scoreOf(category: HandCategory, kickers: number[]): number {
  let base = CATEGORY_SCORE[category] * 1e10;
  let mult = 1e8;
  for (const k of kickers) {
    base += k * mult;
    mult /= 100;
  }
  return base;
}

function* combinations<T>(arr: T[], k: number): Generator<T[]> {
  const n = arr.length;
  if (k > n) return;
  const indices = Array.from({ length: k }, (_, i) => i);
  yield indices.map((i) => arr[i]!);
  while (true) {
    let i = k - 1;
    while (i >= 0 && (indices[i] ?? 0) === i + n - k) i -= 1;
    if (i < 0) return;
    indices[i] = (indices[i] ?? 0) + 1;
    for (let j = i + 1; j < k; j += 1) {
      indices[j] = (indices[j - 1] ?? 0) + 1;
    }
    yield indices.map((idx) => arr[idx]!);
  }
}

export function compareHands(a: EvaluatedHand, b: EvaluatedHand): number {
  return a.score - b.score;
}
