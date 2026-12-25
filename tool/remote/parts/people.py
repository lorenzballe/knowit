"""What founders read (remote/people.json): the people the build has, changed,
joined by others, left out or put in another order.

    {"people": [{"id": "ada-lovelace", "name": "Ada Lovelace",
       "role": {"en": "Wrote the first program", "it": "…"},
       "photo": {"file": "people/ada-lovelace-2.webp", "author": "…",
                 "licence": "Public domain", "page": "https://commons…"},
       "picks": [{"book": "sapiens", "said": "Their exact words",
                  "where": "GatesNotes", "year": 2016, "url": "https://…"}]}],
     "hide": ["marc-andreessen"], "order": ["ada-lovelace", "bill-gates"]}

A person the build has needs their id and only what changes; a new one needs
a name, a role and a pick. A photo's file is under web/cards/, free to use
and credited; a new picture takes a new name, as phones keep the old one by
name. The app (lib/data/founders.dart) passes over what it cannot read.
"""
from __future__ import annotations

import re

from parts import kit

FOUNDERS = kit.ROOT / "lib" / "data" / "founders.dart"
SITE = kit.ROOT / "web" / "cards"
KEYS = {"id", "name", "role", "photo", "picks"}
FILE = re.compile(r"people/[a-z0-9-]+\.(webp|jpg|png)\Z")
MOST = 120 * 1024


def _built() -> set[str]:
    text = FOUNDERS.read_text(encoding="utf-8")
    return set(re.findall(r"\n    id: '([a-z0-9-]+)'", text[text.index("kFounders = ["):]))


def _https(v) -> bool:
    return isinstance(v, str) and v.startswith("https://")


def _photo(photo, where: str) -> list[str]:
    if not isinstance(photo, dict) or set(photo) != {"file", "author", "licence", "page"}:
        return [f"{where}: is {{\"file\", \"author\", \"licence\", \"page\"}}"]
    out = []
    file = photo["file"]
    if not isinstance(file, str) or not FILE.match(file):
        out.append(f"{where}.file: is people/<name>.webp, .jpg or .png")
    elif not (SITE / file).is_file():
        out.append(f"{where}.file: web/cards/{file} is not there")
    elif (SITE / file).stat().st_size > MOST:
        out.append(f"{where}.file: is larger than {MOST // 1024} KB")
    for k in ("author", "licence"):
        if not isinstance(photo[k], str) or not photo[k].strip():
            out.append(f"{where}.{k}: is never empty")
    if not _https(photo["page"]):
        out.append(f"{where}.page: is the photo's page, https://")
    return out


def _pick(pick, where: str) -> list[str]:
    if not isinstance(pick, dict) or set(pick) - {"said"} != {"book", "where", "year", "url"}:
        return [f"{where}: is {{\"book\", \"said\", \"where\", \"year\", \"url\"}}"]
    out = []
    if not kit.is_id(pick["book"]):
        out.append(f"{where}.book: is a book's id")
    if not isinstance(pick.get("said", ""), str) or len(pick.get("said", "")) > 260:
        out.append(f"{where}.said: is their exact words, 260 characters at the most")
    if not isinstance(pick["where"], str) or not pick["where"].strip():
        out.append(f"{where}.where: is never empty")
    if type(pick["year"]) is not int or not 1900 <= pick["year"] <= 2100:
        out.append(f"{where}.year: is a year")
    if not _https(pick["url"]):
        out.append(f"{where}.url: is where anyone can read it, https://")
    return out


def check(doc) -> list[str]:
    if doc is None:
        return []
    if not isinstance(doc, dict) or set(doc) - {"people", "hide", "order"}:
        return ["is {\"people\", \"hide\", \"order\"}"]
    out, built, ids = [], _built(), set()
    people = doc.get("people", [])
    if not isinstance(people, list):
        return ["people: is a list"]
    for i, p in enumerate(people):
        w = f"people[{i}]"
        if not isinstance(p, dict) or set(p) - KEYS or not kit.is_id(p.get("id")):
            out.append(f"{w}: is an id and {kit.listed(sorted(KEYS - {'id'}))}")
            continue
        if p["id"] in ids:
            out.append(f"{w}.id: {p['id']} is there twice")
        ids.add(p["id"])
        if p["id"] not in built:
            out += [f"{w}.{k}: a new person needs it" for k in ("name", "role", "picks") if k not in p]
        if "name" in p and (not isinstance(p["name"], str) or not 0 < len(p["name"].strip()) <= 40):
            out.append(f"{w}.name: is 1 to 40 characters")
        if "role" in p:
            out += kit.words(p["role"], f"{w}.role", 60)
        if "photo" in p:
            out += _photo(p["photo"], f"{w}.photo")
        if "picks" in p:
            if not isinstance(p["picks"], list) or not p["picks"]:
                out.append(f"{w}.picks: is a list of one book or more")
            else:
                for n, k in enumerate(p["picks"]):
                    out += _pick(k, f"{w}.picks[{n}]")
    for key in ("hide", "order"):
        named = doc.get(key, [])
        if not isinstance(named, list) or len(set(map(str, named))) != len(named):
            out.append(f"{key}: is a list of people, each once")
            continue
        out += [f"{key}: {n!r} is nobody the app has" for n in named if n not in built | ids]
    return out
