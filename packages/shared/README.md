# @pokertrainer/shared

Shared contracts for anything that crosses package or app boundaries.

## What Lives Here

- Card, action, position, and spot types
- Zod schemas for coach analysis, recorded hands, and WebSocket messages
- Ranked-play wire protocol
- Shared helper titles/labels for user-facing enum values

## Public Entry Point

- `@pokertrainer/shared`

## Boundaries

- No UI imports
- No DB access
- No runtime side effects; this package should stay safe to import anywhere

## Commands

```bash
pnpm --filter @pokertrainer/shared lint
pnpm --filter @pokertrainer/shared typecheck
pnpm --filter @pokertrainer/shared test
```
