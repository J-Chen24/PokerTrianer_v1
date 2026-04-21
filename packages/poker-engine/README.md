# @pokertrainer/poker-engine

Pure poker and coaching logic shared by the web app, simulation, rating, and game server.

## What Lives Here

- Action validation and legal-action derivation
- Pot-odds helpers and side-pot calculation
- Hand-strength proxy and board-texture heuristics
- Deterministic 5-to-7 card evaluator for showdown resolution
- Heuristic advice engine and built-in strategy agents

## Public Entry Points

- `@pokertrainer/poker-engine`
- `@pokertrainer/poker-engine/agents`

## Boundaries

- No React, DB access, UI imports, or network code
- Keep logic deterministic unless a future phase explicitly introduces seeded stochastic behavior
- Current coaching output is heuristic-only; equity/range work is a later phase

## Commands

```bash
pnpm --filter @pokertrainer/poker-engine lint
pnpm --filter @pokertrainer/poker-engine typecheck
pnpm --filter @pokertrainer/poker-engine test
```
