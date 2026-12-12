#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."
mise install
mise exec -- pnpm install --frozen-lockfile

# Linked worktrees share the original checkout's Git hooks.
if [[ -d .git ]]; then
    mise exec -- pre-commit install
fi

if [[ "$(uname -s)" == Darwin ]]; then
    mise exec -- tuist install --path VanessaGames
    mise exec -- tuist generate --path VanessaGames --no-open
fi
