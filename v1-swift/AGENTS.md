# PokerTrainer AGENTS.md

## Project
- PokerTrainer is a local-only iOS app built with SwiftUI.
- It is a Texas Hold'em decision trainer and lightweight research/training tool.
- It is a learning product, not a casino product.
- It is not a multiplayer app.
- It is not a real-money app.
- It should prioritize training usefulness, reviewability, and controlled experimentation.

## Non-goals
- Do not add a fake or ungrounded backend just to claim an AI coach.
- Do not add Supabase by default.
- Do not add authentication or cloud sync unless a phase explicitly needs them.
- Do not add LLM calls inside the app.
- Do not present heuristic advice as exact GTO or solver output.
- Do not add advanced solver logic unless explicitly requested in a later phase.
- Do not introduce real-money, gambling, or casino-style product behavior.
- Do not silently expand scope into online infrastructure without a clear coaching or product reason.

## Architecture
- SwiftUI Views should render UI and handle simple user interaction only.
- ViewModels should coordinate UI state and user flows.
- Poker, analysis, replay, simulation, strategy, and offline hand-capture logic should live in pure Swift Core types where practical.
- Persistence must remain separate from UI and separate from poker/analysis logic.
- Simulation logic must remain separate from coaching/advice logic.
- If the product evolves toward an online coach, the app should depend on a stable coaching service boundary rather than hard-coding backend details into views.
- Backend request/response contracts should stay versioned and explicit.
- Keep files small, readable, and focused.
- Prefer explicit models and simple data flow over clever abstractions.
- Avoid force unwraps unless absolutely unavoidable.
- Do not move poker logic into SwiftUI views.
- Do not mix persistence concerns into view code.

## Engineering Rules
- Functionality first, polish second.
- Prefer deterministic, explainable heuristic logic where full solver logic is not available.
- Avoid over-engineering.
- Prefer scoped patches over speculative future-proof abstractions.
- Do not refactor unrelated code.
- Do not rename types or move files unless necessary.
- Preserve existing behavior unless the requested phase explicitly changes it.
- Do not silently break earlier training, review, or simulation flows when adding new work.
- Content quality and training usefulness are more valuable than new infrastructure.
- Extend existing flows before adding parallel systems.
- If a change touches persisted models or shared core types, make the smallest compatible change possible.
- If a new phase touches code paths with known correctness issues, fix those issues first if they would undermine the requested work.
- Keep benchmark/history architecture summary-first; do not add raw per-trial logs unless explicitly requested.

## Product Principles
- The app should feel like a trainer and research sandbox, not a game product.
- Game Mode exists to generate realistic training material from play, not to become a progression-heavy game loop.
- Visual polish is secondary to correctness, clarity, and educational usefulness.
- Minimal UI is preferred.
- Coaching output should be educational, practical, and honest about uncertainty.
- If an online coaching engine is introduced later, the app should clearly distinguish between:
  - full online coaching
  - local Game Mode play
  - queued hands awaiting analysis
- Simulation results should be useful for comparison, not framed as exact truth.
- Strategy tools should remain transparent and understandable.
- Prefer educational clarity over flashy features.

## Language Guidance
### Allowed wording
- simple recommendation
- rough analysis
- training heuristic
- proxy metric
- broadly reasonable
- heuristic profile
- rule-based profile
- educational feedback
- confidence label
- board texture
- strength proxy

### Disallowed wording
- exact solver output
- exact GTO
- perfect EV
- optimal strategy
- precise equity unless it is truly calculated
- solved recommendation
- mathematically optimal action
- superhuman poker agent
- exact win rate unless grounded by actual simulation logic

### Guidance
- Always label heuristic outputs honestly.
- If a metric is approximate, say so in names, comments, and UI.
- Simulation metrics should be labeled as heuristic or proxy when appropriate.
- Coaching output must remain educational and must not imply solver-level precision.
- Review and training screens must not overclaim certainty.

## Current State
- Phase 1 complete: project structure and architecture foundation.
- Phase 2 complete: core training flow, poker/action models, action validation, pot odds, hand strength proxy, advice engine, focused core tests.
- Phase 3 complete: local replay/history persistence and review flow.
- Phase 4 complete: multiple predefined training spots, simple spot progression, and cleaner training session flow.
- Phase 5A complete: spot categorization, filtering, better educational feedback, and session summary.
- Phase 5B complete: basic local simulation / strategy benchmarking with simple rule-based strategy profiles.
- Phase 6 complete: stronger heuristic coaching, board texture awareness, improved educational analysis output, and more informative review detail.
- Phase 9 complete: local custom DecisionSpot library with validation, persistence, and integration into training and simulation.
- Phase 10 complete: spot packs, experiment presets, benchmark result history, and a minimal rough-proxy benchmark comparison, all local-only.
- Phase 11 complete: richer heuristic strategy behavior, persisted benchmark breakdowns, and educational benchmark interpretation.
- Phase 12 complete: concept-based coaching with rough hand-role classification, decision-theme guidance, and plan/caution hints layered on top of the existing heuristic analysis.
- Phase 13 complete: explicit coaching contracts, offline recorded-hand capture, offline analysis queueing, and connectivity-aware sandbox/game capture flow.
- Phase 14 complete: heads-up session-based Game Mode, live hero decision capture, post-hand local recap/review ingestion, replayable game-mode training spots, and continued raw hand queueing for future backend analysis.
- Phases 7 and 8 are not documented in this repo state; do not assume undocumented features exist.
- Current priority: preserve the trainer-first architecture while tightening the gameplay-to-training bridge and keeping the coaching boundary ready for future backend analysis.
- Before starting new work, check existing flows and avoid duplicating already completed phases.

