#!/usr/bin/env python3
"""What can be told of a day's cards without looking at them, before anybody
does:

    python3 tool/cards/venti/controlla.py 2026-12-31

The words are all there and fit their places, the figures exist and say where
they come from, every card has its facts and its source in FATTI.md, no card is
one the app or an earlier day already has, and the twenty are not twenty of the
same. Says "all clear", or what is wrong.
"""
import json
import re
import sys
from collections import Counter
from pathlib import Path

import pagina

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
# The longest each may be, in signs: what fits the smallest phone's card.
MOST = {"tag": 18, "q": 132, "head": 32, "hint": 50, "sum": 150, "keep": 66, "src": 48, "aria": 110}
SHOWN = {"nome": 30, "detto": 62, "gesto": 44}


def look(day: str) -> list[str]:
    folder = pagina.DAYS / day
    wrong: list[str] = []
    listed = json.loads((folder / "elenco.json").read_text(encoding="utf-8"))["carte"]
    ids = [c.get("id", "") for c in listed]
    files = {f.stem for f in (folder / "carte").glob("*.js")}
    wrong += [f"{i}: is listed twice" for i, n in Counter(ids).items() if n > 1]
    wrong += [f"{i}: is listed and has no carte/{i}.js" for i in ids if i not in files]
    wrong += [f"{i}: is drawn and not in elenco.json" for i in sorted(files) if i not in ids]
    figures = json.loads((HERE / "sagome.json").read_text(encoding="utf-8"))
    told = (HERE / "FIGURE.md").read_text(encoding="utf-8")
    facts = (folder / "FATTI.md").read_text(encoding="utf-8") if (folder / "FATTI.md").exists() else ""
    subjects = {p.name for p in (ROOT / "tool" / "cards" / "bank").iterdir() if p.is_dir()}
    bank = {f.stem for f in (ROOT / "tool" / "cards" / "bank").glob("*/*.json")}
    before = {f.stem: f.parents[1].name for f in pagina.DAYS.glob("*/carte/*.js") if f.parents[1].name < day}
    per, kinds = Counter(), Counter()
    for c in listed:
        i = c.get("id", "")
        for k, most in SHOWN.items():
            said = c.get(k, "")
            if not said or len(said) > most:
                wrong.append(f"{i}: elenco.json's {k!r} is up to {most} signs, in Italian ({len(said)})")
        if i not in files:
            continue
        path = folder / "carte" / f"{i}.js"
        words, code = pagina.head(path), path.read_text(encoding="utf-8")
        topic = words.get("topic", "")
        per[topic] += 1
        kinds[words.get("kind", "")] += 1
        if topic not in subjects:
            wrong.append(f"{i}: {topic!r} is not a subject")
        elif not i.startswith(topic + "-"):
            wrong.append(f"{i}: its id opens with its subject, {topic}-")
        for k, most in MOST.items():
            said = words.get(k, "")
            if not said:
                wrong.append(f"{i}: has no {k!r}")
            elif len(said) > most:
                wrong.append(f"{i}: {k!r} is {len(said)} signs, {most} at most")
            if re.search(r"[—–]|\"|(?<=\w)'(?=\w)", said):
                wrong.append(f"{i}: {k!r} has a long dash or a typewriter's quote")
        if "Due({" not in code:
            wrong.append(f"{i}: is not drawn with Due({{…}})")
        for k in ("half", "end"):
            if not re.search(rf"\b{k}\s*[:(]", code):
                wrong.append(f"{i}: has no {k}(): it could not be photographed through")
        for n in set(re.findall(r"\.fig\(\s*['\"`](\w+)['\"`]", code)):
            if n not in figures:
                wrong.append(f"{i}: the figure {n!r} is not in sagome.json")
        for n in figures:
            if re.search(r"['\"`]" + re.escape(n) + r"['\"`]", code) and f"`{n}`" not in told:
                wrong.append(f"{i}: FIGURE.md does not say where {n!r} comes from")
        # A card done again takes a new id, `<the old one>-2`.
        if i in bank:
            wrong.append(f"{i}: the app already has a card of this id")
        if i in before:
            wrong.append(f"{i}: was already shown on {before[i]}: done again, it is {i}-2")
        if i not in facts:
            wrong.append(f"{i}: FATTI.md says nothing of it")
    wrong += [f"{t}: {n} cards in one day, 3 at most" for t, n in per.items() if n > 3]
    # The first day went out before this was a rule.
    if day > "2026-12-29" and len(listed) >= 10 and max(kinds.values()) > len(listed) * 0.7:
        wrong.append(f"the kinds are too alike: {dict(kinds)}")
    return wrong


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    problems = look(sys.argv[1])
    print("\n".join(problems) if problems else f"{sys.argv[1]}: all clear")
    raise SystemExit(1 if problems else 0)
