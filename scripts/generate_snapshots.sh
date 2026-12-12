#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."
mise exec -- tuist test --path VanessaGames ClausyTheCloud --no-selective-testing \
    --test-targets ClausyTheCloudTests/ContentViewSnapshotTests "$@"
