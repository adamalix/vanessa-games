#!/bin/bash

# This script will install dependencies & generate the workspace. It then creates a
# build server configuration for the workspace, which enables editors other than
# Xcode to provide code completion etc via the swift language server.
set -euo pipefail
cd "$(dirname "$0")/.."
pnpm exec turbo run generate:ios
xcode-build-server config -scheme ClausyTheCloud -workspace VanessaGames.xcworkspace
