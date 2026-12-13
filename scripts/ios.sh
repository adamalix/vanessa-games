#!/bin/bash
set -euo pipefail

action=$1
# Hosted tests re-sign the app. Keep their products out of the cached simulator build.
derived_data="$PWD/DerivedData/$action"
cd "$(dirname "$0")/.."

# Tuist rewrites the workspace for each scheme. Keep another scheme from
# regenerating it mid-build or shutting down a simulator that's still in use.
exec 9>"${TMPDIR:-/tmp}/vanessa-games-simulator.lock"
lockf 9

if [[ "$action" == prepare ]]; then
    tuist install
    if [[ "${WARM_IOS_CACHE:-}" == true ]]; then
        tuist cache --destination simulator --no-upload
    fi
    exit 0
fi

scheme=$2
if [[ -z "${CI:-}" ]]; then
    # Leave all sources and schemes available to Xcode, even on failure.
    trap 'pnpm generate:ios' EXIT
fi

case "$action" in
    build)
        tuist generate --no-open --destination simulator
        tuist xcodebuild build -workspace VanessaGames.xcworkspace -scheme "$scheme" \
            -derivedDataPath "$derived_data" -destination 'generic/platform=iOS Simulator'
        ;;
    test)
        # Tuist defaults to selective testing. Allow a full rerun via its environment flag.
        tuist test "$scheme" --device "${IOS_SIMULATOR:-iPhone 18 Pro}" \
            --destination simulator --binary-cache --no-upload \
            -- -derivedDataPath "$derived_data"
        ;;
    *)
        echo "Unknown iOS action: $action" >&2
        exit 1
        ;;
esac
