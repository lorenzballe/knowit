#!/usr/bin/env python3
"""Puts steps written in a file of their own into the paths (docs/paths/STEPS.md):

    python3 tool/paths/put_steps.py my-steps.json

The file says the steps, as remote/steps.json has them, and where in their
chapters they go: after how many of the chapter's other steps (its cards and
its courses).

    {"steps": {"prices-tricks": {"kind": "match", …}},
     "chapters": {"prices": {"prices-tricks": 1}}}

A chapter in two paths gets them in both. A step already there is written
again, in its new place. Then: python3 tool/remote/check.py, and
python3 tool/remote/bundle.py.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
STEPS = ROOT / "remote" / "steps.json"
PATHS = ROOT / "remote" / "paths.json"


def told(doc: dict) -> str:
    """remote/steps.json as it is kept: a line a word, and a line for each
    thing of a step, so that what changed is seen."""
    j = lambda v: json.dumps(v, ensure_ascii=False)  # noqa: E731
    words = ",\n".join(f"    {j(k)}: {j(v)}" for k, v in doc["words"].items())
    steps = []
    for name, step in doc["steps"].items():
        rows = []
        for k, v in step.items():
            if isinstance(v, list) and any(not isinstance(x, str) for x in v):
                rows.append(f"      {j(k)}: [\n" + ",\n".join("        " + j(x) for x in v) + "\n      ]")
            else:
                rows.append(f"      {j(k)}: {j(v)}")
        steps.append(f"    {j(name)}: {{\n" + ",\n".join(rows) + "\n    }")
    text = "{\n" + f'  "_": {j(doc["_"])},\n' + '  "words": {\n' + words + "\n  },\n" + '  "steps": {\n' + ",\n".join(steps) + "\n  }\n}\n"
    if json.loads(text) != doc:
        raise ValueError("the steps written out are not the steps")
    return text


def _end(text: str, start: int) -> int:
    """Where the list that opens at [start] closes."""
    depth, quoted, i = 0, False, start
    while True:
        c = text[i]
        if quoted:
            i += c == "\\"
            quoted = c != '"'
        elif c == '"':
            quoted = True
        elif c in "[{":
            depth += 1
        elif c in "]}":
            depth -= 1
            if depth == 0:
                return i
        i += 1


def placed(steps: list, where: dict[str, int]) -> list:
    """[steps] of a chapter with the ones [where] names among them, each
    after so many of the others."""
    kept = [s for s in steps if not (isinstance(s, str) and s.startswith("step:") and s[5:] in where)]
    out, met = [f"step:{n}" for n, at in where.items() if at == 0], 0
    for s in kept:
        out.append(s)
        if not (isinstance(s, str) and s.startswith("step:")):
            met += 1
            out += [f"step:{n}" for n, at in where.items() if at == met]
    missing = [n for n in where if f"step:{n}" not in out]
    if missing:
        raise ValueError(f"there are {met} other steps, and {', '.join(missing)} is after more than that")
    return out


def put(text: str, chapters: dict[str, dict[str, int]]) -> str:
    """[text], the paths' document, with the steps in their chapters."""
    for name, where in chapters.items():
        found = [m.end() for m in re.finditer(rf'"id": "{re.escape(name)}",\s*"title": \{{[^}}]*\}},', text)]
        if not found:
            raise ValueError(f"no chapter is called {name}")
        for at in reversed(found):
            start = text.index("[", text.index('"steps":', at))
            end = _end(text, start)
            steps = placed(json.loads(text[start : end + 1]), where)
            lines, names = [], []
            for s in steps:
                if isinstance(s, str):
                    names.append(json.dumps(s, ensure_ascii=False))
                    continue
                if names:
                    lines.append(", ".join(names))
                    names = []
                lines.append(json.dumps(s, ensure_ascii=False))
            if names:
                lines.append(", ".join(names))
            pad = " " * 12
            text = text[:start] + "[\n" + ",\n".join(pad + line for line in lines) + "\n" + pad[2:] + "]" + text[end + 1 :]
    json.loads(text)
    return text


def main() -> int:
    doc = json.loads(STEPS.read_text(encoding="utf-8"))
    paths = PATHS.read_text(encoding="utf-8")
    for name in sys.argv[1:]:
        new = json.loads(Path(name).read_text(encoding="utf-8"))
        doc["steps"].update(new.get("steps") or {})
        paths = put(paths, new.get("chapters") or {})
    STEPS.write_text(told(doc), encoding="utf-8")
    PATHS.write_text(paths, encoding="utf-8")
    print(f"{len(doc['steps'])} steps in remote/steps.json")
    return 0


if __name__ == "__main__":
    sys.exit(main())
