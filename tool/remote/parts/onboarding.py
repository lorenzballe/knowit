"""The first run from the server (remote/onboarding.json): which of its
questions are asked, and in what order.

    {"steps": ["loves", "personalize"],
     "personalize": ["why", "when", "goal"]}

`steps` are the questions between the welcome and the day
(OnboardingRemote.steps: the few questions and the three loved; an empty
list asks none); `personalize` the pages of the few questions
(OnboardingRemote.pages), at least one. The welcome is always first; the
first card, the gift and the trial after the questions are the switches'
(`trial.firstRun`, `trial.reverse`), and the three loved still need
`firstRun.loves` on. Their words are strings (personalWhyTitle, …,
lovesTitle) in remote/strings/. Layouts by audience as everywhere.
"""
from __future__ import annotations

from parts import kit

KEYS = ("steps", "personalize")


def _layout(layout: dict, where: str) -> list[str]:
    problems = [f"{kit.at(where, k)}: is not a key of the first run's part ({', '.join(KEYS)})" for k in layout if k not in KEYS]
    if "steps" in layout:
        problems += kit.name_list(layout["steps"], kit.at(where, "steps"), kit.screens("steps"))
    if "personalize" in layout:
        problems += kit.name_list(layout["personalize"], kit.at(where, "personalize"), kit.screens("pages"), empty_ok=False)
    return problems


def check(doc) -> list[str]:
    return kit.layouts(doc, "first run", _layout)
