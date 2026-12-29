#!/usr/bin/env python3
"""How long the good cards last, and which ones to make next.

    python3 tool/cards/stock.py              the table, for sixty days
    python3 tool/cards/stock.py --days 90    for another length

A reader is dealt good cards only (`pick`: 2 loved, 1 kept) while there are
any, on the phone (lib/data/day_rules.dart) and on the server
(functions/src/deal.ts): three to read and two that ask, every day. The first
week spends the loved ones, then one goes out a day. So the good cards run
out in three ways, and this says how soon and what is missing:

- the loved ones, one a day after the first week;
- the ones to read, three a day;
- a subject's own, for the reader who loves it: with fewer than BAR it is
  empty in three weeks.

It reads the bank the phones download (web/cards/v2/cards.json).
"""
import argparse
import json
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
BANK = ROOT / "web" / "cards" / "v2" / "cards.json"

# How many good cards a subject needs to give one a day for three weeks.
BAR = 20
# What a reader's first week spends of the loved ones, about; then one a day.
FIRST_WEEK, FIRST_WEEK_LOVED = 7, 28
READS, ASKS = 3, 2


def stock(cards):
    """By subject: the loved, the kept, the ones that ask and that are read, and the genres with no good card."""
    out = defaultdict(Counter)
    genres = defaultdict(Counter)
    for c in cards:
        if c.get("disabled") or c.get("place"):
            continue
        t, pick = c["topic"], c.get("pick", 0)
        genres[t][c.get("genre", "")] += pick > 0
        out[t]["all"] += 1
        if pick > 0:
            out[t]["loved" if pick >= 2 else "kept"] += 1
            out[t]["reads" if c["kind"] == "read" else "asks"] += 1
    return out, {t: sorted(g.split(".")[-1] for g, n in gs.items() if g and not n) for t, gs in genres.items()}


def missing(by, days):
    """How many cards to make: by subject to its bar, and how many of all of them loved and to read."""
    total = Counter()
    for c in by.values():
        total.update(c)
    return {
        "subjects": {t: BAR - good for t in by if (good := by[t]["loved"] + by[t]["kept"]) < BAR},
        "loved": max(0, FIRST_WEEK_LOVED + days - FIRST_WEEK - total["loved"]),
        "reads": max(0, READS * days - total["reads"]),
        "asks": max(0, ASKS * days - total["asks"]),
        "total": total,
    }


def main():
    p = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    p.add_argument("--days", type=int, default=60)
    days = p.parse_args().days
    by, empty = stock(json.loads(BANK.read_text(encoding="utf-8"))["cards"])
    need = missing(by, days)
    total = need["total"]
    print(f"{'subject':12} loved kept  asks reads  to make  genres with no good card")
    for t in sorted(by, key=lambda t: by[t]["loved"] + by[t]["kept"]):
        c = by[t]
        print(f"{t:12} {c['loved']:5} {c['kept']:4} {c['asks']:5} {c['reads']:5} {need['subjects'].get(t, 0) or '':>8}  {', '.join(empty[t])}")
    print(
        f"\nGood cards: {total['loved'] + total['kept']} ({total['loved']} loved, {total['kept']} kept;"
        f" {total['asks']} ask, {total['reads']} are read)."
        f"\nThey last: the loved {max(0, total['loved'] - FIRST_WEEK_LOVED) + FIRST_WEEK} days,"
        f" the ones to read {total['reads'] // READS}, the ones that ask {total['asks'] // ASKS}."
        f"\nFor {days} days of good cards and {BAR} in every subject: {sum(need['subjects'].values())} for the subjects under it,"
        f" of all the new ones at least {need['loved']} loved, {need['reads']} to read, {need['asks']} that ask."
    )


if __name__ == "__main__":
    main()
