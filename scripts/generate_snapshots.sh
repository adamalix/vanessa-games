#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."
# Tuist narrows the workspace to the selected scheme, even when a snapshot fails.
trap 'mise exec -- tuist generate --no-open' EXIT
mise exec -- tuist test ClausyTheCloud --no-selective-testing \
    --test-targets ClausyTheCloudTests/ContentViewSnapshotTests "$@"
