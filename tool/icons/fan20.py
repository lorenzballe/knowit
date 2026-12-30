"""Builds the Ventaglio 20 app icon for iOS and Android from its layers.

    python3 tool/icons/fan20.py && python3 tool/icons/sizes.py

The icon is the logo's A over a fan of twenty cards, one per subject colour.
Its layers live in tool/icons/source/:

- fan20-cards.png: the twenty cards, nothing cut away.
- fan20-letter.png: the A, as coverage (white = A).
- fan20-hull.png: the A with its inside filled; the cards never show there.

Writes:

- source/master-light.png and master-dark.png, which sizes.py cuts to every
  flat size (iOS, Android legacy, web, the in-app mark).
- The iOS 1024 dark and tinted icons for older iOS.
- ios/Runner/AppIcon.icon: the Icon Composer file iOS 26 draws as Liquid
  Glass, with the A and the cards as separate layers, a cream ground in light
  mode and near-black in dark mode. iOS makes the clear and tinted looks from
  the same layers.
- Android's adaptive icon: the mark as a foreground over the near-black ground,
  and a one-colour monochrome layer for the themed icons of Android 13+.
"""

import json
import pathlib
import shutil

import numpy as np
from PIL import Image, ImageFilter

ROOT = pathlib.Path(__file__).resolve().parents[2]
SOURCE = ROOT / "tool" / "icons" / "source"
ICON = ROOT / "ios" / "Runner" / "AppIcon.icon"
APPICON = ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
RES = ROOT / "android" / "app" / "src" / "main" / "res"

INK = np.array([19, 19, 21.0])       # the A on the light icon
# The dark ground is lit from above (the owner's choice, 28 December 2026), and
# it is the one iOS draws behind the icons beside ours in dark mode: measured on
# a phone under the Calculator, the Phone and Wiser alike (29 December), LIT at
# the top edge, falling evenly to SHADE at FALL of the way down, no tint in it.
LIT = np.array([33, 33, 33.0])
SHADE = np.array([13, 13, 13.0])
FALL = 1.0
# What Icon Composer is told to have that on the phone. iOS spreads a gradient:
# the build whose file said 43 to 21 was shown as 46 to 18, each end pushed out
# by about an eighth of the way between the two, and it ignores where the file
# says the fall ends. So the file says 31 to 15. Not Apple's ground by its name
# ("system-dark"): Icon Composer on a Mac draws that one lighter, 52 to 16.
FILE_LIT = np.array([31, 31, 31.0])
FILE_SHADE = np.array([15, 15, 15.0])
CREAM = np.array([244, 241, 234.0])  # the light ground; the A on the dark icon
SIZE = 1024
# The logo is now the A alone, cream on near-black, the same mark the launch
# draws (tool/icons/launch.py, LaunchMark): no cards, and one look in light
# and dark. Set False to bring the fan of twenty cards back.
A_ALONE = True

ANDROID_DENSITIES = [("mdpi", 108), ("hdpi", 162), ("xhdpi", 216), ("xxhdpi", 324), ("xxxhdpi", 432)]
SAFE_RADIUS = 0.30  # of the 108dp side; the guaranteed circle is 0.3055


