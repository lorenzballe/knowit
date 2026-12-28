"""Holds the store listing (store/listing.md) to the stores' own limits, and
to the app as it is.

Each field is the text under its heading, in each language. App Store
Connect and the Play Console refuse a field over its limit, and the App
Store gives no weight to a keyword the name or subtitle already holds, so
those are caught here rather than at upload.

Then every number the listing says is held to the app's own, read from the
code, not written down here: how many subjects there are, how many cards a
day and how many of a free day's are chosen for the reader, the trial's
free days and the hours before their end a plan has to be cancelled, the
minutes a day, the languages, the cards in a path, the
levels of how sure, how many cards are drawn. Each Google Play description
has to say the first six, and that the cards are in English while they
are. A feature behind a switch that is off where it is set live
(remote/app.json) may not be named at all; neither may a lock screen,
which Android's widgets do not reach, nor a price, which the store says in
the reader's own money. Google Play's rules for the title and the short
description are held too: no price or ranking words, no call to press
anything, no emoji, no words in capitals.

German, Spanish, French and Portuguese are held to the same limits and
rules, every figure they say to one of the app's, and each has to say the
cards are in English.

store/plans.md, the two plans' names, descriptions and benefits, is held to
the same rules and to the limits of the fields it is pasted into.

Last, store/play_it_en.md, the page the Play Console is filled from, has to
carry every Google Play field word for word; and every store picture in
store/google-play/ and store/app-store/ has to be the size its store asks
for its device, without transparency, within its store's weight and count.

    python3 store/check_listing.py
"""
from __future__ import annotations

import json
import re
import sys
import unicodedata
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
LISTING = HERE / "listing.md"
PLAY_PAGE = HERE / "play_it_en.md"
PLANS = HERE / "plans.md"

# Heading (as written, before any parenthesis) to its limit, per language.
# What's New is held to Google Play's 500, the shorter of the two stores'.
_ENGLISH_HEADS = {"App name": 30, "Subtitle": 30, "Keywords": 100, "Promotional text": 170,
                  "Short description": 80, "Description": 4000, "What's New": 500}
# The languages besides English and Italian, by the name of their section.
OTHERS = {"deutsch": "de", "español": "es", "français": "fr", "português": "pt"}
LIMITS = {
    "en": dict(_ENGLISH_HEADS),
    "it": {"Nome dell'app": 30, "Sottotitolo": 30, "Parole chiave": 100, "Testo promozionale": 170,
           "Descrizione breve": 80, "Descrizione": 4000, "Novità": 500},
    **{lang: dict(_ENGLISH_HEADS) for lang in OTHERS.values()},
}
# The two plans, as each store takes them: App Store Connect a display name
# and a description for each plan, the Play Console a name and up to four
# benefits for the subscription.
PLAN_LIMITS = {"Yearly name": 30, "Monthly name": 30, "Plan description": 45, "Name": 55,
               **{f"Benefit {n}": 40 for n in range(1, 5)}}
NAME = {"en": ("App name", "Subtitle", "Keywords"), "it": ("Nome dell'app", "Sottotitolo", "Parole chiave"),
        **{lang: ("App name", "Subtitle", "Keywords") for lang in OTHERS.values()}}
# What Google Play shows: the title, the short description and the description.
PLAY = {"en": ("App name", "Short description", "Description"),
        "it": ("Nome dell'app", "Descrizione breve", "Descrizione"),
        **{lang: ("App name", "Short description", "Description") for lang in OTHERS.values()}}

WORDS = {
    "en": ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven",
           "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen", "twenty"],
    "it": ["zero", "uno", "due", "tre", "quattro", "cinque", "sei", "sette", "otto", "nove", "dieci", "undici",
           "dodici", "tredici", "quattordici", "quindici", "sedici", "diciassette", "diciotto", "diciannove", "venti"],
}


