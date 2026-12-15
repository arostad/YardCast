#!/usr/bin/env python3
"""Generate macOS AppIcon.appiconset (light/dark) and docs/icon.png from 1024px masters."""
from __future__ import annotations

import json
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
LIGHT = ROOT / "yardcast-icons/v2/06-closeup.png"
DARK = ROOT / "yardcast-icons/v3/06-night.jpg"
ICONSET = ROOT / "YardCast/Assets.xcassets/AppIcon.appiconset"
ABOUT_ICONSET = ROOT / "YardCast/Assets.xcassets/AboutAppIcon.imageset"
DOCS_ICON = ROOT / "docs/icon.png"
MASKED_DARK_PNG = ROOT / "yardcast-icons/v3/06-night.png"

SIZES = [
    (16, "icon_16x16.png", "icon_16x16@2x.png"),
    (32, "icon_32x32.png", "icon_32x32@2x.png"),
    (128, "icon_128x128.png", "icon_128x128@2x.png"),
    (256, "icon_256x256.png", "icon_256x256@2x.png"),
    (512, "icon_512x512.png", "icon_512x512@2x.png"),
]


def require_master(path: Path, label: str) -> None:
    if not path.is_file():
        print(f"error: missing {label} master at {path}", file=sys.stderr)
        sys.exit(1)


def load_rgba(path: Path) -> Image.Image:
    image = Image.open(path).convert("RGBA")
    if image.size != (1024, 1024):
        image = image.resize((1024, 1024), Image.Resampling.LANCZOS)
    return image


def apply_squircle_alpha(image: Image.Image, alpha_from: Image.Image) -> Image.Image:
    """Match corner transparency to the light master squircle mask."""
    image = image.convert("RGBA")
    mask = alpha_from.convert("RGBA")
    if mask.size != image.size:
        mask = mask.resize(image.size, Image.Resampling.LANCZOS)
    rgb = image.split()[:3]
    alpha = mask.getchannel("A")
    return Image.merge("RGBA", (*rgb, alpha))


def prepare_dark_master(light: Image.Image, dark_path: Path) -> Image.Image:
    dark = load_rgba(dark_path)
    masked = apply_squircle_alpha(dark, light)
    MASKED_DARK_PNG.parent.mkdir(parents=True, exist_ok=True)
    masked.save(MASKED_DARK_PNG)
    return masked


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


def write_light_dark_preview(light: Image.Image, dark: Image.Image, dest: Path) -> None:
    gap = 48
    canvas = Image.new("RGBA", (1024 * 2 + gap, 1024), (32, 32, 36, 255))
    canvas.paste(light, (0, 0), light)
    canvas.paste(dark, (1024 + gap, 0), dark)
    dest.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(dest)


def main() -> None:
    require_master(LIGHT, "light")
    require_master(DARK, "dark")

    light = load_rgba(LIGHT)
    dark = prepare_dark_master(light, DARK)
    ICONSET.mkdir(parents=True, exist_ok=True)

    for base, one_x, two_x in SIZES:
        save_size(light, base, ICONSET / f"light_{one_x}")
        save_size(dark, base, ICONSET / f"dark_{one_x}")
        save_size(light, base * 2, ICONSET / f"light_{two_x}")
        save_size(dark, base * 2, ICONSET / f"dark_{two_x}")

    (ICONSET / "Contents.json").write_text(json.dumps(build_contents(), indent=2) + "\n")

    ABOUT_ICONSET.mkdir(parents=True, exist_ok=True)
    save_size(light, 256, ABOUT_ICONSET / "about-light.png")
    save_size(dark, 256, ABOUT_ICONSET / "about-dark.png")
    save_size(light, 512, ABOUT_ICONSET / "about-light@2x.png")
    save_size(dark, 512, ABOUT_ICONSET / "about-dark@2x.png")
    (ABOUT_ICONSET / "Contents.json").write_text(
        json.dumps(
            {
                "images": [
                    {"filename": "about-light.png", "idiom": "universal", "scale": "1x"},
                    {
                        "appearances": [{"appearance": "luminosity", "value": "dark"}],
                        "filename": "about-dark.png",
                        "idiom": "universal",
                        "scale": "1x",
                    },
                    {"filename": "about-light@2x.png", "idiom": "universal", "scale": "2x"},
                    {
                        "appearances": [{"appearance": "luminosity", "value": "dark"}],
                        "filename": "about-dark@2x.png",
                        "idiom": "universal",
                        "scale": "2x",
                    },
                ],
                "info": {"author": "xcode", "version": 1},
            },
            indent=2,
        )
        + "\n"
    )

    DOCS_ICON.parent.mkdir(parents=True, exist_ok=True)
    save_size(light, 180, DOCS_ICON)

    preview = ROOT / "yardcast-icons/previews/light-dark-1024.png"
    write_light_dark_preview(light, dark, preview)
    artifact = Path("/opt/cursor/artifacts/yardcast-icon-light-dark-1024.png")
    write_light_dark_preview(light, dark, artifact)

    print(f"Generated {ICONSET}, {DOCS_ICON}, {MASKED_DARK_PNG}, {preview}")


if __name__ == "__main__":
    main()