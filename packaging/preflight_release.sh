#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "== Tools =="
for tool in codesign hdiutil xcrun; do
  if command -v "$tool" >/dev/null; then
    echo "OK: $tool -> $(command -v "$tool")"
  else
    echo "MISSING: $tool"
  fi
done

echo
echo "== Xcode =="
xcodebuild -version || true

echo
echo "== Signing identities =="
security find-identity -v -p codesigning || true

echo
echo "== Runtime dependencies for app users =="
command -v adb || echo "adb missing"
command -v scrcpy || echo "scrcpy missing"

echo
echo "== Source app =="
APP="$ROOT/apps/Android Phone Mirror.app"
if [[ -d "$APP" ]]; then
  echo "OK: $APP"
  plutil -lint "$APP/Contents/Info.plist"
  grep -R "AppFactory2.0\\|/Users/" -n "$APP" || true
else
  echo "MISSING: $APP"
fi

echo
echo "== Release config =="
if [[ -f "$ROOT/packaging/release.env" ]]; then
  echo "OK: packaging/release.env"
else
  echo "MISSING: packaging/release.env"
  echo "Copy packaging/release.env.example to packaging/release.env."
fi