def number(word: str, lang: str) -> int | None:
    """[word] as a whole number, in figures or in [lang]'s words; None
    when it is no number ("a few", "the")."""
    w = word.strip().lower()
    if re.fullmatch(r"\d{1,3}([.,]\d{3})+|\d+", w):
        return int(re.sub(r"[.,]", "", w))
    if lang == "it" and w in ("un", "una"):
        return 1
    return WORDS[lang].index(w) if w in WORDS[lang] else None


def app_facts(root: Path = ROOT) -> dict[str, object]:
    """The numbers the listing may say, as the app's code has them."""
    def read(rel: str) -> str:
        return (root / rel).read_text(encoding="utf-8")

    def const(rel: str, name: str) -> int:
        return int(re.search(rf"const int {name} = (\d+);", read(rel)).group(1))

    order = re.search(r"const List<String> kTopicOrder = \[(.*?)\];", read("lib/data/topics.dart"), re.S).group(1)
    # Thinking is the app's own voice, not a subject (lib/data/topics.dart):
    # the app counts twenty, beside it.
    subjects = [k for k in re.findall(r"'([a-z_]+)'", order) if k != "thinking"]
    per_day = const("lib/data/pills_repository.dart", "kPillsPerDay")
    own_free = const("lib/data/daily.dart", "kOwnCardsFree")
    en = json.loads(read("lib/l10n/app_en.arb"))
    # The minutes a day as the app says them, on the home-screen widget's
    # foot ("Five cards, two minutes."): the welcome said them too until it
    # was redrawn in build 6.
    minutes = number(re.search(r"(\w+) minutes?", en["widgetFootPlain"], re.I).group(1), "en")
    levels = [int(v) for v in re.search(r"const List<int> kConfidenceLevels = \[([^\]]*)\]",
                                        read("lib/models/pill.dart")).group(1).split(",")]
    # How long before the free days end a plan has to be cancelled, as the
    # paywall says it beside its button.
    cancel = int(re.search(r"(\d+) hours before", en["paywallCancelBefore"]).group(1))
    cards = drawn = 0
    languages = set()
    for meta in (root / "tool/cards/bank").glob("*/*.json"):
        card = json.loads(meta.read_text(encoding="utf-8"))
        # A retired card is one no reader meets: not counted, whatever is
        # drawn on it.
        if card.get("disabled"):
            continue
        cards += 1
        languages.add(card.get("language", "en"))
        page = meta.with_suffix(".html")
        if page.exists() and "Kit.single()" in page.read_text(encoding="utf-8"):
            drawn += 1
    return {
        "subjects": len(subjects),
        "per_day": per_day,
        "own_free": own_free,
        "at_random": per_day - own_free,
        "trial_days": const("lib/sync/subscription.dart", "kTrialDays"),
        "cancel_hours": cancel,
        "minutes": minutes,
        "languages": len(list((root / "lib/l10n").glob("app_*.arb"))),
        "path_cards": const("lib/explore/blocks/core/paths_block.dart", "kPathLength"),
        "explore_cards": free_in_explore(root),
        "lessons": lessons(root),
        "sure": (min(levels), max(levels)),
        "score": per_day * 100,
        "cards": cards,
        "drawn": drawn,
        "card_languages": languages,
        "flags": {**live_flags(root), **live_shelves(root)},
    }


def free_in_explore(root: Path = ROOT) -> int:
    """How many cards a day Explore gives without Astute+, where that is set
    live: remote/app.json, or the app's own number where that says nothing."""
    declared = json.loads((root / "tool/remote/parts/app_knobs.json").read_text(encoding="utf-8"))["tunables"]
    live = json.loads((root / "remote/app.json").read_text(encoding="utf-8")).get("tunables") or {}
    return int(live.get("explore.freeCards", declared["explore.freeCards"]["default"]))


