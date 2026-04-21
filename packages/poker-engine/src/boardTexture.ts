import type {
  BoardTextureCategory,
  BoardTextureProfile,
  Card,
} from '@pokertrainer/shared';
import { PREFLOP_DEFAULT_BOARD } from '@pokertrainer/shared';

export function classifyBoardTexture(board: Card[]): BoardTextureProfile {
  if (board.length < 3) return { ...PREFLOP_DEFAULT_BOARD };

  const rankCounts = new Map<number, number>();
  for (const c of board) {
    rankCounts.set(c.rank, (rankCounts.get(c.rank) ?? 0) + 1);
  }
  const isPaired = Array.from(rankCounts.values()).some((v) => v >= 2);

  const suitCounts = new Map<string, number>();
  for (const c of board) {
    suitCounts.set(c.suit, (suitCounts.get(c.suit) ?? 0) + 1);
  }
  const isMonotone = Array.from(suitCounts.values()).some((v) => v === board.length);

  const uniqueRanks = Array.from(new Set(board.map((c) => c.rank))).sort(
    (a, b) => a - b,
  );
  let minAdjacentGap = Number.POSITIVE_INFINITY;
  for (let i = 0; i < uniqueRanks.length - 1; i += 1) {
    const a = uniqueRanks[i];
    const b = uniqueRanks[i + 1];
    if (a == null || b == null) continue;
    minAdjacentGap = Math.min(minAdjacentGap, b - a);
  }

  const hasCloseRanks = minAdjacentGap <= 3;
  const maxSuitRepeats = Math.max(0, ...Array.from(suitCounts.values()));
  const twoToneOrHeavy = maxSuitRepeats >= 2;
  const isCoordinated =
    isMonotone ||
    (hasCloseRanks && twoToneOrHeavy) ||
    (hasCloseRanks && minAdjacentGap <= 2);

  const category = categorize({
    isMonotone,
    isPaired,
    isCoordinated,
    hasCloseRanks,
    twoToneOrHeavy,
  });

  return { category, isPaired, isMonotone, isCoordinated };
}

function categorize(args: {
  isMonotone: boolean;
  isPaired: boolean;
  isCoordinated: boolean;
  hasCloseRanks: boolean;
  twoToneOrHeavy: boolean;
}): BoardTextureCategory {
  const { isMonotone, isPaired, isCoordinated, hasCloseRanks, twoToneOrHeavy } = args;
  if (isMonotone) return 'wet';
  if (isCoordinated && twoToneOrHeavy && hasCloseRanks) return 'wet';
  if (isCoordinated || twoToneOrHeavy) return 'semiWet';
  if (isPaired && !hasCloseRanks) return 'dry';
  if (hasCloseRanks) return 'semiWet';
  return 'dry';
}
