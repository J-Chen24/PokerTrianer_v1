# @pokertrainer/web

Next.js app for the product surfaces: Training, Review, Spots, Simulation, Ranked Play, and scaffolded Research pages.

## What Lives Here

- App Router routes under `src/app`
- Surface-level UI under `src/features`
- Local browser persistence for review entries and custom spots via IndexedDB
- Ranked-play client socket wiring and table UI

## Boundaries

- Keep poker math and coaching logic in workspace packages, not React components.
- Consume shared contracts from `@pokertrainer/shared`.
- Treat Research routes as scaffolds unless the phase explicitly fills them in.

## Commands

```bash
pnpm --filter @pokertrainer/web dev
pnpm --filter @pokertrainer/web build
pnpm --filter @pokertrainer/web lint
pnpm --filter @pokertrainer/web typecheck
pnpm --filter @pokertrainer/web test
```

## Environment

- `NEXT_PUBLIC_GAME_SERVER_URL` for the ranked-play WebSocket host

## Key Dependencies

- `@pokertrainer/shared`
- `@pokertrainer/poker-engine`
- `@pokertrainer/training-core`
- `@pokertrainer/simulation-core`
- `@pokertrainer/rating`
