#!/bin/bash
# Ensures the built .app references the App Icon asset catalog entry.
set -euo pipefail

APP="${1:-build/YardCast.app}"
PLIST="$APP/Contents/Info.plist"

test -d "$APP" || { echo "missing app bundle: $APP" >&2; exit 1; }
test -f "$PLIST" || { echo "missing Info.plist in $APP" >&2; exit 1; }

ICON_NAME="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIconName' "$PLIST" 2>/dev/null || true)"
test "$ICON_NAME" = "AppIcon" || {
  echo "CFBundleIconName must be AppIcon (found: ${ICON_NAME:-<unset>})" >&2
  exit 1
}

test -f "$APP/Contents/Resources/Assets.car" || {
  echo "missing compiled Assets.car in app bundle" >&2
  exit 1
}

echo "bundle icon metadata OK (CFBundleIconName=AppIcon, Assets.car present)"