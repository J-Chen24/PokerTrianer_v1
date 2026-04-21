# PokerTrainer V2 AGENTS.md

Guidance for agents working in this repo. Supersedes the frozen legacy notes at [`v1-swift/AGENTS.md`](v1-swift/AGENTS.md), which describe the Swift V1 and are kept only as archaeology.

## Project

- PokerTrainer V2 is a web-first Texas Hold'em decision trainer with a server-authoritative ranked live-play mode.
- Training, Review, Game Mode, Ranked Play, and local Research/Simulation are all first-class surfaces.
- The audience is people who take poker seriously. The aesthetic target is closer to chess.com or lichess for poker than to a casino product.
- It is a real app with real competitive play. It is not a casino product and not a real-money product.
- Ranked play is a legitimate mode, not just a generator of training material.
- Research/Simulation screens should look and feel professional and analytical.

## Non-goals

- No real money, no chips as currency, no purchasable progression, no loot, no daily quests, no streak mechanics, no engagement loops whose primary purpose is retention rather than learning.
- No LLM calls from the app.
- No fake or ungrounded "AI coach". If coaching output is heuristic, it must say so. If it is evaluator-backed, it must say so, with its assumptions surfaced.
- No CFR, subgame solvers, search (MCTS), RL, neural approximators, or imported solver solutions, unless a future phase explicitly requests it.
- No "exact GTO", "optimal", "solved", "exact EV", or "mathematically optimal" language, ever.
- No Supabase / no auth providers beyond what is already in `apps/game-server/src/auth.ts` unless a phase explicitly needs it.
- No silent scope expansion into online infrastructure without a clear coaching or product reason.

## Repo layout

```
apps/
  web/            Next.js 15 + React 19 app (UI + REST)
  game-server/    Node + ws server for ranked tables
packages/
  poker-engine/   Cards, hand evaluator, action validator, pot odds,
                  hand-strength proxy, board texture, coaching heuristics,
                  concept engine. The natural home for an equity engine.
  training-core/  Spots, filters, session state, feedback, summary.
  simulation-core/ SimulationRunner, strategy agents, aggregator.
  rating/         Glicko-2, decision-quality scorer, hybrid MMR, ranks, decay.
  db/             Drizzle schema, migrations, typed queries (Postgres / Neon).
  shared/         Types, Zod schemas, WebSocket protocol, CoachAnalyzing contract.
infra/docker/     Game-server deploy artifacts.
v1-swift/         Preserved Swift V1. Do not edit. Reference only.
```

## Architecture

- Pure poker/analysis logic lives in `packages/poker-engine`, `packages/training-core`, `packages/simulation-core`, and `packages/rating`. These must stay UI-free, framework-free, and deterministic where possible.
- Shared types, Zod schemas, and wire contracts live in `packages/shared`. Anything that crosses the app/server boundary must be defined here.
- The coaching boundary is the `CoachAnalyzing` contract in [`packages/shared/src/coachContract.ts`](packages/shared/src/coachContract.ts). All coaching consumers (Training, Review, Game Mode recap, eventual richer analysis) should flow through it. Do not invent parallel analysis pipelines.
- Next.js (`apps/web`) handles UI, REST, and client state. It must not own poker math.
- `apps/game-server` is server-authoritative for ranked hands. Game state is never trusted from clients.
- Persistence (Drizzle/Postgres) is separated from poker logic and from UI. Gameplay-derived spots, recorded hands, review entries, and rating state each have their own tables or stores.
- Keep files small and focused. Prefer explicit models and simple data flow over clever abstractions.
- No poker math inside React components. No DB calls inside poker-engine. No UI imports inside shared.

## Engineering Rules

- Functionality and correctness first, polish second.
- Prefer deterministic, explainable logic. If a component must be stochastic (Monte Carlo equity, matchmaking jitter), seed it explicitly, expose the seed in metadata, and make same-input-same-output reproducible in tests.
- Prefer scoped patches over speculative future-proof abstractions.
- Do not refactor unrelated code. Do not rename types or move files unless necessary.
- Preserve existing behavior unless the requested phase explicitly changes it.
- Content quality and training usefulness are more valuable than new infrastructure.
- Extend existing flows before adding parallel systems.
- If a change touches persisted models or shared core types, make the smallest compatible change possible and prefer optional fields with defaults.
- If a new phase touches code paths with known correctness issues, fix those first if they would undermine the requested work.
- Avoid force casts and non-null assertions unless unavoidable. Keep TypeScript strict.
- Keep benchmark/history architecture summary-first; do not add raw per-trial logs unless explicitly requested.

## Product Principles

