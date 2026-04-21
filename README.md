# PokerTrainer V2

A web-first Texas Hold'em decision trainer with server-authoritative ranked live play. This is the active V2 TypeScript monorepo; the legacy Swift app is preserved under `v1-swift/` for reference only.

## Stack

- Next.js 15 + React 19 + TypeScript strict
- Node + `ws` for server-authoritative ranked play
- Postgres + Drizzle ORM for the DB layer
- pnpm workspaces + Turborepo
- Tailwind v4 + Vitest

## Workspace Layout

```text
apps/
  web/           Next.js app for Training, Review, Spots, Simulation, Ranked Play, Research
  game-server/   Node WebSocket server for ranked tables
packages/
  poker-engine/  Poker rules, evaluator, heuristic analysis, built-in agents
  training-core/ Spot library, filtering, session state, validation, summaries
  simulation-core/ Heuristic strategy runs, summaries, comparisons
  rating/        Glicko-2, decision-quality scoring, hybrid MMR, ranks, decay
  shared/        Shared types, Zod schemas, coach contract, WS protocol
  db/            Drizzle schema and DB client
v1-swift/        Archived Swift V1, not for active edits
```

## Commands

```bash
pnpm install
pnpm dev
pnpm lint
pnpm typecheck
pnpm test
```

## Environment

Set the variables documented in:

- [`.env.example`](.env.example)
- [`apps/web/.env.example`](apps/web/.env.example)
- [`apps/game-server/.env.example`](apps/game-server/.env.example)

These examples document expected names only. The current code still reads `process.env` directly for the server and DB tooling.

## Package Docs

See the README in each workspace for local commands, boundaries, and entrypoints:

- [`apps/web/README.md`](apps/web/README.md)
- [`apps/game-server/README.md`](apps/game-server/README.md)
- [`packages/poker-engine/README.md`](packages/poker-engine/README.md)
- [`packages/training-core/README.md`](packages/training-core/README.md)
- [`packages/simulation-core/README.md`](packages/simulation-core/README.md)
- [`packages/rating/README.md`](packages/rating/README.md)
- [`packages/shared/README.md`](packages/shared/README.md)
- [`packages/db/README.md`](packages/db/README.md)

## Honest Language

This trainer currently uses heuristic analysis, not solver output. Keep user-facing language honest: rough analysis, heuristic verdict, PlayScore, and broadly reasonable are fine; GTO, optimal, solved, and exact EV are not.
