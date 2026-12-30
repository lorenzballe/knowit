# The core blocks

The engine's own family (`lib/explore/blocks/core/`): every shelf Explore had
before it came from the server, each a block of its own name; blocks that show
any cards, from any source, at every size; and blocks that are not cards. Any
of them can be placed, sized, aimed and scheduled from the server, in
`remote/explore.json` (docs/REMOTE.md, `explore`).

Every block reads the fields every section has — `id`, `block`, `title`,
`subtitle`, `source`, `size`, `style`, `limit`, `audience`, `gap` (see
docs/REMOTE.md) — and the fields its entry below names; the checker
(`tool/remote/parts/explore_blocks/core.py`) refuses any other, so a misspelt
field is caught before it reaches a phone. A key that starts with `_` is a note
for whoever reads the document and is passed over everywhere.

A block with nothing to show — no cards from its source, a date gone by, a
reader it is not for — is not drawn at all, title and room above it included.

`remote/examples/explore-gallery.json` shows every block below at every size;
`tool/explore_shots.dart` photographs it (`--plain-name gallery`).

## How a card is drawn

Every tile draws a card as the app does: the subject's colour, its mark (and,
from 150 points wide, its name), the question set as large as its box takes
with the app's own `ScaledText`, and a foot that says how long it takes — once
read, the line to keep, and a tick by the mark. A tap opens the card in the
viewer among the section's cards, and the card counts as read, as from any
shelf. A card with a web face has its question and subject too, and is drawn
the same way.

**A question is never cut.** Each tile has a smallest size it sets a question
at (9.5 points in the smallest boxes, 14 in the largest), and a card whose
question cannot be set whole at that size, in that box, at the reader's own
text size, is not put in it: the block asks its source for six times as
many cards as it has boxes and takes the ones that fit, the smallest boxes
choosing first. A small box gets a short question; a long one waits for a
bigger box.

So a layout whose boxes are too small for most questions would come out
nearly empty, and the checker refuses it: on a 375-point phone, the narrowest
the app is drawn for, every box must be able to hold the shortest quarter of
the bank's questions, reckoned from its area. Two columns hold every question
in every shape; three columns square or portrait; four columns portrait only,
and only just (set in the app's own fonts, the shortest fifth of the bank at
375 points wide, most of it at 430). Three columns of landscape tiles, and four of
square or landscape, are refused; so is a 1×1 item of a four-column mosaic
unless its rows are taller (`ratio`).

## Cards, at every size

### `carousel`

A row of cards that scrolls sideways, at one of five steps. `m` and `l` are the
two tiles Explore always had: the small one of the shelves further down and the
big one of today's shelf.

| `size` | Tile, points | Question |
|---|---|---|
| `xs` | 120 × 140 | 9.5–12.5, from the top |
| `s` | 140 × 158 | 10–13.5, from the top |
| `m` (default) | 158 × 172 | 10.5–15, from the top |
| `l` | 214 × 236, with a foot | 12–19, centred |
| `xl` | 280 × 300, with a foot | 14–26, centred |

Fields: `source` (required), `size`, `limit` (10).

```json
{"id": "space-row", "block": "carousel", "size": "s",
 "title": {"en": "Space this week", "it": "Lo spazio questa settimana"},
 "source": {"query": {"subjects": ["space"], "seed": "week"}}}
```

### `grid`

Cards in rows and columns, ending on whole rows once there is more than one.

Fields: `source` (required), `columns` (2, 3 or 4; 2), `shape` (`square`,
`portrait` — half again as tall as wide, the default — or `landscape`, 0.72 as
tall), `limit` (two rows).

```json
{"id": "numbers-grid", "block": "grid", "columns": 3, "shape": "portrait",
 "title": "Numbers to work out",
 "source": {"query": {"formats": ["number", "estimate"]}}}
```

### `bento`

A mosaic: each item spans 1 to 4 columns and 1 to 3 rows of a grid of 2 to 4
columns, laid in order, each in the first place it fits, so the mosaic has no
hole it could fill. A row is as tall as a column is wide, times `ratio`. The
smallest boxes get the shortest questions; a box no card fits is left out and
the mosaic packs up without it.

Fields: `source` (required), `columns` (2–4; 3), `items` (a list of `"CxR"`,
one to twelve; by default `2x1 1x2 1x1 1x1` at two columns,
`2x2 1x1 1x1 1x1 2x1` at three and `2x2 2x1 2x1 4x1` at four, where a 1×1 is
too small for a question unless `ratio` makes its rows taller), `ratio`
(0.5–2; 1).

```json
{"id": "history-mosaic", "block": "bento", "columns": 4,
 "items": ["2x2", "2x1", "2x1", "4x1", "1x2", "3x2"],
 "source": {"query": {"subjects": ["history"], "unread": true}}}
```

### `hero`

One card across the page, big: the question set up to 38 points.

Fields: `source` (required), `size` (`m` 260, `l` 340 — the default — or `xl`
420 points tall).

```json
{"id": "card-of-the-day", "block": "hero", "size": "xl",
 "title": {"en": "One to read slowly", "it": "Una da leggere con calma"},
 "source": {"ids": ["space-gravity-delay"]}}
```

### `banner`

A card as a strip across the page: its mark at one end, level with its
question, which is set to the rest.

Fields: `source` (required), `size` (`s` 96, `m` 120 — the default — or `l`
148 points tall), `limit` (1; up to 3 strips, one under the other).

```json
{"id": "one-strip", "block": "banner", "size": "s",
 "source": {"query": {"subjects": ["technology"]}}}
```

### `pair`

Two cards side by side; without two to show, not shown.

Fields: `source` (required), `size` (`s` 160, `m` 200 — the default — or `l`
250 points tall).

```json
{"id": "two-sides", "block": "pair", "size": "l",
 "source": {"query": {"formats": ["debate"]}}}
```

### `list`

Rows: a small tile of the card's colour with its mark, and the whole question
beside it, however many lines it takes, with the subject under it.

Fields: `source` (required), `size` (`s`, `m` — the default — or `l`: tiles of
40, 52 and 64 points beside questions of 13.5, 14.5 and 16), `limit` (5).

```json
{"id": "saved-list", "block": "list", "size": "s", "limit": 3,
 "title": {"en": "You kept these", "it": "Le hai tenute"},
 "source": {"mine": "saved"}}
```

### `stack`

A small deck: the card on top, two more showing beside it, a swipe either way
for the next or the one before, a tap to open the one on top. A reader who
asked for less motion gets the next card at once; a screen reader gets "next"
and "previous" as actions, and "card 2 of 8".

Fields: `source` (required), `size` (`s` 200 × 236, `m` 240 × 284 — the
default — or `l` 276 × 326), `limit` (8).

```json
{"id": "maths-deck", "block": "stack", "size": "m",
 "source": {"query": {"subjects": ["maths"], "seed": "day"}}}
```

### `ticker`

A row that moves on by itself at a walking pace (18 points a second), round and
round. Still for a reader who asked for less motion, still while a finger is on
it and for two seconds after, and still while it is off screen or Explore is
not in front.

Fields: `source` (required), `size` (`xs`, `s` — the default — or `m`),
`limit` (12).

```json
{"id": "procession", "block": "ticker", "size": "xs",
 "source": {"query": {"formats": ["trueOrFalse"]}}}
```

### `single`

One card at the deck's own size, its face as the deck shows it on Today
(`PillCard`): a tap opens it to be read and answered.

Fields: `source` (required).

```json
{"id": "one-card", "block": "single",
 "source": {"ids": ["psychology-streaks-1"]}}
```

### `cover`

