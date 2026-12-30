#!/usr/bin/env python3
"""Writes the page the owner votes a day's cards on: one index.html with
everything in it, docs/cards/venti/<day>/pub/index.html (not kept in git).

    python3 tool/cards/venti/pubblica.py 2026-12-31 [--detto "Ieri: 7 nell’app, 9 da rifare, 4 buttate."]

What it reads: the day's `elenco.json` (the cards in the order they are shown,
each with the name, the line and the gesture the owner reads, in Italian), its
`carte/`, and the front of every card, which it photographs itself where
`pub/fronti/<id>.png` is missing or older than the card.

Then the page is tried (prova.cjs) and published over the last one, at the same
address: slug and rules are in the skill `astute-venti`.
"""
import argparse
import base64
import io
import json
import re
import subprocess
import sys
from pathlib import Path

from PIL import Image

import pagina

HERE = Path(__file__).resolve().parent
KIT = HERE.parents[2] / "docs" / "cards" / "kit"
COLOURS = {
    "thinking": "#F2F1EC", "economics": "#FFE600", "sport": "#A6FF00", "nature": "#00D451", "science": "#00E5A0",
    "language": "#00D9D9", "technology": "#00A6FF", "food": "#FF7A1A", "history": "#FFB000", "life": "#FFC49B",
    "maths": "#0E9A70", "space": "#2B5CFF", "philosophy": "#4C6FFF", "cinema": "#6E3AFF", "psychology": "#9B5CFF",
    "music": "#C13AFF", "weird_facts": "#E040FB", "art": "#FF00A8", "pop_culture": "#FF3D7F",
    "human_body": "#FF2D5F", "medicine": "#FF3B30",
}
# What a card's page asks for, and what stands in its place on the voting page.
PARTS = (
    ('<link rel="stylesheet" href="kit/fonts.css">', "@@FONTS@@"),
    ('<link rel="stylesheet" href="kit/astute-card.css"><link rel="stylesheet" href="due.css">', "@@CSS@@"),
    ('<script src="kit/vendor/gsap.min.js"></script><script src="sagome.js"></script>', "@@GSAP@@"),
    ('<script src="kit/astute-card.js"></script><script src="due.js"></script>', "@@JS@@"),
)


def data(raw: bytes, kind: str) -> str:
    return f"data:{kind};base64," + base64.b64encode(raw).decode()


def fonts() -> str:
    css = re.sub(r"/\*.*?\*/", "", (KIT / "fonts.css").read_text(encoding="utf-8"), flags=re.S)
    faces = [line for line in css.splitlines() if "fonts/Fraunces.woff2" in line or "fonts/Figtree.woff2" in line]
    return "\n".join(re.sub(r"url\(fonts/([^)]+)\)", lambda m: "url(" + data((KIT / "fonts" / m.group(1)).read_bytes(), "font/woff2") + ")", line) for line in faces)


def front(day: str, card: str) -> str:
    """The card at rest, photographed as a phone shows it."""
    folder = pagina.DAYS / day
    shot = folder / "pub" / "fronti" / f"{card}.png"
    if not shot.exists() or shot.stat().st_mtime < (folder / "carte" / f"{card}.js").stat().st_mtime:
        shot.parent.mkdir(parents=True, exist_ok=True)
        subprocess.run(["node", str(HERE / "scatta.cjs"), day, card, str(shot), "366x606", "3", "0"], check=True, timeout=90)
    picture = Image.open(shot).convert("RGB")
    picture = picture.resize((640, round(640 * picture.height / picture.width)), Image.LANCZOS)
    out = io.BytesIO()
    picture.save(out, "webp", quality=80, method=6)
    return data(out.getvalue(), "image/webp")


def held(key: str, value) -> str:
    return f'<script type="application/json" id="{key}">' + json.dumps(value, ensure_ascii=False).replace("</", "<\\/") + "</script>"


def build(day: str, said: str = "") -> Path:
    folder = pagina.DAYS / day
    listed = json.loads((folder / "elenco.json").read_text(encoding="utf-8"))
    figures = json.loads((HERE / "sagome.json").read_text(encoding="utf-8"))
    shared = (HERE / "due.js").read_text(encoding="utf-8")
    pagina.write(day)
    pages, fronts, rows, used = {}, {}, [], set()
    for c in listed["carte"]:
        key = c["id"]
        source = (folder / "carte" / f"{key}.js").read_text(encoding="utf-8")
        named = [n for n in figures if re.search(r"['\"`]" + re.escape(n) + r"['\"`]", source + shared)]
        used |= set(named)
        page = (folder / "pagine" / f"{key}.html").read_text(encoding="utf-8")
        for a, b in PARTS:
            if page.count(a) != 1:
                raise SystemExit(f"{key}: its page does not ask for {a}")
            page = page.replace(a, b)
        pages[key], fronts[key] = page, front(day, key)
        rows.append({"id": key, "n": c["nome"], "d": c["detto"], "g": c["gesto"], "c": COLOURS[pagina.head(folder / "carte" / f"{key}.js")["topic"]], "f": named})
    kit = {
        "fonts": fonts(), "css": (KIT / "astute-card.css").read_text(encoding="utf-8"), "js": (KIT / "astute-card.js").read_text(encoding="utf-8"),
        "gsap": (KIT / "vendor" / "gsap.min.js").read_text(encoding="utf-8"), "bridge": (KIT / "astute-bridge.js").read_text(encoding="utf-8"),
        "due_css": (HERE / "due.css").read_text(encoding="utf-8"), "due_js": shared, "sagome": {n: figures[n] for n in figures if n in used},
    }
    page = (HERE / "voto.html").read_text(encoding="utf-8")
    for a, b in {
        "__FONTS__": kit["fonts"], "__CARTE__": json.dumps(rows, ensure_ascii=False),
        "__CHIAVE__": listed.get("chiave", f"astute-{day}"), "__GIORNO__": day,
        "__DETTO__": f'<p class="ieri">{said}</p>' if said else "",
        "__DATI__": held("foto", fronts) + held("kit", kit) + held("carte", pages),
    }.items():
        page = page.replace(a, b)
    out = folder / "pub" / "index.html"
    out.parent.mkdir(exist_ok=True)
    out.write_text(page, encoding="utf-8")
    print(f"{len(rows)} carte, {len(used)} figure, {out.stat().st_size / 1e6:.1f} MB: {out.relative_to(pagina.DAYS.parents[2])}")
    return out


if __name__ == "__main__":
    args = argparse.ArgumentParser()
    args.add_argument("day")
    args.add_argument("--detto", default="")
    a = args.parse_args()
    sys.exit(0 if build(a.day, a.detto) else 1)
