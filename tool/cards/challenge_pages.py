"""A page on the site for every card, for a reader to send a friend.

A card leaves the app as a line and a link (lib/widgets/share_sheet.dart):
its question, and where to answer it. The link opens one of these. The
friend, with or without the app, meets the card itself under a line saying a
friend sent it, and over the way to get the app:

- a card with a page is played there, its drawing and all, in the browser;
- a card in words is drawn on the page in its subject's colour: the question,
  its options to pick from when it has them, and the answer behind a tap —
  the answer, what to keep, and where it comes from. The friend thinks
  first; the answer is never in the chat.

A link's preview in a chat is the card's question over a picture: the front
of its drawing, or for a card in words its subject's picture
(tool/cards/og_images.py).

As a post's link does, the link opens the app on a phone that has it: the
site vouches for the app (site/.well-known/), and on an iPhone browsing the
page Safari's own banner offers the app, Open where it is installed, Get where
it is not (apple-itunes-app, its argument the card's link). The link is
short, astutetheapp.com/c/<id>; the site serves it from c/<id>.html.

The card's words are the card's, in English, as the app shows them; the
page's own (who sent it, the buttons, the way to the app) are in English and
in Italian, the reader's shown as on every page of the site that holds both
(tool/site/chrome.py, lang_script).

Written when the site is put together (.github/workflows/deploy.yml), from the
bank as it is published, into <site>/c/<id>.html; the card pages already sit
at <site>/cards/pages/, and the kit they load is copied beside them.

    python3 tool/cards/challenge_pages.py _site
"""
from __future__ import annotations

import hashlib
import html
import json
import re
import sys
from pathlib import Path

# Where the app can be had, said as every page of the site says it: the
# stores live, from tool/site/chrome.py, so one switch there reaches these
# pages too. Until the App Store listing is live (APP_STORE_OPEN), Google
# Play is the button and the App Store's is marked as coming and leads to the
# list for the iPhone (/get#notify), so that no friend is sent to the store's
# empty page.
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "site"))
import chrome  # noqa: E402
from chrome import APP_STORE_OPEN, where  # noqa: E402

SITE = "https://astutetheapp.com"
APP_STORE = "https://apps.apple.com/app/id6806852300"
GOOGLE_PLAY = "https://play.google.com/store/apps/details?id=com.astuto.app"

# The subjects' colours, as the app draws them (lib/data/topics.dart).
COLOURS = {
    "economics": "#FFE600", "sport": "#A6FF00", "nature": "#00D451", "science": "#00E5A0",
    "maths": "#0E9A70", "language": "#00D9D9", "technology": "#00A6FF", "space": "#2B5CFF",
    "philosophy": "#4C6FFF", "cinema": "#6E3AFF", "psychology": "#9B5CFF", "music": "#C13AFF",
    "weird_facts": "#E040FB", "art": "#FF00A8", "pop_culture": "#FF3D7F", "human_body": "#FF2D5F",
    "medicine": "#FF3B30", "food": "#FF7A1A", "history": "#FFB000", "life": "#FFC49B",
    "thinking": "#F2F1EC",
}

# A card's `topic` is its subject's key (tool/cards/bank/<topic>/).
NAMES = {"weird_facts": "Weird facts", "pop_culture": "Pop culture", "human_body": "Human body"}


def two(en: str, it: str) -> str:
    """One of the page's own lines in English and in Italian, the reader's
    shown (the card's own words are the card's, in English)."""
    return f'<span class="l-en">{en}</span><span class="l-it" lang="it">{it}</span>'


def subject_name(topic: str) -> str:
    return NAMES.get(topic, topic.replace("_", " ").capitalize())


def _subjects_it() -> dict[str, str]:
    """The subjects' names in Italian, as the app says them (subjectName)."""
    arb = Path(__file__).resolve().parents[2] / "lib" / "l10n" / "app_it.arb"
    return dict(re.findall(r"(\w+)\{([^{}]+)\}", json.loads(arb.read_text(encoding="utf-8"))["subjectName"]))


SUBJECTS_IT = _subjects_it()


