import { describe, expect, it } from 'vitest';

import type { Card } from '@pokertrainer/shared';

import { classifyBoardTexture } from './boardTexture';

const c = (rank: number, suit: 'c' | 'd' | 'h' | 's'): Card =>
  ({ rank, suit }) as Card;

describe('classifyBoardTexture', () => {
  it('returns preflop when fewer than 3 cards', () => {
    expect(classifyBoardTexture([]).category).toBe('preflop');
    expect(classifyBoardTexture([c(14, 's')]).category).toBe('preflop');
  });

  it('flags monotone as wet', () => {
    const p = classifyBoardTexture([c(14, 'h'), c(9, 'h'), c(3, 'h')]);
    expect(p.isMonotone).toBe(true);
    expect(p.category).toBe('wet');
  });

  it('flags paired non-coordinated boards as dry', () => {
    const p = classifyBoardTexture([c(14, 'c'), c(5, 'd'), c(5, 's')]);
    expect(p.isPaired).toBe(true);
    expect(p.category === 'dry' || p.category === 'semiWet').toBe(true);
  });

  it('flags coordinated close-rank two-tone boards as semi-wet or wet', () => {
    const p = classifyBoardTexture([c(9, 'h'), c(10, 'h'), c(11, 'c')]);
    expect(p.isCoordinated).toBe(true);
    expect(p.category === 'wet' || p.category === 'semiWet').toBe(true);
  });
});
