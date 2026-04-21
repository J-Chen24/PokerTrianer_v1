import { drizzle } from 'drizzle-orm/postgres-js';
import postgres from 'postgres';

import * as schema from './schema';

export type DbClient = ReturnType<typeof drizzle<typeof schema>>;

let _client: DbClient | null = null;

/**
 * Lazily create a Drizzle client. If DATABASE_URL is not configured, returns
 * null so callers can fall back to IndexedDB / in-memory behavior.
 */
export function getDb(): DbClient | null {
  if (_client) return _client;
  const url = process.env.DATABASE_URL;
  if (!url) return null;
  const sql = postgres(url, { prepare: false });
  _client = drizzle(sql, { schema });
  return _client;
}

export { schema };