def subject_label(topic: str) -> str:
    """The card's subject over its question, in the reader's language, as
    the app labels a card."""
    en = subject_name(topic)
    return two(_e(en.upper()), _e(SUBJECTS_IT.get(topic, en).upper()))


def _luminance(hex_colour: str) -> float:
    def lin(c: float) -> float:
        return c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4
    h = hex_colour.lstrip("#")
    r, g, b = (int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))
    return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b)


def ink_of(hex_colour: str) -> str:
    """The words' colour on a subject's colour, as the app picks it (inkOn)."""
    return "#10100C" if _luminance(hex_colour) > 0.34 else "#FFFFFF"


CSS = """html[data-lang="it"] .l-en,html:not([data-lang="it"]) .l-it{display:none!important}
@font-face{font-family:Figtree;src:url(/assets/fonts/figtree-latin.woff2) format("woff2");font-weight:300 900;font-display:swap}
@font-face{font-family:Fraunces;src:url(/assets/fonts/fraunces-latin.woff2) format("woff2");font-weight:300 900;font-display:swap}
*{box-sizing:border-box}
html,body{margin:0;background:#0c0c0e;color:#f4f2ec;font-family:Figtree,system-ui,sans-serif;-webkit-font-smoothing:antialiased}
body{min-height:100vh;min-height:100dvh;display:flex;flex-direction:column;align-items:center;
  background:radial-gradient(90% 70% at 15% 0%,color-mix(in srgb,var(--c) 26%,transparent),transparent 65%),
    radial-gradient(70% 60% at 100% 100%,color-mix(in srgb,var(--c) 12%,transparent),transparent 70%),#0c0c0e;
  padding:max(16px,env(safe-area-inset-top)) 16px max(24px,env(safe-area-inset-bottom))}
header{width:100%;max-width:440px;display:flex;align-items:center;justify-content:space-between;margin-bottom:14px}
.brand{display:flex;align-items:center;gap:9px;color:inherit;text-decoration:none;font:700 19px/1 Fraunces,Georgia,serif;letter-spacing:-.02em}
.brand img{border-radius:8px}
.from{display:inline-flex;align-items:center;gap:8px;font-size:13px;color:rgba(244,242,236,.7)}
.from::before{content:"";width:7px;height:7px;border-radius:50%;background:var(--c);box-shadow:0 0 0 4px color-mix(in srgb,var(--c) 22%,transparent)}
.stage{width:100%;max-width:440px;display:flex;flex-direction:column;gap:14px}
.card{width:100%;border-radius:30px;overflow:hidden;background:var(--c);color:var(--ink);
  box-shadow:inset 0 1px 0 rgba(255,255,255,.25),0 30px 80px -30px color-mix(in srgb,var(--c) 70%,transparent);animation:rise .6s cubic-bezier(.2,.7,.1,1) both}
@keyframes rise{from{opacity:0;transform:translateY(14px) scale(.985)}}
.card.drawn{aspect-ratio:390/700}
.card.drawn iframe{width:100%;height:100%;border:0;display:block}
.card.words{padding:26px 24px 24px;min-height:min(520px,66vh);display:flex;flex-direction:column}
.subject{font-size:11.5px;font-weight:750;letter-spacing:.14em;opacity:.7}
.q{font:600 clamp(25px,7vw,32px)/1.12 Fraunces,Georgia,serif;letter-spacing:-.02em;margin:14px 0 22px;text-wrap:balance}
.choices{display:flex;flex-direction:column;gap:9px;margin-top:auto}
.choices button,.reveal{all:unset;cursor:pointer;display:block;padding:15px 17px;border-radius:16px;font-size:16px;font-weight:650;line-height:1.3;
  background:color-mix(in srgb,var(--ink) 11%,transparent);border:1.5px solid transparent;transition:background .2s,border-color .2s,opacity .2s,transform .2s}
.choices button:hover:not(:disabled){background:color-mix(in srgb,var(--ink) 18%,transparent);transform:translateX(3px)}
.reveal{text-align:center;margin-top:auto;background:var(--ink);color:var(--c)}
.reveal:hover{transform:translateY(-2px)}
.choices button.right{border-color:var(--ink);background:color-mix(in srgb,var(--ink) 20%,transparent)}
.choices button.wrong{opacity:.55;text-decoration:line-through}
.choices button:disabled{cursor:default}
.beside{display:flex;flex-direction:column}
.wait{display:none}
.answer{border-radius:30px;padding:24px 24px 22px;color:#f4f2ec;
  background:radial-gradient(120% 70% at 0% 0%,color-mix(in srgb,var(--c) 24%,transparent),transparent 60%),color-mix(in srgb,var(--c) 6%,#17171a);
  box-shadow:inset 0 0 0 1px color-mix(in srgb,var(--c) 30%,transparent);animation:in .45s cubic-bezier(.2,.7,.1,1)}
.answer[hidden]{display:none}
@keyframes in{from{opacity:0;transform:translateY(10px)}to{opacity:1;transform:none}}
.verdict{font:700 22px/1.2 Fraunces,Georgia,serif;margin:0 0 10px;color:var(--c)}
.a{font-size:16.5px;line-height:1.55;margin:0}
.steps{margin:12px 0 0;padding-left:20px;font-size:15px;line-height:1.5}
.other{font-size:15px;line-height:1.5;margin:12px 0 0}
.keep{margin-top:18px;padding:14px 16px;border-radius:16px;background:rgba(244,242,236,.06);border-left:3px solid var(--c)}
.keep span{display:block;font-size:10.5px;font-weight:750;letter-spacing:.14em;color:var(--c);margin-bottom:6px}
.keep p{margin:0;font-size:15.5px;font-weight:650;line-height:1.4}
.src{font-size:12.5px;opacity:.6;margin:14px 0 0;line-height:1.4}
.play{display:none}
.more{width:100%;max-width:440px;text-align:center;margin-top:26px}
.more h2{font:600 22px/1.2 Fraunces,Georgia,serif;letter-spacing:-.02em;margin:0 0 6px}
.more p{margin:0 0 16px;opacity:.7;font-size:14px;line-height:1.45}
.stores{display:flex;gap:10px;justify-content:center;flex-wrap:wrap}
.stores a{display:inline-flex;align-items:center;justify-content:center;height:46px;padding:0 18px;border-radius:14px;
  background:#f4f2ec;color:#0c0c0e;font-weight:700;font-size:15px;text-decoration:none;transition:transform .2s}
.stores a:hover{transform:translateY(-2px)}
.stores a.alt{background:transparent;color:#f4f2ec;border:1px solid rgba(244,242,236,.25)}
.stores a .soon{margin-left:8px;padding:3px 7px;border-radius:999px;background:#f4f2ec;color:#0c0c0e;font-size:9.5px;font-weight:750;letter-spacing:.08em;text-transform:uppercase}
.hint{font-size:14.5px;line-height:1.45;opacity:.8;margin:auto 0 14px}
.hint+.reveal,.hint+.guess{margin-top:0}
.guess{margin-top:auto;display:flex;gap:8px;align-items:center;flex-wrap:wrap}
.guess input{all:unset;flex:1 1 120px;min-width:0;padding:14px 16px;border-radius:16px;font-size:17px;font-weight:650;background:color-mix(in srgb,var(--ink) 11%,transparent);color:var(--ink)}
.guess input::placeholder{color:var(--ink);opacity:.55}
.guess .unit{font-size:14px;font-weight:650;opacity:.75}
.guess button{all:unset;cursor:pointer;padding:14px 18px;border-radius:16px;font-size:16px;font-weight:700;background:var(--ink);color:var(--c)}
.guess.done{opacity:.6;pointer-events:none}
.choices button.side{border-color:var(--ink);background:color-mix(in srgb,var(--ink) 20%,transparent)}
.choices button.other-side{opacity:.6}
/* A wide screen holds the whole card in one view: the card on the left, the
   answer opening beside it, the way to the app in a line below. */
@media (min-width:900px) and (min-height:540px){
  body{height:100vh;height:100dvh;display:grid;grid-template-rows:auto minmax(0,1fr) auto;justify-items:center;padding:22px 40px 24px;row-gap:20px}
  header,.stage,.more{max-width:1120px;margin:0}
  .from{font-size:14px}
  .stage{display:grid;grid-template-columns:minmax(0,1fr) minmax(0,1fr);gap:28px;min-height:0;height:100%}
  .card.words{height:100%;min-height:0;padding:36px 36px 32px;overflow:auto}
  .q{font-size:clamp(24px,min(3.1vw,5.4vh),42px);margin:18px 0 26px}
  .beside{min-height:0;height:100%}
  .wait{display:flex;flex-direction:column;justify-content:center;height:100%;border-radius:30px;padding:40px;
    border:1.5px dashed color-mix(in srgb,var(--c) 35%,transparent);background:color-mix(in srgb,var(--c) 4%,transparent)}
  .wt{margin:0;font:600 34px/1.1 Fraunces,Georgia,serif;letter-spacing:-.02em}
  .ws{margin:10px 0 28px;color:rgba(244,242,236,.6);font-size:16px}
  .wait i{display:block;height:12px;border-radius:6px;margin-top:12px;background:linear-gradient(90deg,rgba(244,242,236,.06),color-mix(in srgb,var(--c) 22%,transparent),rgba(244,242,236,.06));background-size:200% 100%;animation:shine 2.4s linear infinite}
  .wait i:nth-of-type(2){width:86%}.wait i:nth-of-type(3){width:62%}
  @keyframes shine{to{background-position:-200% 0}}
  .answer{height:100%;overflow:auto;padding:36px 36px 30px;display:flex;flex-direction:column}
  .a{font-size:18px}
  .verdict{font-size:28px}
  .src{margin-top:auto;padding-top:16px}
  .stage.drawn{grid-template-columns:auto minmax(280px,400px);justify-content:center;gap:56px}
  .card.drawn{height:100%;width:auto;max-width:none}
  .play{display:flex;justify-content:center}
  .eyebrow{margin:0 0 14px;font-size:12px;font-weight:750;letter-spacing:.16em;text-transform:uppercase;color:var(--c)}
  .lead{margin:0;font:600 30px/1.18 Fraunces,Georgia,serif;letter-spacing:-.02em;text-wrap:balance}
  .more{display:grid;grid-template-columns:1fr auto;align-items:center;column-gap:24px;text-align:left;padding-top:18px;border-top:1px solid rgba(244,242,236,.1)}
  .more h2{font-size:20px;margin:0 0 2px}
  .more p{margin:0}
  .stores{grid-row:1/3;grid-column:2}
}
@media (prefers-reduced-motion:reduce){.card,.answer,.wait i{animation:none}}
"""

