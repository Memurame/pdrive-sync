#!/usr/bin/env bash
# Bereitet den Quellbaum des offiziellen Proton Drive CLI (ProtonDriveApps/sdk, cli/)
# für pdrive-sync vor. Gemeinsam für alle Pakete (Nix, Arch, …).
#
#   cd <sdk>/cli && bash scripts/patch-sdk.sh <pfad-zu-pdrive-sync/src>
#
# - eigene Datenverzeichnisse (~/.cache|.local/share|.local/state/pdrive-sync)
# - eigener Schlüsselbund-Eintrag (getrennte Sitzung vom offiziellen CLI)
# - unser Code nach src/sync/
set -euo pipefail

src=${1:?Aufruf: patch-sdk.sh <pdrive-sync-src>}

replace() { # datei alt neu – bricht ab, wenn "alt" fehlt
  grep -qF -- "$2" "$1" || { echo "patch-sdk: '$2' nicht in $1 gefunden" >&2; exit 1; }
  local a=${2//|/\\|} n=${3//|/\\|}
  sed -i "s|$a|$n|" "$1"
}

# exakte Bun-Version in engines lockern (no-op, wenn schon gelockert)
sed -i -E 's/"bun": "([0-9])/"bun": ">=\1/' package.json

# SDK-Pakete aus den (isolierten) node_modules statt aus den Nachbarordnern
# kompilieren, sonst finden sie ihre Abhängigkeiten nicht (no-op, wenn erledigt)
sed -i -e 's|"\.\./client/js/src|"./node_modules/@protontech/drive-sdk/src|' \
       -e 's|"\.\./incubating/account/js/src|"./node_modules/proton-drive-sdk-account/src|' tsconfig.json

replace src/config.ts "const APP_DIR_NAME = 'proton-drive-cli';" "const APP_DIR_NAME = 'pdrive-sync';"
replace src/credentials/constants.ts "'ch.proton.drive/drive-sdk-cli'" "'pdrive-sync'"

mkdir -p src/sync
cp "$src"/*.ts src/sync/
