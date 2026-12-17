"""Which of the app's finished looks is worn (remote/looks.json).

    {"shareDay": "b", "sharePicture": "c", "hardCards": "ringed",
     "firstDayEnd": "celebration",
     "learn": {"look": "mix", "audience": {"minDays": 3}}}

Each is one of the looks the build carries (LooksRemote.kinds in
lib/remote/remote_screens.dart, the developer tools' looks in
lib/state/debug_looks.dart), read from the app's code; the paywall's look
is the paywall's part's. Null, as committed, is every look as built.
"""
from __future__ import annotations

from parts import kit
from parts.app import check_audience


def check(doc) -> list[str]:
    """The problems with this part, each a line a person can act on."""
    if doc is None:
        return []
    if not isinstance(doc, dict):
        return ["is an object, a look to the one worn, or null for every look as built"]
    kinds = kit.looks()
    problems = []
    for kind, value in doc.items():
        if kind == "_":
            continue
        if kind not in kinds:
            extra = " (the paywall's look is `look` in remote/paywall.json)" if kind == "paywall" else ""
            problems.append(f"{kind!r} is not a look the server can pick ({kit.listed(kinds)}){extra}")
            continue
        name = value
        if isinstance(value, dict):
            problems += [f"{kind}: {k!r} is not a key of a look (look, audience)" for k in value if k not in ("look", "audience")]
            problems += check_audience(value.get("audience"), f"{kind}.audience")
            name = value.get("look")
        if name not in kinds[kind]:
            problems.append(f"{kind}: is one of {kit.listed(kinds[kind])}, or {{\"look\": …, \"audience\": …}}")
    return problems