HEAD = """<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
{lang}
<title>{title} · Astute</title>
<meta name="description" content="A card from Astute, sent by a friend. Five like it every morning.">
<meta name="robots" content="noindex">
<meta name="theme-color" content="#0c0c0e">
<meta name="color-scheme" content="dark">
<meta property="og:type" content="website">
<meta property="og:site_name" content="Astute">
<meta property="og:title" content="{title}">
<meta property="og:description" content="{teaser}">
<meta property="og:url" content="{url}">
<meta name="apple-itunes-app" content="app-id=6806852300, app-argument={url}">
<link rel="canonical" href="{url}">
<meta property="og:image" content="{image}">
<meta name="twitter:card" content="summary_large_image">
<link rel="icon" type="image/png" sizes="64x64" href="/favicon.png">
<link rel="apple-touch-icon" href="/apple-touch-icon.png">
<link rel="stylesheet" href="/c/card.css?v={v}">
<style>:root{{--c:{colour};--ink:{ink}}}</style>
</head>
<body>
<header>
  <a class="brand" href="/?ref=challenge"><img src="/assets/icon.webp" width="28" height="28" alt="">Astute</a>
  <span class="from"><span class="l-en">A friend sent you this card</span><span class="l-it" lang="it">Un amico ti ha mandato questa carta</span></span>
</header>
"""

