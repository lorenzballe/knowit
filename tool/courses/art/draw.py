#!/usr/bin/env python3
"""Draw the courses: every lesson's picture, every drawing that explains and
every cover, written into the courses' own files (tool/courses/src), which
carry them to the phones.

    python3 tool/courses/art/draw.py            # draw, then run bundle.py
    python3 tool/courses/art/draw.py --out DIR  # only to look at them

A drawing may also be written, or replaced, straight in a course's file; this
one touches only the ones named here. Where a drawing that explains stands, and
the words under it, are the course's own: its `art` stop is only drawn here."""

import argparse
import json
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

from posters import COLOURS, COVERS, EXPLAINS, LESSONS, drawn  # noqa: E402


def main() -> int:
    ask = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ask.add_argument("--out", type=pathlib.Path)
    out = ask.parse_args().out
    lessons = {f"{c}-{k}": drawn(c, v) for c, of in LESSONS.items() for k, v in of.items()}
    explains = {f"{c}-{k}": drawn(c, v) for c, of in EXPLAINS.items() for k, v in of.items()}
    fronts = {k: drawn(k, v) for k, v in COVERS.items()}
    if out:
        out.mkdir(parents=True, exist_ok=True)
        named = {f"{k}-{what}": v for what, of in (("cover", fronts), ("explains", explains)) for k, v in of.items()}
        for k, v in {**lessons, **named}.items():
            (out / f"{k}.svg").write_text(v)
        return 0
    left = set(lessons) | set(fronts) | {f"{k} (its art stop)" for k in explains}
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
                for stop in lesson.get("stops", []):
                    if stop["kind"] == "art" and lesson["id"] in explains:
                        stop["art"] = explains[lesson["id"]]
                        wide, high = map(float, re.search(r'viewBox="0 0 (\S+) (\S+)"', stop["art"]).groups())
                        stop["shape"] = round(wide / high, 4)
                        left.discard(f"{lesson['id']} (its art stop)")
        path.write_text(json.dumps(doc, ensure_ascii=False, indent=1) + "\n")
    if left:
        print("drawn for nothing:", ", ".join(sorted(left)))
        return 1
    print(f"{len(lessons)} lessons, {len(explains)} that explain, {len(fronts)} covers")
    return 0


if __name__ == "__main__":
    sys.exit(main())
