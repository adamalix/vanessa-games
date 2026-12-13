#!/bin/sh
set -eu

export PATH="$HOME/.local/bin:$PATH"
"$CI_PRIMARY_REPOSITORY_PATH/scripts/swiftlint.sh" --check