FOOT = """<section class="more">
  <h2><span class="l-en">Five cards like this, every morning.</span><span class="l-it" lang="it">Cinque carte così, ogni mattina.</span></h2>
  <p><span class="l-en">Questions with a why, drawn to be played. {where}.</span><span class="l-it" lang="it">Domande con il perché, disegnate per essere giocate. {where_it}.</span></p>
  <div class="stores">
    {stores}
  </div>
</section>
{script}</body>
</html>
"""

DRAWN = """<main class="card drawn">
  <iframe src="/cards/{page}" title="{title}" loading="eager" allow="autoplay"></iframe>
</main>
<aside class="beside play">
  <p class="eyebrow"><span class="l-en">Play it here</span><span class="l-it" lang="it">Giocala qui</span></p>
  <p class="lead"><span class="l-en">Answer on the card, say how sure you are, and it turns over to show you why.</span><span class="l-it" lang="it">Rispondi sulla carta, di’ quanto sei sicuro, e si gira per mostrarti il perché.</span></p>
</aside>
"""

# Picks an option, or shows the answer: the friend has thought first.
# Picks an option, takes a side, or shows the answer: the friend has thought first.
SCRIPT = """(function () {
  var it = document.documentElement.dataset.lang === 'it';
  var W = it
    ? { both: 'Le due parti, allora.', right: 'Giusta.', wrong: 'Non proprio.', spot: 'Esatto.', close: 'Ci sei quasi: hai sbagliato di ', off: 'Hai sbagliato di ', end: '.', guess: 'La tua stima' }
    : { both: 'Both sides, then.', right: 'Right.', wrong: 'Not quite.', spot: 'Spot on.', close: 'Close enough: ', off: 'You were ', end: ' off.', guess: 'Your guess' };
  var answer = document.querySelector('.answer'), verdict = document.querySelector('.verdict');
  function open() { var w = document.querySelector('.wait'); if (w) w.remove(); answer.hidden = false; answer.scrollIntoView({behavior: 'smooth', block: 'nearest'}); fitAll(); }
  document.querySelectorAll('.choices button').forEach(function (b) {
    b.addEventListener('click', function () {
      var side = b.dataset.right === 'side', right = b.dataset.right === '1';
      document.querySelectorAll('.choices button').forEach(function (o) {
        o.disabled = true;
        if (side) o.classList.add(o === b ? 'side' : 'other-side');
        else if (o.dataset.right === '1') o.classList.add('right');
        else if (o === b) o.classList.add('wrong');
      });
      if (verdict) verdict.textContent = side ? W.both : right ? W.right : W.wrong;
      open();
    });
  });
  var guess = document.querySelector('.guess');
  if (guess && it) { var field = guess.querySelector('input'); field.placeholder = W.guess; field.setAttribute('aria-label', W.guess); }
  if (guess) guess.addEventListener('submit', function (e) {
    e.preventDefault();
    var said = parseFloat(guess.querySelector('input').value);
    if (isNaN(said)) return;
    var value = parseFloat(guess.dataset.value), unit = guess.dataset.unit || '';
    var factor = parseFloat(guess.dataset.factor || '');
    var off = Math.abs(said - value), shown = Math.round(off * 100) / 100;
    var close = factor > 0 && said > 0 && value > 0 && Math.max(said / value, value / said) <= factor;
    if (verdict) verdict.textContent = off === 0 ? W.spot : (close ? W.close : W.off) + shown + (unit ? ' ' + unit : '') + W.end;
    guess.classList.add('done');
    var h = document.querySelector('.hint'); if (h) h.remove();
    open();
  });
  var reveal = document.querySelector('.reveal');
  if (reveal) reveal.addEventListener('click', function () { reveal.remove(); var h = document.querySelector('.hint'); if (h) h.remove(); open(); });
  // On a wide screen the card and its answer each hold their height: what
  // they say is set no larger than they hold, so neither ever scrolls inside.
  function fit(box, text, least) {
    if (!box || !text) return;
    text.style.fontSize = '';
    var size = parseFloat(getComputedStyle(text).fontSize);
    while (box.scrollHeight > box.clientHeight + 1 && size > least) { size -= 1; text.style.fontSize = size + 'px'; }
  }
  var card = document.querySelector('.card.words');
  function fitAll() {
    fit(card, card && card.querySelector('.q'), 18);
    if (answer && !answer.hidden) fit(answer, answer.querySelector('.a'), 13);
  }
  fitAll();
  if (document.fonts) document.fonts.ready.then(fitAll);
  window.addEventListener('resize', fitAll);
})();
"""


