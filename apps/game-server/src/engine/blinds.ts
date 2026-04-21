import type { MatchMode } from '@pokertrainer/shared';

export interface BlindLevel {
  smallBlind: number;
  bigBlind: number;
  ante: number;
}

const STRUCTURE: BlindLevel[] = [
  { smallBlind: 10, bigBlind: 20, ante: 0 },
  { smallBlind: 15, bigBlind: 30, ante: 0 },
  { smallBlind: 25, bigBlind: 50, ante: 0 },
  { smallBlind: 40, bigBlind: 80, ante: 0 },
  { smallBlind: 60, bigBlind: 120, ante: 10 },
  { smallBlind: 100, bigBlind: 200, ante: 20 },
  { smallBlind: 150, bigBlind: 300, ante: 30 },
  { smallBlind: 200, bigBlind: 400, ante: 40 },
  { smallBlind: 300, bigBlind: 600, ante: 60 },
  { smallBlind: 500, bigBlind: 1000, ante: 100 },
  { smallBlind: 800, bigBlind: 1600, ante: 200 },
  { smallBlind: 1500, bigBlind: 3000, ante: 400 },
];

export function blindLevelSeconds(mode: MatchMode): number {
  switch (mode) {
    case 'hyper':
      return 90;
    case 'turbo':
      return 120;
    case 'standard':
      return 180;
  }
}

export function blindLevelAt(index: number): BlindLevel {
  const i = Math.max(0, Math.min(index, STRUCTURE.length - 1));
  return STRUCTURE[i]!;
}

export const STARTING_STACK = 1500;
export const MAX_SEATS = 6;
