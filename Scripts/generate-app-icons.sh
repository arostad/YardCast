#!/bin/bash
# Regenerate AppIcon assets (Python + Pillow). Skips when committed assets already exist.
set -euo pipefail
cd "$(dirname "$0")/.."
ICONSET="YardCast/Assets.xcassets/AppIcon.appiconset/Contents.json"
if ! python3 -c "import PIL" 2>/dev/null; then
  if [ -f "$ICONSET" ]; then
    echo "Pillow not installed; using committed AppIcon assets."
    exit 0
  fi
  echo "error: Pillow is required to generate icons and no committed AppIcon set was found" >&2
  exit 1
fi
python3 Scripts/generate-app-icons.py
if command -v sips >/dev/null; then
  echo "App icon PNGs generated."
fi