# The shared style and script, named by what is in them: a page asks for
# them at a new address whenever they change, so a browser holding
# yesterday's cannot dress today's page with it.
VERSION = hashlib.sha1((CSS + SCRIPT).encode("utf-8")).hexdigest()[:10]


def _e(text: object) -> str:
    return html.escape(str(text or ""), quote=True)


def words_card(card: dict) -> str:
    """A card in words, drawn on the page: the question, what to pick, and the answer behind a tap."""
    kind = card.get("kind")
    options = card.get("options") if kind == "pickOne" else None
    correct = card.get("correct")
    out = [f'<main class="card words">\n  <div class="subject">{subject_label(card.get("topic", ""))}</div>\n'
           f'  <h1 class="q">{_e(card.get("question"))}</h1>\n']
    sides = card.get("sides") if kind == "debate" else None
    if options:
        out.append('  <div class="choices">\n')
        for i, option in enumerate(options):
            out.append(f'    <button type="button" data-right="{1 if i == correct else 0}">{_e(option)}</button>\n')
        out.append("  </div>\n")
    elif sides and len(sides) == 2:
        # A debate has no right answer: the friend takes a side, then reads both.
        out.append('  <div class="choices">\n')
        for side in sides:
            out.append(f'    <button type="button" data-right="side">{_e(side)}</button>\n')
        out.append("  </div>\n")
    elif kind in ("number", "estimate") and isinstance(card.get("value"), (int, float)):
        # A number is guessed, not just shown: the friend locks a guess in
        # and is told how far off it was, as the day's challenge tells the
        # reader who sent it.
        if card.get("hint"):
            out.append(f'  <p class="hint">{two("Hint", "Suggerimento")} · {_e(card["hint"])}</p>\n')
        factor = card.get("withinFactor") if kind == "estimate" else None
        out.append(f'  <form class="guess" data-value="{card["value"]}" data-unit="{_e(card.get("unit", ""))}"'
                   f'{f" data-factor={chr(34)}{factor}{chr(34)}" if factor else ""}>\n'
                   f'    <input type="number" inputmode="decimal" step="any" required placeholder="Your guess" aria-label="Your guess">\n'
                   f'    <span class="unit">{_e(card.get("unit", ""))}</span>\n'
                   f'    <button type="submit">{two("Lock in", "Conferma")}</button>\n'
                   f'  </form>\n')
    else:
        if kind in ("number", "estimate") and card.get("hint"):
            out.append(f'  <p class="hint">{two("Hint", "Suggerimento")} · {_e(card["hint"])}</p>\n')
        label = two("See both sides", "Vedi le due parti") if kind == "debate" else two("Show the answer", "Mostra la risposta")
        out.append(f'  <button type="button" class="reveal">{label}</button>\n')
    out.append("</main>\n")
    # The answer sits beside the card on a wide screen, and under it on a
    # phone, so that it is in view the moment it is opened (render, ASIDE).
    out.append('<aside class="beside">\n  <div class="wait" aria-hidden="true">'
               f'<p class="wt">{two("Think first.", "Prima pensaci.")}</p>'
               f'<p class="ws">{two("The answer and the why open here.", "La risposta e il perché si aprono qui.")}</p>'
               '<i></i><i></i><i></i></div>\n')
    out.append('  <section class="answer" hidden>\n')
    if options or (sides and len(sides) == 2) or kind in ("number", "estimate"):
        out.append('    <p class="verdict"></p>\n')
    out.append(f'    <p class="a">{_e(card.get("answer"))}</p>\n')
    steps = card.get("steps") or []
    if kind in ("number", "estimate") and len(steps) > 1:
        out.append('    <ol class="steps">' + "".join(f"<li>{_e(s)}</li>" for s in steps[:-1]) + "</ol>\n")
    if kind == "debate" and card.get("counterpoint"):
        out.append(f'    <p class="other"><b>{two("The other side.", "L’altra parte.")}</b> {_e(card["counterpoint"])}</p>\n')
    if card.get("move"):
        out.append(f'    <div class="keep"><span>{two("WHAT TO KEEP", "DA PORTARE CON TE")}</span><p>{_e(card["move"])}</p></div>\n')
    if card.get("source"):
        out.append(f'    <p class="src">{two("Source", "Fonte")} · {_e(card["source"])}</p>\n')
    out.append("  </section>\n</aside>\n")
    return "".join(out)