The top of the page, and the first thing a reader sees of Explore: the
section's cards in a mosaic, as a magazine lays its cover. Two cards large,
each three fifths of the width, their questions set big; beside each, two
small ones, one above the other; every one in words, in its subject's
colour. The large one stands on the left and then on the right, so the eye
goes down the page in a zigzag. The large tiles take the longest questions
of the first cards dealt, every card is of a subject of its own where the
source gives enough, a small tile takes only a question it holds whole, and
a group that cannot be laid whole is left out. The first time
Explore opens it comes up a tile at a time (still for a reader who asked
for less motion); after that it is simply there. The feed under it leaves
out the cards it laid, and does not open in its shape: a page never shows
the same mosaic of the same cards twice. A film among its cards
(`video-cards`, below) plays out of its tile.

Fields: `title`, `subtitle` (neither by default: the cards are the cover),
and a `source`.

```json
{"id": "cover", "block": "cover", "gap": 6,
 "source": {"query": {"unread": true, "perSubject": 1, "limit": 40}}}
```

### `feed`

Explore without an end. After the shelves, card after card in a mosaic of
two columns that goes on for as long as the reader scrolls: one card across,
two side by side, a tall one beside two, two, two beside a tall one, two, and
round again. A card read already is left out,
and one about a place reaches only the readers who live there, as on every
shelf. Under a cover, the cover's cards are left out too, and the first band
is never in the cover's shape. The films are cards of the feed like the
others, each a tile with its play mark; the day's film, one a day of those
the reader has not watched, opens the feed, and a film watched is a card
read. It is built a band at a time as each band comes near the screen, so
the whole bank costs what the screen shows; a tap opens a card among the
ones laid so far, and a film plays out of its box.

Each card is chosen for the reader as it comes (lib/data/next_cards.dart;
switch `explore.forYou`):

1. **good cards first**, the loved and the kept (`pick`), before any nobody
   has judged; in each part the ones the feed has not shown before
   (`explore.memory` of them are remembered); what the reader turned off
   last;
2. of every hundred, `explore.forYouShare` **for the reader** (their mix,
   sharpened, their taste, what they opened, liked or kept a moment ago, by
   `explore.echo`, and a little less of a subject that keeps going by
   unopened), `explore.newShare` from **what they have met least**, and the
   rest from **what everybody holds**;
3. **never two alike close together**: not two of a subject running, nor two
   of a strand within eight, and in a band two of a subject only where no
   other choice is level.

Among tiles a short question goes before a long one (`explore.headlines`;
`headlineCost`, lib/data/pills_repository.dart): a tile is passed, not read,
and has to stop a thumb.

The ones not laid yet are chosen again after every card opened, liked, kept
or thrown down; the ones laid stay as they were laid until the day turns or
the page is pulled, also after the app is closed (lib/explore/
feed_memory.dart). The deck that goes on past a card opened on Explore
(lib/explore/endless_deck.dart) is chosen the same way, the cards near the
row sooner; opened on a subject's page it stays in the subject while it has a
card not read. With `explore.forYou` off both are the bank in the day's
order, the same on every phone, turning with the day.

The drawn cards the owner loves stand in it whole, as their own picture
(`PosterCard`, lib/widgets/explore/poster_card.dart), two side by side, one
band of them every `explore.feedPosters` (switch `explore.posters`; the ids
of `explore.posterOff` stay in words). The cards the shelves above show come
only after all the others, and never as pictures.

It stands last: the checker refuses a section after it, which could never be
reached. A build that meets a feed anywhere else draws its first round of
bands, thirteen cards.

