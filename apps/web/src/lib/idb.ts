'use client';

import { openDB, type IDBPDatabase } from 'idb';

const DB_NAME = 'pokertrainer';
const DB_VERSION = 2;

export const REVIEW_STORE = 'review_entries';
export const CUSTOM_SPOTS_STORE = 'custom_spots';

let _db: Promise<IDBPDatabase> | null = null;

export function idb(): Promise<IDBPDatabase> {
  if (!_db) {
    _db = openDB(DB_NAME, DB_VERSION, {
      upgrade(raw, oldVersion) {
        if (oldVersion < 1 && !raw.objectStoreNames.contains(REVIEW_STORE)) {
          const s = raw.createObjectStore(REVIEW_STORE, { keyPath: 'id' });
          s.createIndex('createdAt', 'createdAt');
          s.createIndex('source', 'source');
        }
        if (oldVersion < 2 && !raw.objectStoreNames.contains(CUSTOM_SPOTS_STORE)) {
          const s = raw.createObjectStore(CUSTOM_SPOTS_STORE, { keyPath: 'id' });
          s.createIndex('createdAt', 'createdAt');
        }
      },
    });
  }
  return _db;
}