def lessons(root: Path = ROOT) -> int:
    """How many lessons every live course has; 0 when they differ, and then
    the listing may say no number."""
    courses = json.loads((root / "web/courses/courses.json").read_text(encoding="utf-8"))["courses"]
    counts = {sum(len(part.get("lessons", [])) for part in course.get("parts", [])) for course in courses}
    return counts.pop() if len(counts) == 1 else 0


def live_shelves(root: Path = ROOT) -> dict[str, bool]:
    """The shelves of Explore the listing has named, and whether a reader of
    today's build meets them: in remote/explore.json, and not handed over to
    another ("replacedBy"). The ten-card paths became the courses in December
    2026 and the short games went off, and the listing went on promising both;
    a subject's path, later that month, is what the word means now."""
    sections = json.loads((root / "remote/explore.json").read_text(encoding="utf-8"))["sections"]
    shown = {s.get("block") for s in sections if not s.get("replacedBy")}
    return {"explore.paths": bool(shown & {"path", "your-paths", "paths"}), "explore.games": "quick-games" in shown}


def live_flags(root: Path = ROOT) -> dict[str, bool]:
    """Each switch the app declares, and whether it is on for every reader
    where it is set live: remote/app.json, or the build's own value where
    that says nothing. A switch on only for some readers is not shipped to
    the ones reading the listing."""
    declared = json.loads((root / "tool/remote/parts/app_knobs.json").read_text(encoding="utf-8"))["flags"]
    live = (json.loads((root / "remote/app.json").read_text(encoding="utf-8")).get("flags") or {})
    out = {}
    for name, spec in declared.items():
        value = live.get(name, spec.get("default", False))
        if isinstance(value, dict):
            value = value.get("on", spec.get("default", False)) is True and not value.get("audience")
        out[name] = value is True
    return out


# What the listing may say, as patterns per language: the number each
# captures, and the fact it has to be. A pattern that captures a word that
# is no number ("a few minutes") says nothing.
CLAIMS = {
    "en": [
        (r"\b(\w+) subjects\b", "subjects"),
        (r"\bsubjects you (?:choose|pick), out of (\w+)\b", "subjects"),
        (r"\b(\w+) cards (?:a day|every morning|every day|each morning|each day)\b", "per_day"),
        (r"\b(?:gives you|you get) (\w+) cards\b", "per_day"),
        (r"\b(\w+) cards and you are done\b", "per_day"),
        (r"\b(\w+) cards:", "per_day"),
        (r"\ball (\w+) cards\b", "per_day"),
        (r"\b(\w+) more cards a day in Explore\b", "explore_cards"),
        (r"\b(\w+) chosen for you\b", "own_free"),
        (r"\b(\w+) at random\b", "at_random"),
        (r"\b(\w+) days free\b", "trial_days"),
        (r"\b(\w+)[- ]day free trial\b", "trial_days"),
        (r"\bfree for (\w+) days\b", "trial_days"),
        (r"\bcancel at least (\w+) hours before\b", "cancel_hours"),
        (r"\b(\w+) minutes?\b", "minutes"),
        (r"\b(\w+) languages\b", "languages"),
        (r"\b(\w+)-card paths?\b", "path_cards"),
        (r"\bpaths? of (\w+) cards\b", "path_cards"),
        (r"\b(\w+) lessons\b", "lessons"),
        (r"\bscore out of (\d+)\b", "score"),
    ],
    "it": [
        (r"\b(\w+) materie\b", "subjects"),
        (r"\bmaterie che scegli(?: tu)?, tra (\w+)\b", "subjects"),
        (r"(?<!altre )\b(\w+) carte (?:al giorno|ogni mattina|ogni giorno)\b", "per_day"),
        (r"\baltre (\w+) carte al giorno in Esplora\b", "explore_cards"),
        (r"\b(?:ti dà|hai) (\w+) carte\b", "per_day"),
        (r"\b(\w+) carte e per oggi\b", "per_day"),
        (r"\bogni giorno: (\w+) carte\b", "per_day"),
        (r"\btutte e (\w+) le carte\b", "per_day"),
        (r"\b(\w+) scelte per te\b", "own_free"),
        (r"\b(\w+) a caso\b", "at_random"),
        (r"\b(\w+) giorni gratis\b", "trial_days"),
        (r"\bprova gratuita di (\w+) giorni\b", "trial_days"),
        (r"\bdisdici almeno (\w+) ore prima\b", "cancel_hours"),
        (r"\b(\w+) minuti\b", "minutes"),
        (r"(?<!altre )\b(\w+) lingue\b", "languages"),
        (r"\baltre (\w+) lingue\b", "languages-1"),
        (r"\bpercorsi da (\w+) carte\b", "path_cards"),
        (r"\bpunteggio su (\d+)\b", "score"),
        (r"\b(\w+) lezioni\b", "lessons"),
    ],
}
# Said with "more than": a floor the app has to reach.
FLOORS = {
    "en": [(r"\bmore than ([\d,.]+) cards are drawn\b", "drawn"), (r"\bmore than ([\d,.]+) cards(?! are drawn)\b", "cards")],
    "it": [(r"\bpiù di ([\d,.]+) carte sono disegnate\b", "drawn"), (r"\bpiù di ([\d,.]+) carte(?! sono disegnate)\b", "cards")],
}
SURE = {"en": r"\bfrom (\d+)% to (\d+)%", "it": r"\bdal (\d+)% al (\d+)%"}
# What each Google Play description has to say.
REQUIRED = ("subjects", "per_day", "own_free", "at_random", "explore_cards", "trial_days", "cancel_hours", "minutes")
IN_ENGLISH = {"en": r"\bcards are in English\b", "it": r"\bcarte[^.]{0,20}\bsono in inglese\b",
              "de": r"\bKarten sind[^.]{0,20}\bauf Englisch\b", "es": r"\bcartas[^.]{0,20}\bestán en inglés\b",
              "fr": r"\bcartes sont en anglais\b", "pt": r"\bcartas[^.]{0,20}\bestão em inglês\b"}

