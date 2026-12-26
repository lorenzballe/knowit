#!/usr/bin/env python3
"""Draw the courses: every lesson's scene and every cover, written into the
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

import covers  # noqa: E402
from press import INKS  # noqa: E402
import scenes_a  # noqa: E402
import scenes_b  # noqa: E402
import scenes_c  # noqa: E402

SCENES = {**scenes_a.SCENES, **scenes_b.SCENES, **scenes_c.SCENES}


def main() -> int:
    ask = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ask.add_argument("--out", type=pathlib.Path)
    out = ask.parse_args().out
    scenes = {k: v().svg() for k, v in SCENES.items()}
    fronts = {k: v().svg() for k, v in covers.COVERS.items()}
    if out:
        out.mkdir(parents=True, exist_ok=True)
        for k, v in {**scenes, **{f"{k}-cover": v for k, v in fronts.items()}}.items():
            (out / f"{k}.svg").write_text(v)
        return 0
    left = set(scenes) | set(fronts)
    for path in sorted((HERE.parent / "src").glob("*.json")):
        doc = json.loads(path.read_text())
        if doc["id"] in fronts:
            doc["cover"] = fronts[doc["id"]]
            doc["ground"] = [INKS[k] for k in covers.GROUNDS[doc["id"]]]
            left.discard(doc["id"])
        for part in doc["parts"]:
            for lesson in part["lessons"]:
                if lesson["id"] in scenes:
                    lesson["art"] = scenes[lesson["id"]]
                    left.discard(lesson["id"])
        path.write_text(json.dumps(doc, ensure_ascii=False, indent=1) + "\n")
    if left:
        print("drawn for nothing:", ", ".join(sorted(left)))
        return 1
    print(f"{len(scenes)} scenes, {len(fronts)} covers")
    return 0


if __name__ == "__main__":
    sys.exit(main())
