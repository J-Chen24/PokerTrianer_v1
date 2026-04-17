# PokerTrainer AGENTS.md

## Project
PokerTrainer is a local-only iOS SwiftUI Texas Hold'em decision training app.
It is a learning tool, not a casino-style game, not a multiplayer app, and not a real-money product.

## Non-goals
- No backend
- No Supabase
- No networking
- No authentication
- No cloud sync
- No LLM calls inside the app
- Do not present heuristic advice as exact GTO or solver output

## Architecture
- Keep SwiftUI Views focused on rendering and user interaction
- Keep UI coordination in ViewModels
- Keep poker rules, validation, and analysis in pure Swift core types
- Do not move poker logic into SwiftUI views
- Keep persistence logic separate from UI and core poker rules
- Prefer small, readable files

## Engineering rules
- Prefer minimal, scoped patches
- Do not refactor unrelated files
- Do not rename types unless necessary
- No force unwraps unless unavoidable
- Avoid unnecessary abstractions and external dependencies

## Product scope
V1 is intentionally narrow:
- one decision spot
- legal action validation
- deterministic heuristic feedback
- local replay/history
- simple review flow

## Language guidance
Use terms like:
- simple recommendation
- rough analysis
- training heuristic

Do not imply:
- exact solver output
- exact GTO play
- perfect EV accuracy

## Workflow
- For larger changes, propose a short plan before coding
- Build and verify the smallest viable patch
- Keep changes aligned with the current project structure
