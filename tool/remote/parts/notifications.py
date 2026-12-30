"""The daily nudge from the server (remote/notifications.json): what it says
on a given day, and which of the lapse's own messages are sent.

    {"days": [{"date": "2026-12-24", "audience": {"languages": ["it", "en"]},
               "title": {"en": "A card for Christmas Eve", "it": "Una carta per la Vigilia"},
               "body": {"en": "{question}", "it": "{question}"}},
              {"weekdays": [4], "title": {"en": "{step}"},
               "body": {"en": "The next step in “{chapter}”."}}],
     "off": ["book"]}

A day's words take the place of the day's nudge (never of the gift's one
notice, and never of the warning before a trial's charge, which is the
build's and the law's); `{question}` in the body is the question of the card
that morning opens on, and a day with no body says that question. A day may
stand every week instead (`weekdays`, Monday is 1): it then gives way to what
the lapse, the week's book or an answer have to say. The words can also name
what the reader has (NudgeRemote.kNudgeValues: `{step}`, the next one on the
path they follow, its `{chapter}` and `{path}`, `{streak}`, `{read}`,
`{days}`): who has not got it hears the plain nudge. `off`
holds back the lapse's messages (NudgeRemote.kinds: `freeze`, `sure`,
`twoWeeks`, `book`, `answer`); a day they would have spoken says the plain
nudge.
The nudge is planned a fortnight ahead at every launch and return, so a
change reaches a phone the next time it is opened. Layouts by audience as
everywhere.
"""
from __future__ import annotations

import re

from parts import kit
from parts.app import _day, check_audience

KEYS = ("days", "off")
DAY_KEYS = ("date", "dates", "weekdays", "audience", "title", "body", "name")
_PLACE = re.compile(r"\{(\w+)\}")


def _layout(layout: dict, where: str) -> list[str]:
    problems = [f"{kit.at(where, k)}: is not a key of the nudge's part ({', '.join(KEYS)}); the trial's warning is never the server's" for k in layout if k not in KEYS]
    if "off" in layout:
        problems += kit.name_list(layout["off"], kit.at(where, "off"), kit.screens("kinds"))
    days = layout.get("days")
    if days is not None:
        if not isinstance(days, list):
            return problems + [f"{kit.at(where, 'days')}: is a list of days"]
        for i, d in enumerate(days):
            w = f"{kit.at(where, 'days')}[{i}]"
            if not isinstance(d, dict):
                problems.append(f"{w}: is {{\"date\", \"title\", \"body\"}}")
                continue
            problems += [f"{w}: {k!r} is not a key of a day ({', '.join(DAY_KEYS)})" for k in d if k not in DAY_KEYS]
            if "weekdays" in d:
                week = d["weekdays"]
                if not isinstance(week, list) or not week or any(type(x) is not int or not 1 <= x <= 7 for x in week):
                    problems.append(f"{w}.weekdays: is a list of days of the week, 1 (Monday) to 7")
                if "date" in d or "dates" in d:
                    problems.append(f"{w}: stands on dates or every week, not both")
            else:
                dates = d.get("dates", [d.get("date")] if "date" in d else None)
                if not isinstance(dates, list) or not dates or any(_day(x) is None for x in dates):
                    problems.append(f"{w}: says its day in \"date\" (\"2026-12-24\"), its days in \"dates\" or \"weekdays\"")
            problems += check_audience(d.get("audience"), f"{w}.audience")
            problems += kit.words(d.get("title"), f"{w}.title", 60)
            if "body" in d:
                problems += kit.words(d["body"], f"{w}.body", 180)
            for k in ("title", "body"):
                for lang, text in kit.each_word(d.get(k)):
                    for name in _PLACE.findall(text):
                        if name not in kit.screens("kNudgeValues"):
                            problems.append(f"{w}.{k}.{lang}: {{{name}}} is not something the nudge can say ({', '.join(kit.screens('kNudgeValues'))})")
    return problems


def check(doc) -> list[str]:
    return kit.layouts(doc, "nudge", _layout)
