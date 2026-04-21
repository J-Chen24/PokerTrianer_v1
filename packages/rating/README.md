# @pokertrainer/rating

Rating and ranking logic for ranked play.

## What Lives Here

- Glicko-2 rating updates
- Decision-quality scoring for individual hands and aggregate PlayScore
- Hybrid MMR update blending placement with decision quality
- Rank tiers and idle-decay helpers

## Boundaries

- No UI or transport code
- Keep the math explicit and testable
- Decision quality is currently driven by heuristic coaching output, not solver data

## Commands

```bash
pnpm --filter @pokertrainer/rating lint
pnpm --filter @pokertrainer/rating typecheck
pnpm --filter @pokertrainer/rating test
```

## Key Dependencies

- `@pokertrainer/shared`
- `@pokertrainer/poker-engine`