Fields: `title`, `subtitle`, `chapter` (its head as a chapter's, see `text`),
`rule` (false: no line over it), `subjectSubtitle` (the line said in the
subtitle's place on a subject's page, where the cards left are "beyond the
path"). No `source`: it is the whole bank.

```json
{"id": "feed", "block": "feed",
 "title": {"en": "Keep exploring", "it": "Continua a esplorare"},
 "subtitle": {"en": "Something new from every subject.",
              "it": "Qualcosa di nuovo da ogni materia."}}
```

## Not cards

### `text`

Words of the section's own: a `headline` (against a rule of `subject`'s
colour), a `paragraph` (the default) or a `quote` (with its mark in
`subject`'s colour and who said it under it).

Fields: `text` (required, one string or one per language), `kind`, `by` (a
quote's), `subject` (a subject's key), `style.align` (`start` or `center`),
`chapter` and `line`.

With `"chapter": true` a headline opens a **chapter** of the page: a thin rule
across it, the words large (`explore.chapterSize`), and `line` under them.
Explore has two: what waits for a longer moment (courses, books, skills), and
the feed, whose own head is one with the same key. A build from before them
draws the headline against its rule, without the line.

```json
{"id": "sunday-quote", "block": "text", "kind": "quote", "subject": "science",
 "text": {"en": "The first principle is that you must not fool yourself, and you are the easiest person to fool.",
          "it": "Il primo principio è che non devi ingannare te stesso, e tu sei la persona più facile da ingannare."},
 "by": "Richard Feynman, 1974", "audience": {"weekdays": [7]}}
```

### `countdown`

The days to a date on the phone's own calendar, set large — "287 days to the
total eclipse over southern Spain". On the day it says today (`today`, if the
section gives it); after the day, `after`, or nothing at all. A `source` puts a
row of its cards under it.

Fields: `to` (required, `2027-08-02`), `label` (required: what the days are
to), `today`, `after`, `subject` (its colour), `source`, `size` (`xs`, `s` —
the default — or `m`, for the row), `limit` (8).

```json
{"id": "eclipse", "block": "countdown", "to": "2027-08-02", "subject": "space",
 "label": {"en": "to the total eclipse over southern Spain", "it": "all'eclissi totale sul sud della Spagna"},
 "today": {"en": "The total eclipse over southern Spain is today", "it": "Oggi l'eclissi totale sul sud della Spagna"},
 "source": {"ids": ["science-relativity-2", "space-gravity-delay"]},
 "audience": {"until": "2027-08-02"}}
```

### `subjects`

A strip of subjects, each narrowing Explore to it as its chip at the top does —
the lit one again clears it — and taking the page back to its top.

Fields: `subjects` (keys of the subjects of the row at the top; all of them by
default), `size` (`s`: chips like the row at the top; `m`, the default, and
`l`: tiles of the subject's colour).

```json
{"id": "pick-one", "block": "subjects", "size": "m",
 "subjects": ["space", "history", "art", "music"],
 "title": {"en": "Where to start", "it": "Da dove cominciare"}}
```

### `promo`

The offer of Astute+, opening the plans through the paywall's own door: on the
free plan only, unless `plan` is `all`. Its words are the paywall's own unless
the section gives its own.

Fields: `kicker`, `headline`, `line`, `button` (words), `from` (the door's name
in the paywall's numbers; `explore`), `plan` (`free`, the default, or `all`).

```json
{"id": "offer", "block": "promo", "from": "explore promo",
 "audience": {"minDays": 3}}
```

### `spacer`

Room, and nothing else. Its own `gap` is 0, so the room is its `height`.

Fields: `height` (0–240; 24).

```json
{"id": "breath", "block": "spacer", "height": 40}
```

### `divider`

A rule across the page between the margins, with a word in the middle when the
section gives one.

Fields: `label` (words).

```json
{"id": "and-then", "block": "divider", "label": {"en": "and further", "it": "e più in là"}}
```

### `web`

A free section: a page made with the card kit (`docs/cards/kit/`), shown
`height` points tall between the margins, in a card's corner. It is drawn on
the same surface as a free card's face (`lib/widgets/web/`), with the kit, the
reader's theme and language inside it: a page that keeps a drag for itself
marks it (`data-drag`), and every other drag scrolls Explore. Where the phone
has no WebView, the section is passed over, as a block the build does not know
would be.

Fields: `html` (one page or one per language, at most 200 KB each) or `page`
(one of `remote/pages/`, by its id: docs/REMOTE.md, Whole screens and games of
ours), one of the two; `height` (required, 40–1200); `wide` (`true`: from side
to side, with no corners); `action`, as a message's button has one (the whole
section is then one button, and the page itself hears no touch), with `label`,
what a screen reader says of it.

```json
{"id": "kit-page", "block": "web", "height": 220,
 "html": {"en": "<!doctype html>…", "it": "<!doctype html>…"}}
```

A page of ours small in Explore, which opens whole:

```json
{"id": "eyes", "block": "web", "page": "trust-your-eyes", "height": 260,
 "action": {"open": "page", "id": "trust-your-eyes"}}
```

## The reader's own

Four blocks that work out what they show from the reader alone — their day,
their play, their reading, their saves — and so read no `source`. They open
the build's own Explore since the strategic Explore, between the day's
challenge (`bets-day`) and the set the reader is filling (`purpose.set`). A
build older than them passes over all four (docs/REMOTE.md, rule 3).

### `your-day`

The reader's day in a panel: "Today: 3 of 5 read · 2 left", a bar for each of
the five (the read ones filled), the week from Monday to Sunday as dots — a day
finished lit in the streak's orange, today ringed until it is — and the streak
("12 days") by a flame. A tap goes to Today. A second set dealt after the five
does not lengthen the day: the panel counts the five. Not drawn while Explore
is narrowed to a subject, nor before a day has been dealt.

Fields: `title`, `subtitle` (none by default: the panel says what it is).

```json
{"id": "your-day", "block": "your-day", "gap": 4}
```

### `your-five`

"Your five from today" ("Le tue cinque di oggi"): once the day's five are
read, a small row — the five in small, each a card in its own colour, the
name, their subjects — and a tap opens them again at full size, the way they
first came, always from the first card: not the one at the front of Today's
shelf, nor the one the last re-read stopped on (the owner's rule; the
`your-day` panel's "See again" opens them the same way, and so does "See
again" over Today's shelf, from the same function, `openTodaysFive`).
Subjects that do not fit the line are counted ("+2"), never cut in the
middle of a name. Explore is where a reader goes once the day is read, so
the way back to the cards themselves is here too. The reader's own
cards, never the day's challenge that is the same for everyone, which opens
Explore above it. Not drawn before the five are read, nor while Explore is
narrowed to a subject. A build older than it passes over it.

Fields: `title` (in place of the name), `subtitle` (in place of the
subjects).

```json
{"id": "your-five", "block": "your-five", "gap": 12}
```

### `quick-games` — the challenges

Explore's games, called Challenges ("Sfide"): tiles four to a page, two by
two, the pages side by side, a swipe from one to the next and dots under them
that say how many pages there are and which is showing (a tap on a dot goes to
its page; to a screen reader they are the pages' control, adjusted up and
down). First the four games the section always had — Sixty seconds, Spot the
false one, True or false and Which is bigger — then the games of bets that are
a whole game on their own: Closer, closer; Orders of magnitude; Bet a range;
Place your bet; Your number; then the three games of time: In order, What
year? and Before or after?. Three full pages. Not among them: the slip and Bet
a friend, which play nothing; Today's five and each subject's three, which
open Explore and the subjects' pages and whose cards and crowd belong to
their own section; and the bet of the day, one share set on the track.

Every tile is one size on every page, at any text size (the largest any
challenge's words need, up to nearly half as large again; what it asks is
left out above 1.3x). The look is Go deeper's magazine: the app's own
surfaces, no pictures or icons, hairlines. A tile is set like an index
entry on the raised surface: a short rule in the challenge's tone (a deep
tone of its old colour, lifted a little at night), the skill it trains in
small capitals ("Intuition", "Chronology"), the name in Fraunces, what it
asks in a quiet line, and the reader's own figure in tabular figures — the
best of Sixty seconds ("Best 6/8"), today's score of a game of time once
its round is over. Never broken in the middle of a word. A page not full
keeps its empty places.

Every challenge is taken on a screen of its own
(`lib/widgets/explore/challenge_screen.dart`, one screen for all): the
tile's panel grows into the page and back, calmly, and the challenge is
taken there in three moments, each one composition the height of the
screen, with the X in the screen's corner inside the safe area (Apple's
glass on iOS 26) and the head one line level with it — never a card
floating in the screen, never a band of nothing (the owner, November
2026). What it is: the skill at the head, the name large, a sentence or
two on what it measures and why it matters, then the day's round a turn
to a row and the reader's figures between hairlines, over Begin — or
Continue on a round begun — the type and the rows set to the room the
phone has. The round: the name and how far along at the head, a fine rule
under it, the content set as a page, precise flat controls, each answer
told by a calm colour and a word. A short report on the page itself: the
score large, accuracy and the time where it counts, a measured line read
against chance, "Personal best" in words, the cards again under
hairlines, the next challenge, another round or when the next comes, and
the score to send.
No confetti, no exclamation marks; motion is fades and short slides of
150 to 250 ms; haptics light and rare. Sixty seconds and In order are set
this way in full; the other challenges' rounds still deal their cards of
paper on the new page, until they are restyled.

- Sixty seconds (`sixty_game.dart`): the claim set in Fraunces, False and
  True, or a swipe; the minute a fine rule in its tone running down, the
  eight as short rules over the answers.
- Spot the false one (`spot_game.dart`): the four claims one under another, a
  tap and "That's the false one"; then each says what it is, the false one
  struck out, the pick stamped. One pick a day.
- True or false (`true_false_game.dart`): the shelf's claims on a deck, one at
  a time, no clock; each told with the first lines of why.
- The games of bets (`lib/explore/blocks/bets/bet_games.dart`): the cards the
  shelf deals today, one at a time — two figures to tap, a track halving with
  Less and More, a staircase, a track and its widths, the amounts and the
  stakes, a counter and its steppers — then how sure, where the shelf asks it,
  and the bet told on the card with the first lines of why. Closer, closer
  scores every step.
- The games of time (`time_games.dart`), on moments from the cards: cards
  whose question names, once, the year something happened, the year a gap
  until it is told (`lib/data/dated_lines.dart`). In order: four moments
  tapped in the order they happened, then sliding into their true order,
  years and all. What year?: three moments, each year dialled on a ruler of
  the centuries, ten points for the year itself and fewer the further off,
  as fair for the Middle Ages as for last decade. Before or after?: six
  moments one after another, each before or after the one above it, whose
  year is shown.

It is each game's own reckoning that is played: the day's round of Sixty
seconds and its record; the pick of Spot the false one, kept for the day and
recorded as that card's answer, the other three counted read; the claims of
True or false answered as the cards' own; every bet laid exactly as its tile
lays it — the same function, the same drafts kept for the day, the same how
sure — so a card half played on its shelf goes on on the screen where it was
left. The games of time have a round a day that is the same for everybody
(the same subject in view), each game other moments than the others, and
play again with the day's next round; a round is kept for the day as it is
played (`ExplorePlay`, `in-order`, `what-year`, `before-after`), and playing
one never counts a card read. Cards are noted under the section's id and the
game's (`quick-games-sixty`, `quick-games-in-order`). A game with nothing to
play today has no tile; with none, there is no section.

Fields: `title`, `subtitle` (Challenges and "Short exercises in judgement
and estimation, a few minutes each." by default, in the reader's language), `games` (any of `sixty`,
`spot-false`, `true-false`, `bets-bigger`, `bets-closer`, `bets-magnitude`,
`bets-range`, `bets-stake`, `bets-number`, `in-order`, `what-year`,
`before-after`, each once, in the order shown; all of them by default).

```json
{"id": "quick-games", "block": "quick-games",
 "title": {"en": "Challenges", "it": "Sfide"},
 "games": ["sixty", "spot-false", "true-false", "bets-bigger",
           "bets-closer", "bets-magnitude", "bets-range", "bets-stake"]}
```

### `subject-levels`

The subjects the reader has read anything of, four to a row, each a ring in the
subject's colour round a level from 1 to 10, the subject's name under it, the
furthest on first. A tap narrows Explore to the subject, as its chip does; the
subject in view sits on its tint. A reader who has read nothing has no section.

The level is reckoned from points: a card of the subject read is 1, a card
answered right 2 more. Level n is reached at 3 × (n − 1)² points — 3 for level
2, 12 for 3, 27 for 4, 48 for 5, 75 for 6, 108 for 7, 147 for 8, 192 for 9, 243
for 10 — so the first levels come in a day or two and the tenth takes most of a
subject's few hundred cards. Points only grow, so a level never goes down; the
ring fills toward the next level.

Fields: `title`, `subtitle`, `limit` (subjects shown, 8 by default, at most
20).

```json
{"id": "subject-levels", "block": "subject-levels", "limit": 8,
 "title": {"en": "Your subjects", "it": "Le tue materie"}}
```

### `like-saved`

A row of medium tiles of cards like one the reader saved, not read yet, under
a chip that says which: "Because you saved ‘How far away is the Moon…’". The row
follows the most recent save (of the last six) that has any; a card is alike by
points — the same strand 4, one also about the other's strand 3, the same genre
2, each keyword shared 1 — and needs 3. Drawn from the whole bank in the day's
order, narrowed to the subject in view. With nothing saved, or nothing like it
left unread, there is no section.

Fields: `title`, `subtitle`, `limit` (cards, 8 by default).

```json
{"id": "like-saved", "block": "like-saved",
 "title": {"en": "More like what you saved", "it": "Altre come quelle che hai salvato"}}
```

### `continue`

What the reader started and left, the latest first: a part of a path they
opened and read partway, a book stopped at one of its ideas. Each is a tile
with its mark (the subject's, or the book's cover), its name, a bar of how
far, the card that comes next ("5/10 · What deal finally got workers to
save?") and the way on. A tap goes on at that card.
Where that card is past what the free plan opens (a path's third card, or a
book's when it is not the book of the week), the tile shows a lock and
opens the path's or the book's own page instead, where the way on is.

A path counts once it has been opened (the phone keeps the last six opened)
and one of its cards read; a book counts once one of its ideas is read.
Either is gone once it is read whole, except that a part of a path read
whole hands on to the theme's next part, deeper ("Part 2: go deeper"),
while there is one. One tile fills the row; with more,
the next one's edge stays in sight. Nothing started, no section: a new
reader never sees it. Narrowed to a subject, it shows that subject's only.

Fields: `title` ("Continue" by default, in the reader's language),
`subtitle`, `limit` (tiles, 3 by default), `kinds` (what it keeps to, of
`course`, `goal`, `path`, `book`; all four by default. The live page leaves
`path` out: a theme begun is a step of a path, and stands in `your-paths`).

```json
{"id": "continue", "block": "continue", "gap": 20,
 "title": {"en": "Continue", "it": "Continua"}}
```

### `going`

One row of pictures to go on with, on Explore for every subject and on Books
& courses: the course under way (the lesson that comes next, its picture),
the goals, the books begun (the cover whole, how many of its ideas are read)
and the reader's paths (the road of each, its next step, its chapters as
bars), a card each. What was begun is first, the latest first; then the paths
of the skills and subjects they asked for. Nothing is there twice: a path
whose next step is a course already in the row is left out. The disc goes
straight on; the rest of a path's card opens the path. It says "Continue"
once something is begun, "Your paths" before; "See all" opens every path as a
page of posters, the skills' and the subjects'.

It takes the place of `continue` and `your-paths`, which stay in the document
(`"replacedBy": "going"`) for the builds that do not draw it.

Fields: `title` (in place of its own), `subtitle`, `limit` (cards, 5 by
default), `books` (at most how many books, 2 by default), `paths` (`false`,
no paths: Books & courses). Its size is `going.wide` and `going.tall`
(docs/REMOTE.md).

```json
{"id": "going", "block": "going", "gap": 24, "limit": 5, "books": 2}
```

### `path`

A subject's path, first on its page of Explore: what the reader can do at
its end ("See through prices, money and the news."), where they are
(chapter 2 of 6, a short bar a chapter), one thing to do next in the
subject's colour, then every chapter in its order, the one they are in open
on its steps. A step is a theme's cards, a course, or the five questions a
chapter ends on; under a chapter, the book that goes with it. A chapter is
done when its steps are and three of the five are right; the bar never
counts what cannot be done yet. On the free plan the first step of the path
is free whole (`path.freeSteps`), the others open on their first cards
(`path.freeCards`) and then offer the rest; courses keep their own rules.

It is a picture (switch `path.road`): a road made of the subject's own thing
(a till receipt for economics, a film strip for cinema) winding up to its own
sun, the chapters the stops on it, the promise in its sky and the next step at
its foot. A tap on a stop opens the chapter, its steps and its book on a
sheet. The picture and the road are the path's `art` and the document's `road`
(docs/REMOTE.md). Where a path has no picture, or the reader's type is very
large, it is in words:

On the page of Explore it is a page of contents (switch `path.contents`):
every chapter on a line of its own with its minutes, closed, so that the
whole path is in sight in half a screen and the rest of the page close under
it; a tap opens one on its steps. The one thing to do next stays above them.

What every path is made of (promises, chapters, steps, books) is
`remote/paths.json` (docs/REMOTE.md, "A path for everything"). It draws on a
subject's page alone, and reads no field but `gap` and `audience`.

```json
{"id": "path", "block": "path", "gap": 8}
```

### `your-paths`

The reader's own paths on Explore for every subject, a row each: the mark
and name of the subject or the skill, the chapter they are in, how far, and
the next step, with its way in at the right. First the paths taken up, the
latest first, then those of the skills and the subjects they asked for. "See
all" opens every path: the twelve skills, then the subjects.

Fields: `title`, `subtitle`, `limit` (rows, 3 by default).

```json
{"id": "your-paths", "block": "your-paths", "limit": 3,
 "title": {"en": "Your paths", "it": "I tuoi percorsi"}}
```

### `books-courses`

One shelf for books and courses in turn: the week's free book, then a
course and a book, each a cover to swipe, what it is and how long it takes.
"See all" lights the page of Explore it names (`page`, one of `pages`),
where every one of them is.

Fields: `title`, `subtitle`, `limit` (covers, 10 by default), `page`.

```json
{"id": "books-courses", "block": "books-courses", "page": "learn",
 "title": {"en": "Books & courses", "it": "Libri e corsi"}}
```

### `library`

Every book down the foot of a page, with the library's own chips to narrow
it in place (the subjects, the skills) and its groups under them, each a row
of covers. It goes on to the end of the page, so it stands last: the checker
refuses a section after it.

Fields: `title`, `subtitle`, `chapter`, `rule` (see `text`).

```json
{"id": "learn-library", "block": "library", "chapter": true,
 "title": {"en": "Every book", "it": "Tutti i libri"}}
```

### `paths`

Paths of ten cards on one theme, a row of them: each a genre of the bank
(lib/data/genres.dart) with ten cards or more, its cards easy before hard and
a card with a drawing before one without. A theme with twenty cards or more
goes on, deeper, in a second part of ten, and with thirty in a third
(`partsOf`, three parts at most): the row shows each theme at the part the
reader has got to, the first not read through, and the tile says which
(`ECONOMICS · 2/3`). A tile is the subject's colour and mark, the genre's
name, the subject's, and ten steps with the ones read filled.

A tap opens the path's own page (lib/screens/card_path_screen.dart): its
subject, ten cards and about fifteen minutes; its name and part; the moves
its cards train; how far along; the ten in order, read ones ticked, the one
to go on with set apart; and at the foot, always in sight, the way on: start,
go on from card N, the next part, or read it again. Astute+, with a way in:
on the free plan the first two cards of every part are marked free and the
rest locked; the foot says so, and a locked card or "Unlock every path"
opens the plans, which speak of paths (paywall variant `E`). In the viewer,
the card after the two free ones says how many are left and opens the plans
too. The row turns over once a week, the same for every reader, and follows
the subject Explore is narrowed to. With no genre of ten, there is no section.

A path is also reached from an area's own page (lib/screens/area_screen.dart:
the paths of its themes, the moves it trains, more of its cards; opened from
the search before anything is typed and from the area's shelf) and from a
subject's own home in Your journey (lib/screens/subject_home_screen.dart).

Fields: `title`, `subtitle`, `limit` (paths shown, 8 by default).

```json
{"id": "paths", "block": "paths",
 "title": {"en": "Ten-card paths", "it": "Percorsi da 10 carte"}}
```

### `books`

Books in pills: a book's big ideas, four to eight cards in the book's own
order (`book` on a card, lib/data/books.dart). The book of the week, the
same for every reader, is set apart at the head: its cover large on a
ground of its subject's colour, its title and author, why it is worth the
minutes (the prize, the copies sold, the bestseller list), how many ideas
in how many minutes, how far the reader is, and on the free plan that it
is free this week. The other books stand beside it as in a shop's window, two
rows of covers and nothing else (lib/explore/blocks/core/book_wall.dart): a
cover carries its title and its author already, and said again under every
one of them they made the section a screen tall. A begun book has a thin bar
at its cover's foot, one read whole a tick. The window is `books.wallTall`
points tall. On a subject's page, where there are two or three of them, each
is one wide card (`books.wide`): the cover, the title, the author, the ideas
and the minutes. "See all" opens every book at once in a grid. A tap opens
the book's own page: its ideas in order, who recommended it of the people on
`founders`, and the way in (the first two ideas free, the week's book whole).
The window turns once a week; narrowed to a subject it shows that subject's
books, the week's set apart only when it is one of them. With no whole book,
no section. The switch `books.wall` off brings back the week's book over a
row of covers with their titles, authors and dashes.

Fields: `title`, `subtitle`, `only` (`week`: the week's book alone, without
the row after it), `page` (one of `pages`: "See all" lights that page of
Explore instead of opening the grid; without it, or on an app that does not
know the page, the grid).

```json
{"id": "books", "block": "books", "page": "learn",
 "title": {"en": "Books in pills", "it": "Libri in pillole"}}
```

### `learn`

The courses, a row of wide cards (lib/courses/course_wide.dart): the course's
own picture, its subject, its name, how many lessons and minutes, and for one
begun how far along. New ones first on Explore, where the one under way
stands in the row to go on with (`going`) already; on the page of all of them
it leads. A card is `courses.wideRow` points wide in the row and as wide as
the page on the page of all, `courses.wideTall` hundredths of that tall; the
picture shows from `courses.wideFrom` hundredths of its spare height down.
The switch `courses.wide` off brings back the covers side by side.

On the page for every subject the row holds one course of each subject, then
a second of each, the reader's own subjects first. Every `courses.turnDays`
days (7) another subject leads, and a subject with many courses leads with
another of them, so each has its turn.

"See all" opens every course (`MiniCoursesScreen`), with the subjects to
choose from over them (All first, then only the subjects that have a course;
the row stands from `courses.filters` courses on, 2). Under a dozen
(`courses.bySubject`) they stand one under the other; from a dozen they stand
by subject, a row each under its name, the reader's own first, and "See all"
beside a name leaves that subject's alone. A tap opens the course's own page,
and a course finished offers the next of its subject that is not.

A course reaches the phones from the site with no build (docs/COURSES.md):
as many to a subject as there are written.

Fields: `title`, `subtitle`, `limit`, `page` (as `books`), `first` (courses,
by id, to put before the others in this order: a new one, the week's).

```json
{"id": "learn", "block": "learn", "quiet": true, "page": "learn", "limit": 12,
 "first": ["space-how-we-know"]}
```

### `founders`

What founders read: the people who built the companies everyone knows, and
the investors who built Berkshire Hathaway (lib/data/founders.dart), with
the books in pills they recommended in public.

On Explore for every subject, a row of the people, each their face and their
name under it, `founders.face` points wide at the most (a little less where
the next one would not look in from the edge), as an artist stands in a
music app (the switch `founders.faces` off: the large tiles from before, with how
many of the books they recommended are in pills, what they built, and a dash
for each book, filled for the ones read whole). A tap
opens their page: the face, name and what they built, how many books and
ideas, then those books, each its cover, title and author, their words
about it quoted exactly, where and when they said it (a tap opens that
page, so anyone can check), how far the reader is, and a tap anywhere else
opens the book's own page. At its foot, that these are books the person
recommended in public and that they have no connection with Astute, and
who took the photo, under what licence, from Wikimedia Commons, cropped (a
tap opens the photo's page). Fewer than three people, no row.

On a subject's page, where a person would have a book or two, the books of
that subject the people recommended instead, one list and not by person:
each book with its cover, the words of who recommended it, their face and
name beside where they said it, and the others who recommended it too.
None, no section.

The faces are photos free to use from Wikimedia Commons (CC0, public
domain, CC BY or CC BY-SA), cropped square and kept small in the app
(assets/founders/, with CREDITS.md beside them); without one, the initials
of the name stand in. A pick is listed while its book is in the bank and
passed over while it is not, and so is a person with none. Names, roles and
titles are never cut short: a tile is as tall as its words need. With no
`title`, it is called "What founders read" in the reader's language.

Fields: `title`, `subtitle`, `page` (as `books`).

```json
{"id": "founders", "block": "founders", "page": "learn",
 "title": {"en": "What founders read", "it": "Cosa leggono i fondatori"}}
```

### `theme-day`

One of a subject's themes, another each day (lib/explore/blocks/core/
inside_block.dart), only on a subject's page: a row with the theme's own
name: first the cards no other row of the page shows, of them the ones not
read yet, of those the owner's (`pick` in the bank), then the ones whose
question is the shortest to take in (`headlineCost`). The themes take
turns in the bank's order, and one with fewer than three cards has no turn.
Thinking's cards have no themes: there the steps of its path that name their
cards one by one take turns, the ones whose cards are all Thinking's. "See
all" opens the theme whole. How many cards and how large:
`themeDay.count` and `themeDay.size` (docs/REMOTE.md).

Fields: `limit`.

```json
{"id": "theme-day", "block": "theme-day"}
```

### `hard`

The cards readers get wrong most, each under the share of them who had it
right (lib/explore/blocks/core/hard_block.dart), from the first answers the
server counts. Never a card with two ways to answer, whose share would give
it away. Not there until four cards have `hard.answers` answers and no more
than `hard.share` in a hundred right; another deal every day.

Fields: `title`, `subtitle`.

```json
{"id": "hard", "block": "hard"}
```

### `line-of-day`

One sentence worth keeping a day, the same for every reader
(lib/data/day_lines.dart): the words large, who wrote them, and where and
when ("On Liberty, 1859"; the translator for a line first written in
another language), which a tap opens where it was written. A button sends
it on, with where it is from. On Explore for every subject any line; on a
subject's page a line of its themes (thinking, science, life, decisions,
people, money), and none on a page with none. Each line is checked against
the book, letter or talk it comes from, never a line passed around under a
famous name.

Fields: `title`, `subtitle`. The server adds lines to the build's sixty,
writes one for a day (`on`) or takes one away: the key `lines`, beside
`sections` (docs/REMOTE.md, "Beside `sections`, the part may say:").

```json
{"id": "line-of-day", "block": "line-of-day",
 "title": {"en": "Line of the day", "it": "La frase del giorno"}}
```

### `daily-card`

One large card of the day (lib/explore/blocks/core/daily_card_block.dart),
one of seven by its `kind`:

| `kind` | The card | Each item |
|---|---|---|
| `person` | a photo in the person's colour; opens their story | `name`, `line`, `image`, `story` (paragraphs), `accent`, `take`, `source`, `url`, `credit` |
| `number` | a figure over a field of dots that lights up, or a picture; opens where it comes from | `card`, `figure`, `line`, `lit` (the line in the accent), `colour`, `accent`, `dots` (`count`, `lit`, `pace`, seconds the lit ones take, for a figure that is a pace, and `shape` and `litShape`, what each mark is: person, baby, coin, rocket, food, truck, cake, recycle, bottle) or `image`, `story` |
| `side` | cards in a row (`daily.claims` of them a day), each a claim and a scale from Disagree to Agree, the middle too; once the reader has locked in where they stand, everybody else is drawn on the same scale, the reader keeps their place on it and may move it, and the best case each way is a tap away | `card`, `question` (the claim), `sides` (two: `label`, `title`, `text`; the first for the claim, the second against, as the card's own two sides are), `ask`, `left` and `right` (the colours of disagreeing and agreeing) |
| `hard` | a diamond that turns, and a hard question; opens its card | `card`, `question`, `note`, `colour` |
| `story` | a painting or a photo; plays the card's story | `card`, `question`, `image`, `colour` |
| `estimate` | cards in a row (`daily.guesses`), each a bar to pull to a guess; the answer is told on the card with everybody’s guesses on the same bar, and no page opens | `card` (where the figure is from), `question`, `value`, `line` (what is told with it), `low` (0), `high` (100), `step` (1), `unit`, `colour` |
| `poll` | a question with a few answers under a drawing of its own; one is tapped and locked in, and each answer fills to the part of the others that picked it. With no `correct` nobody is right; with one it is told at once, or on the day of `reveal` | `id` (its answers are counted under it), `question`, `options` (two to five), `correct` (0 for the first), `line` (why), `colour`, `art` (an SVG written out, letters as paths; 320 by 128 fills it), `reveal` (a day, as 2027-01-03) |

A `poll` whose answer comes later: `reveal` on the section, with `"per":
"week"`, is the weekday it is told (1 Monday to 7 Sunday), and a `reveal` on
an item is a day of its own. Until then the card says when it comes and how
many have answered, never who is right; on the day it opens on the answer
and who got it wrong, and the morning's notification says it is in, to those
who had answered. An answer nobody knows yet is left out (`correct` and
`line`), and written into the document on its day: the card says it is on
its way until it arrives. From the day after it was answered the card is
folded to a line, which opens it again (`daily.pollFold`); an answer out
while the reader was away waits `daily.owedDays` days for them. `daily.poll`
is how tall it stands with three answers, `daily.pollArt` how tall its
drawing, `daily.polls` how many come at a turn, `daily.ask` whether it can be
sent to a friend.

What everybody says on a `side`, an `estimate` and a `poll` is counted by the
server as they lock it in (sayDaily, functions/src/says.ts) and moves on the
card while it is open (`daily.live`, in seconds). With fewer than
`daily.othersMin` the card says the reader is among the first, and never
makes a number up; `daily.others` off leaves the others out. `daily.confirm`
off takes a tap, or a lifted finger, for the answer. `daily.goOn` goes on to
the next card by itself after so many seconds, `daily.resume` opens a row on
the first card not answered.

`look` gives a kind its shape: `card` (the default) one large card; `open`,
for a number, no card at all, its dots lighting the black of the page; `row`,
for hard questions and stories, several to swipe: black cards edged in
their subject's colour (one with an `image` has it behind), followed by the
bank's hardest cards, and posters. A row shows
`daily.row` items, the next ones each time, the ones not read first. A
story's `focus` (-100 left to 100 right) is where to look in a picture wider
than its poster.

Which days it is met on is its `audience.weekdays`. Which item it shows is
counted from the Monday of `start`: a new one each week with `"per":
"week"`, else a new one each time a day of its comes round. After the last
the first is back, so items added at the end are met in turn. An item whose
card is gone is passed over. Pictures are files of web/cards/daily/, with
who made them in its CREDITS.md. Words are for every language or per
language. Not on a subject's page.

That it changes every day is said on it: over its title the day of the week,
and under the card what tomorrow's is ("Tomorrow: Person of the week"), read
from the other `daily-card` sections of the document and their weekdays
(switches `daily.weekday` and `daily.tomorrow`).

`givesWay` leaves some of its days to another block, on the builds that know
it: `{"to": "daily-drawn", "weekdays": [6]}`. An older build does not read it
and shows this card on those days too, so its day is never empty.

Fields: `title`, `subtitle`, `kind`, `look`, `per`, `start`, `items`, `givesWay`,
and the words of its buttons and lines: `button`, `take`, `sourceWord`,
`photoWord`, those of `side` (`share` with `{n}`, `alone`, `first`), `lock`,
`next`, those of `estimate` (`said`, `away` and `closer` with `{n}`, `exact`,
`first`) and those of `poll` (`many`, `same`, `wrong` and `wrongToo` with
`{n}`, `later` with `{day}`, `got`, `missed`, `soon`, `back`, `first`, `ask`).

### `daily-drawn`

The day's own thing when it is a row of drawn cards, large and whole
(DailyDrawnBlock, in the same file): "Hands on" on Saturday, "True stories"
on Sunday. Each item is a card with its poster (`{"card": "<id>"}`, one that
web/cards/thumbs/poster/ has); `daily.row` of them a day, the next ones every
time the day comes round, the ones not read first. A tap opens the card among
those of its row. `daily.drawn` is how tall they stand, in points. It says
the day and what tomorrow brings as `daily-card` does.

Fields: `title`, `subtitle`, `kind` (`drawn`), `per`, `start`, `items`.

```json
{"id": "daily-hands", "block": "daily-drawn", "kind": "drawn",
 "audience": {"weekdays": [6]}, "start": "2026-12-28",
 "title": {"en": "Hands on", "it": "Mettici le mani"},
 "items": [{"card": "maths-stack-the-books"}, {"card": "food-cut-the-farmland"}]}
```

### `news-today`

The latest news, reasoned: the paper the server writes each morning
(functions/src/news.ts, lib/data/news_paper.dart). On Explore for every
subject, the newest paper's front page, the world's most important stories
of the morning, five at most; on a subject's page, the subject's own stories
of the week. A tap on a story opens its page (lib/widgets/news/
news_story_page.dart) and counts it read. No story, no section. The day of
the paper stands by the title, as a paper dates its front.

`look` lays it out (lib/widgets/news/news_looks.dart), black and quiet, the
only colour each story's subject:

| `look` | The news |
|---|---|
| `front` (the default) | a front page: the lead story on a panel of its own, its headline, its two lines and the outlets that report it, named and counted; every other story under it, the same, a hairline between |
| `lead` | one story leads, large: its headline, why it matters (the story's own step of what it means, beside a rule in its subject's colour) and its outlets; then two more as compact rows, where each is filed, how many outlets report it and when, over its headline |
| `pager` | a story to a card, each across the page and as tall as the tallest, the next a swipe away, dots under them that say how many: its headline, its two lines, why it matters and its outlets at its foot |

Fields: `title`, `subtitle`, `look`, `size` (`s`, `m` — the default — or `l`:
the cards of `row` taller and wider, the headline of `front`, `lead` and
`pager` larger; for a day of big news).

```json
{"id": "news-today", "block": "news-today", "look": "lead",
 "title": {"en": "Latest news", "it": "Ultime notizie"}}
```

### `video-cards`

Cards that are short films (lib/data/video_cards.dart), in a section of
their own: one large across the page, its first frame, or more in a row;
a tap opens one to the whole screen and plays it (lib/widgets/
video_card.dart). On a subject's page, that subject's.

A film is also a card like any other, without this section: the feed deals
it, the day's film first, and so do the shelves that lay any card as a tile
from a query that names no kinds of question nor levels (`cover`,
`carousel`, `grid`, `bento`, `hero`, `pair`, `stack`, `ticker`). Its tile
is its subject's colour with its question in the reader's language, a play
mark in its corner and how long it runs where the tile has room; a tap plays
it out of its tile, never opens it as a card to read, and counts it read.

Fields: `title`, `subtitle`.

```json
{"id": "videos", "block": "video-cards",
 "title": {"en": "Cards to watch", "it": "Carte da guardare"}}
```

## The shelves Explore always had

Each draws its shelf exactly as Explore drew it, from the same reckoning
(`ExploreShelves`): the server's Explore when it has answered, the phone's own
before it, narrowed to the subject chip, dealt once a day from what the reader
had not read. Each tells the page which cards it shows (`ExploreShelves.lay`),
and the rows that choose their own (the theme's, the feed) put those last, so
a card is met once on a page. They deal their own cards; most take the section's `title` and
`subtitle` in place of their own. The themed rows among them (marked ★) also
take a `source` that picks their cards, a `size` and a `style`, and all of it
can be sent for every row of a theme at once, placed or added by the day's
rota: see "Themed rows from the server" below. The rows marked ◆ take a
`size` and a `style` too. The build's own list
(`own_explore.dart`, and `remote/examples/explore-today.json`) gives them ids
that are the names their shelves have always been measured under.

| `block` | The shelf | Its own fields |
|---|---|---|
| `nothing-here` | "Nothing in Cinema yet", on a subject the bank holds no card of, and only there. Not a shelf; no gap of its own. Not in the served document: no subject is empty, and an older build says it over full pages | — |
| `offline` | "You are offline", while Explore is the copy kept from the last time the phone had signal. Not a shelf; no gap of its own | — |
| `today` | Today's shelf, the same for everyone and only today, at the big tile | `title`, `subtitle`, `limit` (8) |
| `top` | The readers' top of the week or of the month, each card on its number: real readers' counts only, shown from five cards held by three readers each. Until then Astute's own ten stand in its place, "Astute’s top ten", on their numbers, in the same row at the same height: ten of the cards the owner loves most (`pick` 2 in the bank), the next ten every Monday, the same for everyone, and on a subject's page that subject's, if it has ten. The drawn ones come first, whole, as their own picture at `explore.posterTop` points across (switch `explore.posters`), and a subject's ten always hold `explore.topTenBest` of its best. With `explore.topTen` off (docs/REMOTE.md), or too few cards, they are "Astute’s picks · Picked by Astute while the readers' list fills up", without the numbers. `title` and `subtitle` name the readers' list and are never put over Astute's | `title`, `subtitle` |
| `loved` | Loved since the start, not read yet: real readers' counts for good, held to the top list's numbers, and no shelf until they are met | `title`, `subtitle` |
| `asking` | A question from every subject, as rows | `title`, `subtitle`, `limit` (6) |
| `mine` | The reader's own subject: the one they pushed up, or read most of | `title`, `subtitle` |
| `where-you-live` | The cards about the reader's place, or the tile that offers to switch it on | `title`, `subtitle` |
| `month` ◆ | A month of one subject | `title`, `subtitle`, `size` |
| `numbers` ★ | Numbers that surprise, the figure set large | `title`, `subtitle`, `source`, `size` |
| `debates` ★ | Pick a side, with the "or" to slide | `title`, `subtitle`, `source`, `size` |
| `sharpest` ★ | For the sharpest | `title`, `subtitle`, `source`, `size` |
| `origins` ★ | Where it came from | `title`, `subtitle`, `source`, `size` |
| `stories` ★ | True stories, played a beat at a time | `title`, `subtitle`, `source`, `size` |
| `true-false` ★ | True or false, decided on the shelf, with spot the false one under it | `title`, `subtitle`, `source`, `size`, `spot` (true) |
| `spot-false` | Spot the false one, on its own | — |
| `came-back` ◆ | The cards that came back, to answer again | `title`, `subtitle`, `size` |
| `move-sampling`, `move-compared` ◆ | The two questions to ask of a number | `title`, `subtitle`, `size` |
| `work` ◆ | Work it out: every way to play a number, with the points left | `title`, `subtitle`, `size` |
| `unmask` ★ | Charts that mislead: "This chart misleads. Can you see how?", then the trick said and the same numbers drawn fairly | `title`, `subtitle`, `source`, `size`, `look`: `before-after` (the default: the original and the corrected chart one over the other, each named), `in-place` (the chart turns fair where it stands, with a switch back to the original) or `current` (the first version, "Unmask the chart") |
| `how-sure` ★ | How sure am I, and why (its own frame: `title` is the question set large, `subtitle` the word over it) | `title`, `subtitle`, `source`, `size` |
| `what-if` ★ | What if it's true | `title`, `subtitle`, `source`, `size` |
| `series` ★ | A few cards that only make the point together (sets the app makes: no `source`) | `title`, `subtitle`, `size` |
| `sixty` ★ | Sixty seconds: eight claims against the clock | `title`, `subtitle`, `source`, `size` |
| `mood` | Your mood, your minutes (its own frame) | — |
| `did-you-know` ★ | Did you know (its own frame) | `title`, `subtitle`, `source`, `size` |
| `surprise` ★ | Not sure where to start: one card from anywhere (a `source` narrows the anywhere) | `title`, `subtitle`, `source`, `size` |
| `practical` ★ | Something to use before tonight | `title`, `subtitle`, `source`, `size` |
| `skills` | Every skill in one row, the reader's own first, each a tap from its page with its cards, books and courses; for every subject only | — |
| `learn-for` | For one thing the reader wants to learn ("To learn: Persuasion"): cards that train it, the books for its area, the mini-courses and courses of its themes. The app adds one or two a day itself, the reader's skills in turn; none for a reader with no skill picked and no aim | `skill` (a key of lib/data/skills.dart), `index` (0, the day's first, or 1, its second) |

```json
{"id": "today", "block": "today", "gap": 0,
 "title": {"en": "Today's shelf", "it": "Lo scaffale di oggi"}, "limit": 10}
```

## Themed rows from the server

The themed rows — `stories`, `debates` (Pick a side), `did-you-know`,
`origins` (Where it came from), `true-false`, `practical`, `sharpest`,
`what-if`, `series`, `unmask`, `how-sure`, `sixty`, `surprise` and `numbers` —
can be changed entirely from the server, without a build: their words, which
cards they show, how big they are, their colour, whether they are on the page
at all, and which of them the day's rota shows. Two keys of the `explore`
part, beside `sections`, say it (lib/explore/theme_rules.dart):

- **`themes`** — one entry per themed block. Its fields are given to *every*
  section that block draws: the ones the document places and the ones the
  day's rota adds (`day-origins`, …), which have no words of their own. A
  section's own field wins over the theme's; the theme's wins over the app's.
  - `title`, `subtitle` — one string, or one per language with `en`, which
    every other language falls back on.
  - `source` — which cards: `{"ids": [...]}`, `{"query": {...}}` or both
    (below).
  - `size` — `s`, `m` (the size the row always had) or `l`.
  - `style` — `accent` and `tint` (see "Size and style").
  - `look` (`unmask`), `spot` (`true-false`) — as on the block.
  - `off` — `true` takes the row off the page altogether: the document's
    own sections of that block and the rota's.
  - `dates` — a list of spans, `{"from": "YYYY-MM-DD", "until": "YYYY-MM-DD",
    …fields}`, both days included: on those days their fields lie over the
    theme's (a Christmas title for a week, a row off for a weekend).
- **`rota`** — the day's turn of themed rows (lib/explore/daily_rows.dart,
  with `"daily": true` and `"dailyThemes": true`): `order`, the rows it
  turns through, in that order (any themed rows; the default is the
  thirteen); `perDay`, how many a day, 0 to 6 (3). The turn is the same
  for everybody on a day, and no row comes two days running while there
  are more rows than twice `perDay`.

**Which cards: `source`.** Without one, a row deals its own cards for the
day, as it always has, leaning to the reader (below). With one:

| `source` | The cards |
|---|---|
| `{"ids": [...]}` | those cards, in that order — the ones the reader had not read when the day was dealt first. A card the phone has not got, that is retired, of another subject than the chip in view, or that the row cannot draw (a card with no side to pick for Pick a side, no claim for true or false, no number for numbers) is passed over |
| `{"query": {...}}` | the theme's own cards that the query lets through — `subjects`, `genres` (lib/data/genres.dart ids, `economics.pricing_tricks`), `principles` (the moves a card trains: `baseRate`, `sampling`, `anchoring`…), `formats`, `difficulty`, `unread`, `perSubject` (2), `limit` — in the day's order, the unread first, leaning to the reader |
| both | the ids first, then the query's |

When a source gives fewer cards than the row needs (4 for most, 3 for what
if and how sure, 8 for sixty seconds), the row is filled from the day's own
deal, so a mistyped id never empties a row. A section's `limit` caps it;
otherwise a row shows as many ids as it names, or its usual eight.
`series` is the one themed row without a `source`: its sets are made by the
app.

**For the reader.** With no `ids`, the cards of each themed row lean to the
reader's own areas and skills — the areas of life they aim at
(AppState.aims) and what they want to learn (AppState.skills): every other
place in the row goes to a card in one of them (its genre, the move it
trains, its subject), starting with the first, so at least half the row is
theirs wherever enough cards are, and the rest stays anybody's, so a row is
still a theme and not one subject's shelf. Deterministic for a day; a reader
with no areas and no skills gets everybody's deal, unchanged
(`readerLean`, lib/data/learn_for.dart; `pickLeaning`,
lib/data/themed_shelves.dart). The round of sixty seconds, the series, the
month and the moves stay everybody's.

**A worked example: Where it came from.** A new name, a new line, five cards
picked by hand, larger, on every phone from the next time Explore is read:

```json
{"themes": {
  "origins": {
    "title": {"en": "Where it all began", "it": "Dove è cominciato tutto"},
    "subtitle": {"en": "The first time, for things you use every day",
                 "it": "La prima volta delle cose di tutti i giorni"},
    "source": {"ids": ["economics-digital-money-1", "language-false-origins-3",
                       "sport-ancient-2", "weird_facts-local-bans-6",
                       "art-synthetics-6"]},
    "size": "l"
  },
  "sixty": {"off": true}
},
 "rota": {"order": ["origins", "stories", "debates", "did-you-know", "true-false",
                    "practical", "what-if", "surprise"], "perDay": 2}}
```

Edit `remote/explore.json`, then `python3 tool/remote/bundle.py`,
`python3 tool/remote/bundle.py --check` and `pytest tool/remote`: the checker
reads `themes` and `rota` as it reads sections — every field against the
block's own, a card that is not in the bank, retired or about a place, a row
that is not a themed row, a span that ends before it starts, a rota longer
than a day can hold — and refuses the document until it is right.

Builds before this one read no `themes`, no `rota` and no `source` on a
themed row: they draw the rows as the document places them, with the app's
words and the day's cards.

## Size and style

Every section may say how big it is and what colour it is drawn in. Which
`size` a block takes:

| Blocks | `size` | What it changes |
|---|---|---|
| `carousel` | `xs`, `s`, `m`, `l`, `xl` | the tile (above) |
| `grid`, `bento` | — (`columns`, `shape`, `items`) | the boxes |
| `hero` | `m`, `l`, `xl` | the card's height |
| `pair`, `list`, `stack` | `s`, `m`, `l` | the tiles |
| `ticker` | `xs`, `s`, `m` | the line |
| `banner`, `single` | their own steps (above) | the card |
| the themed rows ★, `month`, `came-back`, `move-sampling`, `move-compared`, `work` | `s` (0.86×), `m` (as always), `l` (1.2×) | the row's cards, wider and taller; at `l` the row's name a little larger |
| `news-today` | `s`, `m`, `l` | the `row`'s cards taller (and wider on a wide phone), the headline of `front`, `lead`, `pager` larger |
| the rest (the cover, books, the feed, games, text…) | — | drawn at their own size |

`style`, besides what a block reads of it (`style.align` of `text`,
`style.tone` of the bets…), takes two keys on **any** section:

| `style` | What it does |
|---|---|
| `accent` | `#RRGGBB`: the colour the section's name is set in (every shelf with a name, did you know, how sure) |
| `tint` | `#RRGGBB`: a soft wash of that colour behind the whole section, a fill and never an outline, deeper at night than on paper |

Both can be sent for a themed row through `themes` (and for some days only
through its `dates`), so the rota's rows take them too
(lib/widgets/explore/section_look.dart).

```json
{"id": "big-news", "block": "news-today", "look": "lead", "size": "l",
 "style": {"tint": "#2B5CFF"},
 "title": {"en": "The big story", "it": "La notizia del giorno"}}
```

## Special themes: `events`

A special theme for some days — Christmas, the summer, an eclipse — is sent
with the document too (lib/explore/explore_event.dart). `events` is a list;
the first whose `audience` lets the reader in is the day's (the same rule
every section is aimed with: `from`, `until`, `languages`, `plus`,
`rollout`… docs/REMOTE.md), so its days are its `from` and `until`:

| Field | What it says |
|---|---|
| `id` | its name: the banner is the section `event-<id>` |
| `audience` | who and when; the checker asks for `from` or `until`, so an event always ends |
| `accent` | `#RRGGBB`: the banner's colour, and the colour of the names of the event's own sections |
| `tint` | `#RRGGBB`: a soft wash at the top of the page, behind the shelves, fading within a screen's height |
| `banner` | the panel that opens the page (the `event` block): `kicker`, `title` (required), `subtitle`, `art` — `snow`, `stars`, `lights` or `none`, drawn by the app in fills, the same every time; `false` for none |
| `after` | the id of the section the event's own sections follow (after the banner when not given) |
| `sections` | sections for those days only, as any section — a row of Christmas cards (`origins` with a `source`), a countdown, a text |
| `themes` | as `themes` above, laid over the document's for those days, block by block, field by field |

The `event` block can also be placed by the document like any section, with
`title`, `subtitle`, `kicker`, `accent` and `art`:

```json
{"id": "eclipse-banner", "block": "event", "accent": "#20264A", "art": "stars",
 "title": {"en": "The eclipse is on Wednesday"},
 "audience": {"from": "2027-07-30", "until": "2027-08-02"}}
```

A worked example, Christmas week:

```json
{"events": [{
  "id": "christmas",
  "audience": {"from": "2026-12-20", "until": "2026-12-26"},
  "accent": "#9E1B32",
  "tint": "#1E5B3A",
  "banner": {"kicker": {"en": "Christmas week", "it": "Settimana di Natale"},
             "title": {"en": "Twelve cards of Christmas", "it": "Dodici carte di Natale"},
             "subtitle": {"en": "Where the tree, the carols and the cards came from",
                          "it": "Da dove vengono l'albero, i canti e i biglietti"},
             "art": "snow"},
  "after": "cover",
  "sections": [
    {"id": "xmas-origins", "block": "origins", "size": "l",
     "title": {"en": "Where Christmas came from", "it": "Da dove viene il Natale"},
     "source": {"ids": ["economics-digital-money-1", "language-false-origins-3",
                        "sport-ancient-2", "weird_facts-local-bans-6"]}}
  ],
  "themes": {"surprise": {"title": {"en": "A card under the tree"}},
             "sixty": {"off": true}}
}]}
```

Builds before this one read no `events` and draw no `event` block: Explore is
the document's own on those days.