def load():
    def grey(name):
        img = Image.open(SOURCE / f"fan20-{name}.png").convert("L").resize((SIZE, SIZE), Image.LANCZOS)
        return np.asarray(img, dtype=np.float64) / 255

    cards = Image.open(SOURCE / "fan20-cards.png").convert("RGBA").resize((SIZE, SIZE), Image.LANCZOS)
    cards = np.asarray(cards, dtype=np.float64)
    letter, hull = grey("letter"), grey("hull")
    # The cards stop where the hull starts, but along the A's outer edge they
    # run on a few pixels under the letter, so no seam shows between layers.
    outside = 1 - hull
    grown = np.asarray(Image.fromarray((outside * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(7)),
                       dtype=np.float64) / 255
    keep = np.maximum(outside, grown * letter)
    if A_ALONE:
        keep = np.zeros_like(keep)
    return cards[..., :3], cards[..., 3] / 255 * keep, letter


def lit_ground(size=SIZE, grain=True):
    """The dark ground with its light from above. A few greys spread over
    hundreds of pixels show as stripes, so each pixel is rounded up or down at
    random (always the same way: the seed is fixed)."""
    y = (np.arange(size) + 0.5) / size
    t = np.clip(y / FALL, 0, 1)[:, None]
    out = np.repeat((LIT * (1 - t) + SHADE * t)[:, None, :], size, axis=1)
    if grain:
        out = out + (np.random.default_rng(20).random((size, size, 1)) - 0.5)
    return out


def rgba(rgb, alpha):
    out = np.zeros(alpha.shape + (4,), dtype=np.uint8)
    out[..., :3] = np.broadcast_to(rgb, alpha.shape + (3,)).round().clip(0, 255).astype(np.uint8)
    out[..., 3] = (alpha * 255).round().clip(0, 255).astype(np.uint8)
    return Image.fromarray(out, "RGBA")


def flat(ground, card_rgb, card_a, letter, ink):
    out = ground * (1 - card_a[..., None]) + card_rgb * card_a[..., None]
    out = out * (1 - letter[..., None]) + ink * letter[..., None]
    return Image.fromarray(out.round().clip(0, 255).astype(np.uint8), "RGB")


def card_grey(card_rgb):
    # Each card keeps its own shade of grey, so the fan still reads in one colour.
    lum = card_rgb @ np.array([0.2126, 0.7152, 0.0722]) / 255
    return 0.38 + 0.4 * lum


def ios_icon(card_rgb, card_a, letter):
    if ICON.exists():
        shutil.rmtree(ICON)
    assets = ICON / "Assets"
    assets.mkdir(parents=True)
    rgba(card_rgb, card_a).save(assets / "1-cards.png", optimize=True)
    rgba(CREAM if A_ALONE else INK, letter).save(assets / "2-letter-light.png", optimize=True)
    rgba(CREAM, letter).save(assets / "2-letter-dark.png", optimize=True)

    def colour(c):
        r, g, b = (c / 255).tolist()
        return f"srgb:{r:.5f},{g:.5f},{b:.5f},1.00000"

    lit = {
        "linear-gradient": [colour(FILE_LIT), colour(FILE_SHADE)],
        "orientation": {"start": {"x": 0.5, "y": 0}, "stop": {"x": 0.5, "y": 1}},
    }
    doc = {
        "fill-specializations": [
            {"value": lit if A_ALONE else {"solid": colour(CREAM)}},
            {"appearance": "dark", "value": lit},
        ],
        "groups": [
            {
                "layers": [{
                    "glass": True,
                    "image-name-specializations": [
                        {"value": "2-letter-light.png"},
                        {"appearance": "dark", "value": "2-letter-dark.png"},
                    ],
                    "name": "Letter",
                }],
                "lighting": "individual",
                "name": "Letter",
                "shadow": {"kind": "neutral", "opacity": 0.5},
                "specular": True,
                "translucency": {"enabled": False, "value": 0.5},
            },
            {
                "layers": [{"glass": True, "image-name": "1-cards.png", "name": "Cards"}],
                "lighting": "individual",
                "name": "Cards",
                "shadow": {"kind": "layer-color", "opacity": 0.5},
                "specular": True,
                "translucency": {"enabled": False, "value": 0.5},
            },
        ],
        "supported-platforms": {"squares": "shared"},
    }
    (ICON / "icon.json").write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")


def android(card_rgb, card_a, letter):
    alpha = np.maximum(card_a, letter)
    ys, xs = np.nonzero(alpha > 0.02)
    far = np.sqrt((xs + 0.5 - SIZE / 2) ** 2 + (ys + 0.5 - SIZE / 2) ** 2).max() / SIZE
    scale = SAFE_RADIUS / far

    fg_a = 1 - (1 - card_a) * (1 - letter)
    premult = card_rgb * (card_a * (1 - letter))[..., None] + CREAM * letter[..., None]
    with np.errstate(divide="ignore", invalid="ignore"):
        fg_rgb = np.where(fg_a[..., None] > 0, premult / fg_a[..., None], 0)
    fg = rgba(fg_rgb, fg_a)
    mono = letter + (1 - letter) * card_a * (card_grey(card_rgb) - 0.1)
    mono_img = rgba(np.full(3, 255.0), np.clip(mono, 0, 1))

    for density, px in ANDROID_DENSITIES:
        inner = round(px * scale)
        folder = RES / f"mipmap-{density}"
        folder.mkdir(parents=True, exist_ok=True)
        for name, img in (("ic_launcher_foreground", fg), ("ic_launcher_monochrome", mono_img)):
            canvas = Image.new("RGBA", (px, px), (0, 0, 0, 0))
            small = img.resize((inner, inner), Image.LANCZOS)
            canvas.paste(small, ((px - inner) // 2, (px - inner) // 2))
            canvas.save(folder / f"{name}.png", optimize=True)

    # A launcher shows the middle 72 of the 108 points, so that is where the
    # light starts and falls.
    def hexa(c):
        return "#%02X%02X%02X" % tuple(c.astype(int).tolist())

    (RES / "drawable" / "ic_launcher_background.xml").write_text(f"""<?xml version="1.0" encoding="utf-8"?>
<!-- Made by tool/icons/fan20.py: the near-black ground, lit from above. -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:aapt="http://schemas.android.com/aapt"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path android:pathData="M0,0h108v108h-108z">
        <aapt:attr name="android:fillColor">
            <gradient
                android:type="linear"
                android:startX="54"
                android:startY="18"
                android:endX="54"
                android:endY="{18 + 72 * FALL:g}"
                android:startColor="{hexa(LIT)}"
                android:endColor="{hexa(SHADE)}" />
        </aapt:attr>
    </path>
</vector>
""")


def main():
    card_rgb, card_a, letter = load()
    dark = flat(lit_ground(), card_rgb, card_a, letter, CREAM)
    light = dark if A_ALONE else flat(CREAM, card_rgb, card_a, letter, INK)
    light.save(SOURCE / "master-light.png", optimize=True)
    dark.save(SOURCE / "master-dark.png", optimize=True)

    dark.save(APPICON / "Icon-App-Dark-1024x1024@1x.png")
    grey = card_grey(card_rgb) * 255
    tinted = np.zeros(card_a.shape) * (1 - card_a) + grey * card_a
    tinted = tinted * (1 - letter) + 255 * letter
    Image.fromarray(tinted.round().clip(0, 255).astype(np.uint8), "L").convert("RGB").save(
        APPICON / "Icon-App-Tinted-1024x1024@1x.png")

    ios_icon(card_rgb, card_a, letter)
    if A_ALONE:  # no cards layer to draw
        doc = json.loads((ICON / "icon.json").read_text())
        doc["groups"] = [g for g in doc["groups"] if g["name"] != "Cards"]
        (ICON / "icon.json").write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")
        (ICON / "Assets" / "1-cards.png").unlink()
    android(card_rgb, card_a, letter)


if __name__ == "__main__":
    main()
