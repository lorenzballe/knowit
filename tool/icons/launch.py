"""Builds the launch screen's mark: the logo's A alone, cream on black.

    python3 tool/icons/launch.py

The phone shows it before the app draws (iOS LaunchScreen, Android's
launch_background and its 12+ splash icon), and the app's own first frame
(lib/widgets/launch_intro.dart) draws the same picture at the same size and
place, then fans the twenty cards out from behind it. So the image keeps the
icon's whole square, the A where the icon has it: the cards the app draws
are laid in the same square.

Writes:
- ios/Runner/Assets.xcassets/LaunchImage.imageset: 1x, 2x, 3x of a 180 pt square
  (light and dark the same: the launch is black in both).
- android drawable-nodpi/launch_a.png (the pre-12 window background, 180 dp)
  and splash_a.png (Android 12+'s icon: the A inside its 160 dp circle).
- assets/brand/launch-a.png: the app's copy, 540 px, and launch-hull.png, the
  A's filled shape in black, which keeps the cards out of the letter.
"""

import pathlib

import numpy as np
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parents[2]
SOURCE = ROOT / "tool" / "icons" / "source"
CREAM = (244, 241, 234)
LAUNCH_PT = 180  # the square the mark is laid in, in points


def letter(px):
    a = Image.open(SOURCE / "fan20-letter.png").convert("L").resize((px, px), Image.LANCZOS)
    out = np.zeros((px, px, 4), dtype=np.uint8)
    out[..., :3] = CREAM
    out[..., 3] = np.asarray(a)
    return Image.fromarray(out, "RGBA")


def main():
    lid = ROOT / "ios" / "Runner" / "Assets.xcassets" / "LaunchImage.imageset"
    for scale, suffix in [(1, ""), (2, "@2x"), (3, "@3x")]:
        img = letter(LAUNCH_PT * scale)
        img.save(lid / f"LaunchImage{suffix}.png", optimize=True)
        img.save(lid / f"LaunchImage-dark{suffix}.png", optimize=True)
    nodpi = ROOT / "android" / "app" / "src" / "main" / "res" / "drawable-nodpi"
    letter(LAUNCH_PT * 4).save(nodpi / "launch_a.png", optimize=True)
    # Android 12+: a 240 dp icon whose middle 160 dp circle is all that is
    # sure to show. The A's own box, scaled so its corners stay inside.
    full = letter(2048)
    box = full.getchannel("A").point(lambda v: 255 if v > 8 else 0).getbbox()
    a = full.crop(box)
    side = 960  # 240 dp at 4x
    circle = side * 160 / 240
    w, h = a.size
    k = circle * 0.92 / (w * w + h * h) ** 0.5
    a = a.resize((round(w * k), round(h * k)), Image.LANCZOS)
    icon = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    icon.alpha_composite(a, ((side - a.width) // 2, (side - a.height) // 2))
    icon.save(nodpi / "splash_a.png", optimize=True)
    letter(LAUNCH_PT * 3).save(ROOT / "assets" / "brand" / "launch-a.png", optimize=True)
    # The A with its inside filled, in black: laid between the cards the app
    # fans out and the A, so the cards never show through the letter, as on
    # the icon.
    px = LAUNCH_PT * 3
    hull = Image.open(SOURCE / "fan20-hull.png").convert("L").resize((px, px), Image.LANCZOS)
    out = np.zeros((px, px, 4), dtype=np.uint8)
    out[..., 3] = np.asarray(hull)
    Image.fromarray(out, "RGBA").save(ROOT / "assets" / "brand" / "launch-hull.png", optimize=True)


if __name__ == "__main__":
    main()
