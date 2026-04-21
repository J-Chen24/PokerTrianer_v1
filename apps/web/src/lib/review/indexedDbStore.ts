'use client';

import { idb, REVIEW_STORE } from '@/lib/idb';

import type { ReviewEntry, ReviewStore } from './types';

export const indexedDbReviewStore: ReviewStore = {
  async list(limit = 200) {
    const raw = await idb();
    const all = (await raw.getAllFromIndex(REVIEW_STORE, 'createdAt')) as ReviewEntry[];
    all.sort((a, b) => b.createdAt.localeCompare(a.createdAt));
    return all.slice(0, limit);
  },
  async get(id) {
    const raw = await idb();
    return ((await raw.get(REVIEW_STORE, id)) as ReviewEntry | undefined) ?? null;
  },
  async append(entry) {
    const raw = await idb();
    await raw.put(REVIEW_STORE, entry);
  },
  async remove(id) {
    const raw = await idb();
    await raw.delete(REVIEW_STORE, id);
  },
  async clear() {
    const raw = await idb();
    await raw.clear(REVIEW_STORE);
  },
  async update(id, patch) {
    const raw = await idb();
    const existing = (await raw.get(REVIEW_STORE, id)) as ReviewEntry | undefined;
    if (!existing) return;
    const merged: ReviewEntry = {
      ...existing,
      tags: patch.tags ?? existing.tags,
      note: patch.note ?? existing.note,
    };
    await raw.put(REVIEW_STORE, merged);
  },
};
