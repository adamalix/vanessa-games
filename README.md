# Vanessa Games

Clausy the Cloud runs on the web and iOS. Rainbow Unicorn Flight runs on the web. Both web games use React, TypeScript, and Canvas.

Open the [interactive build graph](docs/build-graph.html) in a browser to see which games a change affects and how to add another game.

## Playing Clausy

Tap a pot or drag Clausy over a sprout. Let go to keep watering. The web game also accepts the left and right arrow keys or 1–6 to pick a pot. Grow all six flowers for a rainbow. Music and effects start with the first interaction and have independent switches.

The two builds use the same illustrations, sprites, and original music and effects in [the Clausy asset package](packages/clausy-assets/public/garden). Tuist bundles them into the iOS app. Regenerate the workspace when adding or renaming files there.

### How the games stay in sync

- Both [TypeScript](apps/clausy-the-cloud-web/src/game.ts) and [Swift](apps/clausy-the-cloud-ios/Sources/ClausyGame/ClausyGameEngine.swift) measure positions in pot spacings. The first drops take 0.46 seconds to land. Each flower needs 2.1 seconds of watering, and switching pots saves partial growth.
- The game uses elapsed time from [requestAnimationFrame](https://developer.mozilla.org/en-US/docs/Web/API/Window/requestAnimationFrame) and [CADisplayLink](https://developer.apple.com/documentation/quartzcore/optimizing-iphone-and-ipad-apps-to-support-promotion-displays). Each frame advances at most 50 ms. Backgrounding pauses the game and resets the frame timestamp.
- Following [Apple’s touch guidance](https://developer.apple.com/videos/play/wwdc2026/358/), the whole garden accepts input. [Pointer capture](https://developer.mozilla.org/en-US/docs/Web/API/Pointer_events) keeps a drag active across the browser controls. SwiftUI provides separate VoiceOver actions for the pots.
- [Web Audio](https://developer.mozilla.org/en-US/docs/Web/API/Web_Audio_API/Best_practices) starts on a user gesture. iOS prepares [AVAudioPlayer](https://developer.apple.com/documentation/avfaudio/avaudioplayer) off the main actor and honors Silent Mode.

Run `pnpm test --filter=clausy-the-cloud` and the `ClausyTheCloud` scheme tests after changing the game rules.

## Setup

Install and activate [mise](https://mise.jdx.dev/), then run `./scripts/setup.sh`. It installs tools, workspace dependencies and Git hooks. On macOS it also generates `VanessaGames.xcworkspace`. For iOS, use the Xcode version in [.xcode-version](.xcode-version) and an iOS 27 simulator.

## Building games

| Command                                                 | What runs                                                        |
| ------------------------------------------------------- | ---------------------------------------------------------------- |
| `pnpm build:web`                                        | Both Vite games, each in `apps/<game>-web/dist/`                 |
| `pnpm dev --filter=clausy-the-cloud`                    | Clausy’s development server                                      |
| `pnpm dev --filter=rainbow-unicorn-flight`              | Rainbow’s development server                                     |
| `pnpm build:ios`                                        | Tuist generation and a simulator build                           |
| `pnpm exec turbo run test --filter=@vanessa/clausy-ios` | Only Clausy’s simulator tests, including snapshots locally       |
| `pnpm check:ios --affected`                             | Only the native builds, tests and lint selected by the changes   |
| `pnpm build`                                            | All three builds on macOS                                        |
| `pnpm test`                                             | Web gameplay, Swift gameplay, assets, engine and local snapshots |
| `pnpm lint`                                             | Type-aware Oxlint and SwiftLint                                  |
| `pnpm typecheck`                                        | TypeScript in each web game                                      |
| `pnpm exec turbo run format:check`                      | Repository formatting                                            |

Run `pnpm check:web` or `pnpm check:ios` for a platform’s checks. Append `--affected` to limit work to changes against the base branch, `--dry=json` to inspect the plan, or `--force` to bypass Turbo’s cache.

### iOS caching

Turbo selects game and engine tasks. When a test task runs, [Tuist selective testing](https://tuist.dev/en/docs/guides/features/selective-testing/generated-xcode-project) skips test targets whose code and dependencies already passed. Run `TUIST_TEST_SELECTIVE_TESTING=false pnpm check:ios --force` to rerun every native test.

Setup and pushes to main warm [Tuist’s module cache](https://tuist.dev/en/docs/guides/features/cache/module-cache) for the simulator. Run `WARM_IOS_CACHE=true pnpm exec turbo run generate:ios` to refresh it locally. Simulator builds and tests use matching binaries and compile missing modules from source. Xcode editing and archives use the full source workspace.

## Adding a game

- **Web** — Put a Vite project in `apps/<slug>-web/`. Extend [tsconfig.base.json](tsconfig.base.json) and call [webGame](vite.config.base.ts) with the slug for its Pages URL. Both games use the dependency catalog in [pnpm-workspace.yaml](pnpm-workspace.yaml).
- **iOS** — Follow [Clausy](apps/clausy-the-cloud-ios/) in `apps/<slug>-ios/`. The Swift package exports the game library. The Tuist target in `App/Project.swift` supplies the app entry point, resources, signing and hosted tests. Give it a unique scheme and register the library in [Tuist/Package.swift](Tuist/Package.swift). [Workspace.swift](Workspace.swift) discovers each app.
- **Shared inputs** — Put reusable code and media in `packages/<name>/`. Give each package a private `package.json` and list it as a `workspace:*` dependency in each consumer. Mirror Swift package dependencies there so Turbo can follow the same graph. Run `pnpm install` after changing dependencies.

Regenerate Xcode with `pnpm exec turbo run generate:ios` after changing targets, Swift packages or bundled filenames. Run `./scripts/generate_snapshots.sh --device 'iPhone 18 Pro' --os 27.2` for the 21 local reference images. The script records missing images and reports differences. Use `./scripts/swiftlint.sh` for Swift fixes or `./scripts/periphery.sh` to check for unused code.

## CI and deployment

[GitHub Actions](.github/workflows/ci.yml) uses the same mise versions and Turbo tasks as local builds. Mise reads pnpm’s version from `packageManager` in [package.json](package.json).

- **Main** runs the full graph and saves successful Turbo results separately for Linux and macOS. When a web build changes, Pages publishes both games from their built or restored `dist/` directories at their existing URLs.
- **Pull requests** restore the main cache and run only `--affected` tasks. A missing cache entry for an unchanged game never adds work. A Linux dry run decides whether to start an Xcode runner. A change to Clausy’s sprite checks both Clausy apps. A change to Rainbow stays on Linux.
- **iOS** runs on GitHub’s hosted `xcode-27` runner. Main saves Tuist’s module binaries and successful test hashes alongside Turbo results in GitHub Actions. PRs read those caches without warming unrelated modules. Native commands take turns updating the workspace. CI excludes local snapshots. Set `IOS_SIMULATOR` to override the default iPhone 18 Pro.

For App Store distribution, archive the `ClausyTheCloud` scheme in Xcode. Point Xcode Cloud at the root `VanessaGames.xcworkspace`. Include the iOS app, engine, shared assets, Tuist manifests, `ci_scripts/`, `scripts/` and root tool and dependency files in its start conditions.
