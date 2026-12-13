#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."
if [[ "${1:-}" != --check ]]; then
    sources=(packages/*/Sources packages/*/Tests/*Tests)
    for app in apps/*-ios/App; do
        sources+=("$app/Sources" "${app%/App}/Sources" "${app%/App}/Tests")
    done
    mise exec -- swiftlint --fix "${sources[@]}"
fi
mise exec -- pnpm lint --filter='{./apps/*-ios}...'
