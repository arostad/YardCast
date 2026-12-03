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
  sleep 2
  for _ in $(seq 1 120); do
    count_mode=$(find "$OUT" -name "*-${mode}@*.png" 2>/dev/null | wc -l | tr -d ' ')
    if [ "${count_mode}" -ge 6 ]; then
      break
    fi
    sleep 1
  done
  pkill -x YardCast 2>/dev/null || true
  sleep 1
}

test -d "$APP" || { echo "missing $APP — run ./build.sh first" >&2; exit 1; }

capture_appearance light
capture_appearance dark

find "$OUT" -name '*.png' -print
count=$(find "$OUT" -name '*.png' | wc -l | tr -d ' ')
test "$count" -ge 12 || { echo "expected 12 PNG screenshots in ${OUT}, found ${count}" >&2; exit 1; }

chmod +x Scripts/validate-ui-screenshots.swift
swift Scripts/validate-ui-screenshots.swift "$OUT"

echo "screenshots in ${OUT} (retention is set in CI upload step)"