- The product is a serious poker app. Everything about the feel should signal "built for players who care about getting better", not "built to capture attention".
- Training screens should make decisions, feedback, and reasoning easy to read.
- Review screens should make past decisions easy to inspect and diff against the recommendation.
- Research/Simulation screens should look professional and analytical: readable tables, grouped text, short notes, and small focused charts only when clearly helpful.
- Ranked live-play UI should feel like cards on a table with minimal decoration. No confetti, no coin rain, no level-up animations. Chip amounts are points, not currency.
- Leaderboards, seasonal resets, and visible rating (e.g. "Glicko 2300") are allowed because they reflect skill. Cosmetic-only rewards are allowed only if they do not gate or distort play.
- No daily quests, streak bonuses, loot, or mechanics that incentivize volume over quality.
- Educational clarity beats flashy features, always.

## Coaching & Analysis Scope

What the engine may compute and surface:

- 5–7 card hand evaluation (already present in [`packages/poker-engine/src/handEvaluator.ts`](packages/poker-engine/src/handEvaluator.ts)).
- Exact equity on the river via the evaluator.
- Monte Carlo equity pre-river against an explicit villain range.
- Pot odds, required equity, break-even math.
- Board texture tags, draw potential buckets, hand-strength proxy tiers.
- Range representations: preset villain ranges keyed by position, scenario, and opponent style.
- Concept / theme / plan / caution labels built from the above.
- Decision-quality signals for rating (see `packages/rating`).

What is out of scope unless a future phase explicitly requests it:

- CFR, subgame solvers, MCTS, search, RL, neural approximators.
- Imported solver solutions or solver-style bet-sizing trees.
- Any "optimal action" claim.

Evaluator-backed equity is **not** a solver. Do not let it drift into one. Do not describe it with solver language.

## Honesty Tiers (Language Guidance)

All user-facing analysis falls into exactly three labeled tiers.

### Tier 1 - Grounded math

Anything derived directly from the hand evaluator, exact river equity, or Monte Carlo equity against an explicit range.

- Must always surface the range assumption in view (e.g. "vs. a `standard-opponent` preset range").
- May state equity, pot odds, required equity, break-even math.
- Must not be called "GTO", "optimal", "solved", or "exact EV".

### Tier 2 - Heuristic / proxy

Hand-strength buckets, board texture tags, draw potential, concept/theme labels, `isBroadlyReasonable`, `PlayScore`, and any other derived signal that is not grounded in evaluator math.

- Must be labeled with "rough", "proxy", "heuristic", "training heuristic", or similar.
- Confidence labels should accompany recommendations.

### Tier 3 - Not computed

Anything the engine cannot currently ground.

- Do not guess. Say "not analyzed" or omit.
- Do not invent numbers to fill a field.

### Allowed wording

- simple recommendation, rough analysis, training heuristic, proxy metric, broadly reasonable
- heuristic profile, rule-based profile, educational feedback, confidence label
- board texture, strength proxy, PlayScore, heuristic verdict
- equity, required equity, pot odds (only when grounded in evaluator math)
- range assumption, assumed opponent range (only with a named preset or explicit range shown)

### Disallowed wording

- exact solver output, exact GTO, perfect EV, optimal strategy
- precise equity (unless it is truly calculated against an explicit range)
- solved recommendation, mathematically optimal action, superhuman poker agent
- exact win rate (unless grounded by actual simulation logic)

### Uncertainty surfacing

- Heuristic recommendations show a confidence label.
- Equity numbers show the range assumption used.
- `isBroadlyReasonable` / `PlayScore` is labeled as a rough verdict, not a grade.
- If a street or spot is known to be handled poorly, say so rather than emit a confident answer.

## Ranked Play & Game Mode

- **Game Mode** (single-player vs bots) exists to let users drill hands at their own pace and to feed training material into Review and analysis. It is not a progression loop.
- **Ranked Play** (server-authoritative, [`apps/game-server`](apps/game-server/src/)) exists to measure decision skill against other humans using Glicko-2 and decision-quality signals from [`packages/rating`](packages/rating/src/). Rank should track how well you play, not how long you play.
- Both modes capture decision points through the same `CoachAnalyzing` contract so Review, analysis queue, and post-hand recap stay consistent across modes.
- Ranked hands must be recorded server-side and be replayable. Clients must never be the source of truth for stacks, pot, or showdown.
- Chip amounts are points. No real-money stakes. No real-money language.

## Current State

