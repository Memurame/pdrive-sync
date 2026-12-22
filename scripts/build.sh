#!/usr/bin/env bash
# Baut pdrive-sync im vorbereiteten SDK-Quellbaum (siehe patch-sdk.sh).
# node_modules müssen schon da sein. Ergebnis: release/main
#
#   cd <sdk>/cli && bash scripts/build.sh <version>
set -euo pipefail

version=${1:?Aufruf: build.sh <version>}
channel=${PDRIVE_CHANNEL:-beta}

export CLI_APP_VERSION_NAME=external-drive-pdrive_sync
export CLI_VERSION="$version-$channel"
# build-cli.mjs nimmt die SDK-Version sonst aus Git-Tags, die im Tarball fehlen
if [[ -z ${JS_VERSION:-} ]]; then
  JS_VERSION=$(sed -n 's|^## js/v\([0-9.]*\) .*|\1|p' ../client/js/CHANGELOG.md | head -n1)
  [[ -n $JS_VERSION ]] || { echo "build: SDK-Version nicht gefunden" >&2; exit 1; }
  export JS_VERSION
fi

CLI_OUTPUT_DIR=release bun ./scripts/build-cli.mjs src/sync/main.ts
