#!/usr/bin/env python3
"""Writes the pages of a day's cards, docs/cards/venti/<day>/pagine/<id>.html
(not kept in git), from what its folder holds:

    python3 tool/cards/venti/pagina.py 2026-12-31 [id …]

A card is docs/cards/venti/<day>/carte/<id>.js: a head of comments
(`//@ key: value`) with its words, then the script that draws it with what
every card shares (due.js, due.css, sagome.json, all beside this file).
"""
import json
import re
import shutil
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
DAYS = HERE.parents[2] / "docs" / "cards" / "venti"
KEYS = ("topic", "kind", "tag", "q", "head", "hint", "sum", "keep", "src", "css", "hintclass", "aria")


def head(path: Path) -> dict:
    """The words a card's file opens with."""
    return dict(re.findall(r"^//@ (\w+): (.*)$", path.read_text(encoding="utf-8"), re.M))


def write(day: str, only: list[str] = ()) -> list[str]:
    folder = DAYS / day
    out = folder / "pagine"
    out.mkdir(exist_ok=True)
    for name in ("due.js", "due.css"):
        shutil.copy(HERE / name, out / name)
    (out / "sagome.js").write_text("window.SAGOME=" + (HERE / "sagome.json").read_text(encoding="utf-8").strip() + ";", encoding="utf-8")
    model = (HERE / "modello.html").read_text(encoding="utf-8")
    done = []
    for f in sorted((folder / "carte").glob("*.js")):
        if only and f.stem not in only:
            continue
        said = {"hintclass": "", "css": "", **head(f)}
        body = re.sub(r"^//@ .*\n", "", f.read_text(encoding="utf-8"), flags=re.M)
        page = model
        for k in KEYS:
            page = page.replace("{{" + k + "}}", said.get(k, ""))
        (out / f"{f.stem}.html").write_text(page.replace("{{script}}", body).replace("{{id}}", f.stem), encoding="utf-8")
        done.append(f.stem)
    return done


if __name__ == "__main__":
    if len(sys.argv) < 2:
        raise SystemExit(__doc__)
    print(*write(sys.argv[1], sys.argv[2:]))
