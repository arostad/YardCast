#!/bin/bash
# Regenerate AppIcon assets (Python cross-platform; uses sips when available for parity checks).
set -euo pipefail
cd "$(dirname "$0")/.."
python3 Scripts/generate-app-icons.py
if command -v sips >/dev/null; then
  echo "App icon PNGs generated (sips available on this host)."
fi