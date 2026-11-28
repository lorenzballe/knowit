#!/usr/bin/env python3
"""Writes the welcome's cards: the fronts of five real cards, small, for the
first screen the app shows (lib/screens/intro_scenes.dart, kIntroCards).

    PYTHONPATH=<pillow> python3 tool/intro_cards.py

Each is the photograph tool/cards/thumbs.cjs took of the card's front
(web/cards/thumbs/large/<id>-front.webp), made 480 pixels wide, which is
as large as the welcome ever draws one on a phone at three pixels to the
point, and saved as assets/welcome/<id>.webp. Run it again when one of the
five is drawn again, or when the five change: the list below is the
welcome's, in the order it deals them, and test/intro_test.dart holds the
two to each other and to the bank.
"""
from __future__ import annotations

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
THUMBS = ROOT / "web" / "cards" / "thumbs" / "large"
OUT = ROOT / "assets" / "welcome"

# kIntroCards, left to right across the fan: the wheel's colours from violet
# round to red, the opener of a first day in the middle.
CARDS = [
    "psychology-stroop-other-way",
    "space-bones-in-orbit",
    "nature-half-mountain-tsunami",
    "history-baia-sunken-city",
    "medicine-mri-field-strength",
]

WIDTH = 480


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for old in OUT.glob("*.webp"):
        if old.stem not in CARDS:
            old.unlink()
    for card in CARDS:
        front = Image.open(THUMBS / f"{card}-front.webp").convert("RGB")
        height = round(front.height * WIDTH / front.width)
        small = front.resize((WIDTH, height), Image.LANCZOS)
        path = OUT / f"{card}.webp"
        small.save(path, "WEBP", quality=80, method=6)
        print(f"{path.relative_to(ROOT)}: {WIDTH}x{height}, {path.stat().st_size} bytes")


if __name__ == "__main__":
    main()
