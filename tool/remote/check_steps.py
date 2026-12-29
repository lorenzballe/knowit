#!/usr/bin/env python3
"""Checks steps written in a file of their own, before they go in the
remote document (remote/steps.json, docs/paths/STEPS.md):

    python3 tool/remote/check_steps.py my-steps.json

The file is `{"steps": {"<name>": {…}, …}}`, as in remote/steps.json.
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from parts import steps  # noqa: E402

if __name__ == "__main__":
    bad = 0
    for name in sys.argv[1:]:
        doc = json.loads(Path(name).read_text(encoding="utf-8"))
        said = steps.told(doc)
        bad += len(said)
        print("\n".join(said) or f"{name}: {len(doc.get('steps') or {})} steps, all clear")
    sys.exit(1 if bad else 0)
