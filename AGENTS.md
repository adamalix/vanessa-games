# Vanessa Games

## Project map

- `apps/<game>/src/` — React and TypeScript web games.
- `VanessaGames/Games/` — SwiftUI games and their tests.
- `VanessaGames/Shared/` — shared game engine and assets.
- `VanessaGames/Project.swift` — Tuist targets and schemes.

## Build from the repo root

**Web** — `pnpm build`

**iOS simulator**

```sh
tuist xcodebuild build -workspace VanessaGames/VanessaGames.xcworkspace \
  -scheme ClausyTheCloud -destination 'generic/platform=iOS Simulator'
```