# The words that name a feature behind each switch.
FEATURES = {
    "listen": {"en": [r"\blisten", r"\bread aloud\b", r"\baudio\b"], "it": [r"\bascolt", r"\bad alta voce\b", r"\baudio\b"],
               "de": [r"\b(?:an|zu)?h(?:ö|oe)r", r"\bvorgelesen\b", r"\baudio\b"], "es": [r"\bescuch", r"\ben voz alta\b", r"\baudio\b"],
               "fr": [r"\b(?:é|e)cout", r"\b(?:à|a) voix haute\b", r"\baudio\b"], "pt": [r"\bouv[ei]", r"\bem voz alta\b", r"\b(?:á|a)udio\b"]},
    "bookAudio": {"en": [r"\baudio ?books?\b", r"\bbooks?\b[^.]{0,40}\b(?:read aloud|listen|audio)"],
                  "it": [r"\baudiolibr", r"\blibr[oi]\b[^.]{0,40}\b(?:ad alta voce|ascolt|audio)"],
                  "de": [r"\bh(?:ö|oe)rb(?:u|ü)ch"], "es": [r"\baudiolibro"], "fr": [r"\blivres? audio\b"], "pt": [r"\baudiolivro"]},
    "invite": {"en": [r"\binvit(?:e|ation)"], "it": [r"\binvit[ao]\b", r"\binvita un amico\b"],
               "de": [r"\beinlad"], "es": [r"\binvit"], "fr": [r"\binvit"], "pt": [r"\bconvid"]},
    "share.challenge": {"en": [r"\bchallenge a friend\b"], "it": [r"\bsfid(?:a|are) un amico\b"],
                        "de": [r"\bFreund herauszufordern\b"], "es": [r"\bretar a un amigo\b"],
                        "fr": [r"\bd(?:é|e)fier un ami\b"], "pt": [r"\bdesafiar um amigo\b"]},
    "explore.paths": {"en": [r"\bpaths?\b"], "it": [r"\bpercors[oi]\b"], "de": [r"\bpfade?n?\b", r"\bweg(?:es?)?\b"],
                      "es": [r"\brutas?\b", r"\bcaminos?\b"], "fr": [r"\bparcours\b", r"\bchemins?\b"],
                      "pt": [r"\bpercursos?\b", r"\bcaminhos?\b"]},
    "explore.games": {"en": [r"\bshort (?:challenges|games)\b"], "it": [r"\b(?:sfide|giochi) brevi\b"],
                      "de": [r"\bkurzen? (?:übungen|herausforderungen|spiele)\b"],
                      "es": [r"\b(?:desafíos|retos|juegos) (?:breves|cortos)\b"],
                      "fr": [r"\bcourts (?:défis|jeux)\b"], "pt": [r"\b(?:desafios|jogos) curtos\b"]},
    "cardAi": {"en": [r"\bassistant\b", r"\bcoach\b"], "it": [r"\bassistente\b", r"\bcoach\b"],
               **{lang: [r"\bassist", r"\bcoach\b"] for lang in ("de", "es", "fr", "pt")}},
}
LOCK_SCREEN = {"en": r"\block ?screen\b", "it": r"\bschermata di blocco\b", "de": r"\bsperrbildschirm",
               "es": r"\bpantalla de bloqueo\b", "fr": r"\b(?:é|e)cran de verrouillage\b", "pt": r"\b(?:ecr(?:ã|a)|tela) de bloqueio\b"}
