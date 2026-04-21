import { describe, expect, it } from 'vitest';

import { DEFAULT_QUEUE_CONFIG, tryPairQueue } from './queue';

import type { QueueEntry } from './queue';

function entry(
  id: string,
  mmr: number,
  enqueuedAt: number,
  calibrating = false,
): QueueEntry {
  return {
    session: {
      id,
      userId: id,
      displayName: id,
      send: () => {},
      currentMatchId: null,
    },
    mmr,
    enqueuedAt,
    calibrating,
  };
}

describe('tryPairQueue', () => {
  const config = { ...DEFAULT_QUEUE_CONFIG };
  const immediate = { ...DEFAULT_QUEUE_CONFIG, partialFillAfterSeconds: 0 };

  it('does not pair when fewer than minSeatsToStart', () => {
    const bucket = [entry('a', 1500, 0)];
    expect(tryPairQueue(bucket, 1_000, config)).toBeNull();
  });

  it('pairs two MMR-close players once partial-fill is allowed', () => {
    const bucket = [entry('a', 1500, 0), entry('b', 1520, 0)];
    const result = tryPairQueue(bucket, 1_000, immediate);
    expect(result).not.toBeNull();
    expect(result!.picked.map((e) => e.session.id)).toEqual(['a', 'b']);
    expect(result!.waitingLeft).toEqual([]);
  });

  it('excludes an out-of-window player but pairs the rest', () => {
    // head=a(1500). b=1550 is within 150 window. c=2500 is way out.
    const bucket = [entry('a', 1500, 0), entry('b', 1550, 0), entry('c', 2500, 0)];
    const result = tryPairQueue(bucket, 1_000, immediate);
    expect(result).not.toBeNull();
    expect(result!.picked.map((e) => e.session.id).sort()).toEqual(['a', 'b']);
    expect(result!.waitingLeft.map((e) => e.session.id)).toEqual(['c']);
  });

  it('waits for more players when default config is in effect', () => {
    const bucket = [entry('a', 1500, 0), entry('b', 1520, 0)];
    expect(tryPairQueue(bucket, 1_000, config)).toBeNull();
  });

  it('widens window after head waits longer', () => {
    // initial window 150, growth 50/s. After 30s, window becomes 1650.
    const start = 0;
    const bucket = [entry('a', 1500, start), entry('b', 3000, start + 29_000)];
    // At t=0+3s: head wait = 3s -> window = 300. b's mmr = 3000 is still out.
    expect(tryPairQueue(bucket, start + 3_000, config)).toBeNull();
    // At t=35s: head wait = 35s -> window = 150 + 50*35 = 1900. |1500-3000|=1500 < 1900 \u2705
    const result = tryPairQueue(bucket, start + 35_000, config);
    expect(result).not.toBeNull();
    expect(result!.picked.map((e) => e.session.id).sort()).toEqual(['a', 'b']);
  });

  it('allows calibrating players to join any MMR group', () => {
    const bucket = [entry('a', 2500, 0), entry('b', 1100, 0, true)];
    const result = tryPairQueue(bucket, 1_000, immediate);
    expect(result).not.toBeNull();
    expect(result!.picked.length).toBe(2);
  });

  it('fills partial table after partialFillAfterSeconds even below max seats', () => {
    const bucket = [
      entry('a', 1500, 0),
      entry('b', 1510, 1_000),
      entry('c', 1520, 2_000),
    ];
    // At t=25s, head wait = 25s > partialFillAfterSeconds (20). Should pair 3.
    const result = tryPairQueue(bucket, 25_000, config);
    expect(result).not.toBeNull();
    expect(result!.picked.length).toBe(3);
  });
});
