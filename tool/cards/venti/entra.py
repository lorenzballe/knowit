#!/usr/bin/env python3
"""A card the owner voted in becomes a real one:

    python3 tool/cards/venti/entra.py 2026-12-29 medicine-forssmann [id …]
    python3 tool/cards/venti/entra.py 2026-12-29 --prova /some/folder     # every card, in a folder, nothing real

It writes tool/cards/bank/<topic>/<id>.html, the day's page in one file (what
every card shares and only the figures this one draws, inside it), and
<id>.json: the words the page already says, and those only the app wants, which
are written by hand, after the vote, in docs/cards/venti/<day>/schede/<id>.json

    {"genre", "strand", "difficulty", "answer", "move", "simply", "why",
     "keywords", "era", "region", "hook", "mood", "numeracy", "source",
     "source_kind", "reference", "quote"}            (tool/cards/RULES.md)

Then: python3 tool/cards/check.py, node tool/cards/card_check.cjs, and the
bundle, as for any other card.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent)]
import pages  # noqa: E402
from pagina import DAYS, head, write  # noqa: E402

BANK = HERE.parent / "bank"
FIGURES = json.loads((HERE / "sagome.json").read_text(encoding="utf-8"))
WANTED = ("genre", "strand", "difficulty", "answer", "move", "simply", "why", "keywords", "era", "region", "hook", "mood", "source", "source_kind", "reference")


def rights() -> dict[str, str]:
    """Where each figure comes from (FIGURE.md)."""
    return dict(re.findall(r"^\| `(\w+)` \| ([^|]+?) \|", (HERE / "FIGURE.md").read_text(encoding="utf-8"), re.M))


def one_file(day: str, card: str) -> str:
    """The day's page of [card] with everything it needs inside it."""
    write(day, [card])
    page = (DAYS / day / "pagine" / f"{card}.html").read_text(encoding="utf-8")
    script = (DAYS / day / "carte" / f"{card}.js").read_text(encoding="utf-8")
    names = [n for n in FIGURES if re.search(rf"['\"`]{re.escape(n)}['\"`]", script)]
    # A name put together from a stem and a number ('belle' + i).
    for stem in set(re.findall(r"['\"`]([a-z]+)(?:\$\{|['\"`]\s*\+)", script)):
        names += [n for n in FIGURES if re.fullmatch(rf"{stem}\d+", n) and n not in names]
    figures = json.dumps({n: FIGURES[n] for n in names}, separators=(",", ":"))
    said, whence = head(DAYS / day / "carte" / f"{card}.js"), rights()
    note = (f"<!-- {said['aria']}. Drawn on {day} and voted in by the owner\n     (docs/cards/venti/{day}; the facts in its FATTI.md).\n"
            + "".join(f"     Figure {n}: {whence[n]}, public domain or CC0.\n" for n in names) + "     -->\n")
    for tag, inside in (
        ('<link rel="stylesheet" href="due.css">', "<style>\n" + (HERE / "due.css").read_text(encoding="utf-8").strip() + "\n</style>"),
        ('<script src="sagome.js"></script>', f"<script>window.SAGOME={figures}</script>"),
        ('<script src="due.js"></script>', "<script>\n" + (HERE / "due.js").read_text(encoding="utf-8").strip() + "\n</script>"),
        ("<title>", note + "<title>"),
    ):
        assert page.count(tag) == 1, (card, tag)
        page = page.replace(tag, inside)
    return page


def words(text: str) -> str:
    return re.sub(r"\s+", " ", re.sub(r"<[^>]+>", " ", text)).strip()


def card_json(day: str, card: str, form: dict) -> dict:
    said = head(DAYS / day / "carte" / f"{card}.js")
    return {
        "id": card, "topic": said["topic"], **{k: form[k] for k in ("genre", "strand") if k in form}, "kind": "page",
        "difficulty": form.get("difficulty"), "principle": "none", "question": words(said["q"]), "answer": form.get("answer"),
        "move": form.get("move") or words(said["keep"]), "simply": form.get("simply"), "why": form.get("why"),
        "keywords": form.get("keywords"), "era": form.get("era"), "region": form.get("region"), "hook": form.get("hook"),
        "mood": form.get("mood"), "numeracy": form.get("numeracy", 0), "abstraction": form.get("abstraction", "concrete"),
        "shelf_life": "evergreen", "mature": form.get("mature", False), "language": "en", "figure": "none",
        "web": {"kit": pages.KIT_VERSION, "touch": "drags", "graded": False, "label": f"{said['aria']}. {words(said['hint'])}"[:pages.LABEL_CHARS[1]]},
        "source": form.get("source") or words(said["src"]), "source_kind": form.get("source_kind"), "reference": form.get("reference"),
        **({"quote": form["quote"]} if form.get("quote") else {}), "written": day, "pick": 2,
    }


def main(argv: list[str]) -> None:
    if not argv or argv[0].startswith("-"):
        raise SystemExit(__doc__)
    day, rest = argv[0], argv[1:]
    trial = Path(rest[rest.index("--prova") + 1]) if "--prova" in rest else None
    ids = [f.stem for f in sorted((DAYS / day / "carte").glob("*.js"))] if trial else rest
    bad = 0
    for card in ids:
        form = DAYS / day / "schede" / f"{card}.json"
        fields = json.loads(form.read_text(encoding="utf-8")) if form.exists() else {}
        # Thinking has no genres (tool/cards/genres.py).
        missing = [k for k in WANTED if not fields.get(k) and not (card.startswith("thinking-") and k in ("genre", "strand"))]
        if missing and not trial:
            print(f"{card}: schede/{card}.json has no {', '.join(missing)}")
            bad += 1
            continue
        page, made = one_file(day, card), card_json(day, card, fields)
        wrong = pages.check_page(made, page)
        print(f"{card}: {len(page.encode()) // 1000} KB" + "".join(f"\n  {w}" for w in wrong))
        bad += bool(wrong)
        where = trial or BANK / made["topic"]
        where.mkdir(parents=True, exist_ok=True)
        (where / f"{card}.html").write_text(page, encoding="utf-8")
        (where / f"{card}.json").write_text(json.dumps(made, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    raise SystemExit(1 if bad else 0)


if __name__ == "__main__":
    main(sys.argv[1:])
