#!/usr/bin/env python3
"""Generate macOS AppIcon.appiconset (light/dark) and docs/icon.png from 1024px masters."""
from __future__ import annotations

import json
import math
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
LIGHT = ROOT / "yardcast-icons/v2/06-closeup.png"
DARK = ROOT / "yardcast-icons/v3/06-night.png"
if not DARK.exists():
    DARK = ROOT / "yardcast-icons/v3/06-night.jpg"
ICONSET = ROOT / "YardCast/Assets.xcassets/AppIcon.appiconset"
DOCS_ICON = ROOT / "docs/icon.png"

SIZES = [
    (16, "icon_16x16.png", "icon_16x16@2x.png"),
    (32, "icon_32x32.png", "icon_32x32@2x.png"),
    (128, "icon_128x128.png", "icon_128x128@2x.png"),
    (256, "icon_256x256.png", "icon_256x256@2x.png"),
    (512, "icon_512x512.png", "icon_512x512@2x.png"),
]


def load_rgba(path: Path) -> Image.Image:
    image = Image.open(path).convert("RGBA")
    if image.size != (1024, 1024):
        image = image.resize((1024, 1024), Image.Resampling.LANCZOS)
    return image


def save_size(image: Image.Image, pixels: int, dest: Path) -> None:
    dest.parent.mkdir(parents=True, exist_ok=True)
    resized = image.resize((pixels, pixels), Image.Resampling.LANCZOS)
    resized.save(dest)


def build_contents() -> dict:
    images: list[dict] = []
    for base, one_x, two_x in SIZES:
        images.append(
            {
                "filename": f"light_{one_x}",
                "idiom": "mac",
                "scale": "1x",
                "size": f"{base}x{base}",
            }
        )
        images.append(
            {
                "appearances": [{"appearance": "luminosity", "value": "dark"}],
                "filename": f"dark_{one_x}",
                "idiom": "mac",
                "scale": "1x",
                "size": f"{base}x{base}",
            }
        )
        images.append(
            {
                "filename": f"light_{two_x}",
                "idiom": "mac",
                "scale": "2x",
                "size": f"{base}x{base}",
            }
        )
        images.append(
            {
                "appearances": [{"appearance": "luminosity", "value": "dark"}],
                "filename": f"dark_{two_x}",
                "idiom": "mac",
                "scale": "2x",
                "size": f"{base}x{base}",
            }
        )
    return {"images": images, "info": {"author": "xcode", "version": 1}}


def main() -> None:
    light = load_rgba(LIGHT)
    dark = load_rgba(DARK)
    ICONSET.mkdir(parents=True, exist_ok=True)

    for base, one_x, two_x in SIZES:
        save_size(light, base, ICONSET / f"light_{one_x}")
        save_size(dark, base, ICONSET / f"dark_{one_x}")
        save_size(light, base * 2, ICONSET / f"light_{two_x}")
        save_size(dark, base * 2, ICONSET / f"dark_{two_x}")

    (ICONSET / "Contents.json").write_text(json.dumps(build_contents(), indent=2) + "\n")

  # README icon (180px displayed width)
    DOCS_ICON.parent.mkdir(parents=True, exist_ok=True)
    save_size(light, 180, DOCS_ICON)
    print(f"Generated {ICONSET} and {DOCS_ICON}")


if __name__ == "__main__":
    main()