'use client';

import { idb, CUSTOM_SPOTS_STORE } from '@/lib/idb';

import type { DecisionSpot } from '@pokertrainer/shared';

export interface CustomSpotEntry {
  id: string;
  spot: DecisionSpot;
  createdAt: string;
}

export const customSpotStore = {
  async list(): Promise<CustomSpotEntry[]> {
    const raw = await idb();
    const all = (await raw.getAllFromIndex(
      CUSTOM_SPOTS_STORE,
      'createdAt',
    )) as CustomSpotEntry[];
    return all.sort((a, b) => b.createdAt.localeCompare(a.createdAt));
  },
  async get(id: string): Promise<CustomSpotEntry | null> {
    const raw = await idb();
    return ((await raw.get(CUSTOM_SPOTS_STORE, id)) as CustomSpotEntry | undefined) ?? null;
  },
  async put(entry: CustomSpotEntry): Promise<void> {
    const raw = await idb();
    await raw.put(CUSTOM_SPOTS_STORE, entry);
  },
  async remove(id: string): Promise<void> {
    const raw = await idb();
    await raw.delete(CUSTOM_SPOTS_STORE, id);
  },
};
