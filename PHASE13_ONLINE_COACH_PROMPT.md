Continue from the current PokerTrainer project state.

First, inspect the existing codebase and confirm the current implementation before making changes.

Current expected repo state:
- Phase 1 through Phase 12 are complete as documented in `AGENTS.md`
- The app is still a local SwiftUI Texas Hold'em trainer/research tool, but the next architectural direction is an eventual online-first smart coach
- Existing training, review, simulation, custom spots, packs, presets, benchmark history, and concept-based coaching should continue to work unless the new phase explicitly gates them

Architecture must remain disciplined:
- SwiftUI Views for rendering and simple interaction
- ViewModels for state and user flow
- pure Swift Core for poker, analysis, simulation, sandbox play, and queueable hand-capture logic
- persistence separated from UI and from poker/coaching logic
- backend-facing coaching logic must sit behind an explicit service boundary

Now implement Phase 13 only.

Phase 13 goal:
Lay the foundation for an online-first smart coach by introducing a backend-ready coaching boundary, local offline hand capture, and an offline sandbox flow that can queue hands for later analysis.

Hard constraints:
- Respect `AGENTS.md`
- Keep scope tight and architectural
- Do not add solver logic
- Do not add CFR, RL, MCTS, search, or real-time solving
- Do not fake an AI coach with ungrounded text
- Do not add authentication or cloud sync unless absolutely necessary
- Do not add full multiplayer or casino-style gameplay
- Do not silently break current training/review/simulation behavior
- Prefer a small, clean, backend-ready slice over an oversized rewrite

Phase 13 features to implement:

1. Coaching service boundary
- Introduce explicit request/response models for future backend coaching
- Add a protocol or service boundary so the UI is not tied directly to a concrete engine
- Keep current local heuristic analysis usable as a temporary implementation where needed
- Include source/version metadata in the response model when practical

2. Offline hand-history capture
- Add a local hand-history model suitable for later backend analysis
- Capture enough context to reconstruct the hand for coaching later:
  - hero cards
  - board runout
  - positions
  - stack/pot state
  - ordered action history
  - result/end reason

3. Offline analysis queue
- Add persistence for recorded hands waiting to be analyzed later
- Queue items should be backward-compatible and easy to inspect
- Keep queue state simple:
  - pending
  - uploaded / analyzed later if needed
  - failed if needed

4. Offline sandbox mode
- Add a lightweight offline sandbox play mode
- It does not need to be a perfect poker engine
- It should let the user play through a simple local hand flow and record it
- Opponents may be simple style-based or lightly randomized; keep them clearly labeled and not solver-like
- The point is hand capture, not exact poker realism

5. Connectivity-aware UI honesty
- Add minimal UI states that make it clear when smart coaching is unavailable offline
- Offline mode should direct users toward sandbox/capture behavior
- Online mode should preserve access to the main coaching product surface

6. Persistence compatibility
- Extend persisted models carefully
- Old review history and saved data must keep decoding where practical
- Prefer defaults and optional fields

Suggested additions (adapt to actual repo):
- `Core/Models/`
  - `CoachAnalysisContract.swift`
  - `RecordedHand.swift`
  - `OfflineAnalysisQueueItem.swift`
- `Core/Engine/`
  - `OfflineSandboxEngine.swift`
- `App/ViewModels/`
  - connectivity-aware status view model if needed
  - offline sandbox view model
  - queue list view model
- `App/Views/`
  - offline sandbox screen
  - offline analysis queue screen

Implementation guidance:
- Preserve the current local trainer while creating a path to an online-first coach
- Prefer one coaching contract with multiple execution modes over two unrelated coach systems
- Keep wording honest:
  - queued for later analysis
  - offline sandbox
  - backend-ready
  - heuristic fallback
- Avoid pretending the backend already exists if it does not

Testing expectations:
- Add focused tests for:
  - new hand-history encoding/decoding
  - queue persistence
  - sandbox hand progression or recording
  - backward-compatible decode defaults if touched

Execution requirements:
1. Summarize the inspected repo state briefly
2. Propose a short implementation plan
3. List files to add/change
4. State assumptions briefly
5. Implement the smallest coherent Phase 13 slice
6. Build and self-check before stopping
7. Run the smallest relevant tests
8. If something fails, inspect and fix it yourself
9. Before stopping, report:
  - what was implemented
  - what was verified
  - changed files
  - blockers
  - anything intentionally deferred

Keep the patch scoped to Phase 13 only.
