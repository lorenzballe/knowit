#!/usr/bin/env python3
"""Draw the flat object of each course's cover (posters.py) and write it into
the course's own file (tool/courses/src) as `cover`, with its `color`.

    python3 tool/courses/art/draw.py            # draw, then run bundle.py
    python3 tool/courses/art/draw.py --out DIR  # only to look at them

What a phone of today prints is not here: the covers and the lessons' scenes are
pictures, drawn by covers/draw.cjs and put in their place by pictures.py."""

import argparse
import json
import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

from posters import COLOURS, COVERS, drawn  # noqa: E402


def main() -> int:
    ask = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ask.add_argument("--out", type=pathlib.Path)
    out = ask.parse_args().out
    objects = {k: drawn(k, v) for k, v in COVERS.items()}
    if out:
        out.mkdir(parents=True, exist_ok=True)
        for k, v in objects.items():
            (out / f"{k}-cover.svg").write_text(v)
        return 0
    left = set(objects)
    for path in sorted((HERE.parent / "src").glob("*.json")):
        doc = json.loads(path.read_text())
        if doc["id"] not in objects:
            continue
        doc["cover"] = objects[doc["id"]]
        doc["color"], doc["flat"] = COLOURS[doc["id"]], True
        left.discard(doc["id"])
        path.write_text(json.dumps(doc, ensure_ascii=False, indent=1) + "\n")
    if left:
        print("drawn for nothing:", ", ".join(sorted(left)))
        return 1
    print(f"{len(objects)} covers' objects")
    return 0


if __name__ == "__main__":
    sys.exit(main())
