#!/bin/sh
set -eu

cd "$CI_PRIMARY_REPOSITORY_PATH"
brew install zstd
curl -fsSL https://mise.run | sh
export PATH="$HOME/.local/bin:$PATH"
mise trust -y
mise install node pnpm tuist swiftlint
mise exec -- pnpm install --frozen-lockfile
CI=true mise exec -- pnpm exec turbo run generate:ios

# Xcode Cloud's test-only workers restore build products without a checkout.
./scripts/swiftlint.sh --check
