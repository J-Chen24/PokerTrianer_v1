# @pokertrainer/game-server

Server-authoritative ranked-play server built on Node and `ws`.

## What Lives Here

- WebSocket connection handling and session registry
- Matchmaking queues and match lifecycle orchestration
- No-limit Hold'em hand state machine, blind progression, timers, surrender, and reconnect handling
- Ranked-play decision scoring and post-match rating updates

## Boundaries

- Never trust client state for stacks, pot, board, or legal actions.
- Use `@pokertrainer/shared` for all wire contracts and spot shapes.
- Keep auth changes scoped; current token verification is a placeholder until a later phase replaces it.

## Commands

```bash
pnpm --filter @pokertrainer/game-server dev
pnpm --filter @pokertrainer/game-server build
pnpm --filter @pokertrainer/game-server lint
pnpm --filter @pokertrainer/game-server typecheck
pnpm --filter @pokertrainer/game-server test
```

## Environment

- `PORT` to select the listen port
- `SKIP_AUTH=1` for local guest-mode development

## Key Dependencies

- `@pokertrainer/shared`
- `@pokertrainer/poker-engine`
- `@pokertrainer/rating`
- `@pokertrainer/db`