def render(card: dict) -> str:
    cid = card["id"]
    topic = card.get("topic", "")
    colour = COLOURS.get(topic, "#F2F1EC")
    web = card.get("web") or {}
    page = web.get("page")
    front = (web.get("thumbs") or {}).get("front")
    image = f"{SITE}/cards/{front}" if page and front else f"{SITE}/cards/og/{topic if topic in COLOURS else 'thinking'}.png"
    asks = card.get("kind") not in ("read",)
    head = HEAD.format(
        lang=chrome.lang_script("both", f"/c/{cid}"),
        title=_e(card.get("question")),
        teaser="Can you get it? A card from Astute, sent by a friend." if asks
        else "A card from Astute, sent by a friend. Tap to find out.",
        url=f"{SITE}/c/{cid}",
        image=_e(image),
        colour=colour,
        ink=ink_of(colour),
        v=VERSION,
    )
    body = DRAWN.format(page=_e(page), title=_e(card.get("question"))) if page else words_card(card)
    body = f'<div class="stage {"drawn" if page else "words"}">\n{body}</div>\n'
    foot = FOOT.format(
        where=where(sentence=True),
        where_it=where(sentence=True, lang="it"),
        stores=stores(),
        script="" if page else f'<script src="/c/card.js?v={VERSION}" defer></script>\n',
    )
    return head + body + foot


