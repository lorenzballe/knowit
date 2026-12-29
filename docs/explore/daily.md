# The top slot: Today's challenge and Today's three, played from the server

The box at the top of Explore for every subject (**Today's challenge**, the
white "Play") and the box at the top of each subject's page (**Today's
three**) are one block, `three` (lib/explore/blocks/bets/three.dart). Its
section can carry a `slot`: what the box holds, per subject and per day.
The app reads it in lib/explore/blocks/bets/daily_slot.dart; the covers are
drawn in slot_cover.dart; `python3 tool/remote/bundle.py` refuses a slot
that does not check (tool/remote/parts/explore_blocks/slot.py).

## Without a slot (the build's own day)

* **Explore for every subject**: Today's five, dealt from the date alone, the
  same five for everyone ("The same five for everyone today"). The cards
  chosen by hand (`pick` 1 or 2 in the bank) come first: each subject's in
  turn, one each time the five come round to it, so none is back before all
  have been; a subject with fewer than twelve (`kFiveTurns`) is made up with
  its shortest questions. Asked from the easiest to the hardest.
* **A subject's page**: three of *that subject's* cards, picked for the
  reader (`DailyDeal.personal`): the next ones round the subject's daily
  circle that they have not read or answered, the chosen ones first (three a
  day of a subject with many, one a day of a subject with few, `kThreeSpan`),
  leaning to their level in the subject (easy until five answers; then hard
  from 75 % right, medium from 50 %), to the areas they aim at and to short
  questions; never the five's card of it. Kept all day.

  What is asked is changed with no build: mark a card in the bank (`pick`),
  or take its mark away, and every phone deals from it once its bank is
  fresh. The line under the button says
  **"Picked for you today. About a minute."** — "the same for everyone" is
  said only when the server picked the cards.

## A worked example

```json
{
  "id": "three",
  "block": "three",
  "gap": 6,
  "slot": {
    "height": "standard",
    "title": {"en": "Today's three", "it": "I tre di oggi"},
    "picks": [
      {
        "subject": "nature",
        "date": "2026-12-24",
        "format": "quiz",
        "height": "tall",
        "ids": ["nature-adaptation-2", "nature-animal-minds-3",
                "nature-ancient-trees-8", "nature-animal-minds-2"],
        "title": {"en": "Christmas four"},
        "line": {"en": "The same four for everyone tonight."}
      },
      {
        "subject": "history",
        "from": "2026-12-26", "until": "2026-12-28",
        "format": "video", "height": "hero",
        "ids": ["video-eratosthenes"]
      },
      {
        "subject": "*", "weekdays": [7],
        "format": "story", "count": 1,
        "filter": {"difficulty": "easy"}
      },
      {
        "subject": "space", "date": "2027-01-01",
        "format": "link", "ids": ["space-1"],
        "link": {"courses": "space"},
        "button": {"en": "See the courses"}
      },
      {
        "subject": "all", "date": "2027-01-01",
        "format": "quiz", "count": 4, "opens": "story",
        "filter": {"kinds": ["trueOrFalse"]},
        "title": {"en": "New Year: true or false"},
        "subtitle": {"en": "Four claims. One score."}
      }
    ]
  }
}
```

The same document, checked, is `remote/examples/explore-slot.json`. To use
it, copy its `slot` into the `three` section of `remote/explore.json`, then
`python3 tool/remote/bundle.py` (and `--check`, `pytest tool/remote`).

## The fields

`slot` (all optional):

| field | what |
|---|---|
| `picks` | the list of picks; **the first that matches the page and the day wins** |
| `height` | the default height for every pick (below) |
| `title`, `subtitle`, `line`, `button` | default words for every pick (below) |

A pick:

| field | what | if left out |
|---|---|---|
| `subject` | a subject key (`nature`), a list of them, `"*"` (every subject's page) or `"all"` (Explore for every subject) | `"*"` |
| `date` | `"yyyy-mm-dd"` or a list of days, on the reader's calendar | every day |
| `from`, `until` | first and last day, inclusive | — |
| `weekdays` | `1` Monday … `7` Sunday | — |
| `format` | `quiz`, `card`, `story`, `video`, `link` (below) | `quiz` |
| `ids` | the cards, in order | — |
| `cards` | the cards, each `{"id": "...", "opens": "story"}` | — |
| `count` | how many cards, 1 to 8 | all named; else 3 on a subject's page, 5 on Explore |
| `filter` | when no cards are named: `kinds` (`trueOrFalse`, `pickOne`, `number`, `estimate`), `difficulty` (`easy`/`medium`/`hard` or a list), `subjects` (on `"all"` only) | — |
| `height` | `compact`, `standard`, `tall`, `hero` | the slot's, else `standard` |
| `opens` | what a tap on a card opens: `card`, `story`, `video`, `link` | `card` |
| `link` | `{"course": id}`, `{"book": id}`, `{"subject": key}` or `{"courses": key or "all"}` | — |
| `title` | the small capitals at the top | Today's three / Today's challenge; "Today's pick" for another number or format |
| `subtitle` | a line under the title (on the challenge: its big head) | none (challenge: "Five questions. Five subjects. One score.", or "N questions. One score.") |
| `line` | the small line under the button | "The same three for everyone today" (a pick) / "Picked for you today" (the reader's own) |
| `button` | the button's label (challenge and covers) | Play / Watch / Open |

Words are one string for every language, or `{"en": ..., "it": ...}` with
English as the fallback. Every string can also be replaced app-wide in
`remote/strings/<lang>.json` (`threeTitle`, `threeSame`, `threePicked`,
`slotTitle`, `slotSame`, `slotPicked`, `slotOpen`, `slotWatch`, `slotHead`,
`fiveTitle`, `fiveIntroHead`, `fiveIntroLine`, `fiveStart`).

### Formats

* **quiz** — the day's game: each card answered, locked in and explained,
  then the score. On a subject's page only that subject's cards are played
  (another subject's card named is left out); only cards a quiz can ask (a
  pick of two or three, or a share 0–100 %).
* **card** — a cover: one card set large, or a few as rows; the button (and
  each row) opens the cards in the deck viewer.
* **story** — a cover; "Play" plays the card full screen as a story
  (StoryPlayer), whose last screen opens the card.
* **video** — a cover with the film's first frame; "Watch" plays the video
  card full screen (VideoCardScreen). Video cards only (`video-eratosthenes`).
* **link** — a cover whose button opens the `link`: a course, a book's page,
  a subject's page in Explore, or the courses of a subject.

### Heights

* `compact` — as tall as what it holds, the question set smaller.
* `standard` — as tall as what it holds (the default).
* `tall` — at least two thirds of the screen: the question larger and
  balanced in the room, the answers and the button at the foot.
* `hero` — the whole screen under the status bar.

The card is never taller than what it holds at `compact`/`standard`, so it
has no band of nothing under its last line; what an answer comes to grows
it gently (AnimatedSize).

## Safe fallbacks

* A `format`, `height` or `opens` this build does not know: the build's own
  day (for `format`), `standard`, `card`.
* A pick whose cards come to none on the page (all unknown, retired, of
  another subject, a `video` pick with no film of the subject): the build's
  own day.
* A `link` to nothing this build has: the card opens instead.
* Builds that know nothing of `slot` pass over it and show their own day.
* The cards are kept for the day once dealt; changing the pick on the
  server deals afresh (the pick's signature is part of the key).

## Counting

The server counts a play of today's game (functions/src/daily.ts) only when
it is exactly three cards of one subject, or five of five subjects. A slot of
another number is played and scored on the phone, and its result speaks of
how often readers get each card right rather than of today's players.