PRICE = r"[€$£]\s?\d|\d\s?[€$£]|\bEUR\b|\bUSD\b"
# Google Play's metadata rules, for the title and the short description.
PLAY_WORDS = {
    "en": r"\b(?:free|best|top|#1|number one|download|install|sale|discount|no ads)\b",
    "it": r"\b(?:gratis|gratuit\w*|migliore|miglior|top|#1|scarica|installa|sconto|offerta|senza pubblicità)\b",
    "de": r"\b(?:gratis|kostenlos|beste[nrs]?|top|#1|nummer eins|herunterladen|installieren|rabatt|angebot|ohne werbung)\b",
    "es": r"\b(?:gratis|gratuit\w*|mejor|top|#1|descarga\w*|instala\w*|descuento|oferta|sin anuncios)\b",
    "fr": r"\b(?:gratuit\w*|meilleur\w*|top|#1|t(?:é|e)l(?:é|e)charge\w*|installe\w*|promo\w*|r(?:é|e)duction|sans pub\w*)\b",
    "pt": r"\b(?:gr(?:á|a)tis|gratuit\w*|melhor|top|#1|descarrega\w*|baixa\w*|instala\w*|desconto|oferta|sem an(?:ú|u)ncios)\b",
}


def fields(text: str) -> dict[str, dict[str, str]]:
    """{language: {heading: text}} from the listing's sections."""
    out: dict[str, dict[str, str]] = {}
    for part in re.split(r"^## ", text, flags=re.M)[1:]:
        title, _, body = part.partition("\n")
        name = title.strip().lower()
        lang = "en" if name.startswith("english") else "it" if name.startswith("italiano") else OTHERS.get(name.split()[0] if name else "")
        if not lang:
            continue
        for sub in re.split(r"^### ", body, flags=re.M)[1:]:
            head, _, value = sub.partition("\n")
            head = head.split(" (")[0].strip()
            out.setdefault(lang, {})[head] = value.strip()
    return out


