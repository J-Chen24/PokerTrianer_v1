import type { ClientMessage, MatchMode } from '@pokertrainer/shared';

import { SngMatch } from './engine/sngMatch';
import {
  DEFAULT_QUEUE_CONFIG,
  queueSnapshotFor,
  tryPairQueue,
  type QueueConfig,
  type QueueEntry,
} from './matchmaking/queue';
import { SessionRegistry } from './sessionRegistry';

import type { Session } from './sessionRegistry';

export interface UserRatingProvider {
  getRating(userId: string): { mmr: number; calibrating: boolean };
}

const GUEST_RATING = { mmr: 1500, calibrating: true } as const;

class DefaultRatingProvider implements UserRatingProvider {
  getRating(_userId: string) {
    return { ...GUEST_RATING };
  }
}

/**
 * Orchestrates matchmaking queues and live SNG matches.
 */
export class MatchHub {
  private readonly sessions: SessionRegistry;
  private readonly queues = new Map<MatchMode, QueueEntry[]>();
  private readonly matches = new Map<string, SngMatch>();
  private readonly ratings: UserRatingProvider;
  private readonly queueConfig: QueueConfig;
  private tickTimer: NodeJS.Timeout | null = null;

  constructor(
    sessions: SessionRegistry,
    options: { rating?: UserRatingProvider; queueConfig?: QueueConfig; startTicking?: boolean } = {},
  ) {
    this.sessions = sessions;
    this.ratings = options.rating ?? new DefaultRatingProvider();
    this.queueConfig = options.queueConfig ?? DEFAULT_QUEUE_CONFIG;
    if (options.startTicking !== false) {
      this.tickTimer = setInterval(() => this.tick(), 1000);
      if (typeof this.tickTimer.unref === 'function') this.tickTimer.unref();
    }
  }

  handle(session: Session, msg: ClientMessage): void {
    switch (msg.type) {
      case 'joinQueue':
        this.enqueue(session, msg.mode);
        return;
      case 'leaveQueue':
        this.removeFromQueues(session);
        return;
      case 'action':
        if (session.currentMatchId) {
          this.matches.get(session.currentMatchId)?.applyAction(session, msg.action);
        }
        return;
      case 'surrender':
        if (session.currentMatchId) {
          this.matches.get(session.currentMatchId)?.surrender(session);
        }
        return;
      case 'rejoin':
        this.matches.get(msg.matchId)?.reattach(session);
        return;
      case 'pong':
        return;
    }
  }

  onDisconnect(session: Session): void {
    this.removeFromQueues(session);
    if (session.currentMatchId) {
      this.matches.get(session.currentMatchId)?.disconnect(session);
    }
  }

  shutdown(): void {
    this.queues.clear();
    for (const match of this.matches.values()) match.shutdown();
    this.matches.clear();
    if (this.tickTimer) clearInterval(this.tickTimer);
    this.tickTimer = null;
  }

  /** Run pending matchmaking across all queues once (exposed for tests). */
  tick(now: number = Date.now()): void {
    for (const mode of Array.from(this.queues.keys())) {
      this.pairMode(mode, now);
      this.emitQueueUpdates(mode, now);
    }
  }

  private enqueue(session: Session, mode: MatchMode): void {
    this.removeFromQueues(session);
    const bucket = this.queues.get(mode) ?? [];
    const rating = this.ratings.getRating(session.userId);
    bucket.push({
      session,
      mmr: rating.mmr,
      enqueuedAt: Date.now(),
      calibrating: rating.calibrating,
    });
    this.queues.set(mode, bucket);
    this.pairMode(mode, Date.now());
    this.emitQueueUpdates(mode, Date.now());
  }

  private removeFromQueues(session: Session): void {
    for (const [mode, bucket] of this.queues) {
      const i = bucket.findIndex((e) => e.session.id === session.id);
      if (i !== -1) {
        bucket.splice(i, 1);
        this.queues.set(mode, bucket);
      }
    }
  }

  private pairMode(mode: MatchMode, now: number): void {
    const bucket = this.queues.get(mode);
    if (!bucket) return;
    while (true) {
      const result = tryPairQueue(bucket, now, this.queueConfig);
      if (!result) return;
      this.queues.set(mode, result.waitingLeft);
      const match = new SngMatch(
        result.picked.map((e) => e.session),
        {
          mode,
          onEnd: (m) => this.matches.delete(m.id),
        },
      );
      this.matches.set(match.id, match);
      match.start();
      // refresh bucket reference after mutation
      const updated = this.queues.get(mode);
      if (!updated || updated.length < this.queueConfig.minSeatsToStart) return;
    }
  }

  private emitQueueUpdates(mode: MatchMode, now: number): void {
    const bucket = this.queues.get(mode);
    if (!bucket || bucket.length === 0) return;
    for (const entry of bucket) {
      const snap = queueSnapshotFor(entry, bucket, now, this.queueConfig, mode);
      entry.session.send({ type: 'queueUpdate', ...snap });
    }
  }
}
