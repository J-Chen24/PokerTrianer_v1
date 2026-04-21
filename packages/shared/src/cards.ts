import { z } from 'zod';

export const SUITS = ['c', 'd', 'h', 's'] as const;
export type Suit = (typeof SUITS)[number];

export const SUIT_SYMBOL: Record<Suit, string> = {
  c: '\u2663',
  d: '\u2666',
  h: '\u2665',
  s: '\u2660',
};

export const RANKS = [2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14] as const;
export type Rank = (typeof RANKS)[number];

export function rankShortName(rank: Rank): string {
  switch (rank) {
    case 10:
      return 'T';
    case 11:
      return 'J';
    case 12:
      return 'Q';
    case 13:
      return 'K';
    case 14:
      return 'A';
    default:
      return String(rank);
  }
}

export function rankFromShort(short: string): Rank | null {
  switch (short.toUpperCase()) {
    case 'A':
      return 14;
    case 'K':
      return 13;
    case 'Q':
      return 12;
    case 'J':
      return 11;
    case 'T':
      return 10;
    default: {
      const n = Number.parseInt(short, 10);
      if (Number.isFinite(n) && n >= 2 && n <= 9) return n as Rank;
      return null;
    }
  }
}

export const cardSchema = z.object({
  rank: z.union([
    z.literal(2),
    z.literal(3),
    z.literal(4),
    z.literal(5),
    z.literal(6),
    z.literal(7),
    z.literal(8),
    z.literal(9),
    z.literal(10),
    z.literal(11),
    z.literal(12),
    z.literal(13),
    z.literal(14),
  ]),
  suit: z.enum(SUITS),
});

export type Card = z.infer<typeof cardSchema>;

export function cardId(card: Card): string {
  return `${rankShortName(card.rank)}${card.suit}`;
}

export function cardDisplay(card: Card): string {
  return `${rankShortName(card.rank)}${SUIT_SYMBOL[card.suit]}`;
}

export function cardsEqual(a: Card, b: Card): boolean {
  return a.rank === b.rank && a.suit === b.suit;
}

export function parseCard(input: string): Card | null {
  const trimmed = input.trim();
  if (trimmed.length < 2) return null;
  const rankStr = trimmed.slice(0, trimmed.length - 1);
  const suitChar = trimmed.slice(-1).toLowerCase();
  const rank = rankFromShort(rankStr);
  if (!rank) return null;
  if (!SUITS.includes(suitChar as Suit)) return null;
  return { rank, suit: suitChar as Suit };
}

export function fullDeck(): Card[] {
  const deck: Card[] = [];
  for (const suit of SUITS) {
    for (const rank of RANKS) {
      deck.push({ rank, suit });
    }
  }
  return deck;
}