def limits(all_fields: dict[str, dict[str, str]]) -> list[str]:
    found = []
    for lang, caps in LIMITS.items():
        got = all_fields.get(lang, {})
        for head, limit in caps.items():
            value = got.get(head)
            if value is None:
                found.append(f"[{lang}] {head}: missing")
            elif len(value) > limit:
                found.append(f"[{lang}] {head}: {len(value)} characters, the limit is {limit}")
        name, subtitle, keywords = (got.get(h, "") for h in NAME[lang])
        words = keywords.split(",")
        if any(w != w.strip() or not w for w in words):
            found.append(f"[{lang}] keywords: one is empty or has spaces round it")
        if len(set(words)) != len(words):
            found.append(f"[{lang}] keywords: a keyword is there twice")
        said = set(re.findall(r"\w+", (name + " " + subtitle).lower()))
        repeated = [w for w in words if w.lower() in said]
        if repeated:
            found.append(f"[{lang}] keywords already in the name or subtitle: {', '.join(repeated)}")
    return found


def numbers(all_fields: dict[str, dict[str, str]], facts: dict[str, object]) -> list[str]:
    """Every number said held to the app's, and what each Google Play
    description has to say."""
    found = others(all_fields, facts)
    for lang, got in all_fields.items():
        if lang not in CLAIMS:
            continue
        for head, text in got.items():
            said = set()
            for pattern, fact in CLAIMS[lang]:
                for m in re.finditer(pattern, text, re.I):
                    value = number(m.group(1), lang)
                    if value is None:
                        continue
                    key = fact.removesuffix("-1")
                    want = facts[key] - (1 if fact.endswith("-1") else 0)
                    said.add(key)
                    if value != want:
                        found.append(f"[{lang}] {head}: \"{m.group(0)}\" says {value}, the app has {want} ({key})")
            for pattern, fact in FLOORS[lang]:
                for m in re.finditer(pattern, text, re.I):
                    value = number(m.group(1), lang)
                    if value is not None and value > facts[fact]:
                        found.append(f"[{lang}] {head}: \"{m.group(0)}\", the bank has {facts[fact]} ({fact})")
            for m in re.finditer(SURE[lang], text, re.I):
                if (int(m.group(1)), int(m.group(2))) != facts["sure"]:
                    found.append(f"[{lang}] {head}: \"{m.group(0)}\", the app asks from {facts['sure'][0]}% to {facts['sure'][1]}%")
            if head == PLAY[lang][2]:
                missing = [k for k in REQUIRED if k not in said]
                if missing:
                    found.append(f"[{lang}] {head}: does not say the app's {', '.join(missing)}")
                if facts["card_languages"] - {lang} and not re.search(IN_ENGLISH[lang], text, re.I):
                    found.append(f"[{lang}] {head}: does not say the cards are in English")
    return found


def others(all_fields: dict[str, dict[str, str]], facts: dict[str, object]) -> list[str]:
    """German, Spanish, French and Portuguese, held more simply than English
    and Italian: every figure they say is one the app has (or a floor under
    how many cards are drawn), the trial's days are said, and so are the
    cards' English."""
    found = []
    lo, hi = facts["sure"]
    allowed = {facts[k] for k in ("subjects", "per_day", "own_free", "at_random", "explore_cards", "trial_days",
                                  "cancel_hours", "minutes", "languages", "path_cards", "score")}
    allowed |= {facts["languages"] - 1, *range(lo, hi + 1, 10)}
    for lang, got in all_fields.items():
        if lang in CLAIMS:
            continue
        for head, text in got.items():
            bare = re.sub(r"https?://\S+", "", text)
            for m in re.finditer(r"(?<![\w.,])(\d[\d.,]*\d|\d)(?![\w.,]?\d)", bare):
                value = number(m.group(1), "en")
                if value is None or value in allowed:
                    continue
                if value % 100 == 0 and value <= facts["drawn"]:
                    continue
                found.append(f"[{lang}] {head}: \"{m.group(0)}\" is no number the app has")
            if head == PLAY[lang][2]:
                if not re.search(rf"\b{facts['trial_days']}\b", text):
                    found.append(f"[{lang}] {head}: does not say the trial's {facts['trial_days']} days")
                if facts["card_languages"] - {lang} and not re.search(IN_ENGLISH[lang], text, re.I):
                    found.append(f"[{lang}] {head}: does not say the cards are in English")
    return found


