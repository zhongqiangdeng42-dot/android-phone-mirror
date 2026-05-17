#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="$ROOT/packaging/release.env"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "Missing $ENV_FILE"
  exit 1
fi

# shellcheck disable=SC1090
source "$ENV_FILE"

if ! xcrun notarytool --help >/dev/null 2>&1; then
  echo "xcrun notarytool is unavailable. Install or update Xcode."
  exit 1
fi

notarize_one() {
  local dmg_path="$1"

  if [[ ! -f "$dmg_path" ]]; then
    echo "Missing DMG: $dmg_path"
    echo "Run packaging/build_release.sh first."
    exit 1
  fi

  echo "Submitting DMG for notarization: $dmg_path"
  xcrun notarytool submit "$dmg_path" \
    --apple-id "$APPLE_ID" \
    --team-id "$TEAM_ID" \
    --password "$APP_SPECIFIC_PASSWORD" \
    --wait

  echo "Stapling notarization ticket: $dmg_path"
  xcrun stapler staple "$dmg_path"
  xcrun stapler validate "$dmg_path"
}

notarize_one "$ROOT/dist/Android Phone Mirror-$VERSION.dmg"

echo "Notarized DMGs:"
echo "$ROOT/dist/Android Phone Mirror-$VERSION.dmg"
