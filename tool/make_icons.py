#!/usr/bin/env python3
"""Draws the app icon: a wheel that is a speech bubble, with a voice inside.

Needs Pillow. Run it from the root of the repository after changing the shape.
Android 8 and newer use the same shape from `ic_mark.xml` instead.
"""

import json
from pathlib import Path

from PIL import Image, ImageDraw

INK = "#14201F"
AMBER = "#FFC53D"
PAPER = "#F3F6F1"

# In units of a 108 x 108 field, like the Android icon.
CENTER = (54, 52)
RADIUS = 22
STROKE = 8
TAIL = [(33.5, 60), (34, 78), (50, 77)]
BARS = [(44, 6), (54, 11), (64, 6)]
BAR_WIDTH = 6

ANDROID = Path("android/app/src/main/res")
IOS = Path("ios/Runner/Assets.xcassets")
OVERSAMPLING = 4


def draw_mark(size, visible, background, corner=0.0, round_field=False):
    """Draws `visible` units of the field into `size` pixels."""
    big = size * OVERSAMPLING
    image = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    if round_field:
        draw.ellipse((0, 0, big - 1, big - 1), fill=background)
    else:
        draw.rounded_rectangle(
            (0, 0, big - 1, big - 1), big * corner, fill=background
        )
    scale = big / visible
    offset = (108 - visible) / 2

    def at(x, y):
        return ((x - offset) * scale, (y - offset) * scale)

    def circle(x, y, radius, color):
        draw.ellipse((*at(x - radius, y - radius), *at(x + radius, y + radius)), fill=color)

    draw.polygon([at(*point) for point in TAIL], fill=AMBER)
    circle(*CENTER, RADIUS + STROKE / 2, AMBER)
    circle(*CENTER, RADIUS - STROKE / 2, background)
    for x, half in BARS:
        y = CENTER[1]
        draw.rounded_rectangle(
            (*at(x - BAR_WIDTH / 2, y - half), *at(x + BAR_WIDTH / 2, y + half)),
            BAR_WIDTH / 2 * scale,
            fill=PAPER,
        )
    return image.resize((size, size), Image.LANCZOS)


def main():
    for name, size in {
        "mdpi": 48,
        "hdpi": 72,
        "xhdpi": 96,
        "xxhdpi": 144,
        "xxxhdpi": 192,
    }.items():
        draw_mark(size, 76, INK, corner=0.22).save(
            ANDROID / f"mipmap-{name}/ic_launcher.png"
        )

    folder = IOS / "AppIcon.appiconset"
    for entry in json.loads((folder / "Contents.json").read_text())["images"]:
        points = float(entry["size"].split("x")[0])
        size = round(points * int(entry["scale"][0]))
        # The App Store refuses icons with transparency.
        draw_mark(size, 76, INK).convert("RGB").save(folder / entry["filename"])

    folder = IOS / "LaunchImage.imageset"
    for scale, suffix in ((1, ""), (2, "@2x"), (3, "@3x")):
        draw_mark(160 * scale, 76, INK, round_field=True).save(
            folder / f"LaunchImage{suffix}.png"
        )


if __name__ == "__main__":
    main()