def features(all_fields: dict[str, dict[str, str]], facts: dict[str, object]) -> list[str]:
    """No switch that is off named, no lock screen, no price."""
    found = []
    off = [name for name, on in facts["flags"].items() if not on]
    for lang, got in all_fields.items():
        for head, text in got.items():
            for name in off:
                for pattern in FEATURES.get(name, {}).get(lang, []):
                    m = re.search(pattern, text, re.I)
                    if m:
                        found.append(f"[{lang}] {head}: \"{m.group(0)}\" names {name}, which is off for readers")
            if head in PLAY.get(lang, ()) and re.search(LOCK_SCREEN.get(lang, r"(?!)"), text, re.I):
                found.append(f"[{lang}] {head}: Android's widgets are on the home screen, not the lock screen")
            m = re.search(PRICE, text)
            if m:
                found.append(f"[{lang}] {head}: \"{m.group(0)}\": the store says the price, in the reader's money")
    return found


def play_rules(all_fields: dict[str, dict[str, str]]) -> list[str]:
    """Google Play's metadata rules for the title and the short description."""
    found = []
    for lang, (title, short, _) in PLAY.items():
        got = all_fields.get(lang, {})
        for head in (title, short):
            text = got.get(head, "")
            m = re.search(PLAY_WORDS[lang], text, re.I)
            if m:
                found.append(f"[{lang}] {head}: \"{m.group(0)}\" is a word Google Play refuses here")
            if any(unicodedata.category(c) == "So" for c in text):
                found.append(f"[{lang}] {head}: no emoji or symbols here")
            caps = [w for w in re.findall(r"[^\W\d_]{3,}", text) if w.isupper()]
            if caps:
                found.append(f"[{lang}] {head}: no words in capitals ({', '.join(caps)})")
    return found


def play_page(all_fields: dict[str, dict[str, str]], page: str) -> list[str]:
    """Every Google Play field, word for word, on the page it is copied from."""
    found = []
    for lang, heads in PLAY.items():
        if lang not in ("en", "it"):
            continue
        for head in heads:
            value = all_fields.get(lang, {}).get(head)
            if value and value not in page:
                found.append(f"store/play_it_en.md: [{lang}] {head} is not the listing's, word for word")
    return found


def plans(text: str, facts: dict[str, object]) -> list[str]:
    """The two plans' words, in every language of the listing."""
    found = []
    all_fields = fields(text)
    for lang in LIMITS:
        got = all_fields.get(lang, {})
        for head, limit in PLAN_LIMITS.items():
            value = got.get(head)
            if not value:
                found.append(f"[{lang}] {head}: missing")
            elif len(value) > limit:
                found.append(f"[{lang}] {head}: {len(value)} characters, the limit is {limit}")
            elif "\n" in value:
                found.append(f"[{lang}] {head}: more than one line")
    return [f"store/plans.md: {p}" for p in found + features(all_fields, facts)]


def problems(text: str, facts: dict[str, object] | None = None, page: str | None = None) -> list[str]:
    facts = facts or app_facts()
    all_fields = fields(text)
    found = limits(all_fields) + numbers(all_fields, facts) + features(all_fields, facts) + play_rules(all_fields)
    if page is not None:
        found += play_page(all_fields, page)
    return found


# Each store's pictures: the folder, the sizes the store takes there, and how
# many it shows (Google Play: two to eight a device; the App Store: one to
# ten). Google Play takes JPEG or 24-bit PNG with no transparency, at most
# 8 MB; the App Store takes the same, and these sizes exactly.
SHOTS = {
    ("google-play", "phone"): ({(1080, 1920)}, 2, 8),
    ("google-play", "tablet-7"): ({(1080, 1920)}, 2, 8),
    ("google-play", "tablet-10"): ({(1440, 2560)}, 2, 8),
    ("app-store", "iphone-6.9"): ({(1320, 2868), (1290, 2796), (1260, 2736)}, 1, 10),
    ("app-store", "iphone-6.5"): ({(1242, 2688), (1284, 2778)}, 1, 10),
    ("app-store", "ipad-13"): ({(2064, 2752), (2048, 2732)}, 1, 10),
}
SINGLE = {"feature-graphic": (1024, 500), "icon-512": (512, 512)}
MAX_BYTES = 8 * 1024 * 1024