def stores() -> str:
    """The two stores' buttons at a page's foot: the App Store's first once
    its listing is live; until then Google Play's, and the App Store's after
    it, marked as coming and leading to the list for the iPhone, in the
    reader's language."""
    app_store = f"{APP_STORE}?ct=challenge"
    google_play = f"{GOOGLE_PLAY}&referrer=utm_source%3Dchallenge"
    if APP_STORE_OPEN:
        return (f'<a href="{app_store}">App Store</a>\n'
                f'    <a class="alt" href="{google_play}">Google Play</a>')
    return (f'<a href="{google_play}">Google Play</a>\n'
            f'    <a class="alt l-en" href="{chrome.notify_link("en")}">App Store<span class="soon">Coming soon</span></a>'
            f'<a class="alt l-it" lang="it" href="{chrome.notify_link("it")}">App Store<span class="soon">In arrivo</span></a>')


def write(site: Path, bank: dict) -> int:
    out = site / "c"
    out.mkdir(parents=True, exist_ok=True)
    (out / "card.css").write_text(CSS, encoding="utf-8")
    (out / "card.js").write_text(SCRIPT, encoding="utf-8")
    n = 0
    for card in bank.get("cards") or []:
        if not card.get("id") or not card.get("question"):
            continue
        # A card taken out of the app (wrong, or the same as another) has no
        # page: its link, guessed or sent before it was taken out, finds the
        # site's own page for an address that is not there.
        if card.get("disabled"):
            continue
        (out / f"{card['id']}.html").write_text(render(card), encoding="utf-8")
        n += 1
    return n


def main(argv: list[str]) -> int:
    if len(argv) != 1:
        print(__doc__, file=sys.stderr)
        return 2
    site = Path(argv[0])
    bank = json.loads((site / "cards" / "v2" / "cards.json").read_text(encoding="utf-8"))
    n = write(site, bank)
    print(f"{n} card pages written to {site / 'c'}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
