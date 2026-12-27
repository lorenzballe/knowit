"""The first run from the server (remote/onboarding.json): which of its
questions are asked, and in what order.

    {"steps": ["loves", "personalize"],
     "personalize": ["why", "when", "goal"]}

`steps` are the questions between the welcome and the day
(OnboardingRemote.steps: the few questions, the three loved, what to
skip, the skills to train; an empty list asks none); `personalize` the pages of the few questions
(OnboardingRemote.pages), at least one. The welcome is always first; the
first card, the gift and the trial after the questions are the switches'
(`trial.firstRun`, `trial.reverse`), and the three loved still need
`firstRun.loves` on, as the skips need `firstRun.skips` and the
skills `firstRun.skills`. `opening` lists the cards of a new reader's first
three days, by day, in place of the build's own (lib/data/first_days.dart):

    {"opening": {"1": [five ids at least], "2": [...], "3": [...], "more": [...]}}

each a card of the bank with a drawn page, live, and never a dark one or one
for grown-ups; `more` are the ones kept for a reader's own subjects. The order
is the order they are dealt in, so the very first is the card the first run
plays (`trial.firstRun`) to a reader who named no subject. A build that lacks
enough of them keeps its own list.
Their words are strings (personalWhyTitle, …,
lovesTitle) in remote/strings/. Layouts by audience as everywhere.
"""
from __future__ import annotations

import json
from pathlib import Path

from parts import kit

KEYS = ("steps", "personalize", "opening")
DAYS = ("1", "2", "3", "more")
BANK = Path(__file__).resolve().parents[2] / "cards" / "bank"


def _unfit(path: Path) -> str | None:
    """Why a card of the bank cannot stand in a new reader's first days, or None."""
    card = json.loads(path.read_text(encoding="utf-8"))
    if card.get("disabled"):
        return "is retired: no reader is dealt it"
    if card.get("mature"):
        return "is for grown-ups"
    if card.get("mood") == "dark":
        return "is a dark one"
    if not path.with_suffix(".html").exists() and not card.get("scene"):
        return "has no drawing"
    return None


def _opening(value, where: str) -> list[str]:
    """The opening's cards by day: three days of five at least, each a live card of the bank, none twice."""
    if not isinstance(value, dict):
        return [f"{where}: is a map of {kit.listed(DAYS)} to lists of card ids"]
    problems = [f"{kit.at(where, k)}: is not one of {kit.listed(DAYS)}" for k in value if k not in DAYS]
    known = {p.stem: p for p in BANK.glob("*/*.json")}
    seen: set[str] = set()
    for day in DAYS:
        ids = value.get(day, [])
        if not isinstance(ids, list) or not all(isinstance(i, str) for i in ids):
            problems.append(f"{kit.at(where, day)}: is a list of card ids")
            continue
        if day != "more" and len(ids) < 5:
            problems.append(f"{kit.at(where, day)}: a day of the opening lists five cards at least")
        for i in ids:
            if i not in known:
                problems.append(f"{kit.at(where, day)}: {i!r} is not a card of the bank")
            elif why := _unfit(known[i]):
                problems.append(f"{kit.at(where, day)}: {i!r} {why}")
            if i in seen:
                problems.append(f"{kit.at(where, day)}: {i!r} is listed twice")
            seen.add(i)
    return problems


def _layout(layout: dict, where: str) -> list[str]:
    problems = [f"{kit.at(where, k)}: is not a key of the first run's part ({', '.join(KEYS)})" for k in layout if k not in KEYS]
    if "steps" in layout:
        problems += kit.name_list(layout["steps"], kit.at(where, "steps"), kit.screens("steps"))
    if "personalize" in layout:
        problems += kit.name_list(layout["personalize"], kit.at(where, "personalize"), kit.screens("pages"), empty_ok=False)
    if "opening" in layout:
        problems += _opening(layout["opening"], kit.at(where, "opening"))
    return problems


def check(doc) -> list[str]:
    return kit.layouts(doc, "first run", _layout)