## Next Phase Guidance
- Planned next phase: Phase 15 - deeper coach integration over captured Game Mode hands and linked review material.
- Phase 15 should focus on:
  - consuming queued recorded hands through the existing coaching boundary rather than inventing a second pipeline
  - enriching hand-linked review and recap flows without changing the trainer-first positioning
  - keeping Game Mode, Training, Review, and Queue clearly connected through shared recorded-hand identifiers
  - preserving the rule that immediate in-app coaching remains honest about whether it is local heuristic output or richer backend analysis
  - maintaining separation between game-derived training spots and simulation inputs unless a later phase explicitly changes that rule
- Phase 15 should not expand into:
  - solver logic
  - CFR, RL, MCTS, or search
  - a fake “AI coach” without grounded backend behavior
  - heavy analytics infrastructure
  - full multiplayer or casino gameplay
- If backend work continues, extend the existing contracts, queueing, and recorded-hand flow before trying to build richer intelligence.
- Offline mode should continue to support Game Mode, local recap, and queueing without claiming equivalence to future smart coaching.
- If Game Mode opponents are adjusted, prefer simple labeled styles and bounded decision trees over deep or solver-like opponent logic unless a later phase explicitly requires more.

## Workflow
- For larger changes, propose a short plan before coding.
- Keep patches surgical and scoped to the current phase.
- Do not refactor unrelated files.
- Preserve dirty user changes.
- Never overwrite user work unless explicitly asked.
- Build and verify with the smallest relevant build/test command.
- If a build fails, inspect the error, make the smallest grounded fix, and retry.
- Do not ask for manual error copy-paste unless local verification tooling is unavailable.
- Commit only when explicitly asked.
- Report clearly:
  - what changed
  - what was verified
  - any blockers
  - any deferred items
- When continuing phase work, do not silently bypass or replace earlier training/review/simulation flows.

## Testing
- Add focused tests only where valuable.
- Prefer narrow tests for core logic.
- Prioritize tests for:
  - action validation
  - pot odds
  - advice logic
  - replay/history persistence
  - recorded-hand backward compatibility
  - Game Mode session flow and decision capture
  - game-derived spot ingestion
  - simulation aggregation
  - strategy profile mapping
  - board texture classification
  - session summary logic
- Do not invent broad UI test suites unless clearly needed.
- Do not add large testing infrastructure unless requested.
- If verification is blocked by environment/tooling, report the exact blocker.
- Do not claim correctness without verification.
- For benchmark interpretation or segmented result work, prefer tests on aggregation and interpretation logic rather than broad UI coverage.

## Persistence Notes
- Extend persisted models carefully.
- Avoid breaking old saved JSON when extending persisted models.
- Prefer backward-compatible Codable changes with sensible defaults.
- Default to backward-compatible decoding whenever possible.
- Keep file-backed persistence simple unless a later phase explicitly changes that decision.
- Do not silently migrate storage architecture without being asked.
- When adding fields to persisted review/history/strategy/simulation data, prefer optional fields or defaults.
- If persistence models change, ensure older saved entries still decode cleanly.
- If benchmark history needs richer detail, store small compatible summary snapshots rather than introducing a new persistence architecture.
- For online-coach pivot work, prefer storing queued upload payloads or hand-history records locally rather than inventing a full sync system immediately.
- Keep gameplay-derived spots in their own store separate from the manual custom spot library unless a later phase explicitly merges them.

## UI Notes
- Keep SwiftUI UI minimal, readable, and functional.
- No fancy animations by default.
- No redesign unless explicitly requested.
- Optimize for clarity and training usefulness.
- Game Mode UI should prioritize hand state, stacks, action clarity, and short post-hand recap over decorative game feel.
- Training screens should make decisions, feedback, and reasoning easy to read.
- Review screens should make past decisions easy to inspect.
- Simulation screens should emphasize understandable setup and readable results.
- Educational feedback should be visually clearer than decorative styling.
- For benchmark detail/comparison work, tables, grouped text, and short notes are preferred over charts unless a very small chart is clearly helpful.
