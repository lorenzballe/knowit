"""Profile from the server (remote/profile.json): which sections it shows,
in what order, and the words over them.

    {"order": ["top", "messages", "library", "plus"],
     "hidden": ["takeaways"],
     "titles": {"library": {"en": "Your shelf", "it": "Il tuo scaffale"}}}

or `{"layouts": [{"audience": {...}, "order": [...]}, ...]}`, the first a
reader is let into being theirs. The sections are ProfileLayout.sections
(lib/remote/remote_screens.dart); the plan and the way out (`account`) and
the policy and the terms (`about`) can never be hidden, and deleting the
account is always last. The app passes over an id it does not know; this
is stricter, so a typo is caught here.
"""
from __future__ import annotations

from parts import kit

KEYS = ("order", "hidden", "titles")
TITLE_MAX = 40


def _layout(layout: dict, where: str) -> list[str]:
    sections = kit.screens("sections")
    kept = kit.screens("kept")
    titled = kit.screens("titled")
    problems = [f"{kit.at(where, k)}: is not a key of Profile's part ({', '.join(KEYS)})" for k in layout if k not in KEYS]
    if "order" in layout:
        problems += kit.name_list(layout["order"], kit.at(where, "order"), sections)
    if "hidden" in layout:
        hidden = layout["hidden"]
        problems += kit.name_list(hidden, kit.at(where, "hidden"), sections)
        if isinstance(hidden, list):
            for h in hidden:
                if h in kept:
                    problems.append(f"{kit.at(where, 'hidden')}: {h!r} can never be hidden: the plan, signing out, the privacy policy and the terms stay reachable")
    titles = layout.get("titles")
    if titles is not None:
        if not isinstance(titles, dict):
            problems.append(f"{kit.at(where, 'titles')}: is an object, a section's id to its words")
        else:
            for sid, value in titles.items():
                if sid not in titled:
                    problems.append(f"{kit.at(where, 'titles')}: {sid!r} has no head to rename; these do: {kit.listed(titled)}")
                else:
                    problems += kit.words(value, f"{kit.at(where, 'titles')}.{sid}", TITLE_MAX)
    return problems


def check(doc) -> list[str]:
    return kit.layouts(doc, "Profile", _layout)
