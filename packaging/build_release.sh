#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="$ROOT/packaging/release.env"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "Missing $ENV_FILE"
  echo "Copy packaging/release.env.example to packaging/release.env and fill it in."
  exit 1
fi

# shellcheck disable=SC1090
source "$ENV_FILE"

BUILD_DIR="$ROOT/build/release"
DIST_DIR="$ROOT/dist"

if ! command -v codesign >/dev/null; then
  echo "codesign not found"
  exit 1
fi

if ! command -v hdiutil >/dev/null; then
  echo "hdiutil not found"
  exit 1
fi

stage_and_build() {
  local source_app="$1"
  local app_name="$2"
  local bundle_id="$3"
  local dmg_name="$4"

  local staged_app="$BUILD_DIR/$app_name.app"
  local dmg_path="$DIST_DIR/$dmg_name-$VERSION.dmg"

  if [[ ! -d "$source_app" ]]; then
    echo "Missing source app: $source_app"
    exit 1
  fi

  rm -rf "$staged_app" "$dmg_path"
  cp -R "$source_app" "$staged_app"

  /usr/libexec/PlistBuddy -c "Set :CFBundleName $app_name" "$staged_app/Contents/Info.plist"
  /usr/libexec/PlistBuddy -c "Set :CFBundleDisplayName $app_name" "$staged_app/Contents/Info.plist"
  /usr/libexec/PlistBuddy -c "Set :CFBundleIdentifier $bundle_id" "$staged_app/Contents/Info.plist"
  /usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $VERSION" "$staged_app/Contents/Info.plist"
  /usr/libexec/PlistBuddy -c "Set :CFBundleVersion $VERSION" "$staged_app/Contents/Info.plist"

  mkdir -p "$staged_app/Contents/Resources/Legal"
  cp "$ROOT/legal/LICENSE" "$staged_app/Contents/Resources/Legal/LICENSE"
  cp "$ROOT/legal/THIRD_PARTY_NOTICES.txt" "$staged_app/Contents/Resources/Legal/THIRD_PARTY_NOTICES.txt"
  cp "$ROOT/legal/PRIVACY.md" "$staged_app/Contents/Resources/Legal/PRIVACY.md"
  cp "$ROOT/README-AndroidPhoneMirror.md" "$staged_app/Contents/Resources/README.md"

  chmod +x "$staged_app/Contents/MacOS/AndroidPhoneMirror"

  echo "Signing app: $app_name"
  codesign --force --deep --options runtime --timestamp \
    --sign "$SIGN_IDENTITY" \
    "$staged_app"

  codesign --verify --deep --strict --verbose=2 "$staged_app"
  spctl --assess --type execute --verbose=4 "$staged_app" || true

  echo "Creating DMG: $dmg_path"
  hdiutil create \
    -volname "$app_name" \
    -srcfolder "$staged_app" \
    -ov \
    -format UDZO \
    "$dmg_path"

  echo "Signing DMG: $dmg_path"
  codesign --force --timestamp \
    --sign "$SIGN_IDENTITY" \
    "$dmg_path"

  codesign --verify --verbose=2 "$dmg_path"
}

rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR" "$DIST_DIR"

stage_and_build \
  "$ROOT/apps/Android Phone Mirror.app" \
  "Android Phone Mirror" \
  "$BUNDLE_ID" \
  "Android Phone Mirror"

echo "Built DMGs:"
echo "$DIST_DIR/Android Phone Mirror-$VERSION.dmg"
echo
echo "Next notarize with:"
echo "packaging/notarize_release.sh"
