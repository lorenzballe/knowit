#!/usr/bin/env python3
"""Puts the courses' pictures where the site and the app read them.

    python3 tool/courses/pictures.py <dir>

<dir> holds what tool/courses/art/covers/draw.cjs drew, or any WebP by the
same names:

    <course id>-front.webp   the whole of its book's cover: the course's `front`
    <course id>-head.webp    the top of its own page: its `head`
    <lesson id>.webp         a lesson's scene: its `art`
    <lesson id>-stop.webp    what it has drawn between its paragraphs: its `art` stop

Each goes to `web/cards/courses/` (the covers to `covers/` in it) under its own
name and the first eight characters of its SHA-256, and the course's file
(`tool/courses/src/<id>.json`) is told (docs/COURSES.md). A changed picture has
another name, so a phone never goes on showing the one it kept; the old file
stays, for the phones that still hold the old courses. Then:

    python3 tool/courses/bundle.py
"""
from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

import bundle

KINDS = tuple(bundle.COVER_SHAPE)


def put(source: Path, name: str, folder: str = "courses") -> str:
    """Copies [source] under the name of its bytes; returns the path a course says."""
    data = source.read_bytes()
    ref = f"{folder}/{name}-{hashlib.sha256(data).hexdigest()[:8]}.webp"
    path = bundle.PICTURES / ref
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)
    return ref


def tell(course: dict, refs: dict[str, str]) -> dict:
    """[course] with its pictures named, right before the drawing they stand for."""
    out: dict = {}
    for key, value in course.items():
        if key in refs:
            continue
        if key in ("cover", "flat", "color", "parts") and not set(refs) <= set(out):
            out.update(refs)
        out[key] = value
    return {**out, **refs}


def place(course: dict, found: dict[str, Path]) -> tuple[dict, list[str]]:
    """[course] told of every picture of its own among [found], by name; and
    the names it took."""
    took: list[str] = []
    covers = {}
    for kind in KINDS:
        name = f"{course['id']}-{kind}"
        if name in found:
            covers[kind] = put(found[name], name, "courses/covers")
            took.append(name)
    if covers:
        course = tell(course, covers)
    for part in course["parts"]:
        for lesson in part["lessons"]:
            if lesson["id"] in found:
                lesson["art"] = put(found[lesson["id"]], lesson["id"])
                took.append(lesson["id"])
            name = f"{lesson['id']}-stop"
            stops = [s for s in lesson.get("stops", []) if s.get("kind") == "art"]
            if name in found and stops:
                stops[0]["art"] = put(found[name], name)
                wide, high = bundle.webp_size(found[name].read_bytes()) or (1, 1)
                stops[0]["shape"] = round(wide / high, 4)
                took.append(name)
    return course, took


def main(argv: list[str]) -> int:
    if len(argv) != 1:
        print(__doc__)
        return 2
    found = {p.stem: p for p in sorted(Path(argv[0]).glob("*.webp"))}
    if not found:
        print("no pictures there")
        return 1
    left, wrong = set(found), []
    for source in sorted(bundle.SOURCES.glob("*.json")):
        course, took = place(json.loads(source.read_text(encoding="utf-8")), found)
        if not took:
            continue
        left -= set(took)
        source.write_text(json.dumps(course, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
        said = bundle.check_course(course, course["id"], bundle.subjects(), bundle.themes())
        wrong += [f"{course['id']}: {m}" for m in said]
        print(f"{course['id']}: {', '.join(took)}")
    wrong += [f"{name}.webp: no course and no lesson of that name" for name in sorted(left)]
    if wrong:
        print("\n".join(wrong))
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
