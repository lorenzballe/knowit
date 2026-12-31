#!/usr/bin/env python3
"""Tells `remote/paths.json` which sign each path and each chapter goes by.

make.py calls it. By hand, to give a chapter a sign that is already there, or
to take one away (nothing after the =):

    python3 tool/paths/signs/put.py economics/prices=signs/economics-prices-1a2b3c4d.webp
    python3 tool/paths/signs/put.py skill.money/mo-invest=

A chapter is named "<path>/<chapter>". It is told in every path that has that
chapter, since it is the same one: "prices" is in economics and in the money
skill. The document stays written as it was; only the `sign` lines change.
Then `python3 tool/remote/bundle.py`.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
DOCUMENT = ROOT / "remote" / "paths.json"
REF = re.compile(r"^signs/[a-z0-9-]+\.webp$")


def _line(text: str, start: int, indent: str, ref: str) -> str:
    """[text] with the `sign` line at [start], or without it."""
    head = f'{indent}"sign": '
    if text.startswith(head, start):
        text = text[:start] + text[text.index("\n", start) + 1:]
    return f'{text[:start]}{head}"{ref}",\n{text[start:]}' if ref else text


def tell_path(text: str, path: str, ref: str) -> str:
    """The sign of [path], under its picture's colours."""
    group, name = ("skills", path[6:]) if path.startswith("skill.") else ("subjects", path)
    at = text.index(f'\n  "{group}": {{\n')
    head = f'\n    "{name}": {{\n'
    start = text.index(head, at) + len(head)
    while text.startswith(('      "art": ', '      "tone": '), start):
        start = text.index("\n", start) + 1
    return _line(text, start, "      ", ref)


def tell_chapter(text: str, chapter: str, ref: str) -> str:
    """The sign of every chapter called [chapter], under its name and its
    shade (tool/paths/shades.py keeps that one right under the name)."""
    head = f'          "id": "{chapter}",\n'
    at, seen = 0, 0
    while (start := text.find(head, at)) >= 0:
        start = text.index("\n", start + len(head)) + 1  # past its title
        if text.startswith('          "shade": ', start):
            start = text.index("\n", start) + 1
        text = _line(text, start, "          ", ref)
        at, seen = start, seen + 1
    if not seen:
        raise SystemExit(f"no chapter is called {chapter}")
    return text


def put_signs(refs: dict[str, str]) -> None:
    text = DOCUMENT.read_text(encoding="utf-8")
    for name, ref in refs.items():
        if ref and not REF.match(ref):
            raise SystemExit(f"{ref}: not a sign")
        path, _, chapter = name.partition("/")
        text = tell_chapter(text, chapter, ref) if chapter else tell_path(text, path, ref)
    json.loads(text)
    DOCUMENT.write_text(text, encoding="utf-8")


if __name__ == "__main__":
    if len(sys.argv) < 2 or "=" not in sys.argv[1]:
        raise SystemExit(__doc__)
    put_signs(dict(a.split("=", 1) for a in sys.argv[1:]))
