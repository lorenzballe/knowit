#!/usr/bin/env python3
"""What the bank knows on a chapter of a path, to write its steps from.

    python3 tool/paths/facts.py prices            # every theme of the chapter
    python3 tool/paths/facts.py prices --most 20  # at most 20 cards a theme

A step to read, to join or to put in order (remote/steps.json,
docs/paths/STEPS.md) says only what cards of the bank already say, and names
them in its `cards`: here they are, the best first, each with its question,
its answer and its source, and the courses and steps the chapter has already.
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent


def bank() -> dict[str, dict]:
    out = {}
    for path in (ROOT / "tool" / "cards" / "bank").glob("*/*.json"):
        card = json.loads(path.read_text(encoding="utf-8"))
        if card.get("id") and not card.get("disabled") and not card.get("place") and not card.get("book"):
            out[card["id"]] = card
    return out


def chapters(doc: dict) -> dict[str, tuple[str, dict]]:
    """Every chapter by its id, with the subject its short themes are of."""
    out = {}
    for group in ("subjects", "skills"):
        for name, path in doc[group].items():
            for c in path["chapters"]:
                out.setdefault(c["id"], (name if group == "subjects" else "", c))
    return out


def told(card: dict) -> str:
    """A card on a few lines."""
    lines = [f"  [{card['id']}] {card['question']}"]
    if card.get("answer"):
        lines.append(f"    = {card['answer']}")
    for key in ("explain", "detail", "why"):
        if isinstance(card.get(key), str):
            lines.append(f"    {key}: {card[key]}")
    if card.get("source"):
        lines.append(f"    source: {card['source']}")
    return "\n".join(lines)


def main() -> int:
    ask = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ask.add_argument("chapter", nargs="+")
    ask.add_argument("--most", type=int, default=14, help="the most cards of a theme, the best first")
    args = ask.parse_args()
    paths = json.loads((ROOT / "remote" / "paths.json").read_text(encoding="utf-8"))
    known, cards = chapters(paths), bank()
    for want in args.chapter:
        if want not in known:
            print(f"{want}: no chapter has that id", file=sys.stderr)
            return 1
        subject, chapter = known[want]
        print(f"# {want}: {chapter['title']['en']}\n")
        met: set[str] = set()
        for step in chapter["steps"]:
            if isinstance(step, dict):
                print(f"## {step['title']['en']} (cards named one by one)")
                mine = [cards[c] for c in step["cards"] if c in cards]
            elif step.startswith(("course:", "step:")):
                print(f"## {step}\n")
                continue
            else:
                theme = step.split("/")[0]
                theme = theme if "." in theme else f"{subject}.{theme}"
                if theme in met:
                    continue
                met.add(theme)
                print(f"## {theme}")
                mine = sorted((c for c in cards.values() if c.get("genre") == theme),
                              key=lambda c: (-c.get("pick", 0), c["id"]))[: args.most]
            print("\n".join(told(c) for c in mine) + "\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())