def images(root: Path = HERE) -> list[str]:
    """Every store picture the size its store asks for, opaque, light
    enough, as many as the store shows, and the same set in every
    language."""
    from PIL import Image

    found = []
    seen: dict[tuple[str, str], set[str]] = {}
    for (store, device), (sizes, least, most) in SHOTS.items():
        for folder in sorted((root / store).glob(f"*/{device}")):
            files = sorted(p for p in folder.iterdir() if p.suffix.lower() in (".png", ".jpg", ".jpeg"))
            where = folder.relative_to(root)
            if not least <= len(files) <= most:
                found.append(f"{where}: {len(files)} pictures, the store takes {least} to {most}")
            names = {p.name for p in files}
            if seen.setdefault((store, device), names) != names:
                found.append(f"{where}: not the same pictures as the other languages")
            for p in files:
                found += picture(p, sizes, root)
    for store in ("google-play", "app-store"):
        if not (root / store).exists():
            found.append(f"{store}: no pictures")
    for lang in sorted(p for p in (root / "google-play").glob("*") if p.is_dir()):
        graphics = list(lang.glob("feature-graphic.*"))
        if not graphics:
            found.append(f"{lang.relative_to(root)}: no feature graphic")
        for p in graphics:
            found += picture(p, {SINGLE["feature-graphic"]}, root)
    icons = list((root / "google-play").glob("icon-512.*"))
    if not icons:
        found.append("google-play: no 512 by 512 icon")
    for p in icons:
        found += picture(p, {SINGLE["icon-512"]}, root, alpha=True)
    return found


def picture(path: Path, sizes: set[tuple[int, int]], root: Path, alpha: bool = False) -> list[str]:
    from PIL import Image

    with Image.open(path) as im:
        size, mode = im.size, im.mode
    where = path.relative_to(root)
    found = []
    if size not in sizes:
        found.append(f"{where}: {size[0]} by {size[1]}, the store takes {' or '.join(f'{w} by {h}' for w, h in sorted(sizes))}")
    if not alpha and mode not in ("RGB", "L"):
        found.append(f"{where}: {mode}, the store takes no transparency")
    if path.stat().st_size > MAX_BYTES:
        found.append(f"{where}: {path.stat().st_size // 1024} kB, over 8 MB")
    return found


def main() -> int:
    text = LISTING.read_text(encoding="utf-8")
    facts = app_facts()
    found = problems(text, facts, PLAY_PAGE.read_text(encoding="utf-8") if PLAY_PAGE.exists() else "")
    found += plans(PLANS.read_text(encoding="utf-8"), facts)
    found += images()
    for p in found:
        print(p)
    if not found:
        for lang, f in fields(text).items():
            print(lang, ", ".join(f"{h} {len(v)}" for h, v in f.items()))
        print(f"the app: {facts['subjects']} subjects, {facts['per_day']} cards a day ({facts['own_free']} chosen on the "
              f"free plan), {facts['trial_days']} days free, {facts['minutes']} minutes, {facts['languages']} languages, "
              f"{facts['cards']} cards ({facts['drawn']} drawn); off: "
              f"{', '.join(n for n, on in facts['flags'].items() if not on) or 'nothing'}")
        print("store listing: within the limits, and every number the app's own")
        print("the plans' words: within the limits, in", len(LIMITS), "languages")
        count = sum(1 for p in HERE.glob("*-*/**/*") if p.suffix in (".jpg", ".png"))
        print(f"store pictures: {count}, each the size its store asks for")
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main())
