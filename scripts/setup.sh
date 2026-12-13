#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."
if [[ "$(uname -s)" == Darwin ]]; then
    mise install
else
    mise install node pnpm pre-commit
fi
mise exec -- pnpm install --frozen-lockfile

# Linked worktrees share the original checkout's Git hooks.
if [[ -d .git ]]; then
    mise exec -- pre-commit install
fi

if [[ "$(uname -s)" == Darwin ]]; then
    WARM_IOS_CACHE=true mise exec -- pnpm exec turbo run generate:ios
fi
