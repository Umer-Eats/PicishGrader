"""Cross-platform PNG test annotator for PicishGrader (macOS, Linux, Windows)."""

import argparse
import json
import os
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

FONT_CANDIDATES = [
    # Windows
    r"C:\Windows\Fonts\arlrdbd.ttf",
    r"C:\Windows\Fonts\comicbd.ttf",
    r"C:\Windows\Fonts\segoeprb.ttf",
    # macOS
    "/System/Library/Fonts/Supplemental/Arial Rounded Bold.ttf",
    "/Library/Fonts/Arial Rounded Bold.ttf",
    "/System/Library/Fonts/Supplemental/Comic Sans MS Bold.ttf",
    # Linux
    "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
]

COLORS = {
    "red": (210, 30, 30, 235),
    "green": (20, 145, 60, 235),
    "blue": (25, 85, 205, 235),
}
BG_COLOR = (255, 255, 255, 225)
SIZES = {"small": 13, "med": 17, "large": 21}


def load_font(size_px: int) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    for path in FONT_CANDIDATES:
        if os.path.exists(path):
            return ImageFont.truetype(path, size_px)
    return ImageFont.load_default()


def rotate_cw(img: Image.Image, degrees: int) -> Image.Image:
    if degrees == 90:
        return img.rotate(-90, expand=True)
    if degrees == 180:
        return img.rotate(180, expand=True)
    if degrees == 270:
        return img.rotate(90, expand=True)
    return img


def main() -> None:
    parser = argparse.ArgumentParser(description="Annotate graded test images as PNG.")
    parser.add_argument("--config", required=True, help="Path to annotations.json")
    args = parser.parse_args()

    config_path = Path(args.config).resolve()
    config = json.loads(config_path.read_text(encoding="utf-8"))

    ws_raw = config.get("workspace", ".")
    workspace = config_path.parent if ws_raw in ("", ".") else Path(ws_raw)
    fonts = {name: load_font(px) for name, px in SIZES.items()}

    for page in config.get("pages", []):
        in_path = Path(page["input"])
        if not in_path.is_absolute():
            in_path = workspace / in_path
        out_path = Path(page["output"])
        if not out_path.is_absolute():
            out_path = workspace / out_path

        if not in_path.exists():
            print(f"Skipping missing input file: {in_path}")
            continue

        img = Image.open(in_path).convert("RGBA")
        img = rotate_cw(img, int(page.get("rotate", 0)))
        overlay = Image.new("RGBA", img.size, (0, 0, 0, 0))
        draw = ImageDraw.Draw(overlay)

        for ann in page.get("annotations", []):
            text = str(ann["text"])
            x, y = float(ann["x"]), float(ann["y"])
            font = fonts.get(ann.get("size", "small"), fonts["small"])
            color = COLORS.get(ann.get("color", "red"), COLORS["red"])
            bbox = draw.textbbox((x, y), text, font=font)
            draw.rectangle([bbox[0] - 4, bbox[1] - 2, bbox[2] + 4, bbox[3] + 2], fill=BG_COLOR)
            draw.text((x, y), text, font=font, fill=color)

        out_path.parent.mkdir(parents=True, exist_ok=True)
        Image.alpha_composite(img, overlay).convert("RGB").save(out_path, "PNG")
        print(f"Saved: {out_path}")


if __name__ == "__main__":
    main()
