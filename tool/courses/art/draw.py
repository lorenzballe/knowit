#!/usr/bin/env python3
"""Draw the courses: every lesson's picture and every cover, written into the
courses' own files (tool/courses/src), which carry them to the phones.

    python3 tool/courses/art/draw.py            # draw, then run bundle.py
    python3 tool/courses/art/draw.py --out DIR  # only to look at them

A drawing may also be written, or replaced, straight in a course's file; this
one touches only the ones named here."""

import argparse
import json
import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

from posters import COLOURS, COVERS, LESSONS  # noqa: E402


def main() -> int:
    ask = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ask.add_argument("--out", type=pathlib.Path)
    out = ask.parse_args().out
    lessons = {f"{c}-{k}": v(COLOURS[c]).svg() for c, of in LESSONS.items() for k, v in of.items()}
    fronts = {k: v(COLOURS[k]).svg() for k, v in COVERS.items()}
    if out:
        out.mkdir(parents=True, exist_ok=True)
        for k, v in {**lessons, **{f"{k}-cover": v for k, v in fronts.items()}}.items():
            (out / f"{k}.svg").write_text(v)
        return 0
    left = set(lessons) | set(fronts)
    for path in sorted((HERE.parent / "src").glob("*.json")):
        doc = json.loads(path.read_text())
        if doc["id"] in fronts:
            doc["cover"] = fronts[doc["id"]]
            doc.pop("ground", None)
            doc["color"], doc["flat"] = COLOURS[doc["id"]], True
            left.discard(doc["id"])
        for part in doc["parts"]:
            for lesson in part["lessons"]:
                if lesson["id"] in lessons:
                    lesson["art"] = lessons[lesson["id"]]
                    left.discard(lesson["id"])
        path.write_text(json.dumps(doc, ensure_ascii=False, indent=1) + "\n")
    if left:
        print("drawn for nothing:", ", ".join(sorted(left)))
        return 1
    print(f"{len(lessons)} lessons, {len(fronts)} covers")
    return 0


if __name__ == "__main__":
    sys.exit(main())
