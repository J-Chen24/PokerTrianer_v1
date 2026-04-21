# @pokertrainer/simulation-core

Heuristic simulation runner and summary utilities for comparing built-in strategy profiles.

## What Lives Here

- Strategy run execution over a spot set
- Decision-level simulation result shapes
- Summary aggregation and head-to-head comparison helpers
- UI-friendly strategy profile option helpers

## Boundaries

- Heuristic benchmarking only; no solver work, no raw per-trial log infrastructure
- No UI code or persistence
- Build on `@pokertrainer/poker-engine` agents and shared spot contracts

## Commands

```bash
pnpm --filter @pokertrainer/simulation-core lint
pnpm --filter @pokertrainer/simulation-core typecheck
pnpm --filter @pokertrainer/simulation-core test
```

## Key Dependencies

- `@pokertrainer/shared`
- `@pokertrainer/poker-engine`
