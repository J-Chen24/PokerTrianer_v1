# @pokertrainer/db

Drizzle schema and optional Postgres client for persistence-backed flows.

## What Lives Here

- Drizzle table definitions for users, matches, hands, review, training, custom spots, and research scaffolds
- `getDb()` helper for lazy client creation
- Drizzle config for schema generation and push workflows

## Public Entry Points

- `@pokertrainer/db`
- `@pokertrainer/db/schema`

## Boundaries

- No poker math or UI concerns
- Keep schema changes backward-compatible where possible
- Current code reads `DATABASE_URL` from the shell; no env loader is introduced here

## Commands

```bash
pnpm --filter @pokertrainer/db lint
pnpm --filter @pokertrainer/db typecheck
pnpm --filter @pokertrainer/db test
pnpm --filter @pokertrainer/db generate
pnpm --filter @pokertrainer/db push
pnpm --filter @pokertrainer/db studio
```
