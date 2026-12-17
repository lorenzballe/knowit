#!/usr/bin/env python3
"""Keeps web/cards/covers/SOURCES.json in step with the covers beside it.

    python3 tool/books/cover_sources.py           # say what is out of step
    python3 tool/books/cover_sources.py --write   # record each cover's hash and the set's version

Each cover of a book of the bank (web/cards/covers/<id>.jpg) is its
publisher's own, taken from Open Library; SOURCES.json records, for each,
where it comes from (the Open Library cover and edition), its credit, and
the hash of its bytes, so a cover changed without its source recorded is
caught by the checker (tool/remote/check.py, parts/books.py:
check_site_covers).

To change a cover: put the new <id>.jpg in place (a JPEG, two by three, 600
x 900 at best), write its `source`, `credit` and `open_library` in
SOURCES.json, run this with --write, then python3 tool/remote/bundle.py:
it puts the covers' version in the remote document (books.coversVersion),
so with the next deploy every phone, even one that kept the old cover,
fetches the new one, no release needed (kBookCoversVersion in
lib/explore/blocks/core/books_block.dart is only for a phone with no
document at all). A cover changed only from
the server, without a release, goes in remote/books/<id>/ instead
(docs/REMOTE.md, "`books`").
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
sys.path.insert(0, str(ROOT / "tool" / "remote"))

from parts import books  # noqa: E402


def main(argv: list[str]) -> int:
    path = books.SITE_COVERS / books.SITE_SOURCES
    doc = json.loads(path.read_text(encoding="utf-8"))
    hashes = {p.stem: books.cover_hash(p.read_bytes())
              for p in sorted(books.SITE_COVERS.glob("*.jpg"))}
    if "--write" in argv:
        for bid, h in hashes.items():
            if bid in doc["covers"]:
                doc["covers"][bid]["sha256"] = h
        doc["version"] = books.covers_version(hashes)
        path.write_text(json.dumps(doc, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    problems = books.check_site_covers()
    for p in problems:
        print(p)
    print(f"version {books.covers_version(hashes)}: now python3 tool/remote/bundle.py")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
