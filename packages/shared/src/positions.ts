import { z } from 'zod';

export const POSITIONS = ['SB', 'BB', 'UTG', 'HJ', 'CO', 'BTN'] as const;
export type Position = (typeof POSITIONS)[number];

export const positionSchema = z.enum(POSITIONS);

export const STREETS = ['preflop', 'flop', 'turn', 'river'] as const;
export type Street = (typeof STREETS)[number];

export const streetSchema = z.enum(STREETS);

export function streetTitle(s: Street): string {
  return s.charAt(0).toUpperCase() + s.slice(1);
}

export function isLatePosition(p: Position): boolean {
  return p === 'BTN' || p === 'CO' || p === 'HJ';
}
