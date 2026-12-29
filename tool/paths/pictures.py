#!/usr/bin/env python3
"""Puts the paths' pictures where the site and the app read them.

    python3 tool/paths/pictures.py <dir>

<dir> holds what tool/paths/art/draw.cjs drew, or any WebP by the same names:
`<path>.webp`, a path's id ("economics", "skill.money").

Each goes to `web/cards/paths/` under its own name and the first eight
characters of its SHA-256, and `remote/paths.json` is told (its `art`, the
first line of the path). A changed picture has another name, so a phone never
goes on showing the one it kept; the old file stays, for the phones that still
hold the old document. With `road.json` among them, the document's `road` is
told too: where the road is in every picture, which the app sets the chapters
on. Then:

    python3 tool/remote/bundle.py
"""
from __future__ import annotations

import hashlib
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DOCUMENT = ROOT / "remote" / "paths.json"
PICTURES = ROOT / "web" / "cards"
ART = '      "art": '


def put(source: Path) -> str:
    """Copies [source] under the name of its bytes; returns what a path says."""
    data = source.read_bytes()
    ref = f"paths/{source.stem.replace('.', '-').replace('_', '-')}-{hashlib.sha256(data).hexdigest()[:8]}.webp"
    path = PICTURES / ref
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)
    return ref


def tell(text: str, path: str, ref: str) -> str:
    """The document's [text] with [path]'s picture named, its first line."""
    group, name = ("skills", path[6:]) if path.startswith("skill.") else ("subjects", path)
    at = text.index(f'\n  "{group}": {{\n')
    head = f'\n    "{name}": {{\n'
    start = text.index(head, at) + len(head)
    if text.startswith(ART, start):
        text = text[:start] + text[text.index("\n", start) + 1:]
    return f'{text[:start]}{ART}"{ref}",\n{text[start:]}'


def tell_road(text: str, road: list) -> str:
    """The document's [text] with where the road is, right under its name."""
    line = '  "road": ' + json.dumps(road, separators=(", ", ": ")) + ",\n"
    text = re.sub(r'\n  "road": .*\n', "\n", text)
    at = text.index('\n  "subjects": {\n') + 1
    return text[:at] + line + text[at:]


def main(argv: list[str]) -> int:
    if len(argv) != 1:
        print(__doc__)
        return 2
    folder = Path(argv[0])
    found = sorted(folder.glob("*.webp"))
    if not found:
        print("no pictures there")
        return 1
    text = DOCUMENT.read_text(encoding="utf-8")
    known = json.loads(text)
    ids = {*known["subjects"], *(f"skill.{s}" for s in known["skills"])}
    for source in found:
        if source.stem not in ids:
            print(f"{source.name}: no path is called that")
            return 1
        ref = put(source)
        text = tell(text, source.stem, ref)
        print(ref)
    if (folder / "road.json").exists():
        text = tell_road(text, json.loads((folder / "road.json").read_text(encoding="utf-8")))
    json.loads(text)
    DOCUMENT.write_text(text, encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