- TS monorepo is set up (pnpm workspaces + Turborepo), Next 15, React 19, Tailwind v4, vitest.
- `packages/poker-engine`: action validator, pot odds, hand-strength proxy, board texture, draw potential, coaching concept engine, heuristic advice engine, and a correct 7-card hand evaluator. Coaching output is **100% heuristic** today; the evaluator is only used for showdown resolution in `apps/game-server`.
- `packages/simulation-core`: runner, strategy profiles, aggregator. Outcome metric is currently `isBroadlyReasonable` agreement, not equity-based.
- `packages/rating`: Glicko-2, decision-quality scorer, hybrid MMR, ranks, decay.
- `packages/db`: Drizzle schema for Postgres.
- `apps/web`: Next.js app with training, review, features surfaces.
- `apps/game-server`: ws-based server with auth, matchmaking, match hub, hand engine.
- No villain-range representation exists anywhere.
- No equity computation (Monte Carlo or exact) exists anywhere.

## Next Phase Guidance

The highest-leverage upgrade is to ground coaching in real equity against explicit opponent ranges, then let ranked play and review inherit that grounding. Suggested sequencing, smallest first:

1. **Equity engine** in `packages/poker-engine`: wraps the existing evaluator; supports exact river equity and seeded Monte Carlo pre-river; accepts a hero hand + board + villain range.
2. **Villain range representation** in `packages/shared`: typed combo set with weights; a small set of named presets (e.g. tight / standard / loose) keyed by position, scenario, and opponent style.
3. **Coaching wiring**: extend `TrainingFeedback` with optional `equity`, `requiredEquity`, and `rangeAssumption` fields (backward-compatible); have `analyzeSpot` call the equity engine when the street and inputs allow it. Label clearly as Tier 1 in UI.
4. **Review/recap surfacing**: show equity and the named range assumption on each decision. Keep heuristic output as a secondary layer.
5. **Simulation outcome metric**: optionally let `simulation-core` score strategies by realized equity deltas in addition to `isBroadlyReasonable` agreement.
6. **Showdown consistency**: ensure no remaining code path scores showdowns with the proxy instead of the evaluator.

What the next phase should not expand into: solver work (CFR/MCTS/RL), a user-facing range editor beyond simple preset selection (unless explicitly requested), large analytics infrastructure, or casino-style play loops.

## Workflow

- For larger changes, propose a short plan before coding.
- Keep patches surgical and scoped to the current phase.
- Do not refactor unrelated files. Preserve dirty user changes. Never overwrite user work unless explicitly asked.
- Build and verify with the smallest relevant command. For TS packages: `pnpm --filter <pkg> test` or `pnpm --filter <pkg> typecheck`. For the workspace: `pnpm typecheck` / `pnpm test`.
- If a build or test fails, inspect the error, make the smallest grounded fix, and retry.
- Commit only when explicitly asked.
- Report clearly: what changed, what was verified, any blockers, any deferred items.
- When continuing phase work, do not silently bypass or replace earlier training / review / simulation / ranked flows.

## Testing

- Use vitest. Keep tests focused and colocated (`*.test.ts` next to the source).
- Priority targets:
  - action validation, pot odds, hand evaluator correctness (including wheel and flushes)
  - equity engine correctness (deterministic seeded MC; exact river equity against known spots)
  - range representation and preset behavior
  - advice engine output shape and honesty-tier labeling
  - board texture classification
  - session summary and feedback aggregation
  - simulation aggregator and runner
  - rating math (Glicko-2 edge cases, decision-quality signals, hybrid MMR composition)
  - recorded-hand backward compatibility in persistence
  - game-server hand engine state transitions
  - coach-analysis contract stability (round-trip Zod)
- Do not invent broad UI test suites unless clearly needed.
- Do not claim correctness without verification.

## Persistence Notes

- Drizzle schema lives in `packages/db`. Extend carefully with backward-compatible migrations.
- Prefer optional columns with defaults over required new columns.
- Do not break existing persisted recorded hands, review entries, or rating state.
- For game-server state: keep hand histories append-only and replayable.
- Keep gameplay-derived spots separate from manual custom spots unless a later phase explicitly merges them.
- Offline / queued analysis payloads should remain locally storable (IndexedDB via `idb`) so the trainer still works with a flaky network.

## UI Notes

- Tailwind v4 + shadcn/ui + lucide-react. Minimal, readable, and functional.
- Typography and spacing over ornamentation. Avoid framer-motion flourishes unless they communicate state.
- Ranked live-play UI: cards, chips (as points), action controls, hand history. No confetti, no level-up pop-ups.
- Training and Review: decisions, feedback, and reasoning first; decoration second.
- Research/Simulation: tables, grouped text, short notes, small focused charts only when clearly helpful.
- Coaching output should visually distinguish Tier 1 (grounded) from Tier 2 (heuristic) so users can trust what they are reading.
