#!/bin/bash
# Headless-ish UI capture for CI: runs the built app in demo mode and writes PNGs.
set -euo pipefail
cd "$(dirname "$0")/.."

APP="$(pwd)/build/YardCast.app"
OUT="$(pwd)/${1:-ui-screenshots}"
mkdir -p "$OUT"

capture_appearance() {
  local mode="$1"
  if [[ "$mode" == "dark" ]]; then
    osascript -e 'tell application "System Events" to tell appearance preferences to set dark mode to true' || true
  else
    osascript -e 'tell application "System Events" to tell appearance preferences to set dark mode to false' || true
  fi
  sleep 1
  export YARDCAST_DEMO_DATA=1
  export YARDCAST_SCREENSHOT_DIR="$OUT"
  export YARDCAST_SCREENSHOT_APPEARANCE="$mode"
  # -n launches a GUI session on macOS runners; ImageRenderer writes PNGs headlessly.
  /usr/bin/open -n -g "$APP" --args -YardCastScreenshotMode
  for _ in $(seq 1 90); do
    if find "$OUT" -name "*-${mode}@2x.png" 2>/dev/null | grep -q .; then
      break
    fi
    sleep 1
  done
  pkill -x YardCast 2>/dev/null || true
}

test -d "$APP" || { echo "missing $APP — run ./build.sh first" >&2; exit 1; }

capture_appearance light
capture_appearance dark

find "$OUT" -name '*.png' -print
count=$(find "$OUT" -name '*.png' | wc -l | tr -d ' ')
test "$count" -ge 10 || { echo "expected 10 PNG screenshots in ${OUT}, found ${count}" >&2; exit 1; }

chmod +x Scripts/validate-ui-screenshots.swift
swift Scripts/validate-ui-screenshots.swift "$OUT"

echo "screenshots in ${OUT} (retention is set in CI upload step)"