# @pokertrainer/training-core

Training-specific domain logic built on shared spot types and the poker engine.

## What Lives Here

- Built-in training spot library
- Training filters and filtered spot selection
- Session state helpers: start, record decision, advance, restart
- Session summary aggregation
- Custom-spot parsing and validation helpers

## Boundaries

- No React/UI code
- No persistence; callers decide where training decisions are stored
- Reuse the shared coaching contract rather than inventing alternate feedback shapes

## Commands

```bash
pnpm --filter @pokertrainer/training-core lint
pnpm --filter @pokertrainer/training-core typecheck
pnpm --filter @pokertrainer/training-core test
```

## Key Dependencies

- `@pokertrainer/shared`
- `@pokertrainer/poker-engine`
