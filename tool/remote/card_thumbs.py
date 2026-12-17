#!/usr/bin/env python3
"""Takes the two pictures a card from the server is shown by outside the
deck — on Explore's shelves, the day's shelf once read, the reader's saved —
its front and its back, as tool/cards/thumbs.cjs takes the bank's.

    python3 tool/remote/card_thumbs.py                # every card whose pictures are missing or old
    python3 tool/remote/card_thumbs.py <id> [<id>…]   those, again

Each picture is the page as the app opens it, at the card's size on a
402-wide phone, at night, as a WebP in `remote/cards/<id>/thumbs/`, with
`page.json` naming the page it was taken from. The bundler publishes them
beside the page only while that is the page as it is now; a card without
them is shown by its question on its colour until they are taken. Needs
node, Playwright and Pillow.
"""
from __future__ import annotations

import json
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

from parts import cards  # noqa: E402

NODE = "/opt/node22/bin/node" if Path("/opt/node22/bin/node").exists() else "node"
SIZE = (732, 1212)  # the card at 366 by 606, twice


def take(folder: Path) -> str:
    entry = cards.load_card(folder)
    if "_html" not in entry:
        return f"{folder.name}: no page.html"
    from PIL import Image

    with tempfile.TemporaryDirectory() as tmp:
        t = Path(tmp)
        (t / "card.html").write_text(entry["_html"], encoding="utf-8")
        (t / "card.json").write_text(json.dumps(cards.published({"cards": [entry]})["cards"][0]), encoding="utf-8")
        run = subprocess.run([NODE, str(HERE / "card_shots.cjs"), str(t / "card.html"), str(t / "card.json"), str(t),
                              "--name", "card", "--preview", "--scale", "2.5"], capture_output=True, text=True)
        if run.returncode:
            return f"{folder.name}: {run.stderr.strip() or run.stdout.strip()}"
        out = folder / "thumbs"
        out.mkdir(exist_ok=True)
        for side in ("front", "back"):
            Image.open(t / f"card-{side}.png").convert("RGB").resize(SIZE, Image.LANCZOS).save(
                out / f"{side}.webp", "WEBP", quality=70, method=6)
        (out / "page.json").write_text(json.dumps({"v": cards.page_hash(entry["_html"])}) + "\n", encoding="utf-8")
    return f"{folder.name}: pictures taken"


def main(argv: list[str]) -> int:
    if argv:
        folders = [cards.SOURCES / a if not Path(a).is_dir() else Path(a) for a in argv]
    else:
        folders = [
            f for f in sorted(cards.SOURCES.iterdir())
            if f.is_dir() and cards.thumbs_of(f, cards.load_card(f).get("_html")) is None
        ] if cards.SOURCES.is_dir() else []
    bad = 0
    for folder in folders:
        said = take(folder)
        print(said)
        bad += not said.endswith("pictures taken")
    if not folders:
        print("every card's pictures are current")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
