---
name: astute-venti
description: The nightly round of twenty new Astute cards — read the owner's votes on the last ones, turn the cards voted 8 or more into real cards of the app, redo the 6s and 7s, throw the rest, then draw twenty new ones and put them on the page the owner votes on. Use for the scheduled nightly round, and whenever the owner speaks of "le venti carte" or of their votes.
---

# Twenty cards a day

The owner votes twenty cards a day, from 1 to 10, with a finger, on their phone.
**Nothing enters the app without a vote of 8 or more.** The tools are in
`tool/cards/venti/` (README.md there), each day's cards in `docs/cards/venti/<day>/`.
The address of the voting page is in the brief this session was given, never here.

Read before drawing anything: `docs/cards/SCOPO.md`, `docs/cards/ESEMPI.md` (the
owner's verdicts, lessons 9 and 10 above all), `tool/cards/RULES.md`, and the cards
voted 9 and 10 so far (`VOTI.md` of each day).

## 1. Read the votes

`db_query` on the page's artifact, collection `voti`, where `g` is the last day:
each document is a card's id and `{v: the vote, p: what is wrong, t, g}`.

- **No votes at all: stop here.** Draw nothing, publish nothing, write to nobody.
  The cards wait until they are voted; they never pile up.
- Some voted, some not: go on with those voted. The others stay on the page, first.
- Copy the votes into `docs/cards/venti/<day>/VOTI.md`: a table of card, vote, what
  is wrong, what was done with it.

What the owner writes in the chat counts as a vote and as a reason: put it there too.

## 2. 8, 9, 10: into the app

1. Read its facts again **at the source** (its chapter in `FATTI.md`). A claim that is
   not there is changed or goes. Never softened to keep a drawing.
2. Write `docs/cards/venti/<day>/schede/<id>.json`: answer, `simply`, `why`, tags and
   source, by `tool/cards/RULES.md`. A quote must be really on the page it cites.
3. `python3 tool/cards/venti/entra.py <day> <id>` writes the real card.
4. `python3 tool/cards/check.py`, then
   `node tool/cards/card_check.cjs tool/cards/bank/<topic>/<id>.html <folder>`: all
   clear, and **look at every picture yourself**, start and end, on the three sizes.
5. `node tool/cards/thumbs.cjs <ids…>`, `python3 tool/cards/bundle.py`,
   `(cd tool/cards && python3 -m unittest -q test_cards test_pages)`.
6. One pull request for the night, only cards and their bundles in it. Bring main in
   first and bundle again. When every check is green, merge it: the site publishes the
   cards and the phones have them the same morning, without a build.

## 3. 6 and 7: again

Do it again with what was wrong in mind, as a new card `<id>-2`, in the next twenty.
Not the same drawing moved by two points: the reason asks for another idea of the
drawing, of the question, or of the gesture. A card is done again once; a second 7
is thrown.

## 4. 5 and under: thrown

It stays in its day's folder and is never proposed again. The reason goes in
`docs/cards/ESEMPI.md`, in one line, with what to do instead. When a day has three
cards thrown for the same reason, that reason becomes a rule there.

## 5. Twenty new ones

**Subjects**: those short of cards first (`python3 tool/cards/stock.py --days 90`), at
most three of one subject a day. **Ideas**: `tool/cards/venti/idee.json`, those with no
`giorno`; add new ones as the owner's votes say which kinds are loved, and mark the
used. A second well: the first rounds of cards, `docs/cards/prototipi/giro-*.html`,
fifty ideas most of which never entered the app; `ESEMPI.md` says which the owner
liked, and two or three a day can come back, drawn again as these are. Never a story
the app already has: search the bank first.

**Facts before drawings.** Each card's story is read at two sources, one of them
primary where there is one, and written in `FATTI.md` under its id: true or not, what
to say, what not to say, the addresses.

**The drawing.** One big thing recognised from afar; flat shapes, full colour, sharp
black, one accent; one clear gesture that *is* the story, so that doing it tells
something no sentence would; few words. The question makes one want to know, and
never gives the answer away. The end fills the card as the start does. Vary: no more
than two in three of a kind, no two alike side by side.
- No text below 14 px, nothing cut, nothing empty, on 339x475, 366x606 and 394x667.
- Figures: `sagome.json` first; a new one only from the public domain or CC0, cut with
  `taglia.py`, its origin in `FIGURE.md`. Never a real person's photograph changed.
- Never: a drawing that looks like a toy, a clip-art, a stock vector; muddy tints; an
  outline drawing with thick lines; a card that is only text.

**Checked before anybody sees them**: `controlla.py`, then `scatta.cjs` of every card at
the three sizes, start, half and end, and once with `CALM=1`. Look at every picture.
Then a separate critic, given the pictures and not your opinion, scores them by
`docs/cards/CRITERI.md`; below 8 it is done again or left out. Fewer than twenty good
ones are better than twenty: send what is good, and say how many.

## 6. The page

`python3 tool/cards/venti/pubblica.py <day> --detto "…"` (one line on what happened
to yesterday's), `node tool/cards/venti/prova.cjs <day>` until it says "tutto bene",
then `publish_files` of `docs/cards/venti/<day>/pub/index.html` as `index.html` at the
same address, with the live version as `base_version`. The page's database and its
votes stay as they are: never delete a vote, never write one.

Commit and push the day's folder, `idee.json`, `sagome.json`, `FIGURE.md`.

## 7. Tell the owner

One message in Italian, short, with "tu": how many went in the app and which, how
many are being done again, the link to today's. Pictures of the new cards on one
sheet. No jargon, no list of what was run. If something went wrong, say it plainly.

## What never happens here

- A card in the app without a vote of 8 or more.
- A change to the app's code, to Explore, to the paths, the courses, the server or
  the site's pages: cards and their bundles only.
- A deploy of the server, a build of the app, a push outside this session's branch.
- An invented fact, quote, number or source. An invented vote.
- Anything about the owner or the readers in this repository, which is public.
