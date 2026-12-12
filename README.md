# Vanessa Games

Clausy the Cloud runs on the web and iOS. Rainbow Unicorn Flight runs on the web. Both web games use React, TypeScript, and Canvas.

## Setup

Install and activate [mise](https://mise.jdx.dev/). For iOS development, use Xcode with the iOS 26 SDK or later.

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

After changing Swift packages or project targets, regenerate the workspace.

```sh
tuist install --path VanessaGames
tuist generate --path VanessaGames --no-open
```

Run `./scripts/swiftlint.sh` to apply SwiftLint fixes and check the result, or `./scripts/periphery.sh` to check for unused code. See the [iOS testing templates](VanessaGames/TestingTemplates/README.md) for new game targets.

## Deployment

Pushes to `main` that change `apps/` deploy both games to GitHub Pages. Each game's `vite.config.ts` needs a base path of `/vanessa-games/<app-folder>/` so the browser can load its assets.

For the App Store, select the `ClausyTheCloud` scheme in Xcode, then archive and upload the app.
