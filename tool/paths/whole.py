#!/usr/bin/env python3
"""Puts the whole paths where the app reads them: `remote/topics.json` and its
pictures (web/cards/paths/whole/).

    python3 tool/paths/whole.py <folder of landscapes>

What is in each path is `docs/paths/fondamenti.json`: a subject's topics, in
order, and the lessons of each. What it looks like is a long landscape, one a
subject (`<subject>.webp`, 1200 wide, with `<subject>.json` beside it: how tall
it is on a grid 800 wide, where its topics stand on the road, and the road's two
edges). The landscape is cut in pieces a thousand of that grid tall, each named
after its bytes, so that a phone takes only what it is looking at.

A lesson keeps its id for good, since what a reader has read is kept by it: one
already in `remote/topics.json` is found again by its title in English, and
where the title changed, by its place.
"""
from __future__ import annotations

import hashlib
import io
import json
import re
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
CONTENTS = ROOT / "docs" / "paths" / "fondamenti.json"
OUT = ROOT / "remote" / "topics.json"
PICTURES = ROOT / "web" / "cards" / "paths" / "whole"

GRID = 800
PIECE = 1000
#: How far apart the road's edges are said, on the grid.
EVERY = 40
#: What a piece has of the next one's top, so that no line shows between two.
OVER = 4


def slug(text: str) -> str:
    text = text.lower().replace("’", "").replace("'", "")
    return re.sub(r"[^a-z0-9]+", "-", text).strip("-")[:60].rstrip("-")


def hexed(rgb) -> str:
    return "#%02x%02x%02x" % tuple(round(c) for c in rgb[:3])


def edge(values: list, pick) -> tuple[int, list[int]]:
    """Every other sample of an edge of the road, the furthest of the two, from
    the first there is: the place of that one, and the values."""
    step = EVERY // 20
    out = []
    for i in range(0, len(values), step):
        two = [v for v in values[i : i + step] if v is not None]
        out.append(pick(two) if two else None)
    first = next(i for i, v in enumerate(out) if v is not None)
    return first, [round(v if v is not None else out[first]) for v in out[first:]]


def landscape(name: str, folder: Path) -> dict:
    told = json.loads((folder / f"{name}.json").read_text(encoding="utf-8"))
    image = Image.open(folder / f"{name}.webp").convert("RGB")
    scale = image.width / GRID
    pictures, tones = [], []
    for i, top in enumerate(range(0, told["h"], PIECE)):
        foot = min(told["h"], top + PIECE)
        box = (0, round(top * scale), image.width, min(image.height, round(foot * scale) + OVER))
        piece = image.crop(box)
        held = io.BytesIO()
        piece.save(held, "WEBP", quality=57, method=5)
        data = held.getvalue()
        ref = f"{name}-{i + 1}-{hashlib.sha256(data).hexdigest()[:8]}.webp"
        (PICTURES / ref).write_bytes(data)
        pictures.append(f"paths/whole/{ref}")
        tones.append(hexed(piece.resize((1, 1), Image.BOX).getpixel((0, 0))))
    first, left = edge(told["L"], min)
    _, right = edge(told["R"], max)
    return {
        "tall": told["h"],
        "pictures": pictures,
        "tones": tones,
        "foot": hexed(image.crop((0, image.height - 30, image.width, image.height)).resize((1, 1), Image.BOX).getpixel((0, 0))),
        "from": first * EVERY,
        "left": left,
        "right": right,
        "stops": told["stops"],
        "lights": [{k: p[k] for k in ("lit", "mid", "deep", "dark", "glow")} for p in told["pieces"]],
    }


def topics(name: str, contents: list, before: dict, drawn: dict) -> list:
    kept = {t["id"]: t for t in before.get("topics", [])}
    out = []
    for i, topic in enumerate(contents):
        had = kept.get(topic["id"], {}).get("lessons", [])
        by_title = {l["title"]["en"]: l["id"] for l in had}
        lessons, taken = [], set()
        for j, title in enumerate(topic["parts"]):
            lid = by_title.get(title["en"]) or (had[j]["id"] if j < len(had) else slug(title["en"]))
            while lid in taken:
                lid += "-2"
            taken.add(lid)
            lessons.append({"id": lid, "title": title})
        x, y, _ = drawn["stops"][i]
        out.append({
            "id": topic["id"],
            "title": topic["title"],
            "at": [x, y],
            "light": drawn["lights"][i],
            "lessons": lessons,
        })
    return out


def lay(doc: dict) -> str:
    """The document, laid out to be read: a topic and a lesson a line."""
    say = lambda v: json.dumps(v, ensure_ascii=False)
    out = ["{", f' "_": {say(doc["_"])},', ' "subjects": {']
    subjects = list(doc["subjects"].items())
    for si, (name, s) in enumerate(subjects):
        w = s["whole"]
        out.append(f'  "{name}": {{')
        out.append('   "whole": {')
        out.append(f'    "tall": {w["tall"]}, "from": {w["from"]}, "foot": {say(w["foot"])},')
        out.append(f'    "tones": {say(w["tones"])},')
        out.append(f'    "pictures": [{", ".join(say(p) for p in w["pictures"])}],')
        out.append(f'    "left": {json.dumps(w["left"], separators=(",", ":"))},')
        out.append(f'    "right": {json.dumps(w["right"], separators=(",", ":"))}')
        out.append("   },")
        out.append('   "topics": [')
        for ti, t in enumerate(s["topics"]):
            out.append(f'    {{"id": {say(t["id"])}, "title": {say(t["title"])}, "at": {say(t["at"])},')
            out.append(f'     "light": {say(t["light"])},')
            out.append('     "lessons": [')
            for li, l in enumerate(t["lessons"]):
                out.append(f'      {say(l)}{"," if li + 1 < len(t["lessons"]) else ""}')
            out.append(f'     ]}}{"," if ti + 1 < len(s["topics"]) else ""}')
        out.append("   ]")
        out.append(f'  }}{"," if si + 1 < len(subjects) else ""}')
    out += [" }", "}", ""]
    return "\n".join(out)


def main() -> None:
    folder = Path(sys.argv[1])
    contents = json.loads(CONTENTS.read_text(encoding="utf-8"))["subjects"]
    before = json.loads(OUT.read_text(encoding="utf-8"))["subjects"] if OUT.exists() else {}
    PICTURES.mkdir(parents=True, exist_ok=True)
    doc = {
        "_": "The whole path of every subject: its topics on a long landscape, and the lessons of each. tool/remote/parts/topics.py says what each thing is; tool/paths/whole.py writes it.",
        "subjects": {},
    }
    for name, said in contents.items():
        drawn = landscape(name, folder)
        doc["subjects"][name] = {
            "whole": {k: v for k, v in drawn.items() if k not in ("stops", "lights")},
            "topics": topics(name, said, before.get(name, {}), drawn),
        }
        print(name, drawn["tall"], len(drawn["pictures"]), "pieces")
    OUT.write_text(lay(doc), encoding="utf-8")
    named = {p for s in doc["subjects"].values() for p in s["whole"]["pictures"]}
    for path in PICTURES.glob("*.webp"):
        if f"paths/whole/{path.name}" not in named:
            path.unlink()


if __name__ == "__main__":
    main()
