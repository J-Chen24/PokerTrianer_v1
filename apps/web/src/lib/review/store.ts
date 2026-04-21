'use client';

import { indexedDbReviewStore } from './indexedDbStore';

import type { ReviewStore } from './types';

/**
 * Returns the active review store. Today this is always IndexedDB (guest-first).
 * Once Clerk + Postgres are wired, authed users will transparently get a
 * Postgres-backed store instead.
 */
export function getReviewStore(): ReviewStore {
  return indexedDbReviewStore;
}
