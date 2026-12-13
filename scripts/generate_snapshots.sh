#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."
exec 9>"${TMPDIR:-/tmp}/vanessa-games-simulator.lock"
lockf 9
# Tuist narrows the workspace to the selected scheme, even when a snapshot fails.
trap 'mise exec -- pnpm generate:ios' EXIT
mise exec -- tuist test ClausyTheCloud --destination simulator --no-selective-testing --no-upload \
    --test-targets ClausyTheCloudTests/ContentViewSnapshotTests "$@"
