import type { MatchMode } from '@pokertrainer/shared';

import type { Session } from '../sessionRegistry';

export interface QueueEntry {
  session: Session;
  mmr: number;
  enqueuedAt: number;
  calibrating: boolean;
}

export interface QueueConfig {
  initialWindow: number;
  windowGrowthPerSecond: number;
  maxWindow: number;
  minSeatsToStart: number;
  maxSeatsToStart: number;
  /** How many seconds before we start a partially-filled table anyway (2-5). */
  partialFillAfterSeconds: number;
}

export const DEFAULT_QUEUE_CONFIG: QueueConfig = {
  initialWindow: 150,
  windowGrowthPerSecond: 50,
  maxWindow: 9999,
  minSeatsToStart: 2,
  maxSeatsToStart: 6,
  partialFillAfterSeconds: 20,
};

export interface QueuePairResult {
  picked: QueueEntry[];
  waitingLeft: QueueEntry[];
}

/**
 * Pure matchmaking logic: given a bucket of queue entries and a config, either
 * produce a set of picked entries (to seat in a match) and the remaining
 * entries, or return no match.
 *
 * Rules:
 *  - widest MMR window = initialWindow + (longestWaitSeconds * windowGrowthPerSecond)
 *  - calibrating players (first 10 matches) treat window as effectively infinite
 *  - prefer filling to maxSeatsToStart, but accept >= minSeatsToStart once
 *    partialFillAfterSeconds elapsed for the head of queue
 */
export function tryPairQueue(
  bucket: QueueEntry[],
  now: number,
  config: QueueConfig,
): QueuePairResult | null {
  if (bucket.length < config.minSeatsToStart) return null;

  const sorted = [...bucket].sort((a, b) => a.enqueuedAt - b.enqueuedAt);
  const head = sorted[0]!;
  const headWait = (now - head.enqueuedAt) / 1000;
  const dynamicWindow = Math.min(
    config.initialWindow + config.windowGrowthPerSecond * headWait,
    config.maxWindow,
  );

  // Greedy: build a group around head's MMR within dynamicWindow. Calibrating
  // players join any group.
  const group: QueueEntry[] = [];
  for (const entry of sorted) {
    if (group.length >= config.maxSeatsToStart) break;
    const withinWindow =
      entry.calibrating ||
      head.calibrating ||
      Math.abs(entry.mmr - head.mmr) <= dynamicWindow;
    if (!withinWindow) continue;
    group.push(entry);
  }

  const canFill = group.length >= config.maxSeatsToStart;
  const canPartialFill =
    group.length >= config.minSeatsToStart &&
    headWait >= config.partialFillAfterSeconds;

  if (!canFill && !canPartialFill) return null;

  const picked = group;
  const pickedIds = new Set(picked.map((p) => p.session.id));
  const waitingLeft = bucket.filter((e) => !pickedIds.has(e.session.id));
  return { picked, waitingLeft };
}

/**
 * Estimated wait info for a single entry (for queueUpdate broadcasts).
 */
export function queueSnapshotFor(
  entry: QueueEntry,
  bucket: QueueEntry[],
  now: number,
  config: QueueConfig,
  mode: MatchMode,
): { mode: MatchMode; waiting: number; waitSeconds: number; ratingWindow: number } {
  const waitSeconds = Math.floor((now - entry.enqueuedAt) / 1000);
  const ratingWindow = Math.min(
    config.initialWindow + config.windowGrowthPerSecond * waitSeconds,
    config.maxWindow,
  );
  return {
    mode,
    waiting: bucket.length,
    waitSeconds,
    ratingWindow,
  };
}
