# Vanessa Games

Clausy the Cloud runs on the web and iOS. Rainbow Unicorn Flight runs on the web. Both web games use React, TypeScript, and Canvas.

## Playing Clausy

Tap a pot or drag Clausy over a sprout. Let go to keep watering. The web game also accepts the left and right arrow keys or 1–6 to pick a pot. Grow all six flowers for a rainbow. Music and effects start with the first interaction and have independent switches.

The two builds use the same illustrations, sprites, and original music and effects in [public/garden](apps/clausy-the-cloud/public/garden). Tuist bundles them into the iOS app. Regenerate the workspace when adding or renaming files there.

### How the games stay in sync

- Both [TypeScript](apps/clausy-the-cloud/src/game.ts) and [Swift](VanessaGames/Shared/GameEngine/Sources/ClausyGameEngine.swift) measure positions in pot spacings. The first drops take 0.46 seconds to land. Each flower needs 2.1 seconds of watering, and switching pots saves partial growth.
- The game uses elapsed time from [requestAnimationFrame](https://developer.mozilla.org/en-US/docs/Web/API/Window/requestAnimationFrame) and [CADisplayLink](https://developer.apple.com/documentation/quartzcore/optimizing-iphone-and-ipad-apps-to-support-promotion-displays). Each frame advances at most 50 ms. Backgrounding pauses the game and resets the frame timestamp.
- Following [Apple’s touch guidance](https://developer.apple.com/videos/play/wwdc2026/358/), the whole garden accepts input. [Pointer capture](https://developer.mozilla.org/en-US/docs/Web/API/Pointer_events) keeps a drag active across the browser controls. SwiftUI provides separate VoiceOver actions for the pots.
- [Web Audio](https://developer.mozilla.org/en-US/docs/Web/API/Web_Audio_API/Best_practices) starts on a user gesture. iOS prepares [AVAudioPlayer](https://developer.apple.com/documentation/avfaudio/avaudioplayer) off the main actor and honors Silent Mode.

Run `pnpm --filter clausy-the-cloud test` and the `ClausyTheCloud` scheme tests after changing the game rules.

## Setup

Install and activate [mise](https://mise.jdx.dev/). Clausy requires iOS 27.0 or later. For iOS development, use Xcode with the iOS 27 SDK or later.

```sh
./scripts/setup.sh
```

The script installs the tools in `mise.toml`, installs the web dependencies with pnpm, and sets up pre-commit hooks in the main checkout. On macOS it also resolves Swift packages and generates `VanessaGames/VanessaGames.xcworkspace`.

## Web

```sh
pnpm --filter clausy-the-cloud dev
pnpm --filter rainbow-unicorn-flight dev
```

Run `pnpm build` for both games or `pnpm --filter clausy-the-cloud build` for one. Vite writes each build to `apps/<game>/dist/`.

| Command             | Check                                                            |
| ------------------- | ---------------------------------------------------------------- |
| `pnpm lint`         | Run Oxlint with type-aware rules and TypeScript diagnostics      |
| `pnpm typecheck`    | Run the TypeScript compiler for each game without emitting files |
| `pnpm format:check` | Check formatting with Oxfmt                                      |

Use `pnpm lint:fix` and `pnpm format` to apply fixes.

## iOS

Open `VanessaGames/VanessaGames.xcworkspace` in Xcode or run these commands from the repository root.

```sh
tuist xcodebuild build -workspace VanessaGames/VanessaGames.xcworkspace \
  -scheme ClausyTheCloud -destination 'generic/platform=iOS Simulator'
tuist test --path VanessaGames --no-selective-testing
```

Clausy’s snapshot tests run locally. To check just the 21 reference images, run `./scripts/generate_snapshots.sh --device 'iPhone 18 Pro' --os 27.2`. This matches the simulator used to record them. The script records missing images and reports differences for review. Tuist excludes the snapshot suite when generating the workspace in CI, so the gameplay and asset tests still run there.

After changing Swift packages or project targets, regenerate the workspace.

```sh
tuist install --path VanessaGames
tuist generate --path VanessaGames --no-open
```

Run `./scripts/swiftlint.sh` to apply SwiftLint fixes and check the result, or `./scripts/periphery.sh` to check for unused code. See the [iOS testing templates](VanessaGames/TestingTemplates/README.md) for new game targets.

## Deployment

Pushes to `main` that change `apps/` deploy both games to GitHub Pages. Each game's `vite.config.ts` needs a base path of `/vanessa-games/<app-folder>/` so the browser can load its assets.

For the App Store, select the `ClausyTheCloud` scheme in Xcode, then archive and upload the app.
