#!/bin/bash
set -euo pipefail

action=$1
scheme=$2
# Hosted tests re-sign the app. Keep their products out of the cached simulator build.
derived_data="$PWD/DerivedData/$action"
cd "$(dirname "$0")/.."

command=(tuist xcodebuild "$action" -workspace VanessaGames.xcworkspace
    -scheme "$scheme" -derivedDataPath "$derived_data")
if [[ "$action" == test ]]; then
    # Xcode can shut down the simulator while another scheme is launching its tests.
    exec lockf -k "${TMPDIR:-/tmp}/vanessa-games-simulator.lock" "${command[@]}" \
        -destination "platform=iOS Simulator,name=${IOS_SIMULATOR:-iPhone 18 Pro}"
fi

exec "${command[@]}" -destination 'generic/platform=iOS Simulator'
