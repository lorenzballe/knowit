# The app, from the server

Almost everything a reader sees can change without a release: the words, the
shelves of Explore and their sizes, which switches are on and for whom, how
every screen is dressed, whole screens and games that no build has ever seen,
and the cards themselves — whose insides can be anything at all. This page is
how that works, and the rules every part keeps. What still needs a build is
said at the end.

## The road

```
remote/                     the sources, reviewed like code
  app.json                  update gate, switches, tunables, experiments
  strings/<language>.json   words that replace the build's own
  explore.json              the shelves of Explore (null: the build's own)
  looks.json                which finished look is worn (null: as built)
  messages.json             banners, cards and sheets in Today, Explore, Profile, Library
  profile.json              Profile's sections: order, hidden, heads
  paywall.json              the paywall's look, plan, offering, headlines (never prices)
  onboarding.json           the first run's question steps and pages
  games.json                the challenges' games: order, on/off, words, picks
  notifications.json        the daily nudge's words by date, lapse messages on/off
  people.json               What founders read: people, photos, books, order (null: as built)
  paths.json                a path for every subject and every skill: promises, chapters, steps, books, search words
  steps.json                the steps of the paths that are not cards: things to read and things to do
  style.json                how the app is dressed: colours, letters, gaps, corners, pace, screen by screen
  pages/<id>/               whole screens and games of ours: page.html, page.json, assets/
  examples/                 a ready example of each, to copy
  today.json                days of Today played by hand (null: every day the reader's own)
  cards/<id>/               cards published from the server: card.json, page.html, assets/
  books/<id>/               books from the server: a new cover, a change, or a whole new book
tool/remote/check.py        every part checked by tool/remote/parts/<part>.py
tool/remote/bundle.py       one document, written twice from the same bytes:
  lib/remote/embedded_config.dart   baked into the build (offline, first run)
  web/remote/config.json            published with the site, beside
  web/remote/version.json           a note naming it by hash
  web/cards/remote/<id>.html        each server card's page, named in the document by its hash
  web/cards/remote/books/           each book's cover, summary and recordings, named by hash
  web/cards/remote/screens/         each whole screen of ours, named by hash
  assets/books/                     the same covers and summaries, carried in the build
```

The deploy (`.github/workflows/deploy.yml`) checks the sources, refuses a stale
copy, and publishes `web/remote/` at `https://astutetheapp.com/remote/`. A
change merged to `main` reaches the site with the next deploy.

The phone (`lib/remote/remote.dart`):

- **restores** the last document it downloaded, before anything reads a part;
- **refreshes** at every launch and every return to the app — never more than
  twice a minute — asking the note first and the document only when the note
  names another;
- **takes a newer document up the moment it arrives**, and bumps
  `Remote.revision`; the app's root listens and redraws everything.

The cards travel the bank's road instead (`tool/cards/`, `web/cards/`), and are
adopted at the next start: a deck on the table is never re-dealt. A free
card's page travels alone and is fetched when its card is near (Free cards,
below).

## The rules every part keeps

1. **The build's own app is the floor.** With no document, a broken one, or
   none of a part, the app is exactly what the build shipped. A part the
   server sends as null means "as built".
2. **Refuse item by item, never whole.** A shelf, a look, a string, a switch
   this build cannot read is skipped; the rest of its part still applies.
3. **An older build skips what it does not know.** A block type, a look, a
   rule key it has never heard of is passed over silently. Anything that needs
   a newer build says so with `{"minBuild": n}` in its audience.
4. **Checked before it ships.** Every part has a checker in
   `tool/remote/parts/`; nothing is bundled while one fails. A checker's
   problems name the file, the item and what to change.
5. **Seen before it ships.** Anything a reader will look at is rendered on
   three phones (`tool/*_shots.dart`, `tool/cards/card_check.cjs`) and looked
   at, as with the cards.

## Who a thing is for, and when

Anything in the document can carry an `audience`, read by `Audience.allows`
(`lib/remote/remote.dart`). Every key must hold; a key this build does not
know makes the rule false.

| Key | Holds when |
|---|---|
| `platforms` | the platform is listed: `ios`, `android`, `web` |
| `minBuild`, `maxBuild` | the build number is in range, inclusive |
| `has` | the build has all that is listed, by name (`tool/remote/parts/app_has.json`, `kBuildHas` in `lib/remote/remote.dart`): `lessons`, the paths told in lessons. For what tells of something new: the two stores number their builds apart, so `minBuild` cannot say it for both. A build that brings something worth telling adds its name in both places |
| `languages` | the app's language is listed: `it`, `en`, … |
| `plus` | `true`: Astute+ only; `false`: free plan only |
| `trial` | `true`: in a free trial or the gift now; `false`: not (builds with the screens kit) |
| `gift` | `true`: in the gift now; `false`: not |
| `lapsed` | `true`: had Astute+, a trial or the gift, and has it no more |
| `freeLeft` | so many days are left of the trial or the gift, today among them: at least `3`, or `[1, 3]`; never holds outside one |
| `doneToday` | `true`: the day's five are finished; `false`: not yet |
| `doneDays`, `streak`, `read` | days finished in the last thirty, the streak, the cards read: at least `7`, or `[7, 14]` |
| `minDays`, `maxDays` | days since the install are in range, inclusive |
| `joinedFrom`, `joinedBefore` | the app was first opened on this phone on that day or after; before that day: `2027-01-10`. What is new is said to who had the app before it (`joinedBefore`: the day after the build came out), never to who has only just found it |
| `from`, `until` | today, on the phone's calendar, is in range: `2026-10-20` |
| `weekdays` | today is listed; Monday is 1, Sunday 7 |
| `hours` | the hour is in `[from, to)`; `[22, 3]` runs across midnight |
| `rollout` | the phone is in the first n% (0–100), split by `salt` or the thing's own name |
| `all`, `any`, `not` | lists of rules, and one rule negated |

The seven from `gift` on, `joinedFrom`, `joinedBefore` and `has` are read by builds
from January 2027; an older one does not know them, and so leaves out what
carries them.

Experiments: `Audience.variantOf(name, variants, weights)` gives each phone
one variant, the same every time.

## The parts

### `app` — the gate, switches, numbers and experiments

`remote/app.json`, every key optional, null or `{}` for none:

```json
{
 "gate": {
  "minBuild": {"ios": 7, "android": 7},
  "blocked": [5, 6],
  "suggestBuild": {"ios": 8, "android": 8},
  "pause": {"on": false, "audience": {"platforms": ["android"]}},
  "message": {"pause": {"it": "Torniamo entro un'ora.", "en": "Back within the hour."}}
 },
 "flags": {"review.ask": {"on": false, "audience": {"maxBuild": 9}}},
 "tunables": {"push.askGapDays": 2, "push.times": ["07:45", "13:00", "21:30"]},
 "experiments": {
  "push.firstAsk": {"variants": ["cameBack", "firstDay"], "weights": [1, 1], "audience": {"rollout": 20}}
 }
}
```

The build number every rule is measured by (`Remote.build`, the `+n` of the
version: CFBundleVersion, versionCode) is read in `main()` before anything
else, by `lib/remote/build_number.dart`; a phone that cannot say is build 0,
which no `minBuild` lets in and no gate sends to the store.

#### The update gate (`gate`)

`lib/remote/gate.dart` decides it; `lib/screens/gate_screen.dart` shows it.

- **Update** — `minBuild` per store (`ios`, `android`) and `blocked`, a list
  of builds for every store or one per store (`{"android": [12]}`): a build
  below the one or named in the other gets a full screen, "Update Astute",
  with one button to its store page (`lib/store_links.dart`, the site's own
  addresses, held to `tool/site/chrome.py` by `tool/remote/test_app.py`).
  Nothing of the app is built under it.
- **Suggest** — `suggestBuild` per store: a window, "A new version of Astute
  is ready", Update or Later. The same build is said again `again` days later
  (7), `times` times in all (3); a newer one starts the count again. It rises
  at a moment that costs the reader nothing: never on the day of the install,
  the tabs on top, nothing else asked in the sitting, before the first card is
  thrown or once the day is done. Nothing else is asked in the sitting it
  rises in.
- **What the new version brings** — `news`, three lines at most, each a few
  strong words (`title`, 60 characters) and where there is one a quieter line
  (`line`, 120), by language, English for a language left out; they stand
  under the title of the window and of the update's full screen. `title` says
  the server's own title for a screen (`hard`, `soft`, `pause`; 60), and
  `picture` puts a picture from our own site across the top in place of the
  fan of cards (3 wide to 2 tall, about 1200 points; the window opens without
  it when it does not come in four seconds). Such a picture goes in
  `web/remote/pictures/`, 400 KB at the most, and is named
  `https://astutetheapp.com/remote/pictures/<name>.webp`; the checker looks
  that it is there. A changed picture takes another name, or phones keep the
  old one.
- **Pause** — `{"on": true, "audience": {…}}`: a full screen, "Astute is
  taking a short break", for an emergency the app cannot ride out (a backend
  that is down, a release that does damage), with Try again, which asks the
  server at once. A pause aimed by the plan or the days since the install
  waits for the app's state to be read; any other holds from the first frame.
- **Message** — the server's own line for a screen (`hard`, `soft`,
  `pause`), by language, in place of the build's line under the title; plain
  text, 300 characters at most. A language it leaves out keeps the build's
  line. Buttons, and a title the server does not set, are words like any
  other (`strings`).

An update goes before a pause: it is the one thing the reader can do about
either. The gate is decided before the first frame — `main()` restores the
document kept from the last run and reads the build before `runApp` — so it
holds on a phone that is offline and on one whose state never finishes
loading, and it sits above the navigator, so nothing the app pushes is
drawn over it. A newer document takes effect the moment it arrives: a gate
closing over a running app keeps it alive underneath and asks it nothing;
every return to the app asks the server again, so a gate lifted there lifts
on the phones. The web app has no store and is never sent to update; a pause
can reach it.

**Careful:** a `minBuild` above the newest build in the store locks every
reader out until the document is put right, and no checker can know which
build the store has. Check it against App Store Connect and the Play Console.

**On the day a new version is in the store** (and not before: until then the
store has nothing newer to give), write its build number and what it brings:

```json
{"gate": {
  "suggestBuild": {"ios": 60, "android": 18},
  "news": [
    {"title": {"en": "See where everyone stands", "it": "Guarda da che parte stanno gli altri"},
     "line": {"en": "Lock your answer in, and theirs come up at once.", "it": "Conferma la tua risposta: arrivano subito le loro."}}
  ]
}}
```

Changing it from the server:

- builds before 7 can no longer be used: `"gate": {"minBuild": {"ios": 7, "android": 7}}`;
- Android build 12 loses a day of reading, say why:
  `"gate": {"blocked": {"android": [12]}, "message": {"hard": {"it": "La 12 perde un giorno di lettura: la nuova lo tiene.", "en": "Build 12 loses a day of reading: the new one keeps it."}}}`;
- the backend is down on Android for an hour:
  `"gate": {"pause": {"on": true, "audience": {"platforms": ["android"]}}}`, and
  `"on": false` (or no gate at all) to lift it.

#### Switches, numbers, experiments (`flags`, `tunables`, `experiments`)

`lib/remote/knobs.dart`. Every knob is declared where it is read, as a
constant naming it with the build's own value and range — a `RemoteFlag`,
`RemoteNumber`, `RemoteTimes` or `RemoteExperiment` — read through
`Flags.on`, `Tunables.number` (`.string`, `.list`) and `Experiments.variant`.
A document that says nothing of a knob, or something this build cannot take
(the wrong type, out of its range, a variant it cannot show), leaves it as
built, one knob at a time.

- **Switches** — `{"name": false}` for everybody, or `{"name": {"on": false,
  "audience": {…}}}` for the readers the audience allows (split by the
  switch's own name); everybody else keeps the build's.
- **Numbers** — `{"push.askGapDays": 2}`, inside the knob's range.
- **Experiments** — `{"name": {"variants": [...], "weights": [...],
  "audience": {…}}}`: each reader the audience allows (split by the
  experiment's name) is given a variant by `Audience.variantOf`, the same one
  every time; weights are equal when left out, and one variant alone gives it
  to the whole audience. The variant is read at the moment the variants part
  ways, and only then; the first time in a sitting it says so to PostHog —
  `experiment exposed`, and `experiment_<name>` on every later event and on
  the profile (docs/TRACKING.md, §6.13).

The knobs this build reads:

| Name | Kind | Build's own | Range | What it changes | Read in |
|---|---|---|---|---|---|
| `push.ask` | switch | on | — | the reminder sheet, and the system's prompt behind it | `AppState.shouldAskForPush` |
| `account.offer` | switch | on | — | the account's sheet after a finished day | `AppState.shouldOfferAccount` |
| `place.ask` | switch | on | — | the place's sheet after a finished day (Explore and Profile still ask when the reader asks them to) | `AppState.shouldAskForPlace` |
| `review.ask` | switch | on | — | the store's rating prompt | `AppState.shouldAskForReview` |
| `trial.firstRun` | switch | off | — | the first run's free trial: after the onboarding, one real card, then the offer of the year's free days, then the day's five (never to a reader with Astute+, never twice a day, never without the store's own year on sale) | `trialOfferDue` (lib/screens/trial_offer.dart) |
| `trial.firstDay` | switch | off | — | Astute+ on the first day (the owner's model, 28 December 2026): after the onboarding one real card, then the offer whole with its way out ("Continue for free"), then, for the reader who said no or whom the store had nothing to offer, the gift of `trial.giftDays` days, every one of them; the morning after the gift the offer comes back with their own numbers. Needs `trial.firstRun`; it stands over `trial.late` and `trial.reverse`, which a build from before it still follows. On in `remote/app.json`: turned off, the model before it is back | `AppState.firstDayOn` (lib/main.dart, lib/state/gift.dart) |
| `trial.endPage` | switch | on | — | the page of the morning after a store's free trial that was not kept: what the free days came to in the reader's own numbers, what stays free, and the offer once more, whole; once for each trial. The gift has its own (`trial.firstDay`) | `trialEndDue` (lib/state/gift.dart) |
| `trial.reverse` | switch | off | — | the new reader's gift: where the first run would offer the trial, after its one card, Astute+ given for fourteen days, held on the phone, with no purchase, no card and nothing to cancel; one quiet line on the finished day's shelf in its last two days, the thirteenth's nudge saying it to a reader with the nudge on, and the morning after it, before the five, what the days came to and what goes back to free, then the paywall. Never to a reader with Astute+, one the store ever held it for, or a phone or an account that had a gift; a gift given is never taken back by the switch | `giftDue` (lib/state/gift.dart) |
| `offer.firstWeek` | switch | off | — | the first week's page: after the five on the seventh day the five are finished (up to the tenth), a reader on the free plan who never had a trial sees what the week came to in their own numbers, and the year's free days under them; once, never on Astute+, never without the store's year with free days for this reader, never on a day with another full-screen moment (a level wins), never on the evening of the reminder sheet or the rating prompt | `firstOfferDue` (lib/state/first_offers.dart) |
| `offer.firstMonth` | switch | off | — | its twin: after the five on a day 30 to 44 days after the install, with seven days of reading at least and two weeks at least after the week's page, "Your first month", with the month's numbers; the same rules | `firstOfferDue` (lib/state/first_offers.dart) |
| `news.ask` | switch | off | — | Ask on a page of the news: the panel under the story, the button at its foot, and the conversation they open, Astute+'s (needs the server that answers about news; `cardAi` off takes it away too) | `NewsAsk.kOn` (lib/widgets/news/news_ask.dart) |
| `cardAi` | switch | off | — | the answers by Claude, Astute+'s: the assistant in Go deeper and the weekly coach in Your journey (a free reader sees them locked); the developer tools have them on regardless | `cardAiOn` (lib/widgets/deeper_sheet.dart) |
| `share.challenge` | switch | off | — | "Challenge a friend" on today's five: at the end of the five on Explore, in place of the score as squares, and under the finished day's share, a line and a link to `astutetheapp.com/sfida`, where a friend plays the same five in a browser and sees both scores (on in `remote/app.json`) | `AppState.shareChallengeOn` (lib/explore/blocks/bets/three.dart, lib/widgets/share_day.dart) |
| `listen` | switch | off | — | Listen: the day's five read aloud by ElevenLabs (question, a pause to think, answer and why), from a quiet entry at the end of Today's header while the five are read; the first card of a day for everybody, the rest Astute+'s (`requirePlus`, source `listen`). Off in `remote/app.json` until the ElevenLabs key and a plan are in; a server without a key answers "not configured" and the app hides it then too (functions/src/listen.ts) | `AppState.listenOn` (lib/listen/listen_sheet.dart) |
| `bookAudio` | switch | off | — | Books read aloud: a book's summary ("Read in 15 minutes" on its page, which needs no switch) heard from the same page by ElevenLabs, a part a clip, played on with the screen locked and kept by a small player over every screen; the week's free book and the first part of any book for everybody, the rest Astute+'s (`requirePlus`, source `book audio`). Off: reading works and listening is hidden. Off in `remote/app.json` until the ElevenLabs key and a plan are in; a server without a key answers "not configured" and the app hides listening then too (functions/src/books.ts) | `AppState.bookAudioOn` (lib/books/summary_entry.dart) |
| `invite` | switch | off | — | Invita un amico: in the profile, "Invite a friend" (a link with the reader's code, through the share sheet, to `astutetheapp.com/invito`) and "Have a code?" for a new reader; a week of Astute+ for each of the two once the friend has finished a first day (functions/src/invite.ts). Off in `remote/app.json` until RevenueCat's key is in place; even on, nothing shows while the server answers "not configured" | `AppState.inviteOn` (lib/screens/profile_screen.dart, lib/widgets/invite_sheet.dart) |
| `firstRun.loves` | switch | on | — | the first run's one question, asked in the positive: after the welcome, up to three subjects the reader loves, or none (Skip); their first three days open on a card of each, and their own cards lean to them after (twice as much); off, the first run goes from the welcome to the day. Your mix is no longer asked in the first run: it is in Profile's fine-tuning | `AppState.lovesAsked` (lib/main.dart) |
| `firstRun.skips` | switch | off | — | the first run's question after the loves: which subjects the reader would rather not have, up to `firstRun.skipsMost`, or none (Skip); they leave Your mix, where they can be put back. Its place is the step `skips` of `remote/onboarding.json` | `AppState.skipsAsked` (lib/main.dart) |
| `firstRun.skills` | switch | off | — | which skills to train as the first run's last question, as many as the reader likes or none (Skip), the same list Profile has; off, it is asked at the end of a later day instead (`skills.askDay`). Its place among the questions is the step `skills` of `remote/onboarding.json` | `AppState.skillsAsked` (lib/main.dart) |
| `firstRun.contact` | switch | off | — | the first run that opens on a card: after the welcome one real card, then four pairs of covers to choose between, the three loved lit on the subjects tapped, the few questions, and a last page that says back what was understood; off, the first run asks its questions first, as it always did | `AppState.contactFirst` (lib/main.dart) |
| `paywall.show` | switch | on | — | the paywall's first screen shows what it sells and stands whole on every phone: a hand of three, a card to read between a course and a book (`paywall.json`'s `cards`, `courses` and `books`), the door's own headline and the line that says the difference (or `paywall.json`'s), two things Astute+ gives (`points`), the plans lined rather than filled; off, the opening before it ("Sharper by" the month) | `kPaywallShowFlag` (lib/screens/paywall_show.dart) |
| `parts.offer` | switch | on | — | Which parts, offered once on the finished day's shelf from the `parts.offerDay`th finished day, to a reader who has not chosen any parts already: the question the first run no longer asks | `AppState.partsOfferDue` (lib/widgets/parts_offer.dart) |
| `retention.cardLevel` | switch | off | — | the subject and level line ("SCIENCE · LV. 3") on the cards of the day | `lib/retention/retention_live.dart` |
| `retention.dayEnd` | switch | on | — | the day's end in rings, once each finished day | `lib/retention/retention_live.dart` |
| `retention.improving` | switch | on | — | "You're answering better", said once, when the answers say so | `lib/retention/retention_live.dart` |
| `retention.subjectUp` | switch | on | — | a subject's new title (Keen, Expert, Scholar, Master), as a screen of its own in the evening | `lib/retention/retention_live.dart` |
| `retention.weekFullOnly` | switch | on | — | the week's page rises by itself for a full week alone; off, also the first time and when a day off is spent | `lib/retention/retention_live.dart` |
| `challenge.fold` | switch | on | — | today's challenge, once played and come back to, is one short row a tap opens; off, its result stands whole all day | `FiveInline` (lib/explore/blocks/bets/challenge_play.dart) |
| `weekGoal` | switch | on | — | the week's goal, the jollies and the week drawn in Journey and on the finished day; off, none of it is shown, earned or spent | `lib/retention/weekly_goal.dart` |
| `skills.reading` | switch | off | — | the strong point and the blind spot stand under the scores in Your journey | `TrainingChapter.kReading` (lib/widgets/training.dart) |
| `firstRun.lights` | switch | off | — | the subjects' and the skills' pages of the first run have the welcome's lights behind them, in the colours picked | `FirstRunLights.kEverywhere` (lib/screens/personalize_screen.dart) |
| `skills.twoPages` | switch | on | — | a skill has two pages, its library (from Explore) and the reader's record (from Your journey); off, one page holds both | `SkillScreen.kTwoPages` (lib/screens/skills_hub_screen.dart) |
| `weekGoal.nudge` | switch | on | — | the evening-before reminder, when the week still needs the next day | `lib/retention/weekly_goal.dart` |
| `less.hint` | switch | on | — | whether the swipe-down hint ("Not interested?") may show at all | `lib/state/app_state.dart` |
| `explore.usefulFor` | switch | off | — | the "Useful for: …" shelf on Explore, for a reader who has chosen no skill; off, Explore has no such shelf | `GoalBlock.kShown` (lib/explore/blocks/core/goal_block.dart) |
| `done.seeAgain` | switch | off | — | "See again" at the start of the row under the finished day's cards; off, the row keeps the dots and the share's mark | `TodayDoneView.kSeeAgain` (lib/screens/today_done_view.dart) |
| `deck.count` | switch | off | — | the count of cards at the head of a deck opened from Explore | `DeckViewerScreen.kCount` (lib/screens/deck_viewer_screen.dart) |
| `less.understood` | switch | on | — | whether "we got it" follows enough swipes down on one subject | `lib/state/app_state.dart` |
| `suggest.weekly` | switch | on | — | whether the weekly suggestion (more of the theme read to the end most) shows on the finished day | `lib/state/app_state.dart` |
| `trial.late` | switch | on | — | the full offer of Astute+ waits for the first days' page (`trial.offerDay`): day one asks only for the reminder: neither the first run's trial offer nor the gift is put; the gift comes on `trial.giftDay` | `AppState.firstRunTrialOn` |
| `journey.preview` | switch | off | — | Your journey for a reader on the free plan: their own journey, worked out from their answers, behind a soft blur, one figure of it in the clear each week (blind spot, strong point, how sure against how right, cards remembered, the next that can be said when one cannot yet), and the way to Astute+ under it; off, its doors open the plans as they always did | `AppState.journeyPreviewOn` (lib/screens/journey_preview.dart) |
| `sixth.path` | switch | on | — | the card after the fifth gives the reader's path, at its next step, where it would only send them to Explore: every evening on Astute+, one invitation in four on the free plan, and never a step the plan stops at; off, it says the day goes on, as it did | `kSixthPath` (lib/widgets/sixth_invite.dart) |
| `today.cardRim` | switch | on | — | the card after the fifth wears the turning rim of every colour, with its light; off, a quiet panel | `MagicCard.kRim` (lib/widgets/magic_card.dart) |
| `explore.feedCalm` | switch | on | — | in Explore's endless mosaic the large cards keep their colour and the others stand on dark paper, their mark coloured; off, every card in full colour | `kFeedCalm` (lib/explore/blocks/core/feed_block.dart) |
| `explore.topTen` | switch | on | — | until readers make a list of their own, Explore has Astute's top ten: ten of the best cards, numbered, the same for everyone, new every Monday; off, a plain row of picks with no numbers | `TopBlock.kTopTen` (lib/explore/blocks/core/shelf_blocks.dart) |
| `explore.topTenMonth` | switch | on | — | Astute's top ten has a month beside the week, with the switch between them: ten others, none of the week's among them; off, the week alone, as where a subject has too few cards marked for two lists | `TopBlock.kTopTenMonth` (lib/explore/blocks/core/shelf_blocks.dart) |
| `explore.posters` | switch | on | — | the best drawn cards stand on Explore as posters, their drawing whole: on the top list and in the endless feed; off, every card there is in words | `kPosters` (lib/widgets/explore/poster_card.dart) |
| `path.contents` | switch | on | — | on a subject’s page in Explore its path is a page of contents: what it promises, the next step, and its chapters a line each, opened with a tap; off, the chapter the reader is in stands open under it, a screen and a half in all | `kPathContents` (lib/paths/path_view.dart) |
| `path.road` | switch | on | — | a path is its picture: a road made of the subject's own thing, its chapters the stops on it, the next step at the foot; off, the same page in words (the page of contents of `path.contents`) | `kPathRoad` (lib/paths/path_road.dart) |
| `path.inOrder` | switch | on | — | on the free plan a path opens in its order, each step once the one before it is done; Astute+ and the week given open any of them. Off, any step opens for everyone, and only what is Astute+'s asks for it | `kPathInOrder` (lib/paths/paths.dart) |
| `path.signs` | switch | on | — | a step of a chapter has what it is drawn on its mark (cards, a page to read, a match, an order…), and its padlock at the row's end; off, its number | `kPathSigns` (lib/paths/path_chapter.dart) |
| `path.sign` | switch | on | — | a path with a `sign` (remote/paths.json) is told by it: a chapter opens on a page of its own, its sign at the head and its steps on a thread; off, on the sheet it had | `kPathSign` (lib/paths/sign.dart) |
| `path.signCards` | switch | on | — | such a path wears its signs everywhere: on its subject's page (the chapters on their thread, the next step open among them), in Your paths and among every path; off, as the document has it since 31 December 2026 (the owner keeps the drawn road), the road is back on all three, and a chapter pressed on it opens its page | `kPathSignCards` (lib/paths/sign_card.dart) |
| `path.byChapter` | switch | on | — | a path is always gone into by its chapter: the button under the road and the arrow on Explore name the chapter the reader is in and open its page, where the steps are; off, they name the next step and go straight into it | `kPathByChapter` (lib/paths/path_chapter.dart) |
| `path.stepAsk` | switch | on | — | the open step of a chapter's page says the question it answers (`ask`), under its name, in the reader's language; where the document has it in English alone, a reader of another language does not see it | `kPathStepAsk` (lib/paths/chapter_page.dart) |
| `act.readColour` | switch | on | — | retired: every other page of a short read took the chapter's colour whole, in builds before steps were told a screen at a time | none |
| `courses.serif` | switch | off | — | a lesson is set in the serif, as a book is; off, in the app’s own sans | `kLessonSerif` (lib/courses/lesson_page.dart) |
| `sheet.whole` | switch | on | — | a sheet that holds a page, as a chapter of a path does, stands on the foot of the screen, edge to edge. Off, it floats a little above it as the small ones do | `kSheetWhole` (lib/widgets/astute_sheet.dart) |
| `deal.goodFirst` | switch | on | — | in the day the phone deals, a good card (`"pick"` in the bank) always comes before one nobody has judged, on the reader's mix; off, how good a card is only weighs on the draw (`deal.best`, `deal.good`), as it did | `kGoodFirst` (lib/data/day_rules.dart); set `deal.serverGoodFirst` with it |
| `explore.forYou` | switch | on | — | Explore's endless feed, and the deck that goes on past a card opened there, are chosen for the reader one card at a time (docs/explore/core.md, the feed); off, both go by the day's order, the same for everybody | `kFlowForYou` (lib/data/next_cards.dart) |
| `courses.wide` | switch | on | — | a course is a wide card, its picture on the right and its words on the left: one after the other in Explore's row, one under the other on the page of all of them; off, the covers, two to a row there | `kCoursesWide` (lib/courses/course_wide.dart) |
| `founders.faces` | switch | on | — | What founders read is a row of faces, each with the name under it; off, tall tiles with the role, how many books and how many are read | `kFounderFaces` (lib/explore/blocks/core/founders_block.dart) |
| `books.wall` | switch | off | — | the books on Explore are a window of covers, the week's large and the others beside it in two rows with no words under them; off, the week's free books side by side (`books.free`) and under them two rows, the words under every cover | `kBookWall` (lib/explore/blocks/core/book_wall.dart) |
| `challenge.line` | switch | off | — | under the head of Today's challenge, before it is played, the grey line that the five are the same for everyone | `kChallengeLine` (lib/explore/blocks/bets/challenge_play.dart) |
| `daily.weekday` | switch | on | — | the card of the day on Explore says the day of the week by its name | `kDailyWeekday` (lib/explore/blocks/core/daily_card_block.dart) |
| `daily.tomorrow` | switch | on | — | under the card of the day, what tomorrow brings ("Tomorrow: Take a guess") | `kDailyTomorrow` (same file) |
| `daily.others` | switch | on | — | once the reader has locked in a claim, a guess or an answer, the card says what everybody else said; off, only the reader's own | `kDailyOthers` (lib/sync/daily_says.dart) |
| `daily.confirm` | switch | on | — | a claim and a guess wait for "Lock it in"; off, they are said as the finger lifts | `kDailyConfirm` (lib/explore/blocks/core/daily_card_line.dart) |
| `daily.resume` | switch | on | — | a row of claims or guesses opens on the first not answered yet | `kDailyResume` (same file) |
| `daily.pollFold` | switch | on | — | the week's question, answered, is one short line from the day after, which a tap opens, until its answer is out | `kDailyPollFold` (lib/explore/blocks/core/daily_card_poll.dart) |
| `daily.ask` | switch | on | — | "Ask a friend" under the week's question once answered: it sends the question and its answers, never which one was picked | `kDailyAsk` (same file) |
| `three.others` | switch | on | — | each question of Today's challenge says how many got it wrong, or how many the guess was closer than, as soon as it is answered | `kThreeOthers` (lib/explore/blocks/bets/day_others.dart) |
| `three.confirm` | switch | on | — | an answer picked in the challenge waits for "Lock it in"; off, the tap is the answer | `kThreeConfirm` (same file) |
| `books.oneList` | switch | on | — | a book with a summary lists the summary's parts alone, its cards a door under them; off, both lists | `kOneList` (lib/explore/blocks/core/books_block.dart) |
| `books.wholeRows` | switch | on | — | All the books' groups hold whole rows of covers, the last group taking the rest | `kWholeRows` (lib/explore/blocks/core/books_block.dart) |
| `search.skills` | switch | on | — | the search, before anything is typed, lists the skills; off, the areas by need | `SearchStart.kSkills` (lib/widgets/explore/search_start.dart) |
| `journey.whole` | switch | off | — | Your journey has every chapter it ever had (the map of the subjects, the habits, the story, the week's review) and not only its five | `JourneyScreen.kWhole` (lib/screens/journey_screen.dart) |
| `week.sunday` | switch | off | — | Sunday's week for a reader on the free plan: on Sunday after the five, or on Monday morning for one who missed Sunday, what the week came to (cards read, right answers, how sure against how right, days in a row, best subject), one figure of Astute+'s blurred, and to a reader without an account the account in one line, three weeks at most; once a week, never on the first day, never over another moment | `AppState.sundayWeekOn` (lib/state/your_week.dart) |
| `calibration.early` | switch | on | — | a first reading of how sure against how right from the second answer that said how sure, marked as early and firming up with more, on the profile, the journey and its preview; off, nothing is said before the full measure | `AppState.earlyReadingOn` (lib/screens/profile_screen.dart) |
| `opening.asks` | switch | on | — | the opening's own shape: three of each of a new reader's first three days' five ask (two to read), and every card with a right answer on those days asks how sure every time rather than by its odds (`SureAsk.always`); off, those days ask two, as every day does | `AppState.openingAsksOn` (lib/data/first_days.dart, lib/models/pill.dart) |
| `firstWeek.drawn` | switch | on | — | the rest of a new reader's first week, days four to seven, dealt on the phone and mostly drawn: four, four, three and three of the five from the strongest drawings (lib/data/drawn_ranks.dart), the rest from the reader's own dealer; off, those days are dealt as any day, by the server first | `AppState.firstWeekDrawnFlagOn` (`dealFirstWeek`, lib/data/first_days.dart) |
| `opening.dayLine` | switch | on | — | the line at the top of Today on a new reader's second and third days: which day it is, how the day before went in its own numbers ("Day 2. Yesterday 2 of 2, and you were 80% sure."), and the subject met for the first time today, when there is one | `AppState.dayLineOn` (lib/widgets/today_line.dart) |
| `streak.told` | switch | on | — | the streak told: on the morning after a freeze kept the streak, Today says so first ("You skipped yesterday: your streak is safe."); the finished day says that one missed day is covered and how many freezes the reader has; and a streak reaching seven days, or another of `streak.moments`, rises once, small, after the five (never with a level, never with the first week's page) | `AppState.streakToldOn` (lib/widgets/today_line.dart, lib/widgets/streak_moment.dart) |
| `points.moment` | switch | on | — | the day's points told as the finished day's shelf lands, on every day after the first (the first has its celebration): a dark capsule over the shelf's head with the streak and what the day's answers added to the Astute score, and confetti in the colours of the day's five bursting inside it, never over a word, gone in about two seconds. Never a screen of its own and never in the way of a touch; nothing waits for it, and whatever rises that evening (a level, the first week's or month's page, the week's streak, the reminder, account, place, widget or rating asks) covers it and it lets go; once a day, only when the day is finished in that sitting; off, the shelf lands as it did | `AppState.pointsMomentOn` (lib/widgets/points_moment.dart) |
| `widget.ask` | switch | on | — | the sheet that offers the home-screen widget after the second finished day; off, it is never put (the widget stays in the phone's own gallery) | `AppState.shouldAskForWidget` |
| `widget.explore` | switch | on | — | once the day's five are read, the card widget turns to cards from Explore; off, it keeps the day's card and says the day is done | `WidgetKnobs.kExplore` (lib/remote/widget_knobs.dart) |
| `widget.hard` | switch | on | — | a hard card stands dark and ringed in its colour on the widgets, as in the app; off, on its colour like any other | `WidgetKnobs.kHard` (lib/remote/widget_knobs.dart) |
| `comeback` | switch | on | — | the come-back screen on the morning after a streak lapsed; off, the app opens straight on Today | `AppState.shouldShowComeback` |
| `explore.doors` | list of names | none | `books`, `courses` | the ways straight to every course and every book in the row at the top of Explore, between All and the subjects, in this order, each opening a page over Explore; none since Books & courses is a page of Explore itself (`explore.pages`); builds before it have both | `kExploreDoors` (lib/screens/explore_screen.dart) |
| `explore.topTenBest` | number | 3 | 0 to 10 | how many of a subject’s best cards its own top ten opens with every week at the least, where it has so many | `kTopTenBest` (lib/data/pills_repository.dart) |
| `explore.posterTop` | number | 156 | 146 to 220 | how wide a poster stands on the top list, in points; every card of a list with one in it is as large as it | `TopRow.kPoster` (lib/widgets/explore/first_shelves.dart) |
| `explore.feedPosters` | number | 3 | 0 to 12 | one band of the endless feed in how many is two posters side by side, the first with them; 0, none | `kFeedPosters` (lib/explore/blocks/core/feed_block.dart) |
| `explore.forYouShare` | number | 60 | 0 to 100 | with `explore.forYou`: of a hundred cards of the feed, how many are chosen for this reader (their mix, their taste, what they opened a moment ago) | `kFlowMine` (lib/data/next_cards.dart) |
| `explore.newShare` | number | 20 | 0 to 100 | and how many from the subjects and corners they have met least; what is left of the hundred are the ones that please everybody | `kFlowNew` (lib/data/next_cards.dart) |
| `explore.echo` | number | 100 | 0 to 300 | how far a card opened, liked or kept brings others like it in the ones that follow, in percent; 0, not at all | `kFlowEcho` (lib/data/next_cards.dart) |
| `explore.memory` | number | 240 | 0 to 600 | how many of the cards the feed has shown wait behind the ones it has not, so tomorrow's does not open on today's; 0, none | `kFlowMemory` (lib/data/next_cards.dart) |
| `explore.headlines` | number | 100 | 0 to 200 | how far a short question goes before a long one among the feed's tiles, in percent of what the build does (a headline first, four lines with figures in them last); 0, a question's length says nothing |
| `explore.posterOff` | list of cards | life-death-penalty-homosexuality, philosophy-zeno-4, technology-louvre-blind-spots, maths-two-tiles-never, psychology-who-holds-wheel, technology-messina-record-span, thinking-airport-tells | cards by id | the drawn cards never shown as posters: a grid of dots, an empty chart or an empty road waiting for a finger, a screen of small labels; they stand in words | `kPosterOff` (lib/widgets/explore/poster_card.dart) |
| `firstDays.formats` | list of names | beauty, draw, hold, match, music, poll, rank, sample, slider, timeline | `beauty`, `clues`, `count`, `diagram`, `draw`, `hold`, `match`, `music`, `poll`, `rank`, `sample`, `slider`, `sort`, `story`, `timeline`, `translate`, `trick`, `why` | the formats the app draws by itself that count as drawn in a new reader's first days, as a page does: a card in one of them may stand in the opening the server names (`onboarding.opening`) and is dealt among the drawings on days four to seven; `[]` leaves those days to the pages, as they were | `kFirstDaysFormats` (lib/data/pills_repository.dart) |
| `deal.best` | number | 12 | 1 to 60 | how many times more one of the best cards (`"pick": 2` in the bank) is dealt than any other of its subject, every day; 1 deals them alike | `kBestWeight` (lib/data/pills_repository.dart) |
| `deal.good` | number | 6 | 1 to 60 | the same for a good card (`"pick": 1`) | `kGoodWeight` (lib/data/pills_repository.dart) |
| `deal.drawn` | number | 3 | 1 to 10 | how many times more a picked card with a drawing is dealt than a picked one of words alone, past the first week | `kDrawnWeight` (lib/data/pills_repository.dart) |
| `deal.taste` | number | 12 | 0 to 30 | how far what a reader likes and throws down moves their own cards, where the phone deals them: 0 learns nothing, higher follows the taste more closely and varies less | `kTastePower` (lib/data/pills_repository.dart); set `deal.serverTaste` with it |
| `deal.loved` | number | 1 | 0 to 5 | how many loved cards (`"pick": 2`) a day holds past the first week, while the reader's mix has one unread: there are few of them, and this is how long they last; one more on the day a reader comes back; 0 deals them as the draw brings them | `kLovedDaily` (lib/data/day_rules.dart); set `deal.serverLoved` with it |
| `deal.pace` | number | 10 | 0 to 60 | over how many days the last good cards of a reader's mix are spread, so they thin out and never stop from one day to the next; 0 deals them while there are any | `kGoodPace` (lib/data/day_rules.dart); set `deal.serverPace` with it |
| `deal.away` | number | 3 | 0 to 60 | past how many days away a reader's next day is one of coming back: a loved card more, the subjects they hold highest, no hard question; 0, never | `kAwayDays` (lib/data/day_rules.dart); set `deal.serverAway` with it |
| `deal.variety` | number | 100 | 0 to 300 | how far a card like the day's others (its genre, the move it trains, true or false, how it opens, its mood), and a little less one like the last two days', waits its turn, in percent; 0, not at all | `kVariety` (lib/data/day_rules.dart); set `deal.serverVariety` with it |
| `push.askGapDays` | number | 3 | 1 to 30 | the days a "Not now" holds the reminder sheet back | `AppState.shouldAskForPush` |
| `push.deferralsAllowed` | number | 3 | 1 to 10 | how many "Not now"s the sheet takes before it stops coming | `AppState.shouldAskForPush` |
| `push.times` | three times | 08:00, 12:30, 20:30 | 05:00–11:00, 11:00–15:00, 17:00–23:00 (the last minute out) | the times the first run's "When do you usually read?" and the reminder sheet offer, and the first of them on the welcome's notification, each where its word ("Morning", "Lunchtime", "Evening") stays true | `lib/state/reminder_times.dart` |
| `firstDay.askAgain` | switch | off | — | a reader who closed the end of their first day without answering its "Remind me tomorrow" is asked once more, on the reminder sheet, the same evening; off, on the next finished day | `kFirstDayAskAgain` (lib/widgets/first_day.dart) |
| `firstDay.ring` | number | 168 | 100 to 200 | the end of the first day: how wide the day's ring is at most, on a phone with the room | `kFirstDayRing` |
| `firstDay.card` | number | 196 | 0 to 320 | the end of the first day: how tall tomorrow's first card stands at most, on a card 346 wide (it is never shorter than its question whole); 0 shows none | `kFirstDayCard` |
| `firstDay.type` | number | 32 | 20 to 40 | the largest size tomorrow's question is set in there, in points; a longer one is set smaller, always whole | `kFirstDayType` |
| `profileTip.day` | number | 6 | 1 to 60 | the finished day "Make it yours" (what Profile holds) comes on | `kProfileTipDay` (lib/widgets/profile_tip.dart) |
| `skills.askDay` | number | 4 | 0 to 60 | the finished day What you want to learn is asked at the end of, once, to a reader who has picked nothing in Profile; or the first evening after it with no larger question of its own. 0, never | `AppState.skillsAskDue` (lib/main.dart) |
| `place.firstAskDay` | number | 2 | 1 to 20 | the finished days before the place's sheet first asks | `AppState.shouldAskForPlace` |
| `place.lastAskDay` | number | 7 | 2 to 30, after `place.firstAskDay` | the finished days before it asks the second and last time (a phone keeps thirty) | `AppState.shouldAskForPlace` |
| `parts.offerDay` | number | 5 | 2 to 30 | the finished days before Which parts is offered on the shelf | `AppState.partsOfferDue` |
| `title.cards` | number | 0 | 0 to 3 | how many of the reader's own cards come out on the new title's fan | `kTitleCards` (lib/retention/levels_live.dart) |
| `title.pace` | number | 100 | 50 to 200 | how fast the new title's scene plays, in percent of its own pace | `kTitlePace` (lib/retention/levels_live.dart) |
| `title.confetti` | number | 170 | 0 to 240 | how many papers fall on the new title's screen | `kTitleConfetti` (lib/retention/levels_live.dart) |
| `retention.mostInARow` | number | 1 | 0 to 3 | how many of the evening's screens may rise one after the other | `lib/retention/retention_live.dart` |
| `retention.improvingDays` | number | 7 | 3 to 60 | days with answers before "you're answering better" can be said | `lib/retention/retention_live.dart` |
| `weekGoal.days` | number | 5 | 1 to 7 | days of seven that make a full week | `lib/retention/weekly_goal.dart` |
| `weekGoal.jollyMax` | number | 2 | 0 to 5 | jollies held at most | `lib/retention/weekly_goal.dart` |
| `weekGoal.nudgeHour` | number | 20 | 17 to 22 | the reminder's hour, the evening before (20 is 20:30) | `lib/retention/weekly_goal.dart` |
| `less.hintDay` | number | 2 | 1 to 30 | the day of the install, counted from 1, the swipe-down hint shows on or after | `lib/state/app_state.dart` |
| `less.understoodAfter` | number | 3 | 2 to 12 | how many swipes down bring "we got it" | `lib/state/app_state.dart` |
| `less.cutPct` | number | 50 | 10 to 90 | what "we got it" leaves of the subject's weight, in percent | `lib/state/app_state.dart` |
| `less.understoodGapDays` | number | 7 | 0 to 60 | days "we got it" keeps quiet for once it has shown | `lib/state/app_state.dart` |
| `less.fanCards` | number | 9 | 3 to 15 | how many subjects stand in the fan on "we got it" | `lib/widgets/less_more.dart` |
| `less.fanPct` | number | 100 | 60 to 140 | how large that fan's cards are, in percent | `lib/widgets/less_more.dart` |
| `suggest.gapDays` | number | 7 | 3 to 60 | days between two weekly suggestions | `lib/state/app_state.dart` |
| `suggest.minFinished` | number | 3 | 1 to 20 | cards of one genre read to the end in the week before it is suggested | `lib/state/app_state.dart` |
| `paywall.showTall` | number | 208 | 110 to 280 | the tallest that hand may be, in points; it takes the room the words and the plans leave it, and steps aside where there is none | `kPaywallShowTall` |
| `paywall.showThings` | number | 3 | 1 to 5 | how many things the hand holds: the card alone, then a course and a book beside it, then one more of each running off the screen | `kPaywallShowThings` |
| `paywall.showPoints` | number | 2 | 0 to 4 | how many of the things Astute+ gives are named under the headline, never the one it says already | `kPaywallShowPoints` |
| `suggest.leanPct` | number | 100 | 5 to 200 | how much a genre told yes to leans its cards, in hundredths of a taste lean (100 is about a like) | `lib/state/app_state.dart` |
| `loves.seedPct` | number | 50 | 10 to 100 | what the first run's loves leave of every other subject on the wheel, in percent (50 is twice as much for the loved) | `lib/state/app_state.dart` |
| `done.rise` | number | 18 | 0 to 40 | the most the finished day's cards rise under the status bar, in points: higher is a taller card (on a phone with an island past about 20 it meets the island) | `lib/screens/today_done_view.dart` |
| `done.riseOverHint` | number | 12 | 0 to 30 | how much more they rise in the first days, over the faded "hold a card" line's empty room | `lib/screens/today_done_view.dart` |
| `done.pictureFill` | number | 100 | 100 to 125 | on the finished day, how far a drawn card's picture may grow (hundredths) to fill a card taller than it; 100: its own size, with empty ground at the card's foot | `lib/screens/today_done_view.dart` |
| `done.flipLift` | number | 22 | 0 to 40 | retired: how far "tap to flip" stood over the foot on a card in words, in builds before `done.flipHeight`; the document says 10, level with a drawn card's | none |
| `done.flipHeight` | number | 45 | 37 to 90 | how far the middle of "tap to flip" stands over the foot of every finished day's card, drawn or in words, in points on a card 366 across | `TodayDoneView.kFlipHeight` (lib/screens/today_done_view.dart) |
| `done.wordsAlign` | number | 1 | 0 to 1 | 1: a finished day's card in words is set as a drawn card is (the page's margins, a smaller answer, the line to keep in a "what to keep" box); 0: as before | `lib/screens/today_done_view.dart` |
| `done.wordsMargin` | number | 25 | 10 to 32 | the margin round a finished day's card in words, in points on a card 324 across | `lib/screens/today_done_view.dart` |
| `done.wordsAnswer` | number | 130 | 120 to 170 | the size of the answer on the back of a finished day's card in words, in tenths of a point on a card 324 across | `lib/screens/today_done_view.dart` |
| `goals.free` | number | 1 | 0 to 20 | how many paths with a goal a reader on the free plan goes through whole, the first ones they begin; of any other they answer the questions before | `kGoalsFree` (lib/goals/goals.dart) |
| `goals.later` | number | 7 | 1 to 60 | how many days after a course is proven it asks once more | `kGoalsLater` (lib/goals/goals.dart) |
| `goals.spine` | number | 11 | 0 to 24 | how wide a course's spine is, in points; 0 takes the book away and leaves a plain box | `kCourseSpine` (lib/courses/course_box.dart) |
| `goals.line` | number | 12 | 8 to 30 | how thick the line of a course's drawing is, in tenths; 27 is the heavy line of before | `kCourseLine` (lib/courses/course_box.dart) |
| `goals.head` | number | 412 | 280 to 520 | how tall the coloured head of a course's page is, status bar included, in points | `kCourseHead` (lib/courses/course_page.dart) |
| `courses.free` | number | 1 | 0 to 20 | how many courses a reader on the free plan reads whole, the first ones they begin | `kCoursesFree` (lib/courses/lesson_page.dart) |
| `courses.taste` | number | 1 | 0 to 20 | how many lessons of every other course are open on the free plan | `kCoursesTaste` (lib/courses/lesson_page.dart) |
| `courses.scene` | number | 400 | 240 to 560 | how tall the scene at the top of a lesson is, status bar included, in points | `kLessonScene` (lib/courses/lesson_page.dart) |
| `courses.title` | number | 40 | 28 to 52 | the size of a lesson's name at its head, in points | `kLessonTitle` (lib/courses/lesson_page.dart) |
| `courses.heading` | number | 30 | 20 to 36 | the size of the headings inside a lesson, in points | `kLessonHeading` (lib/courses/lesson_page.dart) |
| `courses.rule` | number | 35 | 24 to 48 | the size of the line a lesson leaves, in points | `kLessonRule` (lib/courses/lesson_page.dart) |
| `courses.row` | number | 104 | 72 to 140 | how wide a lesson's scene is in its course's contents, in points | `kLessonRow` (lib/courses/lesson_page.dart) |
| `courses.round` | number | 0 | 0 to 60 | how round the lower corners of the scene at the top of a lesson are, in points | `kLessonRound` (lib/courses/lesson_page.dart) |
| `courses.fog` | number | 100 | 0 to 100 | how much of a fade into the page lies over the foot of that scene, in hundredths; 0 shows the drawing whole | `kLessonFog` (lib/courses/lesson_page.dart) |
| `courses.next` | number | 0 | 0 to 440 | how tall the next lesson's scene stands at the foot of a lesson, in points; under 100 there is none, only its name | `kLessonNext` (lib/courses/lesson_page.dart) |
| `courses.over` | number | 74 | 0 to 160 | how far up on its scene a lesson's name begins, in points | `kLessonOver` (lib/courses/lesson_page.dart) |
| `courses.lead` | number | 220 | 0 to 600 | up to how many characters a lesson's first paragraph is told large; 0, never | `kLessonLead` (lib/courses/lesson_page.dart) |
| `courses.filters` | number | 2 | 2 to 200 | from how many courses the page of all of them has its subjects to narrow it by | `kCoursesFilters` (lib/explore/blocks/core/learn_block.dart) |
| `courses.bySubject` | number | 12 | 2 to 400 | from how many courses the page of all of them has them by subject, a row each, the reader's own subjects first; under it, one after the other. 400, never by subject | `kCoursesBySubject` (lib/explore/blocks/core/learn_block.dart) |
| `courses.turnDays` | number | 7 | 0 to 60 | how many days Explore's shelf of courses keeps its order: then another subject leads it, and a subject with many leads with another of them. 0, it never turns | `kCoursesTurn` (lib/explore/blocks/core/learn_block.dart) |
| `story.picture` | number | 68 | 45 to 100 | how much of the screen a story's painting takes, in hundredths of its height | `kStoryPicture` (lib/widgets/explore/story_picture.dart) |
| `story.pan` | number | 5200 | 0 to 12000 | how long the look takes to move over a story's painting at a new stop, in milliseconds | `kStoryPan` (lib/widgets/explore/story_picture.dart) |
| `skills.ring` | number | 0 | 0 to 30 | how much the empty place for a skill's check shows, in hundredths of ink | `SkillRow.kRing` (lib/widgets/skills_sheet.dart) |
| `skills.disc` | number | 0 | 0 to 1 | whether a skill's mark in the list stands on a disc of its colour (1) or bare (0) | `SkillRow.kDisc` (lib/widgets/skills_sheet.dart) |
| `skills.pickedLook` | number | 1 | 0 to 2 | a skill's row once picked: 0 one flat colour, 1 the row as it was, edged with its colour, 2 its two hues | `SkillRow.kPickedLook` (lib/widgets/skills_sheet.dart) |
| `skills.pickedLight` | number | 16 | 0 to 100 | how much of its colour the edged row takes within, in hundredths | `SkillRow.kPickedLight` (lib/widgets/skills_sheet.dart) |
| `profile.topics` | number | 8 | 3 to 20 | how many subjects Your topics shows in Profile, the rest counted in one last pill; 20 shows them all | `kProfileTopics` (lib/screens/profile_screen.dart) |
| `resume.days` | number | 7 | 0 to 60 | for how many days a book or lesson left halfway comes back over the tab bar (Explore and Profile) after the app is closed; 0 never | `kResumeDays` (lib/books/resume_kept.dart) |
| `dock.solid` | number | 66 | 40 to 100 | how solid the small player's glass is, in hundredths; lower lets more of the page through | `kDockSolid` (lib/courses/mini_dock.dart) |
| `books.shelfWidth` | number | 136 | 104 to 180 | how wide a book stands on Explore's shelf, in points; the words under it are the section's `lines` in `remote/explore.json` | `kBookShelfWidth` (lib/explore/blocks/core/books_block.dart) |
| `books.shelfRows` | number | 2 | 1 to 3 | how many rows of books stand on Explore's shelf, one over another; a shelf of fewer than three to a row keeps to one | `kBookShelfRows` (lib/explore/blocks/core/books_block.dart) |
| `books.free` | number | 3 | 1 to 6 | how many books everybody reads whole each week, the same for all, others every Monday; the server lets all six be heard, whatever the number says (functions/src/books.ts) | `kBooksFree` (lib/data/books.dart) |
| `founders.photo` | number | 164 | 96 to 220 | how tall a person's photo stands on their tile in What founders read, in points | `kFounderPhoto` (lib/explore/blocks/core/founders_block.dart) |
| `books.weekDark` | number | 58 | 45 to 85 | how dark the book of the week's panel is made over its cover's colours, in hundredths | `kBookWeekDark` (lib/explore/blocks/core/books_block.dart) |
| `courses.text` | number | 17 | 16 to 24 | the size a lesson's words are set in, in points | `kLessonText` (lib/courses/lesson_page.dart) |
| `courses.decks` | number | 0 | 0 or 1 | 1 puts the themes in ten cards and the courses of cards with a goal back among the courses; 0 leaves only the courses of lessons | `kCourseDecks` (lib/explore/blocks/core/learn_block.dart) |
| `goals.tall` | number | 238 | 150 to 320 | how tall a course stands on Explore, in points | `kCourseTall` (lib/courses/course_box.dart) |
| `goals.wide` | number | 67 | 60 to 140 | how wide a course is, in hundredths of its height | `kCourseWide` (lib/courses/course_box.dart) |
| `goals.object` | number | 54 | 25 to 60 | how much of a course's height its object takes, in hundredths | `kCourseObject` (lib/courses/course_box.dart) |
| `firstRun.skipsMost` | number | 5 | 1 to 10 | the most subjects the first run lets a reader skip | `AppState.kSkipsMost` (lib/state/app_state.dart) |
| `courses.object` | number | 60 | 30 to 65 | how much of the height of a course's own page cover its object takes, in hundredths | `kCoursePageObject` (lib/courses/course_page.dart) |
| `courses.line` | number | 46 | 30 to 70 | how wide the line at the foot of a course's page head is, in hundredths of it, where the head is a picture (`head`, docs/COURSES.md): what is drawn stands at its right | `kCoursePageLine` (lib/courses/course_page.dart) |
| `card.turnMs` | number | 360 | 0 to 900 | how long a drawn card takes to turn over when it answers, and at a tap after, in milliseconds; 0: it does not turn, the answer comes in where the question is | `kCardTurnMs` (lib/widgets/web/page_turn.dart) |
| `mix.glow` | number | 0 | 0 to 100 | how much light each level of Tune your mix throws round itself; 0: none, as in the first run | `kMixGlow` (lib/screens/mix_screen.dart) |
| `card.waits` | number | 1 | 0 to 1 | 1: a card whose drawing is on its way shows its shapes, and with no signal says "No connection" and asks again; 0: the question alone | `WebCardPage.waits` (lib/widgets/web/web_card_page.dart) |
| `continue.courses` | number | 1 | 0 to 3 | courses under way shown in Continue; 0 leaves them on the Courses shelf | `kContinueCourses` (lib/explore/blocks/core/continue_block.dart) |
| `card.retryEvery` | number | 4 | 2 to 60 | how often a card whose drawing could not be fetched looks for the signal again, in seconds | `WebCardPage.retryEvery` (lib/widgets/web/web_card_page.dart) |
| `card.patience` | number | 6 | 3 to 30 | how long a card waits for its drawing before the app sets the question itself, to read and to turn, in seconds; a drawing that comes later still takes its place, until the card is turned | `WebCardPage.patienceSeconds` (lib/widgets/web/web_card_page.dart) |
| `pages.daysAhead` | number | 3 | 0 to 7 | how many days after today have their cards' drawings put on the phone before they come | `AppState.pagesDaysAhead` (lib/state/app_state.dart) |
| `skills.shelfWhole` | number | 0 | 0 to 1 | 0: a skill's shelf in Explore is its cards alone; 1: its books and courses under them too | `kSkillShelfWhole` (lib/explore/blocks/core/learn_for_block.dart) |
| `done.sideBand` | number | 4 | 0 to 30 | on a risen card of the finished day, the widest band of empty ground (points) the tall picture may leave either side of itself; past it the card shows the picture that fills it from side to side, with the spare room at its foot. 0: always the full-width picture; 30: the tall picture as before | `lib/screens/today_done_view.dart` |
| `done.riseMs` | number | 260 | 0 to 1200 | how long the finished day's card takes to rise once the first heart lands, in milliseconds (0: at once) | `lib/screens/today_done_view.dart` |
| `done.tallMost` | number | 125 | 100 to 125 | retired, builds before `done.cardTall`: how tall a finished day's card may stand over the shape its picture was taken at, in hundredths: 100, every card is filled by its picture and "tap to flip" is level with save and share on all of them; 125, a quarter taller where the phone has room, with empty ground under a drawn card's picture | builds before `TodayDoneView.kTallMost` (lib/screens/today_done_view.dart) |
| `challenges.vivid` | number | 1 | 0 to 1 | 1: the challenges' tiles and screens in the app's full colours with their flat pictures; 0: the line drawings on muted grounds | `kVividChallenges` (lib/widgets/explore/game_scenes.dart) |
| `cards.secondMark` | number | 0 | 0 to 1 | 1: a card that trains thinking too shows the lightbulb beside its subject's mark; 0: the subject's mark alone | `CardMark.kSecondMark` (lib/widgets/subject_icon.dart) |
| `skills.shelfMark` | number | 1 | 0 to 1 | 1: a skill's mark before its name on its shelf in Explore; 0: none | `kShelfMark` (lib/explore/blocks/core/learn_for_block.dart) |
| `skills.shelfMarkSize` | number | 21 | 12 to 32 | how large that mark is, in points | `kShelfMarkSize` (lib/explore/blocks/core/learn_for_block.dart) |
| `why.thumb` | number | 620 | 200 to 1500 | how long the thumb on More and Less in Why this card takes, in milliseconds | `kWhyThumb` (lib/widgets/why_sheet.dart) |
| `sixth.pictureMost` | number | 210 | 84 to 280 | the most points tall the fan of five stands on the card after the fifth; less where the words need the room | `MagicCard.kPictureMost` (lib/widgets/magic_card.dart) |
| `sixth.inviteMost` | number | 270 | 84 to 320 | the most points tall the book in front stands on that card, on the evenings it invites to a course or a book; less where the words need the room | `kSixthInviteMost` (lib/widgets/sixth_invite.dart) |
| `sixth.sellNights` | number | 3 | 0 to 7 | how many evenings in seven the card after the fifth offers Astute+, the first always; on the others it invites to a course, the week's free book or Explore. 7 is every evening, 0 none | `sixthOffersTonight` (lib/state/sixth_line.dart) |
| `success.pace` | number | 140 | 60 to 300 | how fast the animation after a purchase runs, in hundredths of the pace it was drawn at; the confetti always falls at its own pace | `kSuccessPace` (lib/screens/purchase_success_screen.dart) |
| `success.confetti` | number | 220 | 0 to 400 | how many pieces of confetti burst out of the circle after a purchase | `kSuccessConfetti` (lib/screens/purchase_success_screen.dart) |
| `page.footFade` | number | 40 | 0 to 80 | how tall the fade over the tab bar is on Explore, its search and Profile, in points; 0 takes it away | `kFootFade` (lib/widgets/foot_fade.dart) |
| `success.marks` | number | 21 | 0 to 30 | how large each subject's mark stands on its card in the animation after a purchase, in points; 0 leaves the cards bare | `kSuccessMarks` (lib/screens/purchase_success_screen.dart) |
| `done.cardTall` | number | 111 | 100 to 125 | how tall a finished day's card may stand over 324 by 452, in hundredths: 111 is the shape its picture (thumbs/poster/) is taken at, so it is filled to the foot | `TodayDoneView.kTallMost` (lib/screens/today_done_view.dart) |
| `done.sixthAlways` | number | 1 | 0 to 1 | 1: a finished day always ends on the sixth card, the rainbow one, with Astute+ or without | `TodayDoneView.kSixthAlways` (lib/screens/today_done_view.dart) |
| `firstRun.lines` | number | 0 | 0 to 1 | 1: the grey line under the title of the first run's subjects and skills pages | `kFirstRunLines` (lib/screens/personalize_screen.dart) |
| `firstRun.questionLights` | number | 0 | 0 to 1 | 1: the first run's four questions have the welcome's lights behind them; 0: plain black | `FirstRunLights.kQuestions` (lib/screens/personalize_screen.dart) |
| `journey.wheel` | number | 1 | 0 to 1 | 1: Your journey has the wheel of the subjects over their levels | `JourneyScreen.kWheel` (lib/screens/journey_screen.dart) |
| `journey.coachRim` | number | 1 | 0 to 1 | 1: the coach's note in Your journey has the turning rainbow edge | `JourneyScreen.kCoachRim` (lib/screens/journey_screen.dart) |
| `done.wordsPlain` | number | 1 | 0 to 1 | 1: a finished day's card in words has no thin rule across its middle and no number at its head, like a drawn card; 0: both as before | `TodayDoneView.kWordsPlain` (lib/screens/today_done_view.dart) |
| `done.drawnInset` | number | 100 | 85 to 100 | how large a plain drawn card's picture is drawn on a finished day's card, in hundredths, so its sides match a card in words | `TodayDoneView.kDrawnInset` |
| `tile.readLine` | number | 0 | 0 to 1 | 1: an Explore tile read shows the line to keep in its foot; 0: it stays as it was before reading | `kTileReadLine` (lib/widgets/explore/card_tiles.dart) |
| `learn.coverLock` | number | 0 | 0 to 1 | retired: a lock under a mini-course's cover, in builds before the one box for every course | none |
| `learn.merged` | number | 1 | 0 to 1 | retired: courses and mini-courses on one page, which newer builds always have | none |
| `done.wordsQuestion` | number | 24 | 16 to 34 | retired: the largest a words card's question was set, in builds before `done.wordsHead` | none |
| `done.fillMost` | number | 100 | 100 to 125 | retired: how far a drawn card's picture grew on a taller card, in builds before `done.pictureFill` | none |
| `done.wordsFront` | number | 340 | 200 to 400 | the largest the question of a finished day's card in words is set on its front, in tenths of a point on a card 324 across; it comes down until it fits | `lib/screens/today_done_view.dart` |
| `done.wordsAnswerMost` | number | 175 | 120 to 220 | the largest its answer is set on the back, the same way | `lib/screens/today_done_view.dart` |
| `done.wordsShort` | number | 360 | 130 to 480 | the largest an answer of a few words is set, the same way | `lib/screens/today_done_view.dart` |
| `done.wordsHead` | number | 100 | 80 to 170 | the headline of a finished day's card in words, in hundredths of a drawn card's own | `TodayDoneView.kWordsHead` (lib/screens/today_done_view.dart) |
| `books.coverLock` | number | 0 | 0 to 1 | 1: a book not paid for shows a lock on its cover; 0: no lock there (its first ideas are free; the lock stays inside) | `LibraryScreen.kCoverLock` (lib/explore/blocks/core/books_block.dart) |
| `explore.chapterSize` | number | 30 | 22 to 40 | how large the head of a chapter of Explore is set, in points: a section of `remote/explore.json` with `"chapter": true` (a `text` headline, or the feed) | `kChapterSize` (lib/explore/blocks/core/chapter_head.dart) |
| `explore.seeAllCards` | number | 60 | 0 to 200 | the most cards the page behind See all on a shelf of cards holds; 0 takes See all off those shelves | `CardsSeeAll.kMost` (lib/explore/blocks/core/cards_see_all.dart) |
| `skills.dayCards` | number | 5 | 2 to 10 | how many cards the day's training on a skill's page holds | `SkillScreen.kDayCards` (lib/screens/skills_hub_screen.dart) |
| `skills.pageBooks` | number | 8 | 0 to 12 | how many books a skill's page shows before See all; 0 shows none | `SkillScreen.kPageBooks` (lib/screens/skills_hub_screen.dart) |
| `skills.pageCourses` | number | 8 | 0 to 12 | how many courses a skill's page shows before See all; 0 shows none | `SkillScreen.kPageCourses` (lib/screens/skills_hub_screen.dart) |
| `path.freeSteps` | number | 1 | 0 to 40 | how many steps of cards of every path are open to everyone, whole, from its first; the others open on their first cards (`path.freeCards`). The courses among its steps keep their own rule, and a chapter's check opens once its steps are done | `kPathFreeSteps` (lib/paths/paths.dart) |
| `path.freeCards` | number | 2 | 1 to 9 | how many cards of a step past the open ones, and of a ten-card theme, a reader on the free plan reads before the card that offers the rest | `kPathFreeCards` (lib/explore/blocks/core/paths_block.dart) |
| `path.ahead` | number | 0 | 0 to 40 | with `path.inOrder`, how many steps past the one a reader on the free plan is at they may open all the same | `kPathAhead` (lib/paths/paths.dart) |
| `path.shade` | number | 100 | 0 to 100 | how much of its chapter's `shade` a card read on a subject's path wears, in hundredths; at 0 every card is its subject's own colour | `kPathShade` (lib/paths/paths.dart) |
| `path.openers` | number | 2 | 0 to 5 | how many of its best cards (`"pick"` in the bank, none of the hard ones) every ten cards of a path opens on, before the others, which go from easy to hard; at 0 the best stand among them. A step whose cards `first` names opens on those (A path for everything, below) | `kPathOpeners` (lib/explore/blocks/core/paths_block.dart) |
| `path.questions` | number | 5 | 0 to 10 | how many questions the check at a chapter's end asks; 0 leaves the checks out, and a chapter is done with its last step | `kPathQuestions` (lib/paths/paths.dart) |
| `path.topics` | number | 1 | 0 or 1 | whether a subject's path is its topics and their lessons (`remote/topics.json`); 0, the chapters of `remote/paths.json`, as before | `kPathTopics` (lib/paths/whole.dart) |
| `path.drafts` | number | 1 | 0 or 1 | whether a lesson that is not written yet opens, on its picture and its name | `kPathDrafts` (lib/paths/whole.dart) |
| `path.freeLessons` | number | 1 | 0 to 60 | how many of a path's lessons, from its first, the free plan has whole | `kPathFreeLessons` (lib/paths/whole.dart) |
| `path.topicSize` | number | 27 | 20 to 34 | the size of a topic's name beside the whole road, in points | `kPathTopicSize` (lib/paths/whole_page.dart) |
| `path.lessonSize` | number | 16 | 14 to 20 | the size of a lesson's name beside the whole road, in points | `kPathLessonSize` (lib/paths/whole_page.dart) |
| `path.glideMs` | number | 260 | 0 to 900 | how long, for each topic it passes, the whole path takes to go down to where the reader is the first time it is opened, in milliseconds; 0, it opens there | `kPathGlideMs` (lib/paths/whole_page.dart) |
| `search.paths` | number | 3 | 0 to 8 | how many answers of the paths (a path, a chapter, a step, a course on one) stand over the books and the cards in Explore's search, in the reader's language and in English; 0, only books and cards | `kSearchPaths` (lib/paths/path_search.dart) |
| `search.books` | number | 3 | 0 to 20 | how many books a search by a title or a writer shows, over the cards | `kSearchBooks` (lib/paths/path_search.dart) |
| `search.held` | number | 80 | 0 to 200 | when the search asks for a page of Explore by its name ("books", "courses"), how many of its courses and books stand under its row, one by one; 0, the row alone | `kSearchHeld` (lib/paths/path_search.dart) |
| `path.cardSeconds` | number | 35 | 10 to 90 | how long a card takes, in seconds, for the minutes a path says of its steps and chapters | `kPathCardSeconds` (lib/paths/paths.dart) |
| `path.titleSize` | number | 30 | 22 to 42 | how large what a path promises is set over it, in points | `kPathTitleSize` (lib/paths/path_view.dart) |
| `path.contentsSize` | number | 19 | 15 to 25 | how large a chapter’s name is set in that page of contents, in points | `kPathContentsSize` (lib/paths/path_view.dart) |
| `path.roadTall` | number | 162 | 110 to 200 | how tall a path's picture stands on its page, in hundredths of its width | `kPathRoadTall` (lib/paths/path_road.dart) |
| `path.roadRoom` | number | 180 | 80 to 400 | how much of the phone's height that picture leaves to what is over and under it, in points, on a short phone | `kPathRoadRoom` (lib/paths/path_road.dart) |
| `path.roadTitle` | number | 27 | 20 to 36 | how large what a path promises is set on its picture, in points | `kPathRoadTitle` (lib/paths/path_road.dart) |
| `path.cardTop` | number | 13 | 0 to 40 | from how far down a path's picture shows on its card in the row to go on with, in hundredths of the picture's height | `kPathCardTop` (lib/paths/path_cards.dart) |
| `path.posterTop` | number | 13 | 0 to 40 | the same, on the posters of the page of every path | `kPathPosterTop` (lib/paths/path_cards.dart) |
| `path.posterTall` | number | 126 | 90 to 160 | how tall a path's poster stands on that page, in hundredths of its width | `kPathPosterTall` (lib/paths/path_cards.dart) |
| `path.signGlow` | number | 14 | 0 to 50 | how much light a sign throws on the page behind it, in hundredths of its colour; 0, none | `kPathSignGlow` (lib/paths/sign.dart) |
| `path.signLight` | number | 30 | 0 to 80 | the same on a card that is a sign: Your paths, and every path | `kPathSignLight` (lib/paths/sign.dart) |
| `path.signTall` | number | 344 | 160 to 520 | how tall the sign at the head of a chapter's page stands at the most, in points; the page takes from it what its steps need, so that nothing scrolls | `kPathSignTall` (lib/paths/chapter_page.dart) |
| `path.signLeast` | number | 168 | 100 to 320 | and at the least: a page with more than that to show scrolls | `kPathSignLeast` (same file) |
| `path.chapterTitle` | number | 44 | 28 to 60 | how large the chapter's name is on its page at the most, in points | `kPathChapterTitle` (same file) |
| `path.stepTitle` | number | 27 | 20 to 36 | how large the open step's name is there, in points | `kPathStepTitle` (same file) |
| `path.stepRow` | number | 58 | 46 to 80 | how tall the row of every other step stands, in points | `kPathStepRow` (same file) |
| `path.stepLeast` | number | 44 | 40 to 60 | and how close the rows go in a chapter with many of them | `kPathStepLeast` (same file) |
| `path.cardSign` | number | 176 | 110 to 320 | how tall the sign on a path's card stands on its subject's page, in points | `kPathCardSign` (lib/paths/sign_card.dart) |
| `path.cardTitle` | number | 27 | 20 to 40 | how large what the path promises is set beside it, in points | `kPathCardTitle` (same file) |
| `path.cardRow` | number | 48 | 40 to 70 | how tall a chapter's row stands on that card, in points | `kPathCardRow` (same file) |
| `step.picture` | number | 58 | 25 to 75 | how tall the picture of a screen of a told step stands at the most, in hundredths of what is between the notches and the button | `kStepPicture` (lib/paths/play/story_play.dart) |
| `step.title` | number | 34 | 24 to 46 | how large the headline of such a screen is, in points | `kStepTitle` (same file) |
| `step.text` | number | 19 | 15 to 25 | how large its lines are | `kStepText` (same file) |
| `step.ask` | number | 32 | 22 to 44 | how large what it asks is at the most | `kStepAsk` (same file) |
| `step.wait` | number | 420 | 0 to 2000 | how long the answer given is looked at before the screen that tells comes, in milliseconds | `kStepWait` (same file) |
| `step.turn` | number | 440 | 0 to 1200 | how long a screen takes to give way to the next, in milliseconds | `kStepTurn` (same file) |
| `courses.wideTall` | number | 57 | 44 to 90 | how tall a wide course stands, in hundredths of its width | `kCourseWideTall` (lib/courses/course_wide.dart) |
| `courses.wideRow` | number | 304 | 220 to 360 | how wide a course stands in a row, in points | `kCourseWideRow` (lib/courses/course_wide.dart) |
| `courses.wideFrom` | number | 74 | 0 to 100 | which part of its picture a wide course shows, from the top (0) to the foot (100) | `kCourseWideFrom` (lib/courses/course_wide.dart) |
| `challenge.invite` | number | 404 | 340 to 560 | how tall Today's challenge stands before it is played, in points: lower than the card it opens into (`challenge.play`), so the first screen shows what comes under it | `kChallengeInvite` (lib/explore/blocks/bets/challenge_play.dart) |
| `founders.face` | number | 116 | 88 to 180 | how wide a face stands in What founders read at the most, in points: a little less where the row would end on a whole one | `kFounderFaceWide` (lib/explore/blocks/core/founders_block.dart) |
| `books.wallTall` | number | 320 | 240 to 440 | how tall the window of books stands, in points: two covers and the room between them | `kBookWallTall` (lib/explore/blocks/core/book_wall.dart) |
| `books.wide` | number | 304 | 230 to 360 | how wide a book stands on a subject's page, in points | `kBookWide` (lib/explore/blocks/core/book_wall.dart) |
| `going.wide` | number | 300 | 220 to 360 | how wide a card of the row to go on with stands (a course, a book, a path), in points | `kGoingWide` (lib/widgets/picture_card.dart) |
| `going.tall` | number | 236 | 180 to 320 | how tall it stands, in points | `kGoingTall` (lib/widgets/picture_card.dart) |
| `column.width` | number | 460 | 390 to 700 | how wide the app stands, in points, on a screen wider than a phone's: a column in the middle of a tablet, or of the web page at a desk. A phone fills its screen whatever this says | `kColumnWidth` (lib/main.dart) |
| `skills.atPath` | number | 1 | 0 to 9 | where the skill's path stands on its page, the lowest first; 0 leaves it out | `SkillScreen.kAtPath` (lib/screens/skills_hub_screen.dart) |
| `skills.atToday` | number | 0 | 0 to 9 | where the day's training stands on a skill's page, the lowest first; 0 leaves it out | `SkillScreen.kAtToday` (lib/screens/skills_hub_screen.dart) |
| `skills.atMoves` | number | 2 | 0 to 9 | where What it trains stands on a skill's page, the lowest first; 0 leaves it out | `SkillScreen.kAtMoves` (lib/screens/skills_hub_screen.dart) |
| `skills.atBooks` | number | 3 | 0 to 9 | where the books stands on a skill's page, the lowest first; 0 leaves it out | `SkillScreen.kAtBooks` (lib/screens/skills_hub_screen.dart) |
| `skills.atCourses` | number | 0 | 0 to 9 | where the courses stands on a skill's page, the lowest first; 0 leaves it out, as they are steps of its path (4 in builds before the path) | `SkillScreen.kAtCourses` (lib/screens/skills_hub_screen.dart) |
| `skills.rowTall` | number | 196 | 110 to 300 | how tall a skill's card is in Explore's row of skills | `lib/explore/blocks/core/skills_row_block.dart` |
| `skills.markWide` | number | 54 | 24 to 120 | how wide the mark of a skill is drawn at the head of its pages | `SkillScreen.kMarkWide` (lib/screens/skills_hub_screen.dart) |
| `skills.markLine` | number | 190 | 80 to 260 | how thick that mark is drawn, in hundredths of a unit | `SkillScreen.kMarkLine` (lib/screens/skills_hub_screen.dart) |
| `skills.light` | number | 0 | 0 to 70 | how strong the light of the skill's colour is at the head of its pages; 0, none | `SkillScreen.kLight` (lib/screens/skills_hub_screen.dart) |
| `skills.pageTopics` | number | 6 | 0 to 6 | how many of a skill's themes the reader's record names; 0, none | `SkillScreen.kPageTopics` (lib/screens/skills_hub_screen.dart) |
| `skills.pageHead` | number | 0 | 0 to 2 | the head of a skill's pages: 2, the name large from the left and the mark large in the skill's colour beside it, on black; 1, the same on the skill's flat colour, with the reader's level; 0, a small mark and the name in the middle, on black | `SkillScreen.kPageHead` (lib/screens/skills_hub_screen.dart) |
| `skills.rowLook` | number | 2 | 0 to 2 | how a skill's card is drawn in Explore's row: 0 full colour, 1 a deep shade of it, 2 the page's own panel | `SkillsRowBlock.kLook` (lib/explore/blocks/core/skills_row_block.dart) |
| `skills.lineTall` | number | 176 | 0 to 240 | how tall the month's line is under the score of a skill; 0 takes it away | `SkillScreen.kLineTall` (lib/screens/skills_hub_screen.dart) |
| `skills.scoreSize` | number | 88 | 48 to 120 | how large the score of a skill is written over its month | `SkillScreen.kScoreSize` (lib/screens/skills_hub_screen.dart) |
| `journey.subjects` | number | 3 | 0 to 20 | how many subjects stand in Your journey before See all; 0 takes them away | `JourneyScreen.kSubjects` (lib/screens/journey_screen.dart) |
| `cards.titleGap` | number | 14 | 0 to 40 | the air between the subject's name and the question on a card's front, in points | `PillCard.kTitleGap` (lib/widgets/pill_card.dart) |
| `cards.smallPrint` | number | 95 | 60 to 100 | how strongly the small prints of a card with white ink are set (its source, the doors at its foot, the notes under an answer), out of a hundred; a dark ink fades as built | `kCardSmallPrint` (lib/widgets/small_print.dart), and the card's page (docs/cards/kit/astute-card.css) |
| `widgetAsk.phone` | number | 328 | 160 to 420 | how tall the phone is drawn at most on the sheet that offers the widget, in points; where there is no room it gives way so the sheet never scrolls | `WidgetAsk.kPhone` (lib/widgets/widget_ask.dart) |
| `widget.small` | number | 21 | 14 to 30 | how large a question may be set on the small card widget, in points: every question is set as large as its words leave room for, up to this. Every `widget.` number and switch reaches a widget the next time the app is opened | `WidgetKnobs.kSmall` (lib/remote/widget_knobs.dart) |
| `widget.medium` | number | 26 | 16 to 40 | the same on the medium card widget | `WidgetKnobs.kMedium` (lib/remote/widget_knobs.dart) |
| `widget.large` | number | 38 | 20 to 56 | the same on the large card widget | `WidgetKnobs.kLarge` (lib/remote/widget_knobs.dart) |
| `widget.tile` | number | 18 | 12 to 26 | the same on a card among others: Explore's on its widget, and the five one above the other on the large one | `WidgetKnobs.kTile` (lib/remote/widget_knobs.dart) |
| `widget.lock` | number | 16 | 12 to 20 | the same on the Lock Screen (iPhone) | `WidgetKnobs.kLock` (lib/remote/widget_knobs.dart) |
| `widget.least` | number | 12 | 11 to 18 | how small a question may be set on a widget before it is cut, in points; one that cannot stand whole even so ends on a whole word | `WidgetKnobs.kLeast` (lib/remote/widget_knobs.dart) |
| `widget.air` | number | 108 | 100 to 130 | the height of a line of a question on a widget, in hundredths of its size | `WidgetKnobs.kAir` (lib/remote/widget_knobs.dart) |
| `widget.edge` | number | 12 | 8 to 20 | how near the widget's edge a long question may come before it is made smaller, in points | `WidgetKnobs.kEdge` (lib/remote/widget_knobs.dart) |
| `widget.head` | number | 13 | 0 to 18 | the size of the subject's name over the question on a widget, in points, its mark with it; 0 takes the row away | `WidgetKnobs.kHead` (lib/remote/widget_knobs.dart) |
| `widget.foot` | number | 12 | 0 to 16 | the size of the line at the foot of a card widget (the streak, the day done, where the card is from), in points; 0 takes it away | `WidgetKnobs.kFoot` (lib/remote/widget_knobs.dart) |
| `widget.footEnd` | number | 1 | 0 to 2 | what that line ends on, on the medium and the large card: 0 nothing, 1 the day's five as dots, 2 the app's name | `WidgetKnobs.kFootEnd` (lib/remote/widget_knobs.dart) |
| `widget.waiting` | number | 20 | 0 to 60 | how much of its colour a card of the five still to read is filled with on the five widget, in hundredths | `WidgetKnobs.kWaiting` (lib/remote/widget_knobs.dart) |
| `widget.hours` | number | 3 | 1 to 24 | how many hours a card from Explore stays on a widget before the next takes its place | `WidgetKnobs.kHours` (lib/remote/widget_knobs.dart) |
| `widget.loved` | number | 3 | 0 to 8 | how many of a day's eight cards from Explore on the widgets are of the best judged (`pick` 2); the others are good ones, and none comes back for a fortnight | `WidgetKnobs.kLoved` (lib/remote/widget_knobs.dart) |
| `widget.cards` | list of cards | none | cards by id | the cards the widgets turn through instead, eight a day in this order; with none, the app's own | `WidgetKnobs.kCards` (lib/remote/widget_knobs.dart) |
| `journey.sun` | number | 286 | 180 to 350 | how wide the sun of the level stands at the head of Your journey, in points | `ScoreSun.kSize` (lib/widgets/training.dart) |
| `journey.skills` | number | 3 | 1 to 12 | how many skills stand under it at least: the reader's own, then the ones they score highest in; the rest behind See all | `TrainingChapter.kSkills` (lib/widgets/training.dart) |
| `skills.blindAnswers` | number | 4 | 2 to 20 | the answers a move needs before it can be called the blind spot | `SkillScreen.kBlindAnswers` (lib/screens/skills_hub_screen.dart) |
| `list.tileTall` | number | 184 | 150 to 280 | how tall two cards side by side are on a See all of cards; a longer question grows its pair | `PillListScreen.kTall` (lib/screens/pill_list_screen.dart) |
| `skills.atCards` | number | 2 | 0 to 9 | where the cards stands on a skill's page, the lowest first; 0 leaves it out | `SkillScreen.kAtCards` (lib/screens/skills_hub_screen.dart) |
| `skills.pageCards` | number | 20 | 0 to 40 | how many of a skill's cards its page shows in a row before See all; 0 shows no row | `SkillScreen.kPageCards` (lib/screens/skills_hub_screen.dart) |
| `books.grouped` | number | 1 | 0 to 1 | 1: All the books has the subjects alone as chips and lays the books in groups (For you, each chosen skill, More); 0: one grid, with For you and the skills as chips | `LibraryScreen.kGrouped` (lib/explore/blocks/core/books_block.dart) |
| `done.warmBack` | number | 1 | 0 to 1 | 1: a finished day's card keeps its back ready behind the front, so it is there the moment the card turns; 0: the back is built only as it turns, as before | `TodayDoneView.kWarmBack` (lib/screens/today_done_view.dart) |
| `three.letters` | number | 0 | 0 to 1 | 1: the answers of the day's challenge on its own page carry their letters (A, B, C) in a round mark; 0: the words alone | `BetButton.kLetters` (lib/explore/blocks/bets/parts.dart) |
| `three.tile` | number | 56 | 46 to 72 | how tall each answer of the day's challenge stands, in points | `BetButton.kTile` (lib/explore/blocks/bets/parts.dart) |
| `three.answer` | number | 16 | 14 to 20 | the largest its answers are set, in points | `BetButton.kAnswer` (lib/explore/blocks/bets/parts.dart) |
| `three.question` | number | 30 | 22 to 40 | the largest its question is set, in points | `BetButton.kQuestion` (lib/explore/blocks/bets/parts.dart) |
| `three.button` | number | 17 | 13 to 20 | the words of its button (Lock it in, Next), in points | `BetButton.kWords` (lib/explore/blocks/bets/parts.dart) |
| `three.explain` | number | 0 | 0 to 1 | 1: the why is written under each answer of the day's challenge; 0: only the verdict and the points, the why told at the end (See the why) | `BetButton.kExplain` (lib/explore/blocks/bets/parts.dart) |
| `three.goOn` | number | 0 | 0 to 30 | after how many seconds the next question of the challenge comes by itself once one is answered; 0 waits for the button | `kThreeGoOn` (lib/explore/blocks/bets/day_others.dart) |
| `game.endColour` | number | 1 | 0 to 1 | 1: the report at the end of a game stands on a card of the challenge's own colour; 0: the quiet grey panel | `ChallengeScreen.kEndColour` (lib/widgets/explore/challenge_screen.dart) |
| `game.confettiFrom` | number | 60 | 0 to 101 | The share of a round got right, in hundredths, from which the end of a game throws confetti; 101: never | `ChallengeScreen.kConfettiFrom` (lib/widgets/explore/challenge_screen.dart) |
| `inside.count` | number | 10 | 3 to 24 | how many themes the "Inside your subjects" shelf shows on all of Explore | `InsideBlock.kCount` (lib/explore/blocks/core/inside_block.dart) |
| `inside.tileWidth` | number | 150 | 110 to 240 | a theme tile's width on that shelf, in points | `InsideBlock.kWidth` |
| `inside.turn` | number | 26 | 0 to 60 | how far a theme tile's colour may turn from its subject's own, in degrees of hue, so tiles differ from one another; 0: all in the subject's plain colour | `InsideBlock.kTurn` |
| `themeDay.count` | number | 8 | 3 to 14 | how many cards the theme of the day's row holds on a subject's page | `ThemeDayBlock.kCount` |
| `themeDay.size` | number | 3 | 1 to 4 | the size of its tiles: 1 smallest, 4 largest | `ThemeDayBlock.kSize` |
| `inside.tileHeight` | number | 104 | 80 to 200 | a theme tile's height on that shelf, in points | `InsideBlock.kHeight` |
| `news.pictures` | number | 1 | 0 to 1 | 1: a story with a photograph the paper may show stands on it; 0: the drawn fields alone | `NewsField.kPictures` (lib/widgets/news/news_field.dart) |
| `news.pictureScrim` | number | 94 | 60 to 100 | How solid the foot of a story's photograph goes under its words, in hundredths | `NewsField.kScrim` (lib/widgets/news/news_field.dart) |
| `news.pictureLift` | number | 140 | 0 to 160 | How much taller the row of stories stands when one has a photograph, in points | `NewsField.kLift` (lib/widgets/news/news_field.dart) |
| `news.pictureTint` | number | 3 | 0 to 40 | How much of the subject's colour the foot of a photograph has, in hundredths; the rest is near black | `NewsField.kTint` (lib/widgets/news/news_field.dart) |
| `news.pictureFade` | number | 72 | 0 to 200 | Over how many points above its words a story's photograph darkens into its foot; higher up it is as it was taken | `NewsField.kFade` (lib/widgets/news/news_field.dart) |
| `news.pictureTop` | number | 60 | 0 to 100 | How dark a story's photograph goes at its top edge, under the subject's name, in hundredths | `NewsField.kTop` (lib/widgets/news/news_field.dart) |
| `news.pictureTall` | number | 74 | 40 to 100 | How much of a card's height a story's photograph takes, in hundredths from the top; the rest is the words' | `NewsField.kTall` (lib/widgets/news/news_field.dart) |
| `news.storyPicture` | number | 210 | 120 to 360 | The height of the photograph at the head of a story's page, in points | `NewsStoryPicture.kHeight` (lib/widgets/news/news_field.dart) |
| `news.storyPictureAt` | number | 7 | 0 to 100 | Which part of a tall photograph the story's page keeps, in hundredths from its top | `NewsStoryPicture.kAt` (lib/widgets/news/news_field.dart) |
| `daily.height` | number | 512 | 420 to 640 | How tall the large card of the day stands on Explore, in points; it grows with the reader's text | `kDailyHeight` (lib/explore/blocks/core/daily_card_block.dart) |
| `daily.title` | number | 30 | 24 to 40 | The size of its headline, in points | `kDailyTitle` (same file) |
| `daily.motion` | number | 1 | 0 or 1 | Whether its pictures move: 0 stands them still | `kDailyMotion` (same file) |
| `daily.poster` | number | 356 | 280 to 460 | How tall a poster of True stories stands, in points | `kDailyPoster` (lib/explore/blocks/core/daily_card_rows.dart) |
| `daily.hard` | number | 264 | 210 to 380 | How tall a card of For the sharpest stands, in points | `kDailyHard` (same file) |
| `daily.hardMore` | number | 4 | 0 to 12 | how many more hard cards, the reader's own, follow the ones the document names in For the sharpest | `kDailyHardMore` (same file) |
| `daily.drawn` | number | 408 | 300 to 520 | How tall the drawn cards of Saturday and Sunday stand (Hands on, True stories), in points | `kDailyDrawn` (lib/explore/blocks/core/daily_card_block.dart) |
| `daily.dots` | number | 288 | 200 to 360 | How tall the dots of One number stand, in points | `kDailyDots` (same file) |
| `daily.row` | number | 4 | 2 to 10 | How many of its own cards a row of the day shows at a time | `kDailyRow` (same file) |
| `daily.guesses` | number | 4 | 1 to 8 | how many estimates Take a guess has on its day | `kDailyGuesses` (lib/explore/blocks/core/daily_card_play.dart) |
| `daily.guess` | number | 366 | 330 to 460 | how tall a card of Take a guess is, in points | `kDailyGuess` (lib/explore/blocks/core/daily_card_play.dart) |
| `daily.claims` | number | 4 | 1 to 8 | How many claims Where do you stand? has in a day | `kDailyClaims` (daily_card_stance.dart) |
| `daily.claim` | number | 350 | 300 to 460 | How tall a claim's card stands, in points | `kDailyClaim` (same file) |
| `daily.claimWords` | number | 28 | 20 to 36 | How large the claim itself is written, at the most, in points | `kDailyClaimWords` (same file) |
| `daily.scale` | number | 80 | 64 to 120 | How tall the scale on a claim's card stands, and the others' dots on it, in points | `kDailyScale` (same file) |
| `daily.claimType` | number | 0 | 0 to 5 | how large the page behind a claim is set where it fits: 0 the largest of six sizes, 5 the smallest | `kDailyClaimType` (same file) |
| `daily.goOn` | number | 0 | 0 to 30 | after how many seconds the next claim, guess or question comes by itself once one is answered; 0 waits for the button | `kDailyGoOn` (lib/explore/blocks/core/daily_card_line.dart) |
| `daily.shareType` | number | 40 | 22 to 56 | how large the part of the others is written over a claim's scale, in points | `kDailyShareType` (same file) |
| `daily.othersMin` | number | 5 | 1 to 1000 | how many others must have answered before their part is told; under it the card says the reader is among the first | `kDailyOthersMin` (lib/sync/daily_says.dart) |
| `daily.live` | number | 20 | 0 to 600 | every how many seconds a card that has told the others asks for them again while it is looked at; 0 never | `kDailyLive` (same file) |
| `daily.poll` | number | 440 | 390 to 540 | how tall the week's question stands with three answers, in points; a fourth adds its own row | `kDailyPoll` (lib/explore/blocks/core/daily_card_poll.dart) |
| `daily.pollArt` | number | 124 | 0 to 200 | how tall the drawing over the week's question stands, in points; 0 leaves it out | `kDailyPollArt` (same file) |
| `daily.polls` | number | 1 | 1 to 4 | how many questions come at each turn | `kDailyPolls` (same file) |
| `daily.owedDays` | number | 14 | 0 to 60 | for how many days an answer that has come out waits, first in the row, for a reader who has not been back since | `kDailyOwed` (same file) |
| `window.picture` | number | 236 | 120 to 360 | how tall the picture at the head of the app's own window stands, in points | `kWindowPicture` (lib/widgets/astute_window.dart) |
| `window.title` | number | 30 | 22 to 38 | how large that window's title is written, in points | `kWindowTitle` (same file) |
| `trial.offerDay` | number | 2 | 2 to 30 | the finished day the first days' page (the full offer of Astute+) comes on, or one of the three after it when that evening is something else's. It says "Your first days"; of 7 to 10 days, "Your first week". A build before 28 December 2026 says the week whatever the day: with one of those still about, leave it out of the document, and each build uses its own | `firstOfferWindow` (lib/state/first_offers.dart) |
| `trial.giftDay` | number | 7 | 2 to 30 | with `trial.late` on, the finished day the new reader's gift (`trial.reverse`) is given on, right after the five, instead of in the first run | `lateGiftDue` (lib/state/gift.dart) |
| `trial.giftDays` | number | 14 | 0 to 30 | how many days the new reader's gift lasts (0: no gift). Read as the gift is given and kept with it, in the account's backup too, so a change never moves the end of a gift already given. A build from before 28 December 2026 always gives fourteen | `AppState.kGiftDaysKnob`, `AppState.giftDays` |
| `consent.offerDay` | number | 2 | 2 to 30 | the finished day the question about usage data first waits on the shelf | `ConsentCard.due` |
| `onboarding.handoverMs` | number | 1400 | 0 to 4000 | how long the end of the first run takes to turn from its dark steps into the app's own ground | `AppState.kHandoverKnob` (lib/main.dart) |
| `onboarding.magicMs` | number | 3400 | 0 to 9000 | the light that rises from the foot and closes round the edge of the screen between the first run's last question and the first card, with one line in the middle: how long all of it takes (0: left out) | `CraftingScreen.kMs` (lib/screens/crafting_screen.dart) |
| `onboarding.magicThick` | number | 100 | 40 to 300 | that light's thickness, in hundredths of the owner's picture | `CraftingScreen.kThick` |
| `onboarding.magicLook` | number | 2 | 0 to 2 | that light's colours: 0 blue, as in the picture; 1 the app's whole spectrum, running round the edge; 2 one colour at a time, the whole edge turning through the rainbow together | `CraftingScreen.kLook` |
| `onboarding.magicTurns` | number | 100 | 0 to 400 | with look 2, how many times it goes round the rainbow while it is up, in hundredths | `CraftingScreen.kTurns` |
| `onboarding.magicSubjects` | number | 12 | 0 to 21 | how many of the subjects the reader has just picked stand under the line, each lighting as its colour goes by; 0 for none | `CraftingScreen.kSubjects` |
| `review.streakDays` | number | 7 | 3 to 60 | the days in a row that end in the rating prompt | `AppState.shouldAskForReview` |
| `explore.freeCards` | number | 0 | 0 to 500 | the cards a reader on the free plan reads in a day beyond the day's five before Explore's endless flow ends on a calm card that names Astute+ (0: no end). A soft end: what is on the page stays open, and the shelves above it are as they were | `AppState.exploreCapped` (lib/explore/blocks/core/feed_cap.dart) |
| `crowd.cards` | switch | on | — | how the other readers answered, on the back of a card once the reader has answered it and never before: a line under the answer ("How readers answered", "What others say" on a debate) opens it in the answer's place — the share who got it right, which option each took as filled bars with the reader's own and the right one picked out, where the numbers fell around the answer with the middle guess, the share who took the reader's side. Off: no line, no panel, and no "64% of readers got it right" beside the verdict. Counts from the scorecard (functions/src/scorecard.ts, crowdDetailOf: explore/crowd-{subject}, two days behind) | `CardCrowd.shows` (lib/sync/crowd.dart, lib/widgets/crowd_panel.dart) |
| `crowd.daily` | switch | on | — | how today's players answered each card of the day's challenge (Today's five, a subject's three): the panel under each question on the result, and on the cards read back after it ("See the why"); off, the result keeps its score among today's players and says nothing card by card | `CardCrowd.dailyOn` (lib/explore/blocks/bets/three.dart) |
| `crowd.picks` | switch | on | — | the crowd on cards with options to pick (both scopes) | `CardCrowd.shows` |
| `crowd.numbers` | switch | on | — | the crowd on cards answered with a number or a share: the columns of guesses and the middle or average guess | `CardCrowd.shows` |
| `crowd.sides` | switch | on | — | the crowd on debates (Pick a side): which side readers took, never right or wrong | `CardCrowd.shows` |
| `crowd.few` | switch | on | — | on a card fewer than the line have answered, "Too few answers yet to compare" and how many so far, behind the same line; off, such a card shows nothing at all | `CardCrowd.saysFew` |
| `crowd.minAnswers` | number | 30 | 10 to 100000 | the answers a card needs, every reader's, before its breakdown is shown; under it the card says it is too few. Never under 10: the server publishes nothing but the count under its own floor (`CROWD_FLOOR`) | `CardCrowd.least` |
| `library.cover` | number | 80 | 56 to 120 | how wide a book's cover stands on the reader's Library, in points | `ReaderLibraryScreen.kCover` (lib/screens/reader_library_screen.dart) |
| `hard.cards` | number | 8 | 0 to 20 | how many cards "Most people get this wrong" holds on Explore; 0 takes it away | `kHardCards` (lib/explore/blocks/core/hard_block.dart) |
| `hard.answers` | number | 100 | 30 to 100000 | the first answers, every reader's, a card needs to be on it | `kHardAnswers` (lib/explore/blocks/core/hard_block.dart) |
| `hard.share` | number | 35 | 5 to 49 | the most readers, out of a hundred, who may have had it right | `kHardShare` (lib/explore/blocks/core/hard_block.dart) |
| `crowd.dailyMin` | number | 5 | 3 to 100000 | the players today the day's challenge needs before it sets the score among them and shows each card's breakdown | `threeCrowdFloor` (lib/explore/blocks/bets/three.dart) |
| `level.moment` | switch | on | — | a level of the Astute score told on a screen of its own as it is reached, at the end of the day or as Your journey opens; off, the levels still count and stand in Your journey, and the one reached meanwhile is told once the switch is on again | `kLevelMoment` (lib/widgets/level_up.dart) |
| `firstRun.cards` | number | 1 | 0 to 3 | how many real cards the first run plays, where it plays any: after the welcome with `firstRun.contact`, and before the trial's offer or the gift; from the second on the title counts them ("2 of 3"); 0 goes straight on | `AppState.kFirstRunCards` (lib/main.dart, lib/screens/first_card_screen.dart) |
| `firstRun.lovesMost` | number | 3 | 1 to 6 | the most subjects the reader can say they love, in the first run and from Profile; brought down, nothing already said is forgotten. The sentences say three: change `lovesTitle`, `lovesCount`, `lovesFull`, `lovesProfileNone` and `lovesEditLine` (the `strings` part) with it | `kLovesMost` (lib/data/reader_profile.dart) |
| `theme.first` | number | 0 | 0 to 2 | the light a new reader's app starts in, settled as they leave the welcome: 0 dark, 1 the phone's own, 2 light. Readers already in keep theirs, and Profile has the choice | `AppState.kFirstTheme` |
| `asks.gapDays` | number | 0 | 0 to 14 | the least days from one sheet the app puts by itself to the next: the account, the place, the widget, the store's rating and What you want to learn wait for it. The reminder's sheet keeps its own days (`push.askGapDays`) and counts as one; Sunday's week and a new version's window wait for nobody; 0 is one a sitting, as built | `AppState.askedLately` (lib/main.dart) |
| `asks.waitMs` | number | 1500 | 500 to 10000, after `done.momentMs` | how long a sheet waits once its moment has come, in milliseconds; the reminder's on a later day waits three seconds more, for the shelf's own line | `AppState.asksWaitMs` (lib/main.dart) |
| `done.momentMs` | number | 650 | 0 to 5000 | how long after the finished day's shelf lands the evening's moment rises: a level, the first week's page, the streak's | `AppState.kDoneMoment` (lib/screens/today_screen.dart) |
| `account.offerDay` | number | 2 | 2 to 30 | the finished day the account is offered at the end of; 2 is the first day the reader came back for (a phone keeps thirty) | `AppState.shouldOfferAccount` |
| `widgetAsk.day` | number | 2 | 2 to 30 | the finished day the home-screen widget is offered from (a phone keeps thirty) | `AppState.shouldAskForWidget` |
| `review.laterDay` | number | 30 | 14 to 99 | the days read in all at the store's second ask; the third stays at a hundred, and thirty days pass between two | `AppState.shouldAskForReview` |
| `streak.moments` | names | `7` | any of 2, 3, 5, 7, 10, 14, 21, 30, 50, 75, 100, 150, 200, 250, 300, 365, 500, 1000; an empty list is none | the streaks that rise once, small, after the five, the number written as a word (`["7", "30"]`). The second and third evenings are where the sheets ask, and a sheet has the evening first | `AppState.kStreakMoments` (lib/widgets/streak_moment.dart) |
| `freeze.free` | number | 1 | 0 to 5 | the freezes the free plan holds at most, one earned every seventh day in a row; brought down, a reader keeps those they hold. No sentence of the app says the number | `AppState.freezeCapacity` |
| `freeze.plus` | number | 3 | 1 to 7 | the same on Astute+ | `AppState.freezeCapacity` |
| `push.daysAhead` | number | 14 | 3 to 30 | how many days the daily reminder goes on reaching a reader who stays away; under 14 the word of the two weeks is never said, under 7 nor is the card they were sure about | `AppState.reminderPlan` |
| `push.evening` | switch | off | — | a second reminder on the evening of a day whose five are still unread, with the next card's question under it, taken back as soon as they are read. Only after a first finished day, never within two hours of the reader's own time nor on the evening the week has its word; its title is `nudgeEveningTitle` (the `strings` part) | `AppState.kEveningFlag` |
| `push.eveningHour` | number | 20 | 17 to 22 | its hour, at half past | `AppState.kEveningHour` |
| `push.eveningDays` | number | 1 | 1 to 7 | how many evenings in a row it comes to a reader who stays away: 1 is the first unread evening alone. With `push.daysAhead` at its most a phone holds 40 reminders of ours, and iOS keeps 64 | `AppState.kEveningDays` |
| `cards.surePct` | number | 100 | 0 to 100 | how often a card with a right answer asks how sure, out of a hundred; each card draws for each reader and day. A new reader's opening days go on asking every time while `opening.asks` is on; Your journey's sureness is measured on what is asked | `AppState.kSurePct` (lib/models/pill.dart, SureAsk) |
| `challenge.hand` | switch | on | — | whether the five cards stand fanned out on Today's challenge before it is played; off, the card is as tall as its words, whatever `challenge.invite` says, so no empty band is left where they were | `kChallengeHand` (lib/explore/blocks/bets/challenge_play.dart) |
| `challenge.title` | number | 34 | 26 to 44 | how large its title may be set there, in points; a long one is set smaller, to keep to three lines | `kChallengeTitle` (lib/explore/blocks/bets/challenge_play.dart) |
| `challenge.facts` | number | 3 | 0 to 3 | how many facts stand over its button: the minutes, the points, the players, the days in a row, the first of those there are; 0, no such line | `kChallengeFacts` (lib/explore/blocks/bets/challenge_play.dart) |
| `challenge.play` | number | 490 | 440 to 620 | how tall the card stands while the five are played and on its result, in points | `kChallengePlay` (lib/explore/blocks/bets/challenge_play.dart) |
| `cards.why` | number | 1 | 0 to 1 | 1: a card with no right answer (a side to take) asks why, in a line of the reader's own, before it turns; 0: it turns as the side is taken | `kCardsWhy` (lib/widgets/pill_card.dart) |
| `deck.throw` | number | 78 | 50 to 140 | how far a card is carried, in points, before letting go of it sends it on; nearer, it comes home. A quick flick sends it from anywhere | `kDeckThrow` (lib/widgets/pill_card_stack.dart) |
| `free.archiveDays` | number | 7 | 1 to 60 | how many days back the archive goes on the free plan (a phone keeps the last thirty days finished). Three sentences say a week and are changed with it, in `remote/strings/`: `paywallReadLine` ("Free, the last seven days. With Astute+, all of them."), `lastSevenDays` ("Last 7 days", on Profile) and `archiveBeforeThisWeek` ("Before this week", on the locked row) | `kFreeArchiveDays` (lib/screens/archive_screen.dart) |
| `books.freeParts` | number | 1 | 1 to 8 | how many parts of any book's summary the free plan reads; the week's books are whole. The sentence `summaryFreeNote` ("The first part is free; the rest comes with Astute+.") is changed with it, in `remote/strings/`. As many are heard: the server follows this number too (`Knobs.freeParts`, functions/src/knobs.ts) | `kBookFreeParts` (lib/data/books.dart) |
| `books.text` | number | 175 | 160 to 220 | how large a book's summary is set, in tenths of a point | `kBookText` (lib/books/summary_reader.dart) |
| `books.check` | switch | on | — | whether a book asks: a question after each part of its summary, and the two that come back days after it is finished. The questions themselves are `sharpen.json` in the book's folder (`books`, below) | `kBookCheck` (lib/books/sharpen_view.dart) |
| `books.exercise` | switch | on | — | whether a book read to its end offers one thing to do this week | `kBookExercise` (lib/books/sharpen_view.dart) |
| `books.takeaway` | switch | on | — | whether it offers a line to take away; the lines already kept stay on Profile | `kBookTakeaway` (lib/books/sharpen_view.dart) |
| `lessonAudio` | switch | on | — | whether a lesson can be heard: the headphones at the head of its page | `kLessonAudio` (lib/courses/lesson_page.dart) |
| `path.passPct` | number | 60 | 0 to 100 | how many of a chapter's questions, in a hundred, must be right for the way on to be the button at their end; fewer, and the button is others to try, with the way on under it in words alone. At 0 the way on is always the button. With fewer than 60 right the words over it say so and the others to try are offered in any case | `kPathPass` (lib/paths/paths.dart) |
| `path.sheetHead` | number | 216 | 132 to 340 | how tall the picture at the head of a chapter’s sheet stands at the most, in points; a chapter with many steps takes from it, so that they stay in view whole | `kPathSheetHead` (lib/paths/path_chapter.dart) |
| `path.roomy` | number | 5 | 0 to 12 | how many steps a chapter may have and still set them with room around; over it its rows stand closer, so that all of them are in sight | `kPathRoomy` (lib/paths/path_chapter.dart) |
| `path.freeActs` | number | 1 | 0 to 40 | how many of a path's things to read and to do ("Steps", below), from its first, are open to everyone; the others are Astute+'s | `kPathFreeActs` (lib/paths/paths.dart) |
| `path.freeScreens` | number | 4 | 0 to 40 | how many screens of a told step past those, a reader on the free plan sees before the page that offers the rest; it comes where the next question would | `kPathFreeScreens` (lib/paths/paths.dart) |
| `act.title` | number | 31 | 22 to 42 | how large the question at the head of a thing to do on a path is set, in points | `kActTitle` (lib/paths/play/stage.dart) |
| `act.why` | number | 17 | 13 to 22 | how large the words at its foot are at the most | `kActWhy` (same file) |
| `act.tile` | number | 19 | 14 to 26 | how large the words of its tiles are at the most | `kActTile` (same file) |
| `act.foot` | number | 96 | 64 to 160 | how tall its foot stands, in points | `kActFoot` (same file) |
| `act.read` | number | 24 | 16 to 30 | retired: how large the lines of a short read were at the most, in builds before steps were told a screen at a time (`step.title`, `step.text`) | none |
| `act.readAt` | number | 42 | 0 to 100 | retired: where the words of a page of it stood, 0 at the top and 100 at the foot, in builds before steps were told a screen at a time (`step.title`, `step.text`) | none |
| `act.readTitle` | number | 70 | 32 to 96 | retired: how large the headline of a page of it was at the most, in builds before steps were told a screen at a time (`step.title`, `step.text`) | none |
| `act.talk` | number | 42 | 24 to 60 | how large what the other person says in a talk can be set | `kActTalk` (lib/paths/play/talk_play.dart) |
| `push.firstAsk` | experiment | `cameBack` | `cameBack`, `firstDay` | whether the reminder sheet comes at the end of the very first finished day, or waits for a reader who came back | `AppState.shouldAskForPush` |
| `intro.look` | experiment | `mix` | `orbits`, `deck`, `twenty`, `mix` | which of its four ways the welcome opens on, the first screen a new reader sees: the name over the mark in two orbits that carry the twenty subjects (`orbits`), over five real cards fanned (`deck`), over the twenty subjects fanned from the mark like a book of colour swatches, five standing out (`twenty`), or over the orbits gathering into the five cards (`mix`); the scenes after the first are the same in all four. Read once as the welcome opens; the developer tools' pick overrides it | `AppState.introLook` (lib/screens/intro_screen.dart) |
| `start.new` | switch | on | — | the start a new reader goes through (1 January 2027): the welcome with the cards, then one question a page, a dot for each at the top; its account is asked once there is something to keep and the offer comes last. Off, the first run before it comes back whole, for who has not begun (`remote/onboarding.json` is that one's) | `AppState.kStartFlag`, `AppState.startOn` (lib/main.dart, lib/start/) |
| `start.whyDrawn` | switch | on | — | the page that asks why: on, four large cards each with its drawing, which draw in once one is picked, three real cards coming up under them; off, four lines with the three cards under them | `kStartWhyDrawn` |
| `start.pages` | parts | `why`, `three`, `level`, `skills`, `brake`, `proof`, `minutes`, `when`, `goal`, `ready`, `save`, `offer` | those, and `cards` (the day's first ones played there), `kept` (what was just read), `book` (one to begin), `found` (how the reader found the app: left out until there are readers to count; before `goal`) | the start's pages and their order; one left out is not shown. `proof` asks nothing: what is still known after a week, reading again and testing oneself. `minutes` is how much time a day: two are the five cards, five add a book’s idea, ten a lesson, and the end of the day proposes that first. A page with nothing for this reader is passed over whatever the list says (the level with no subject loved, the offer where the store has no free days). `promised` follows the goal when its button is held, the first five are chosen in front of the reader (`onboarding.magicMs`) before `ready`, and the gift follows the offer declined | `kStartPages` (lib/start/start_remote.dart) |
| `start.reasons` | parts | `curiosity`, `work`, `impress`, `social` | those | the reasons to learn offered, in order | `kStartReasons` |
| `start.cards.curiosity`, `start.cards.work`, `start.cards.impress`, `start.cards.social` | cards | three each | — | the three cards that come up with each reason | `kStartWhyCards` |
| `start.wall` | cards | twenty | — | the welcome's twenty real cards, in the order of the wheel: the first is what Economics turns over to, the last what Life does. Each column of the wall keeps five of them, a quarter of the rainbow. The bank draws none for language, cinema and pop culture: a card of the next colour stands in | `kStartWall` |
| `start.openMs` | number | 600 | 0 to 8000 | how long the welcome's ring is looked at, once it has drawn itself, before it lets go and becomes the wall of cards, in milliseconds. No page of the welcome turns by itself: a finger turns them. Which pages come after the first, and in what order, is `intro.scenes` | `kStartOpenMs` |
| `start.ribbonMs` | number | 700 | 0 to 8000 | how long the ribbon of the welcome's second page flows before it settles into the twenty subjects by name, in milliseconds | `kStartRibbonMs` |
| `start.bookIds` | parts | forty-two | those | the books the book's page chooses from, by the BOOK's id, two a subject: those of the subjects loved come first | `kStartBookIds` |
| `start.books` | number | 6 | 3 to 6 | how many covers stand there | `kStartBooks` |
| `start.skillsDrawn` | switch | on | — | what to train: on, six large posters each with its drawing; off, the twelve skills as tiles of their colour | `kStartSkillsDrawn` |
| `start.skillCards` | parts | `decisions`, `money`, `people`, `talk`, `fakes`, `focus` | those | the posters, in order, two a row; their words are `startSkillCard` | `kStartSkillCards` |
| `start.skills` | parts | twelve of lib/data/skills.dart | those | the skills offered as tiles, in order, two a row on one page | `kStartSkills` |
| `start.skillsMost` | number | 3 | 1 to 6 | the most skills picked | `kStartSkillsMost` |
| `start.proofRead` | number | 40 | 0 to 100 | why it works: how many lights of a hundred stay on after reading a thing again (Roediger and Karpicke, 2006; another study’s numbers go with its own words, `startProof…`) | `kStartProofRead` |
| `start.proofTested` | number | 61 | 0 to 100 | the same after testing oneself on it | `kStartProofTested` |
| `start.finders` | parts | `friend`, `video`, `store`, `search`, `press`, `elsewhere` | those | the ways a reader may have found the app, in order | `kStartFinders` |
| `start.brakes` | parts | `time`, `where`, `stop`, `forget` | those | what usually stops a reader, in order; the one picked puts its own answer at the head of the offer | `kStartBrakes` |
| `start.cards` | number | 3 | 1 to 4 | how many real cards are played: the first of the day's five, so Today opens on the next | `kStartCards` |
| `start.holdMs` | number | 1350 | 400 to 4000 | how long the goal's button is held, in milliseconds | `kStartHold` |
| `start.logo` | number | 74 | 40 to 110 | how large the A over the welcome's words is, in points (four fifths of it on a small phone) | `kStartLogo` |
| `start.ready` | parts | `cards`, `plan` | `cards`, `hand`, `five`, `picks`, `plan` | what the page of the start made ready holds, in order: the day’s five as they are, or closed, or open and small; a book and a path to begin with; the plan | `kStartReady` |
| `start.perks` | parts | `cards`, `books`, `ask`, `freezes`, `misses` | those | what the offer says Astute+ opens, in order | `kStartPerks` |
| `start.perksMost` | number | 4 | 2 to 5 | how many of them it says | `kStartPerksMost` |
| `start.nudgeMs` | number | 4200 | 1500 to 9000 | retired: how long the notification stayed in sight once an hour was picked, in milliseconds, in builds before the hour stood on a phone | none |
| `start.air` | number | 100 | 0 to 220 | how strong the three soft lights behind the welcome’s pages are, in hundredths of what the opening gave them; 0 leaves them black | `kStartAir` |
| `start.colour` | number | 100 | 0 to 260 | the same behind the questions, in the reader’s own colours: the reason’s, then the three subjects’ | `kStartColour` |
| `start.threeLight` | number | 100 | 0 to 260 | the same on the page of the three subjects, lit by each as it is picked | `kStartThreeLight` |
| `start.airTall` | number | 78 | 30 to 98 | how far down the lights behind a question are still seen, in hundredths of the screen’s height | `kStartAirTall` |
| `start.goalFlame` | number | 236 | 150 to 250 | how large the goal’s flame stands in its ring of days, in points | `kStartGoalFlame` |
| `start.lightTall` | number | 310 | 40 to 420 | retired: how far down a light from above reached, in points, in builds before `start.airTall` | none |
| `start.light` | number | 0 | 0 to 60 | retired: a white light from above, in hundredths, in builds before `start.air` | none |
| `start.shade` | number | 62 | 40 to 80 | how much of the welcome the wall of cards takes, in hundredths of its height | `kStartShade` |

**What a screen holds, and in what order.** These are lists in `tunables`
too: write the parts wanted, in the order wanted, and the parts left out are
gone. A name a build does not know is passed over, and an empty list is the
screen as built, so nothing can be emptied by mistake; the checker refuses a
name that is no part, one said twice, and a list without a part the screen
cannot do without. What stands under the paywall's first screen is a list as
well, `below` in `remote/paywall.json`.

| Name | The parts, in the build's order | What it is | Read in |
|---|---|---|---|
| `done.parts` | `shelf`, `tomorrow`, `actions`, `suggestion`, `ask`, `message` | the finished day on Today: the day's cards with their dots (`shelf`, always there), the line about tomorrow, the way to Your journey with the share, the subject the week suggests more of, what is asked there (usage data, Which parts: without it neither is asked), and the server's message. A part written before `shelf` stands over the cards | `TodayDoneView.kParts` (lib/screens/today_done_view.dart) |
| `trial.perks` | `five`, `ask`, `books` | the things named on the free days' offer and on the gift's page, four at most; also `listen`, `coach`, `gap` and `read`, as in the paywall's `points`. What is switched off for the reader is never named | `kTrialPerks` (lib/screens/trial_offer.dart) |
| `cards.back` | `trap`, `simply`, `other`, `crowd`, `useful`, `keep`, `ask` | the back of a card in words, under its answer: the trap, the lines that open something in the answer's place (the idea put simply, what the other side says, how the readers answered), then at the foot where in a life it is useful, the box "What to keep" and the box "Ask yourself". The room a back has to spare goes over the first of the last three. The answer, the working, Go deeper and the source are always there; a card drawn by its own page has its own back. The page a saved card opens on follows the same list | `kBackParts` (lib/widgets/reveal_body.dart) |
| `deeper.parts` | `simply`, `why`, `sides`, `example`, `quiz`, `take`, `ask` | Go deeper, between the card's head and its source: the idea said simply, why it matters, the two views, an everyday example, a question on a new case, the reader's own reasoning looked at, a question of theirs. The last four are Claude's answers and stand only where the switch `cardAi` is on | `kDeeperParts` (lib/widgets/deeper_sheet.dart) |
| `intro.scenes` | `subjects`, `sure`, `source`, `tomorrow` | the scenes of the opening after its first: the twenty subjects and the mix, how sure against how often right, the source under every card with the way to how the cards are written (`source`, always there: it is where the opening says they are written with AI), and tomorrow's five. The first scene is always the name over the picture `intro.look` gives. Read once as the opening comes up | `kIntroParts` (lib/screens/intro_screen.dart) |
| `journey.chapters` | `learn`, `practice`, `week`, `subjects`, `coach`, `reason` | the chapters of Your journey: what the reader trains with the Astute score, what to practise first, the week with its goal, the subjects' levels, the coach (where `cardAi` is on), how you reason. Also `weekGoal` (the week's goal as a chapter of its own), `know` (what the reader knows, in tiles), `habits`, `story` and `review` (the week gone over again), which only the whole journey (`journey.whole`) has as built. A chapter with nothing to say yet leaves no gap; on the free plan the preview's figure and its door stand over them | `JourneyScreen.kChapters` (lib/screens/journey_screen.dart) |
| `sixth.says` | `tomorrow`, `sure`, `misses`, `today`, `level` | what the card after the fifth says when it offers Astute+, in turn, one a day, each only on an evening it is true: how many of tomorrow's five come at random, a card missed today at 80% sure or more, the cards got wrong that wait in Explore, how many of today's five came at random, a subject the answers measure a level above. One left out is said only on an evening nothing on the list is true | `kSixthSays` (lib/state/sixth_line.dart) |
| `sixth.invites` | `course`, `book`, `course`, `explore` | what that card opens on the evenings it sells nothing, in turn: a course, the week's book, Explore. The one list where a name may stand more than once | `kSixthInviteTurn` (lib/state/sixth_line.dart) |

Changing them from the server:

- the way to Your journey over the finished day's cards, and nothing asked there:
  `"tunables": {"done.parts": ["actions", "shelf", "tomorrow", "message"]}`;
- no rating prompt on Android builds up to 9: `"flags": {"review.ask": {"on": false, "audience": {"platforms": ["android"], "maxBuild": 9}}}`;
- ask about reminders again two days after a "Not now", at 07:45 rather than 08:00:
  `"tunables": {"push.askGapDays": 2, "push.times": ["07:45", "12:30", "20:30"]}`;
- the first run's free trial for half of new readers on iPhone:
  `"flags": {"trial.firstRun": {"on": true, "audience": {"platforms": ["ios"], "rollout": 50}}}`;
- the new reader's gift for a fifth of new readers on Android, as a test:
  `"flags": {"trial.reverse": {"on": true, "audience": {"platforms": ["android"], "rollout": 20}}}`;
- Explore's endless flow ending after thirty cards a day for the free plan:
  `"tunables": {"explore.freeCards": 30}`;
- the first week's page for everybody, the first month's held back:
  `"flags": {"offer.firstWeek": true, "offer.firstMonth": false}`;
- Invita un amico on Android first, once RevenueCat's key is deployed:
  `"flags": {"invite": {"on": true, "audience": {"platforms": ["android"]}}}`;
- the first-evening reminder for a fifth of readers, half and half:
  `"experiments": {"push.firstAsk": {"variants": ["cameBack", "firstDay"], "audience": {"rollout": 20}}}`;
- the crowd on the cards only once a hundred readers have answered one, and never on debates:
  `"flags": {"crowd.sides": false}, "tunables": {"crowd.minAnswers": 100}`;
- the crowd off everywhere at once, the day's challenge included:
  `"flags": {"crowd.cards": false, "crowd.daily": false}`;
- the welcome opening on the mark in its orbits for everybody, instead of the deck:
  `"experiments": {"intro.look": {"variants": ["orbits"]}}`.

A new knob is declared beside the code that reads it, and listed in
`tool/remote/parts/app_knobs.json` (what the checker holds documents to), in
`test/remote_knobs_test.dart` (which fails, naming it, while the two differ)
and in the table above (`tool/remote/test_app.py` checks). A knob a newer
build stops reading stays in `app_knobs.json` with `"retired": true` while
older builds still read it.

`tool/remote/parts/app.py` checks the part: known keys only, builds that are
builds, a suggestion above the floor, numbers in range, `place.lastAskDay`
after `place.firstAskDay`, experiments well formed, and audiences whose
every key is one `Audience.allows` knows, holding what it asks for.

#### The server's own numbers, and its switch

The server reads the same document (`functions/src/knobs.ts`): what each
plan may take in a day of what costs money, what the AI and the voice may
spend, and App Check's switch. The phones skip these names. They sit in the
same `tunables` and `flags` as the app's, are listed in
`tool/remote/parts/server_knobs.json` (what the checker holds documents to,
and `functions/src/knobs.test.ts` holds the server's code to), and a server
switch is `true` or `false`, never an audience: the server has no phone to
aim at. The server asks the site for the document at most every ten
minutes, so a change reaches it within ten minutes of the site's deploy;
until then, and on a server that cannot reach the site, it keeps the
document it was deployed with, and without one the values below. A number
out of its range is not taken, and the server keeps its own. docs/COSTS.md
says what each one protects, and what a reader sees when it is reached.

The plans, as the server tells them apart (`functions/src/plan.ts`): *trial*
is the new reader's gift, the store's free trial, a friend's week, and a
phone that says Astute+ with nothing RevenueCat can show; *plus* is Astute+
paid for.

| Name | Kind | Server's own | Range | What it changes |
|---|---|---|---|---|
| `ai.dayCents` | number | 100 | 0 to 100000 | what all the AI may spend in a UTC day, in US cents: past it Go deeper and the coach say the answers are back tomorrow, and the news waits for the next day (0 switches the AI off) |
| `ai.monthCents` | number | 1500 | 0 to 1000000 | the same for the calendar month: past it the answers are "not available right now" |
| `ai.trialPerDay` | number | 10 | 0 to 200 | questions to Claude a day, Go deeper's and the coach's together, for an account on a trial |
| `ai.plusPerDay` | number | 30 | 0 to 500 | the same for Astute+ paid for |
| `ai.perAddressDay` | number | 100 | 0 to 100000 | the same for every account on one network address together |
| `listen.dayChars` | number | 25000 | 0 to 10000000 | characters Listen may have read aloud in a UTC day, for everybody |
| `listen.monthChars` | number | 300000 | 0 to 100000000 | the same for the month: with the books' and the news', inside Google's free million characters a month (functions/src/limits.ts) |
| `listen.trialCardsPerDay` | number | 5 | 1 to 50 | cards an account on a trial may hear in a day (the free plan hears one, as designed) |
| `listen.plusCardsPerDay` | number | 15 | 1 to 100 | the same on Astute+ |
| `books.monthChars` | number | 300000 | 0 to 100000000 | characters the books may have read aloud in the month: with Listen's and the news', inside Google's free million |
| `books.freePartsPerDay` | number | 12 | 0 to 200 | parts of books an account on the free plan may ask to hear in a day |
| `books.trialPartsPerDay` | number | 24 | 0 to 500 | the same on a trial |
| `books.plusPartsPerDay` | number | 60 | 0 to 1000 | the same on Astute+ |
| `voice.monthChars` | number | 350000 | 0 to 100000000 | characters the news and the courses may have read aloud in the month (functions/src/voice.ts, voiceSpend/{month}): with Listen's and the books', inside Google's free million; past it a reader who taps Listen is told, calmly, that it is not available right now |
| `voice.freePerDay` | number | 5 | 0 to 500 | clips of the news and the courses (a story, a desk's stories, the week's briefing, a lesson) an account on the free plan, or one the server cannot tell, may ask to hear in a UTC day; past it the app's "today's listening is used" sheet offers Astute+ (paywall source `voice limit`) |
| `voice.trialPerDay` | number | 30 | 0 to 1000 | the same on a trial; past it the sheet says when listening is back, with no offer |
| `voice.plusPerDay` | number | 60 | 0 to 2000 | the same on Astute+ |
| `news.least` | number | 5 | 1 to 8 | stories in the morning's paper under which the next hours' runs add to it, three runs a day in all (functions/src/index.ts, newsMorning); 1: only a paper with no story is tried again |
| `news.photos` | titles by subject | the table in functions/src/newsPicture.ts | one to eight titles a subject | what a story of the news without a photograph of its own stands under, a subject at a time: the titles of English Wikipedia articles, tried in order, none on two stories while there is another. `{"nature": ["Snow", "Glacier"]}` changes that subject alone. A title is taken only when its article opens on a photograph free to show; one of the build's own table gives the photograph looked at when it was made (functions/src/newsPhotos.ts), whatever the article opens on since |
| `audio.perAddressDayChars` | number | 30000 | 0 to 10000000 | new characters read aloud in a day, Listen and books together, for every account on one network address |
| `gift.perAddressMonth` | number | 5 | 0 to 10000 | gift windows the server opens in a month for accounts first seen on one network address (0: none) |
| `deal.serverTaste` | number | 12 | 0 to 30 | how far what a reader likes and throws down moves the cards the server deals them (functions/src/taste.ts): 0 learns nothing; set it with the phone's `deal.taste` |
| `deal.serverBest` | number | 12 | 1 to 60 | the phone's `deal.best`, for the days the server deals (functions/src/deal.ts); set the two together |
| `deal.serverGood` | number | 6 | 1 to 60 | the phone's `deal.good`, the same way |
| `deal.serverDrawn` | number | 3 | 1 to 10 | the phone's `deal.drawn`, the same way |
| `deal.serverLoved` | number | 1 | 0 to 5 | the phone's `deal.loved`, for the days the server deals (functions/src/deal.ts); set the two together |
| `deal.serverPace` | number | 10 | 0 to 60 | the phone's `deal.pace`, the same way |
| `deal.serverAway` | number | 3 | 0 to 60 | the phone's `deal.away`, the same way |
| `deal.serverVariety` | number | 100 | 0 to 300 | the phone's `deal.variety`, the same way |
| `deal.serverTrialEvery` | number | 4 | 0 to 60 | one day in how many has a card nobody has judged yet, the one that promises most (functions/src/crowd.ts): readers judge it, and from enough of them it counts as a good card or as one thrown out. How many cards are on trial goes by how many readers a day there are, none under nine at this setting, two with twenty, forty at most; 0, never |
| `deal.serverGoodFirst` | switch | on | — | the phone's `deal.goodFirst`, the same way |
| `audio.elevenlabs` | switch | off | — | the voice of every clip (Listen, books, the news and the courses): off, Google Cloud Text-to-Speech, Chirp 3: HD Charon, as the functions' own service account with no key (functions/src/tts.ts); on, ElevenLabs with ELEVENLABS_API_KEY, as it was (and "not configured" without a key). Each voice keeps its own clips, so switching reads anew what is asked for next |
| `appCheck.enforce` | switch | off | — | the calls that spend money or give Astute+ (Go deeper, the coach, Listen, books read aloud, the invitation) refuse a phone App Check has not vouched for. On only once the consoles are set up and build 6 is the oldest most readers use (docs/COSTS.md) |

Changing them from the server:

- the AI may spend three dollars a day while the month stays at fifteen:
  `"tunables": {"ai.dayCents": 300}`;
- no answers by Claude at all, for anyone, until it is set back:
  `"tunables": {"ai.dayCents": 0}`;
- more of Listen past Google's free million ($30 a million after it):
  `"tunables": {"listen.monthChars": 600000, "listen.dayChars": 60000}`;
- every clip read by ElevenLabs again, with its key and a plan:
  `"flags": {"audio.elevenlabs": true}`;
- free readers hear three stories or lessons a day, Astute+ a hundred:
  `"tunables": {"voice.freePerDay": 3, "voice.plusPerDay": 100}`;
- App Check asked of every paid call, once its consoles are set up:
  `"flags": {"appCheck.enforce": true}`.

### `strings` — words

`remote/strings/<language>.json`, one file for each of the app's thirteen
languages that has any, each the words for some of `lib/l10n/app_en.arb`'s
keys:

```json
{
 "reminderAskTitle": "A che ora te lo ricordiamo?",
 "streakDays": "{n, plural, =1{Un giorno di fila} other{{n} giorni di fila}}",
 "gatePauseTitle": "Astute fa una pausa breve"
}
```

Any string the app shows can be replaced, without a release.
`context.l10n` (`lib/l10n/l10n.dart`) hands out the build's strings with
the server's words in their place — one wrapper per document and language,
`lib/l10n/remote_localizations.dart` — and the strings said with no screen,
the reminders, the trial's warning and the widgets, go through the same one
whenever they are armed again: at every launch and every return. A newer
document redraws every screen that reads a word (`RemoteWordsScope`).

The words are written as the arb files write theirs, and read as
`flutter gen-l10n` reads those (`lib/remote/remote_strings.dart`): `{name}`,
`{n, plural, …}` with the cases gen-l10n knows, mapped as it maps them (`=1`
is `one`), `{x, select, …}`, nested as deep as they go, quotes as plain
quotes; each placeholder is formatted as the build's own code formats it,
numbers through the very NumberFormat the arb names. That is every piece of
ICU the arb files use. The one they do not, a date or time argument
(`{d, date, ::yMd}`), is refused by the checker rather than said differently
from the build.

Type quotes and apostrophes straight, as the keyboard gives them: the two
typefaces draw them turned (`tool/fonts/quotes.py`).

`tool/remote/parts/strings.py` checks the part: a file per language, named
for one of the thirteen; keys of the template only; no empty words; the very
placeholders the build's string has, every one and no other; a plural on a
number, a select on a string, each with `other` and no case twice. Every
word the build itself ships, in all thirteen languages, passes it. Words
that slip past it and do not read are refused on the phone, one string at a
time: that string is the build's own, every other still the server's.

**Adding an arb key** means three steps, in order: the arb files, then
`flutter gen-l10n`, then `python3 tool/remote/gen_strings.py`, which writes
the wrapper from the template and gen-l10n's class and says when the two
disagree. CI runs it with `--check`, and the wrapper does not compile
without the new key anyway.

### `explore` — the shelves

`remote/explore.json` is `{"sections": [...]}`: Explore from top to bottom,
each section drawn by a block (`lib/explore/`). Null, as committed, keeps the
build's own Explore — which is the same kind of list, drawn by the same engine
(`lib/explore/blocks/core/own_explore.dart`), and the same list as a document
in `remote/examples/explore-today.json`. Copied to `remote/explore.json`, that
example draws exactly what null draws: it is where changing Explore starts.
`remote/examples/explore-gallery.json` shows every core block at every size;
docs/explore/core.md is their catalogue.

The Explore the server sends is a weekly schedule, as a paper's is (its note,
`_`, says what is on it and why): the top the same every day, so a reader
learns where things are (the day's challenge, the reader's own five, what
they started, the news, the line of the day); the middle by the day of the
week (the cover on Monday and Saturday, `"audience": {"weekdays": [1, 6]}`,
and one feature for each day); then every day the challenges, the top list,
books, what the founders read and where the reader lives; one door to
Astute+ a day (the offer on Monday, Wednesday, Friday and Sunday, the paths
on Tuesday, Thursday and Saturday, each by `weekdays`); and the feed. The
first edit of it as a front page, each section once, is
`remote/examples/explore-lean-v1.json`; the page as it was before that,
seventeen sections on a Wednesday, `remote/examples/explore-long.json`.
Either, copied over `remote/explore.json` and bundled, is back.

Beside `sections`, the part may say:

| Key | What it does |
|---|---|
| `daily` | `true`: the app adds the day's own rows over the list (three themed rows from a rota, the area of the day, what the reader wants to learn) |
| `dailyThemes` | `true`: the document's own themed rows give way to that rota |
| `themes` | per themed row (`origins`, `stories`, `debates`…): its `title`, `subtitle`, cards (`source`: `ids` and/or a `query`), `size`, `style`, `off`, and `dates` for some days only; given to the row wherever it stands, placed or added by the rota |
| `rota` | the rota's `order` and how many a day (`perDay`), and the id of the section they come after (`after`; without it, spread down the page) |
| `events` | special themes by date (Christmas…): a banner, a tint, their own sections and themes |
| `lines` | the line of the day (the block `line-of-day`): lines the server adds to the build's sixty (lib/data/day_lines.dart), each with its `text`, `author`, `work`, `year`, `theme` (`thinking`, `science`, `life`, `decisions`, `people`, `money`), the `url` where anyone can read it as it was written, and `translator` for one first written in another language. With `"on": "2026-12-25"` it is the line of that day alone; `{"text": "…", "off": true}` takes one of the build's away, written word for word |
| `pages` | pages of Explore of its own, each a chip after All that stays lit while the page changes under it (Books & courses): `id`, `title` (its chip), `find` (lists of words by language, what else the search finds it by: "books", "courses"; typed alone, the search lists under it the books or the courses it holds), `icon` (`book` or `course`), `audience`, `sections` read as Explore's own. Without the key the app has its own Books & courses; `[]` takes it away |

docs/explore/core.md ("Themed rows from the server", "Size and style",
"Special themes") has the fields and a worked example of each. Builds before
the one that reads a key pass it over.

A section:

| Field | What it says |
|---|---|
| `id` | its own name, once in the list: what its shelf and its cards are measured under (`explore shelf seen`, `card shown`, `explore noted`) |
| `block` | which block draws it (docs/explore/README.md, core.md) |
| `title`, `subtitle` | its words: one string for every language, or one per language with `en`, which every other falls back on |
| `source` | where its cards come from (below) |
| `size`, `style`, `limit` | what its block reads: the catalogue says which |
| `audience` | who it is for, and when (above), split by the section's id |
| `gap` | the room above it, 0 to 120 points; 32 unless its block says otherwise |
| `subjectGap` | the same on a subject's page, for a section with another neighbour there; `gap` where it is not said |
| `quiet` | `true`: the section's title alone, without the grey line under it, neither the document's (`subtitle`) nor the block's own. For a title that says it all already: Courses, Books. A build that does not know it shows the line |
| `subjectPages` | `false` keeps it to Explore for every subject, off a subject's page (the chip of one subject); `true` puts it there too. Unless it says, its block decides: the day's challenge, the challenges, a set and the reader's subjects are for every subject only, a shelf of cards is narrowed to the subject |
| `replacedBy` | the block that took this section's place: a build that draws it leaves this one out, one that does not keeps it. A name takes it everywhere; `{"all": "books-courses"}` or `{"subject": "path"}` on Explore for every subject, or on a subject's page, alone |

Kept item by item: a section that cannot be read, whose id is taken already,
aimed at somebody else, drawn by a block this build does not know, or with
nothing to show for this reader is left out — the room above it too — and the
list stands; a block that fails is left out and reported. A part that is not a
list of sections is the build's own Explore.

A card block takes its cards from `source`, narrowed to the subject chip in
view; an unknown source, or one with nothing in it, gives no cards and no
section. A section with no `source` at all draws from the whole bank, in an
order that turns with the day and is the same on every phone: the families'
blocks pick what they need from it (numbers for a bet, debates for two
halves, a theme for a set).

| `source` | The cards |
|---|---|
| none | the whole bank, in the day's order |
| `{"shelf": "today"}` | a shelf of the server's Explore as Explore deals it — `today`, `asking`, `topWeek`, `topMonth`, `loved`, `mine`, `forYou`, `local` — and the phone's own before the server has answered (`forYou` only from the server) |
| `{"ids": ["space-gravity-delay"]}` | those cards, in that order |
| `{"query": {…}}` | the bank, worked out on the phone: `subjects` (keys), `formats` (`read`, `pickOne`, `number`, `estimate`, `debate`, `trueOrFalse`, `diagram`, or a scene's kind: `slider`, `story`…), `difficulty`, `unread`, `perSubject` (2), `limit` (12), `seed` — `day` (the default), `week` or `fixed`: the same pick on every phone for the same seed and section, apart from what each reader has read |
| `{"mine": "saved"}` | the reader's own: `saved`, `liked` (newest first), `due` (came back to be answered) |

One thing on weekdays and another at the weekend, the top list moved under the
questions, half the readers given one card across the page instead of today's
shelf, a count of the days to an eclipse that is gone the day after:

```json
{"sections": [
  {"id": "today", "block": "today", "gap": 0,
   "audience": {"not": {"rollout": 50, "salt": "hero-test"}}},
  {"id": "today-hero", "block": "hero", "size": "xl", "gap": 0,
   "source": {"shelf": "today"},
   "audience": {"rollout": 50, "salt": "hero-test"}},
  {"id": "asking", "block": "asking"},
  {"id": "top", "block": "top"},
  {"id": "weekday-quote", "block": "text", "kind": "quote", "text": {"en": "Look twice.", "it": "Guarda due volte."},
   "audience": {"weekdays": [1, 2, 3, 4, 5]}},
  {"id": "weekend-mosaic", "block": "bento", "source": {"query": {"seed": "week"}},
   "audience": {"weekdays": [6, 7]}},
  {"id": "eclipse", "block": "countdown", "to": "2027-08-02", "subject": "space",
   "label": {"en": "to the total eclipse over southern Spain", "it": "all'eclissi totale sul sud della Spagna"},
   "audience": {"until": "2027-08-02"}},
  {"id": "offer", "block": "promo", "audience": {"minDays": 3}}
]}
```

A newer document is drawn the moment it is taken up, and each section is kept
by its id, so what is on screen stays where it is. The checker reads every
section (`tool/remote/parts/explore.py`) and each family its own blocks
(`explore_blocks/`): sources against the bank — a card that is not there, is
retired or is about a place; a query that finds nothing — and, for the core
blocks, a box too small to set a question whole on a 375-point phone.
`flutter test tool/explore_shots.dart` photographs today's Explore and the
gallery on three phones, at night and on paper.

### `today` — the day's cards, played by hand

`remote/today.json`; null, or no day that names today, and the reader's day
is their own deal, exactly as the build deals it. A day it names can say
which cards Today holds, in what order, and how each is shown: as a card,
or under a cover that opens on the whole screen. Read by
`lib/remote/today_plan.dart`, checked by `tool/remote/parts/today.py`, with
examples in `remote/examples/today-*.json`.

```json
{"days": [
 {"date": "2026-12-24",
  "audience": {"minDays": 3},
  "cards": [
   {"id": "video-eratosthenes", "present": "video"},
   {"dealt": true},
   {"id": "sport-ancient-2", "present": "story"},
   {"id": "cinema-foley-8", "present": "full",
    "cover": {"kicker": {"en": "Up close", "it": "Da vicino"},
              "button": {"en": "Open it", "it": "Aprila"}}},
   {"dealt": true}]}]}
```

A day:

| key | |
|---|---|
| `date`, or `dates` | the day, or a list of days, on the phone's calendar |
| `audience` | who gets it (the table above); left out, everybody |
| `subjects` | only readers who keep at least one of these subjects on (`history`, `science`, … the bank's folders) |
| `name` | a short name, for us |
| `cards` | the day, 3 to 5 slots, in order |

The first day in the list that names today and lets the reader in is theirs;
put the narrower ones (an audience, subjects) first.

A slot is a card of the bank by id (a string alone will do), a video card
(`video-…`, lib/data/video_cards.dart), or `{"dealt": true}`: the next card
of the reader's own deal, so a day can be part chosen, part theirs. Each can
say how it is shown, `present`:

| `present` | in the deck | on a tap |
|---|---|---|
| `card` (or none) | the card, as always | it turns over |
| `full` | a cover: the subject's colour and mark, the kind, the card's line, a big Start | the card on the whole screen, answered and turned there, then Continue |
| `story` | a cover (a story card keeps its own) | the card told a beat at a time, full screen (the story player) |
| `video` | the film's first frame, Play | the film on the whole screen |

A card opened from its cover comes back read, and the deck moves on, when it
was read there: the back of a `full` card reached, a story played to its
last screen, a film watched to its end. Closed before, it waits on the deck;
it can always be thrown on like any card.

`video` plays the card's own film when it is a video card; for any other
card, the slot names one in `film`: a video card's id, or a film on the site,
`{"file": "eratosthenes", "languages": ["en", "it"], "seconds": 52.7,
"ground": "#ffb000", "posterAt": 4}`, played from
`web/cards/video/<file>-<language>.mp4` (the checker looks for every
language's file). With no film it is shown `full`. A dealt slot has no film
of its own: name the card.

`cover` changes the cover's words, by language (English for the rest):
`title` in place of the card's line, `kicker` the chip above it, `button`
the word under the round button.

What the phone does with what it cannot use, a slot at a time: a card it
has not got (newer than its bank, retired, or about a place the reader does
not live in) gives its slot to the next dealt card, shown as a card; a mode
it does not know is a card; fewer than 3 slots are filled from the deal,
more than 5 cut; a card is never in the day twice; keys it does not know
are passed over. A build from before this part never reads it.

The day is played when it is dealt — at the first open of the day, from the
document the phone holds then — and kept with the day: a document arriving
later changes the next day, never the deck on the table. Publish a day the
evening before at the latest. A day with fewer than five cards is counted
as such on Explore's panel; the challenge of the five is not offered on it.
`day started` says `planned` and how many cards were `covered`.

`flutter test tool/today_remote_shots.dart` (with `SHOTS`) photographs each
cover and what it opens, on two phones, at night and on paper.

### `cards` — new cards, and new versions of the bank's, from the server

`remote/cards/<id>/`, one folder a card; no folder, and the part is null.
A card here reaches every phone with the remote document — no release, no
new bank — and is a card like any other wherever a card's id is used: a day
of Today played by hand, a shelf of Explore (`{"ids": [...]}`), a subject's
top slot, the reader's saved and liked cards, Go deeper, how sure and the
three words, and its answer, recorded once by the app's own road. Read by
`lib/remote/remote_cards.dart`, checked by `tool/remote/parts/cards.py`,
with a worked example in `remote/examples/cards-first-light/`.

```
remote/cards/space-sunlight-eight-minutes/
  card.json      the card: the bank's own fields (tool/cards/schema.json)
  page.html      its face: a page made with the card kit, like the bank's
  assets/        pictures and sounds the page shows (png, jpg, webp, gif, svg, mp3, m4a)
  thumbs/        its pictures on the shelves, front and back — taken, never written
```

#### Publishing a card, step by step

1. **Copy the example.** Copy `remote/examples/cards-first-light/space-sunlight-eight-minutes/`
   into `remote/cards/`, and rename the folder to the new card's id:
   lower-case words joined by hyphens, starting with its subject
   (`history-first-printed-map`). The folder's name and `"id"` in
   `card.json` are the same.
2. **Write the card** in `card.json`: `topic` (the subject), `genre` and
   `strand` (from `tool/cards/genres.py`), `kind` (`read` to tell, `page`
   when the page asks and marks the answer), `question`, `answer`, `move`
   (the line to keep), `ask` (the question to carry, shown on a cover),
   `source`, three to six `keywords`, and `web` with `kit` (2), `touch`
   (`taps`, or `drags` for a page with a slider or something to drag) and
   `label` (what the page shows and asks, for a reader who cannot see it).
   Everything else the bank's cards say (`why`, `views`, `reference`, …) a
   server card can say too. Tags left out take the neutral word (`era`
   timeless, `region` none, `hook` story, `mood` wonder, …).
3. **Make the page** in `page.html`. Everything on the card is the page's:
   words, layout, drawings, animations, games. Start from the example or
   from any page of the bank (`tool/cards/bank/<subject>/<id>.html`); keep
   its frame — `<article class="card" data-topic="…">`, the `.label`, the
   question in `.q` word for word as in `card.json`, the `.keep`, the source
   in `.foot`, `Kit.play.card = async () => {…}` (how to play it through)
   and `Kit.single()` at the end. Link the kit as `kit/…` and nothing
   else: the subject's colour, Fraunces and Figtree, the safe areas and the
   rules against scrolling come from it. A picture goes in `assets/` and
   the page names it `assets/<file>` — in an `src`, a `url(…)` or a string
   in the script — and the bundler puts it inside the page.
4. **Check and bundle**: `python3 tool/remote/check.py`, then
   `python3 tool/remote/bundle.py`. The checker says, in a line each, what
   is wrong; nothing is bundled while anything is. The bundler writes the
   page to `web/cards/remote/<id>.html` and the card into the document,
   naming the page by the hash of what is in it.
5. **Take its pictures**: `python3 tool/remote/card_thumbs.py <id>` (needs
   Node and Playwright, like `tool/cards/thumbs.cjs`) plays the page through
   and keeps a picture of its front and of its back in `thumbs/`, with the
   hash of the page they show. Explore shows a card by these; without them
   it shows the card drawn from its words. Pictures of another version of
   the page are refused by the checker: after every change to the page,
   take them again (or delete `thumbs/`). Run `bundle.py` again after.
   **Look at them** — `thumbs/front.webp` and `back.webp` are the card as a
   phone shows it — and at the page itself on a small and a large phone,
   in dark and light (`node tool/remote/card_shots.cjs web/cards/remote/<id>.html
   remote/cards/<id>/card.json <folder> --size 375x667 --theme light`).
6. **Say where it goes.** A new card is met where the server names it: a
   day of `today.json` (`{"id": "<id>", "present": "full"}`), a shelf of
   `explore.json` (`{"ids": ["<id>"]}`). With `"deal": true` in `card.json`
   it is also dealt among the bank's cards, like any of them.
7. **Commit and merge.** The deploy publishes the document and the page;
   every phone takes the card at its next launch or return to the app.

**Changing a card**: edit its folder and bundle again. The page gets a new
hash, so no phone keeps the old one.

**Replacing a card of the bank**: a folder named for the bank card's id,
with `"override": true` in `card.json`. Everywhere the bank's card is, the
new one is — the same id, so what readers saved, answered and liked stays
theirs — once its page is on the phone; until then, and whenever the new
page cannot be had within four seconds, the bank's own page is shown.

**Taking a card down**: delete its folder and bundle. It is offered nowhere
any more; a reader who saved it or has it in today's deck still opens it.

#### What a server card may be

Everything the kit can draw. What it may not do is the same as for the
bank's pages, and the checker holds it: one card a page; the kit linked as
`kit/…` and only the kit (its libraries in `kit/vendor/`: GSAP, D3, p5,
three.js, Matter, Rough, Lottie, Rive, Tone); no `fetch`, no
`XMLHttpRequest`, no frames, forms or embedded objects; no host named but
`astutetheapp.com` (and the SVG namespace); pictures and sounds inside the
page. On the phone the page runs offline behind a policy that shuts the
network out entirely (`kPagePolicy`, lib/widgets/web/card_kit.dart) and
speaks to the app only through the kit's bridge: `Kit.answer`,
`Kit.react`, `Kit.sure`, `Kit.flip`, `Kit.done`, `Kit.haptic`, Go deeper.
It is content, never a feature: no code of the app's is reached from it.

| limit | |
|---|---|
| cards at once | 60 (more are passed over; retire old ones into the bank) |
| `page.html` as written | 200 KB |
| the page with its assets inside | 450 KB |
| one asset | 150 KB |
| `card.json` | 12 KB |
| each picture in `thumbs/` | 200 KB |
| question | the bank's: 3 to 40 words, and at most 200 characters |
| answer | 60 words, 420 characters |
| `web.kit` | at most the kit the apps carry (2); a phone with an older kit passes the card over |

#### What the phone does

- The document carries each card's words and the page's name,
  `remote/<id>.html?v=<hash>`; the page is fetched from
  `https://astutetheapp.com/cards/remote/` as soon as the document is in
  hand, kept on the phone, and shown only when it is the page its hash
  names (anything else under that name is refused).
- A new card answers by id at once; while its page is on its way, or on a
  phone that has never had it and no signal, it is drawn natively from its
  words, as any card whose page will not come.
- A card this build cannot read — a later kit, a subject it does not know,
  a page named anywhere but `remote/` — is passed over, alone; the rest of
  the part stands.
- A card no longer published is kept on the phone (the last 200), so what a
  reader has of it still opens; it is offered nowhere.
- Its pictures, when it has them, are published beside its page
  (`remote/<id>-front.webp`, `-back.webp`, named by the page's hash) and
  show it on Explore's shelves like any card of the bank.
- In Today's `full` mode the page is the whole screen, and answers, reacts
  and ends there as on the deck.

`tool/remote_card_shots.dart` photographs a card (the example, or the
folder `CARD_FOLDER` names) in Today — the cover, the whole screen, the
whole screen answered — and on two shelves of Explore, on two phones, at
night and on paper. The page itself is photographed by a browser at the
very size the app gives it, so the camera runs twice; its head says how.

### `books` — covers, changes and whole new books, from the server

`remote/books/<id>/`, one folder a book; no folder, and the part is null.
Read by `lib/remote/remote_books.dart`, checked by
`tool/remote/parts/books.py` (and `bundle.py --check`), with a worked
example of a whole new book in `remote/examples/books-new-book/`.

```
remote/books/<id>/
  book.json          what the book is, and where it goes
  cover.jpg          its cover (.jpg, .png or .webp), two by three
  cards/1.json ...   a new book's ideas, one card each, in order (4 to 8)
  summary.json       its summary, read and heard (optional)
  audio/part-1.mp3   each part of the summary read aloud (optional)
```

A folder named after a book the app already has changes that book. A
folder with a new name is a new book.

#### Changing a book's cover

1. Get the picture: the book's real cover, the publisher's own, from Open
   Library. Find the book at
   `https://openlibrary.org/search.json?title=<title>&author=<author>&fields=key,title,author_name,cover_i,edition_key&limit=5`
   (or `https://openlibrary.org/isbn/<isbn>.json`, whose `covers` are that
   edition's), pick the English edition's cover, and download it whole from
   `https://covers.openlibrary.org/b/id/<cover id>.jpg` (the `-L.jpg` size is
   at most 500 pixels tall). Look at it: the right book, in English, sharp,
   no library sticker. Make it 2:3 (600 x 900 is right; between 360 and
   1600 pixels wide, at most 400 KB, JPEG, PNG or WebP), cropping or padding
   by as little as it takes and never stretching it.
2. Put it in `remote/books/<id>/cover.jpg`, beside a `book.json`:

   ```json
   {"id": "rich-dad-poor-dad", "override": true,
    "cover": {"source": "The publisher's cover, from Open Library: cover 15105825 (https://covers.openlibrary.org/b/id/15105825-L.jpg) of edition OL40479274M (https://openlibrary.org/books/OL40479274M)",
              "credit": "Cover image via Open Library; © the publisher"}}
   ```

   `cover.source` is required: where the picture comes from and on what
   terms (the Open Library cover and edition, as above; or drawn for
   Astute, `tool/books/covers`). A cover with no source is refused.
   `credit` (optional) is a short line naming whose cover it is.
3. `python3 tool/remote/check.py`, then `python3 tool/remote/bundle.py`,
   and merge. With the next deploy, every phone shows the new cover at its
   next refresh (launch or return to the app), keeps it for offline use,
   and shows the old one until the new one has arrived. Remove the folder,
   bundle, and the old cover is back.

#### Changing or hiding a book

The same `book.json` with `"override": true` may also set: `title` (or
`titles`, one per language: `{"it": "…"}`), `author`, `badge` (the line on
its page), `areas` (the goals of "Per te": `money`, `business`, `people`,
`news`, `health`, `decide`), `position` (its place in the books block and
the library, 1 is first), `audience` (who sees it, as everywhere else), and
`"hidden": true` to take it off every shelf, the library's My list,
Started and Finished included (remove `hidden` and it is back, with the
reader's place in it kept). Its cards, summary and voice stay the bank's;
to change those, change the bank.

#### What a book asks of its reader

Five books ask something of whoever reads them: a question after each part
of the summary with the reason of every answer, two questions that come
back three days and two weeks after the book is finished, one thing to do
this week, and a few lines to take away. `sharpen.json` in the book's
folder changes them, or gives them to a book that has none, a new one
included. What it leaves out stays as the build has it:

```json
{
 "checks": [
  {"prompt": "You get a raise. Which choice follows this chapter?",
   "options": [
    {"text": "Spend it, since you earned it.", "why": "That is how enough keeps moving."},
    {"text": "Decide what enough is, and save the rest.", "why": "Yes. It guards what you have.", "right": true}]}
 ],
 "exercise": {"title": "Name three assets", "steps": ["Write them down.", "Say what each one pays."]},
 "takeaways": ["Buy what pays you.", "Know what you own."]
}
```

`checks` are as many as the parts of the summary, in their order (one is
shown here); the two that come back are `reviews`, written the same way,
the one after three days first; an answer's `why` is a sentence, never just
"right". A reader who has answered a question keeps their pick when its
words change: keep the answers in their order. To stop asking in every
book, the switches `books.check`, `books.exercise` and `books.takeaway`.

#### Adding a new book, step by step

1. **Copy the example.** Copy
   `remote/examples/books-new-book/on-the-origin-of-species/` into
   `remote/books/` and rename the folder to the new book's id: the title in
   lower-case words joined by hyphens (`the-wealth-of-nations`).
2. **Describe it** in `book.json`: `id` (the same as the folder), `title`,
   `titles` for the other languages, `author`, `year`, `subject` (one of the
   app's subjects: `economics`, `nature`, `psychology`, …), `isbn`, a
   `badge`, its `areas`, its `position`, and `cover.source`. Leave out
   `override`.
3. **Write its cards**, 4 to 8, in `cards/1.json`, `cards/2.json`, … in the
   order they are read. Each is a card of the bank (`tool/cards/schema.json`,
   like `tool/cards/bank/`), held to the bank's own checks; the bundler
   fills in each card's `book` (id, title, author, year, part) for you.
4. **Write its summary** in `summary.json` (optional but recommended): 5 to
   8 parts, 2000 to 2500 words in all, with the sources (the first names the
   book's ISBN with a link), checked like the bank's summaries
   (`tool/cards/summaries.py`).
5. **Get its cover** (see above: the real one from Open Library) as `cover.jpg`.
6. **Recordings** (optional): `audio/part-1.mp3` … one MP3 per part of the
   summary, each at most 8 MB. With them, the book can be heard (see Limits).
7. **Check, bundle, merge**: `python3 tool/remote/check.py` says, in a line
   each, what is wrong; nothing is bundled while anything is.
   `python3 tool/remote/bundle.py` writes the document and the files.

After the next deploy the book shows everywhere a book shows: Explore's
books block (at its `position`), "Per te" (by its `areas`), its subject's
filter, the book's page, the reader, the player, My list / Started /
Finished, Continue and the mini player. A phone shows it only once its
cover and summary have arrived; a book that is broken or half downloaded is
not shown at all. Once seen, its cards and files are kept on the phone, so
it keeps working offline.

#### Limits

- **Voice.** The app hears a book's summary through the server
  (`bookClip`, `functions/src/books.ts`), which voices only the bank's
  summaries. A new book is heard only through its own recordings
  (`audio/part-N.mp3`), which the phone streams and then keeps. Without
  recordings its Listen button is not shown and it can only be read.
  Teaching the server to voice remote summaries means changing and
  deploying the functions (no app release), and has not been done.
- **The book of the week** is chosen from the bank's own books, the same
  way the server chooses it for free listening. A new book is never the
  book of the week; hiding the week's book leaves the week without one.
- **First run with no network.** A book in the document the build was made
  with is carried in the build (`assets/books/`). One added later needs
  the phone to have been online once.
- **The site's deploy.** A change reaches phones with the deploy of `main`,
  then at each phone's next refresh.

#### The covers the build knows (web/cards/covers/)

Every book of the bank has its real cover, the publisher's own, at
`web/cards/covers/<id>.jpg`, taken from Open Library; and
`web/cards/covers/SOURCES.json` records, for each, the Open Library cover
and edition it comes from, its credit ("Cover image via Open Library;
© the publisher") and the hash of its bytes. The app says "Book covers via
Open Library, © their publishers" at the foot of How cards are written.
`python3 tool/remote/check.py` (and so `bundle.py` and `bundle.py --check`)
refuses a cover there without its record, or changed since it was
recorded, or a document whose covers' version is not theirs.

To change one of these covers, no release needed: replace the JPEG (the
real cover from Open Library, as above), write its record in
`SOURCES.json` (`source`, `credit`, `open_library`), then
`python3 tool/books/cover_sources.py --write` (it records the file's hash
and the covers' new `version`) and `python3 tool/remote/bundle.py`, which
puts that version in the document as `books.coversVersion`. Merge; with the
next deploy every phone asks for the covers under the new version, so even
one that kept the old cover fetches the new one. (`kBookCoversVersion` in
`lib/explore/blocks/core/books_block.dart` is only what a phone with no
document at all uses; it may lag behind, and can be refreshed at any
release.) A cover in `remote/books/<id>/`
still wins over the site's.

#### Proposed covers, not active

`remote/proposals/book-covers/<id>.jpg` holds a cover drawn for Astute for
each of the 54 books. Nothing reads that folder. To use one, move it to
`remote/books/<id>/cover.jpg` with an override `book.json` as above
(`"source": "Drawn for Astute (tool/books/covers)"`), and bundle.

`tool/book_covers_shots.dart` photographs the books block and My list
before and after, and the example book on the shelf, its page and the
player (`SHOTS=<dir> flutter test tool/book_covers_shots.dart --update-goldens`).

### The screens kit: what the owner changes without a build

Seven parts change the screens the build already has. None of them ships
code: each picks, orders, hides or rewords things the build carries, and
each is read defensively — a part that is missing, `null`, or wrong in one
key leaves that key as built and the rest applies. Old builds ignore these
parts entirely. Every part takes an `audience` (above), or a list of
`layouts`, the first whose audience lets the reader in being theirs:

    {"layouts": [
      {"audience": {"plus": false, "minDays": 7}, "order": ["plus", "top"]},
      {"order": ["top"]}]}

Words are one string for every language, or one per language
(`{"en": "…", "it": "…"}`, English for a language left out). A ready example
of every part is in `remote/examples/`: copy one over the part's file
(`remote/<part>.json`), change it, check, bundle.

**Doing it, step by step (the same for every part):**

1. Open `remote/<part>.json` (it holds `null`: the screen as built).
2. Paste the example from `remote/examples/` and change it.
3. `python3 tool/remote/check.py` — it says, line by line, what to fix.
4. `python3 tool/remote/bundle.py`.
5. Commit, pull request, merge. Phones take it at their next launch.
6. To undo: put `null` back, bundle, merge.

#### `messages` — banners, cards, sheets, windows

Up to 40 messages, each shown in one place: `today` (under the finished
day), `explore` (under the head of Explore), `profile` (under the record),
`library` (top of the library), or `open`: over the app as it is opened and is
at rest, never in the middle of the five, one a sitting. One message per place
at a time: the highest `priority`, the first in the list on a tie.

| Key | |
|---|---|
| `id` | lower-case letters, digits, hyphens; never reuse one (the phone remembers it) |
| `place` | `today`, `explore`, `profile`, `library`, `open` |
| `style` | `banner` (a slim line: with a `subject`, on a wash of its colour; with none, no box, a rule in the rainbow's colours beside the words), `card` (a full card in the subject's colour), `sheet` (rises from below, once a day); at `open` only: `sheet`, `window` (a picture, a title, up to three things to say, a button) and `page` (a whole page of ours) |
| `title` | up to 90 characters; a banner, 70; a window, 60 |
| `kicker`, `body`, `button` | optional; 28, 240 (banner 120, window 170), 24 characters |
| `points` | a window's: one to three of `{"title": …, "line": …}`, 60 and 120 characters |
| `picture` | a window's: an https address on astutetheapp.com; without one, the `subject`'s colour, or the fan of all of them |
| `later` | a window's quiet way out, 24 characters; without one, "Not now" |
| `page` | a `page`'s: its id in `remote/pages/` |
| `subject` | the colour and mark: a subject id (`space`, `history`, …) |
| `action` | what a tap opens, below; no action, no tap |
| `audience` | who and when (dates with `from`/`until`; `trial`, `plus`, `minDays`, …) |
| `subjects` | shown only to readers who keep one of these subjects |
| `times` | on at most this many days, ever |
| `everyDays` | days to wait between showings (1: every day) |
| `priority` | higher wins the place |
| `dismissible` | `false` hides the ×; the reader's × puts it away for good |

What rises over the app is put away for good when it is closed, unless `times`
says it may come back; one whose button was tapped never does.

The words can name what the app knows of the reader: `{until}` (the last day of
what they have for free), `{left}` (how many days of it, today among them),
`{streak}`, `{read}` (cards), `{days}` (finished in the last thirty), `{month}`
and `{year}` (what Astute+ costs them, from the store). A message that names
one the reader has not got is not shown. A build from before 2027 would write
the braces out: the checker asks for an audience such a build cannot read.

```json
{"messages": [
  {"id": "gift-line", "place": "today", "style": "banner",
   "title": {"en": "Everything is open until {until}", "it": "Tutto aperto fino al {until}"},
   "action": {"open": "paywall"},
   "audience": {"gift": true}}]}
```

Actions, `{"open": …}`: `card` (`id` of a card), `cards` (`id`: a deck, the
cards' ids with a comma between; `at`, the one it opens on, from 0; `title`,
what stands over it), `book` (`id`), `course` (`id`), `courses`, `lesson`
(`id`), `subject` (`id`), `path` (`id`: a subject's, or `skill.money`; a
chapter of it after a slash, `economics/prices`), `paths`, `step` (`id`: a step
after its path, `human_body/bo-brain-eyes`, by its name in `steps`), `person` (`id` of a founder),
`skills`, `saved`, `liked`, `archive`, `notes`, `library`, `journey`,
`invite`, `paywall`, `page` (`id`: a page of ours), `tab` (`id`: `today`,
`explore`, `profile`), `url` (`url`, https on astutetheapp.com only). A build
from before January 2027 does not know `cards`, `lesson`, `step`, `person`,
`saved`, `liked`, `archive` and `notes`, nor a chapter after its path, and skips
the message. The checker refuses an id the bank or the server does not have; a
phone that does not have it skips the message. Taps, showings and ×s go to PostHog as `message shown`,
`message tapped`, `message dismissed` with the id.

#### `profile` — Profile's sections

`{"order": [...], "hidden": [...], "titles": {id: words}, "settings": [...]}`.
The sections: `top` (the score and the week), `messages`, `plus` (the
offer), `library`, `cards` (Saved and Liked), `notes` (the archive and the
notes), `topics`, `takeaways`, `learn`, `calibration`, `invite` (friends),
`nudge`, `appearance`, `more` (the place and the sound), `account`, `about`.
Named ones come first in that order, the rest after as built.

`settings` names the sections kept on a page of their own, behind the gear at
the top of Profile; left out, `nudge`, `appearance`, `more`, `account` and
`about`. An empty list (`[]`) puts them all back on Profile and takes the gear
away. `top` never goes there. `account` and `about` (the plan, signing
out, privacy, terms) can be moved but never hidden; deleting the account
always stays last. Heads that take other words: `appearance`, `topics`,
`calibration`, `nudge`, `library`, `cards`, `account`, `about`.

#### `paywall` — what it opens on

`look` (`a`–`d`, the paywall's built looks), `plan` (`year` or `month`
picked as it opens), `offering` (a RevenueCat offering's identifier, else
the dashboard's current one), `points` (what is named under the headline,
in order: `ask`, `books`, `five`, `listen`, `coach`, `gap`, `read`; the
first `paywall.showPoints` of them), `cards`, `courses` and `books` (the ids
the hand over the headline is dealt from, one of each a day, in place of the
build's own lists; a card there asks 60 characters at most, for it is read
whole), `below` (what stands under the first screen of the looks `a` and `c`,
in order: `timeline`,
`features`, `science`, `compare`, `reviews`, `faq`; what is left out is gone;
the plans, the price and its terms, Restore and the way out are not in it,
because they are always there), `reviews` (below), and `headlines` by door: the
`source` the paywall was opened from (`journey`, `explore end`, `book summary`,
`sixth card`, `first run`, `see the plans`, `message`, …) or `*` for every
door. A headline has `title` (80), `mark` (the painted word, which must be
in the title) and `line` (220).

`reviews` are for real ones only, copied from the store as they were left,
and there are none until there are: an invented or touched-up review is
against Apple's and Google's rules and the law. Each is `stars` (1 to 5),
`quote` (240), `name` (as it was signed), `store` (`apple` or `google`) and,
once the quote is given in more than one language, `original`, the one it was
written in; the page then says it is translated. A reader sees the reviews
left on their own phone's store, with the store's name under each.

Never here: prices, free days, discounts and renewal terms. They come from
the store through RevenueCat, and the renewal text Apple asks for
(Guideline 3.1.2) is the build's own; the checker refuses words like a price,
"free", "trial" or "% off" in a headline so the paywall can never promise
what the store does not sell.

#### `onboarding` — the first run's questions

`{"steps": ["personalize", "loves", "skips", "skills"], "personalize": ["why", "when", "goal"]}`.
`steps` orders the question steps (an empty list goes straight from the
welcome to the day); `personalize` picks and orders the pages of the few
questions. The welcome is always first; the gift and the trial stay the
switches' (`trial.firstRun`, `trial.reverse`), and `firstRun.loves` still
switches the loves off.

`opening` lists the cards of a new reader's first three days in place of the
build's own hand-picked list (lib/data/first_days.dart), so a card of the
first impression is changed, added or moved without a build:
`{"opening": {"1": [ids], "2": [ids], "3": [ids], "more": [ids]}}`, five ids
at least for each day, every one a live card of the bank with a drawing, never
a dark one or one for grown-ups, none twice; `more` are the ones kept for a
reader's own subjects. The lists are dealt in their order: a subject the
reader loves first, then the rest, two cards to read and three that ask a
day. So the very first card is the one the first run plays (`trial.firstRun`)
to a reader who named no subject, and day `1` has six. A build that knows
fewer than fifteen of them keeps its own list. A single card is taken out by
retiring it in the bank and here.

The list of 28 December 2026 opens on the cards the owner loved: fifteen of
the first sixteen, fourteen subjects in three days, at least one a day that
asks how sure. To go back to the build's own, take `opening` out.

#### `games` — the challenges

`order` (game keys: `sixty`, `bets-bigger`, `bets-range`, `in-order`,
`crossword`), `off` (games not shown), and `games` per key: `title`,
`skill`, `asks` (words), `audience`, `limit` (rounds of a bets game, 1–12),
`picks` (`[{"date": "2026-12-24", "ids": [...]}]`: Sixty seconds' eight
true-or-false cards picked by hand for that day).

#### `notifications` — the daily nudge

`days`: `[{"dates": ["2026-12-24"], "title": words, "body": words}]` —
the nudge on those dates (`date` for one; title up to 60, body 180, an
optional `audience`), or every week with `"weekdays": [4]` (Monday is 1): one
that stands every week gives way on a day that has something of its own to
say (the freeze, the week's free book, an answer that is in), one written for
its date does not. The words can name `{question}` (the day's), `{step}` (the
next one on the path the reader follows), its `{chapter}` and `{path}`,
`{streak}`, `{read}` (cards) and `{days}` (finished); a day whose words name
what the reader has not got is not theirs. Today it says the next step every
Thursday.
`off`: the lapse's own messages not sent (`freeze`, `sure`, `twoWeeks`,
`book`, and `answer`: the day the answer to a question of the week comes
out, to who has answered it). The warning before a trial charges is never changed. The times
the reader chose stay theirs.

#### `looks` — which finished look is worn

Each key a look's name, or `{"look": …, "audience": …}`: `shareDay`
(`a`–`d`), `sharePicture` (`a`–`c`), `hardCards` (`today`, `ringed`),
`firstDayEnd` (`celebration`, `asBefore`), `learn` (`today`, `score`, `aim`,
`profile`, `aimProfile`, `weekly`, `mix`). The paywall's look is in
`paywall`. On a phone with the developer tools on, the look picked there wins.

- `cardFoot`: the foot of a card's back, where Go deeper, Why this card and
  the source stand. `d` as built (two links, the source under them); `a` one
  line that wraps, `b` one link large and Why this card on the card's front,
  `c` two pills. The pictures of drawn cards on the shelf were taken with `d`.
- `deeper`: how Go deeper's page is set. `app` as built; `playful` a colour
  and a drawing to each part, `column` one plain column, `panels` lit panels,
  `magazine` a magazine page.
- `profileTop`: what Profile opens on. `auto` as built (the score on the free
  plan, the board on Astute+); `a` the score, `b` the week, `c` the board.
- `doneHead`: what stands over the finished day's cards. `none` as built;
  `title` "Day 12" and the share, `masthead` the day and its date in the
  middle.

#### Switches added with the kit

`app.flags` also takes `widget.ask` (ask to add the home-screen widget) and
`comeback` (the welcome back after days away), both on as built.

### Free cards

A card whose inside is a web page made with the card kit
(`docs/cards/kit/`), shown inside the native card frame. It travels in the
bank like every card. There are no blocks to choose from: the page is the
card, made the way the prototypes are made (the `astute-cards` skill,
`docs/cards/CRITERI.md`), and the app keeps only its frame — the shape, the
shadow, the save and share in the corner, the throw.

**What a free card is in the bank.** Two files side by side in
`tool/cards/bank/<topic>/`: the card, `<id>.json`, with every field a card
has, and its page, `<id>.html`. The JSON says what the page needs in `web`:

| key | |
|---|---|
| `kit` | the kit version the page was made with (today 1). |
| `touch` | `taps` or `drags`, below. |
| `label` | what the page shows, in words, for screen readers (20–400 characters). |
| `graded` | `false` for a page that marks nothing. |
| `ground` | `#rrggbb` when the page's ground is not the subject's colour (a night card). |

Any kind may have a web face. A `pickOne` with a page keeps its options in
the JSON: the page sends the option's index, the app records it as it
records a native pick, and a build without the page draws the native card.
The kind `page` is for what options cannot say (a place on an orbit, a
drawing): the page marks the answer itself, and the app keeps it as
`1|what they said` (right), `0|…` (wrong) or `-|…` (nothing to mark), with
the reader's how-sure. A page card is never the question of the day.

**Making one.**

1. Copy `tool/cards/web/template.html`. A page is one `<article
   class="card">` with the card's `data-topic`, a `.q` holding the JSON's
   `question` word for word, and `Kit.single()` at the end. It links only
   the kit: `kit/astute-card.css`, `kit/fonts.css`, `kit/astute-card.js`,
   `kit/vendor/…` (CDN links to what the kit vendors are read as the kit's
   copy). Fraunces, Figtree, JetBrains Mono and Caveat are in `fonts.css`.
2. An asking card answers with `Kit.answer({choice, correct, sure})`; the
   kit's how-sure row (`Kit.sure`) gives the app's five levels. A page can
   also `Kit.flip()`, `Kit.done()` (move on), `Kit.haptic(kind)` and
   `Kit.open(url)` (the reader's browser, http and https only).
3. `Kit.play.card` plays it through as a reader would, for the checker.
   `Kit.onShow.card` draws (it runs again on every resize),
   `Kit.onEnter.card` starts the entrance once the card is on top.
   `Kit.calm` is true when the phone asks for less motion: the end state
   must be the same without it.
4. Leave the corner bottom right to the save and share (`.foot` already
   does). Nothing from the network: no fetch, no outside images, no
   iframes. At most 200 KB, the vendored libraries not counted.

**Checking it.**

- `python3 tool/cards/check.py` — the card and its page together
  (`tool/cards/pages.py`): the page is beside the card, links only the kit,
  asks nothing of the network, says the card's question, answers when the
  card asks, marks `data-drag` when it takes drags, is small enough.
- `node tool/cards/card_check.cjs tool/cards/bank/<topic>/<id>.html [out]`
  — the page as the app shows it, on the three phones' card sizes
  (339×475, 366×606, 394×667), at the start and played through, with
  motion and with less: ready said, the answer the app would record,
  nothing spilling, overlapping, scrolling, under the save and share,
  smaller than 9 px, no script errors, no network. Then look at every
  photograph. `BARE=1` photographs the page without the app's corners, for
  a camera that sets it in the native frame.

**Publishing it.** `python3 tool/cards/bundle.py` publishes the page as a
file of its own, `web/cards/pages/<id>.html`, and the card names it with the
hash of its bytes, `web.page` = `pages/<id>.html?v=<hash>` (and `web.bytes`,
its size), in the app's embedded bank and in `web/cards/v2/cards.json`, the
bundle the phones download and the server deals from (`--today` with the
date of the last bundle keeps the calendar of questions as it was). Commit,
merge: the deploy publishes it, and the server deals it by id like any card.
The bank stays small however many pages there are: a page is fetched by the
phone only when its card is near.

Builds from before pages travelled alone read `web/cards/cards.json`,
written beside it from the same bank (format 1): the pages they already knew
(`tool/cards/legacy_pages.txt`) inside their cards, and no free card after
them, nor a day of the calendar that names one. Their bank never grows by a
page; they meet new free cards once they update.
A build whose kit is older than the card's `kit` keeps the card but never
deals it; `kCardKit` (`lib/models/pill.dart`) and `KIT_VERSION`
(`tool/cards/pages.py`) move together when the kit changes in a way an
older build cannot show.

**How the page reaches the phone.** Like a picture in a feed
(`lib/data/card_pages.dart`): a deck fetches the page of its top card and
the next one, and the pages of the next four free cards after them, before
the reader gets there; each is kept in the app's cache (the 400 most
recently wanted) and in memory (16), so a card met once opens again without
the network. A page kept is the one its name promises — its hash begins
with the `v` — or it is shown once and fetched again. A page that cannot be
had, on a phone with no signal that never met the card, is a page that
breaks: the card is drawn natively.

**How the app shows it.** `CardKit` (`lib/widgets/web/card_kit.dart`) puts
the page together offline: the kit's files from the app's assets, inlined
(fonts and binaries as data URLs), a content policy that refuses the network,
the app's environment and the bridge first in the head. It is loaded into a
web view (`webview_flutter`: WKWebView on iOS, the Android WebView; an iframe
on the web build) behind `WebSurface` (`lib/widgets/web/`), with
`FakeWebSurface` for tests. A deck keeps two pages alive, the top card and
the next, so a card is ready before it comes up; under each page sits a
native poster of the card (its ground, subject, question) until the page
says it is ready, and after six seconds without that the card is shown as a
native read card. A page's clocks (GSAP, CSS animations,
requestAnimationFrame) are held until its card is on top.

**The bridge.** One JSON message at a time each way
(`docs/cards/kit/astute-bridge.js`, `lib/widgets/web/page_messages.dart`).
The page says `ready`, `answer`, `flip`, `tap` (a tap the page did not use:
nothing turns, a page being the whole card, back and all), `done`, `haptic`, `open`,
`zones` (where it wants the finger), `pan` (web build only: a drag that is
not its own) and `error`. The app says `env` (dark, language, less motion,
sound, touch, platform, size, the corner to leave, the subject, the line and
the chip a native card carries, the foot, and, on a hard card, which is
read ringed, `hard`: the colours to draw itself in and the tag it carries,
lib/widgets/hard_ring.dart), `show` and `hide`. A page told no `hard` draws
as it always has. A page drawn in the kit's ink and ground (`--k`, `--c`,
`--edge`) is right ringed by itself; one with colours of its own lights them
up or takes them down under `.kit-hard[data-theme=dark]` or `…=light`, and a
hard page is checked as it is, with `HARD=1` and with `HARD=day`.

**Touch.** With `taps`, a tap goes to the page; a drag anywhere throws the
card and a long press keeps it, as on any card. With `drags`, a touch that
starts inside one of the page's zones (anything marked `data-drag`, or held
with `touch-action: none`) is the page's; everywhere else the deck keeps
its throw. A page that has taken the finger lets the reader move on with
`Kit.done()`, or with the native affordance outside its zones; after the
answer a page usually gives its zones back (`data-drag="off"`).

**Cards for a later build.** From this build on, a card written for a
later one — a kind, a subject, a principle, a difficulty or a place the
build does not know (`LaterCard`, `lib/data/card_json.dart`) — is passed
over wherever it comes: in the bundle (with the day of the calendar that
names it, which then asks its own question), in a served day, on a served
shelf, in search. The rest is kept. More than a quarter of a bundle for a
later build is no bundle for this one, and is refused whole. Anything else
wrong with a card is a bad build and still refuses the whole of what it
came in.

A build from before free cards refuses a bundle that holds a `page` card as
a whole, and keeps the bank it had; a served day with one is refused too,
and the phone deals its own. Nothing breaks, but those phones stop taking
bank updates. While readers are on such builds, prefer a native kind with a
web face (`pickOne` with `web`, as two of the first three are), which every
build reads and the ones with the kit show as pages.

## Changing something

1. Edit the sources under `remote/` (a card from the server in
   `remote/cards/<id>/`, or the bank's in `tool/cards/bank/`).
2. `python3 tool/remote/check.py`, then `python3 tool/remote/bundle.py`.
3. Render what changed on three phones and look at it.
4. Commit, open the pull request, merge: the deploy publishes it, and phones
   take it up at their next launch or return.

## Courses with a goal (`remote/goals.json`)

Explore has one Courses shelf (`learn`): these first, then the `themes` this
file lists, best first; See all has every theme too. All come in one box
(lib/courses/course_box.dart).

What a reader will be able to do, and the steps that make it up. A step is
one rule to use in real life: it opens on a question answered before
starting, shows why through a few cards, says the rule, and has it tried. The
rule is asked again at the end and `goals.later` days on, each time in a case
not seen, so what was learnt is known rule by rule. Words, questions, cards,
colours and drawings are all here: a course is added or changed with no build
(from the build that carries lib/goals/goal_run.dart). A new kind of page in
a step needs one. `tool/remote/parts/goals.py` says every key and checks
them. `"off": true` hides a course; the order is the shelf's. Never change an
`id`: progress is kept by it. `tool/goals/drafts.json` holds the five of the
first format, still to be rewritten.

The games are off Explore since 23 December 2026: the shelf's sections are
kept in `remote/examples/explore-games.json`, to be put back in
`remote/explore.json` as they are.

## A path for everything (`remote/paths.json`)

Each subject and each skill has a path: what the reader can do at its end,
and chapters of steps, in order, from the basics up. It stands first on the
subject's page of Explore, on the subject's own page and on the skill's; the
reader's own stand on Explore for every subject (`your-paths`), and See all
there has every one.

```json
{"subjects": {"economics": {
   "art": "paths/economics-ba85b874.webp",
   "tone": ["#241006", "#6b3a0f", "#d9972b", "#5f9440", "#17502f", "#0b2a20"],
   "line": {"en": "See through prices, money and the news.", "it": "…"},
   "chapters": [
     {"id": "prices", "title": {"en": "Never overpay", "it": "…"},
      "steps": ["pricing_tricks", "everyday_costs/2", "step:prices-sale"],
      "books": ["nudge"]}]}},
 "skills": {"money": {"chapters": [
     {"id": "prices", "title": {"en": "Never overpay"}, "steps": ["economics.pricing_tricks"]}]}}}
```

A step is ten cards of a theme (`pricing_tricks`; `/2` and `/3` are the ten
after them; in a skill the theme comes with its subject), a course
(`course:<id>`), something to read or to do (`step:<name>`: Steps, below), or
cards named one by one with a title of their own (`{"id", "title", "cards"}`).
A chapter has nine steps at the most, so that all of them are seen at once.

Since 30 December 2026 no path names a course. A path is what is done in
order; the courses, the books and what is new each day are free of it, and on
a subject's page they stand under it, behind a heading of their own (`outside`
in remote/explore.json), the subject's courses first (`path-courses`). A course
named in `steps` is a step again. The one a chapter's reader would want is named
`beside` it instead (below): it leaves the chapter's line to the side, for who
likes, and nothing waits for it.

The first step of every path is of that last sort: the best of its subject,
named by hand, since it is the one everybody reads whole (`path.freeSteps`).
To change it, change its `cards`, three to twenty; the title says what they
have in common, in every language.

A theme's ten open on two of its best (`path.openers`). The others are the
cards judged good (`"pick"`), then the ones that ask or are drawn, then pages
of words alone: once chosen they go from easy to hard, and two pages of words
are not in a row while another card waits. A card that a step made by hand
shows on the same path comes after all the others of its theme.

The checker (`tool/remote/parts/paths.py`) says what each may hold. The app adds by itself the check at a chapter's end
(`path.questions` questions from its cards) and, after the last chapter, Go
deeper: the parts of its themes the path does not name. What it cannot find
it passes over, and a subject or a skill left out has the path the app makes
of its themes. What the reader did is kept by step, never by place: chapters
and steps can move without anybody losing theirs.

`sign` is what a path goes by, and what each of its chapters may: a thing of its
own, lit from above, never two in the same hand. It stands at the head of the
chapter's page, on the card of its path (`path.signCards`), and small in the row
of a chapter, grey until the chapter is done. A chapter without one goes by its
path's. The picture is only light and dark, on nothing: the app gives it the
chapter's colour, by day and by night, so one picture does for every path that
has the chapter. To change one, put any picture of a thing lit from above, on a
clear ground, in a folder, named after what it is the sign of
(`economics+prices.png`, `skill.money.png`), and

```
python3 tool/paths/signs/make.py <folder>
python3 tool/remote/bundle.py
```

It goes to the site under the name of its bytes, and the phones take it from
there: no build. How the others are made is in `tool/paths/signs/README.md`.

`walk` is what a chapter is walked by on the builds that can tell a step a
screen at a time (Steps, below); `steps` stays for the ones before, which would
leave out what they cannot tell. What is in `steps` and not in `walk` goes in Go
deeper by itself. `beside` is the courses that go with the chapter, each after
one of its steps, three at the most:

```json
{"id": "prices", "sign": "signs/economics-prices-e1b92593.webp",
 "steps": ["start-economics", "pricing_tricks", "step:prices-first-number"],
 "walk": ["step:prices-shop", "step:prices-anchor", "step:prices-print", "step:prices-goes"],
 "beside": [{"course": "economics-price-tricks", "after": 2}]}
```

`art` is the path's picture, for `path.signCards` off and for a path without a
sign: a road made of its own thing, going up to its own
sun, with the chapters as stops on it (from the build that carries
lib/paths/path_road.dart). To change one: draw it, or put any picture of 800
by 1300 with the road in the same place, and

```
node tool/paths/art/draw.cjs <dir> economics     # or your own economics.webp
python3 tool/paths/pictures.py <dir>
python3 tool/remote/bundle.py
```

The picture goes to the site under the name of its bytes, and the phones take
it from there: no build. `tone`, which the same tool writes, is its colours,
six from its sky to its foot: they stand in its place until it is there, so
nothing flashes (`python3 tool/paths/pictures.py --tones` reads them again for
every picture; without them the path's own colour stands there). `road`, over the paths, is where the road is in every
picture: from its foot up, `[across, down, half its width]`, shares of the
picture. A path without a picture is shown in words, as before.

A chapter of a subject's path may say its `shade`, the colour its cards wear in
place of the subject's own: a shade of it, which the chapter's ticks, its
buttons and its last card wear too. A chapter that does not say one wears the
subject's colour. `python3 tool/paths/shades.py --write` writes them all by
rule; one changed by hand is what the app draws. How much of it is laid on is
`path.shade`.

```json
{"id": "money", "shade": "#ffd100", "title": {}, "steps": []}
```

`first` names the cards a ten opens on, by theme and part, where the app's own
choice is not the right one. They stand first in the order given, and the
others follow.

```json
{"first": {"economics.pricing_tricks": ["economics-slot-payback"],
           "economics.pricing_tricks/2": ["economics-anchoring-6"]}}
```

`find` is what Explore's search finds them by besides their names: the words
people type, by language, under the path (`space`, `skill.persuade`), the
chapter (`skill.money/mo-invest`), the theme (`psychology.sleep_and_dreams`)
or the course (`course:body-sleep`) they lead to.

```json
{"find": {"skill.persuade": {"en": ["negotiate", "sales"], "it": ["negoziare", "vendere"]}}}
```

A reader is answered by the words of their language and by the English ones.
The cards are in English only, so for a reader of another language these are
what makes a search in their own words find anything: a word that finds
nothing is one to add here. Under the paths' answers the search lists the
cards that hold the word, then the ones those paths are made of.

`small` is what the search passes over, by language: what people wrap a thing
in when they ask for help with it.

```json
{"small": {"en": ["better", "learn", "stop"], "it": ["meglio", "imparare", "più"]}}
```

"How to sleep better" is about sleep; "learn", typed alone, is looked for like
any other word, and so is a phrase of `find` made of small words only
("imparare in fretta"). Where a script sets no space between the words, they
are taken out of what was typed (睡眠を改善する方法 is about 睡眠). A search that
answers beside the point because of a word of no weight is one to add here.

## Steps: things to read and to do on a path (`remote/steps.json`)

A path is not only cards. Between one ten and the next its reader has
something short to read and things to do with the hands, written here and
called by name from a chapter of `remote/paths.json`, `step:` before it.

```json
{"words": {"match.how": {"en": "Tap one on each side", "it": "Tocca una cosa per lato"}},
 "steps": {
   "prices-tricks": {
     "kind": "match",
     "title": {"en": "Tricks of the shop", "it": "I trucchi del negozio"},
     "ask": "Which trick is which?",
     "cards": ["economics-decoy-options-5"],
     "pairs": [["Decoy", "An option nobody is meant to buy", "Next to it, the dear one looks like a bargain."]]}}}
```

| `kind` | what the reader does | what it holds |
|---|---|---|
| `story` | goes through 2 to 40 screens, a notch each at the top: something to look at, a figure, what it means, a question and its answer, a card, what to keep | `screens` |
| `read` | the same, written as three to seven pages: a line that says it, a figure, a quote, a drawing; `asks` are its questions, `points` what there is to keep | `pages`, `asks`, `points` |
| `match` | joins each thing to what goes with it | `pairs` |
| `order` | puts four to six things in their order | `items`, `from`, `to`, `why` |
| `sort` | throws each card to its side | `sides`, `items` |
| `guess` | says a number on a line, sees how far off, and what the others said | `items` |
| `side` | says how much they agree, sees the best case for each side and where the others stand | `items` |
| `spot` | taps what gives away an advert, an email, a post, a headline, a letter | `look`, `from`, `head`, `lines`, `marks` |
| `talk` | picks what to say, and reads what comes of it | `who`, `turns` |
| `page` | whatever a page of ours has them do: any game that is none of the eight above | `page`, `count`, `minutes`, `says`, `sign`, `scored` |

A screen of a `story` is whatever is on it, one thing to look at and the words
under it. There are as many as the document says, in the order it says, and any
of it can be changed, moved, added or taken away here:

```json
{"kind": "story", "title": {"en": "Tricks of the shop", "it": "I trucchi del negozio"},
 "ask": "Why show a camera that nobody is meant to buy?",
 "cards": ["economics-charm-prices-1", "economics-decoy-options-2"],
 "screens": [
   {"picture": "steps/shop-cameras-677dcc7c.webp", "title": "Tricks of the shop", "text": "Three cameras, three prices…"},
   {"ask": {"question": "The same clothes cost $34 in one catalogue and $39 in the other.",
            "then": "Which version sells more of them?",
            "answers": ["The $34 one", "The $39 one", "Neither"], "right": 1}},
   {"figure": "$39", "yes": "You saw it: the dearer one", "no": "The dearer one did", "text": "…", "source": "…"},
   {"card": "economics-charm-prices-5"},
   {"parts": [["$170 camera", "22%", 22, true], ["$240 camera", "57%", 57], ["$470 camera", "21%", 21]], "text": "…"},
   {"quote": "…", "by": "…"},
   {"points": ["Round the price up before you judge it: $4.99 is $5.", "…"]}]}
```

| on a screen | what it is |
|---|---|
| `picture` | a picture of light alone (`tool/paths/signs/`), which takes the chapter's colour, or any other with `"own": true`, in its own colours |
| `art` | a drawing, as an SVG, in place of a picture |
| `figure` | a number, as large as the page |
| `title`, `text` | the headline, and one to four paragraphs |
| `kicker` | the small line over it |
| `quote`, `by` | somebody's words, and whose |
| `parts` | how a whole divides: [what, what is said of it, of 100, whether it is the one] |
| `points` | what there is to keep, up to five |
| `card` | a card of the bank, whole, to turn: alone on its screen |
| `ask` | a question, alone on its screen: `question`, `then` (what is asked, large), `answers`, `right`; with `why` it says why itself, without it the next screen does, opening on `yes` or `no` |
| `coloured` | the screen in the chapter's colour, whole |
| `source` | where it comes from |

`asks`, beside `steps`, is what the chapters end on, by the chapter's id: from 3
to 30 questions, each with its answers and `why`. The app takes as many as
`path.questions` says and others each time it is done again; a chapter without
any is asked from its cards.

```json
{"asks": {"prices": [{"question": "…", "answers": ["…", "…", "…"], "right": 1, "why": "…"}]}}
```

A step of each kind, whole, is in `remote/examples/steps-one-of-each.json`;
how to write a good one, and how long each part may be, in
`docs/paths/STEPS.md`; `tool/remote/parts/steps.py` checks them all. To see
one before it goes out, and to put it in its chapters:

```
python3 tool/remote/check_steps.py my-steps.json
OUT=/tmp/seen FILE=my-steps.json flutter test tool/act_shots.dart --update-goldens
python3 tool/paths/put_steps.py my-steps.json
python3 tool/remote/check.py && python3 tool/remote/bundle.py
```

To change one, change it here; to move it, move its name in `paths.json`; to
take it away, take its name out. What a reader has done is kept by the step's
own name, so it moves with it. A build that does not know a kind leaves that
step out of the chapter, and goes on.

`words` are what the steps say whatever is in them (`match.how`, `guess.lock`),
by language. What is said to a `guess` or on a `side` is kept, and counted
among everybody's, by the item's `id`: it is never given to another question.

How many are open to everyone, whether a chapter's rows wear their signs, and
the sizes of everything on these screens are switches and numbers of `app`:
`path.freeActs`, `path.freeScreens`, `path.signs`, `path.roomy` and all of
`step.*` and `act.*`, above.

## The look: any screen's colours, letters and gaps (`remote/style.json`)

Every screen of the app takes its colours, the size of its letters, the room
between things, its corners and the pace of its movements from one place, and
that place asks the server first. With nothing said here, everything is as the
build has it.

```json
{"colours": {"light": {"surface": "#F7F5F0"}, "dark": {"raised": "#141418"}},
 "subjects": {"art": {"colour": "#FF1FA9"}},
 "letters": {"display": {"34": 32}, "body": {"*": 1.03}},
 "gaps": {"24": 20},
 "corners": {"22": 18},
 "pace": 110,
 "screens": {
   "saved": {"letters": {"26": 30}, "gaps": {"14": 20}, "dark": {"surface": "#08080A"}}}}
```

| Key | |
|---|---|
| `colours` | the app's own, for the `light` theme and the `dark`: `surface`, `raised`, `ink`, `muted`, `faint`, `line`, `lineStrong`, `inverse`, `onInverse`, `link`, `alert` |
| `subjects` | a subject's `colour`, the `ink` on it (left out, black or white, whichever reads), and its `mark`, a path on a grid of 24. Its cards, its covers and its shades follow |
| `order` | the subjects' order wherever they are listed; the ones left out come after |
| `letters` | by voice: `display` (Fraunces, the titles), `body` and `label` (Figtree). Each size as built, and what it becomes: `{"34": 32}`; `"*"` is a share of every one not named, 0.7 to 1.4 |
| `gaps` | the room between two things, the same way |
| `margins` | the room round a thing, the same way, without `"*"`: some of it is the phone's own bars |
| `corners` | how round: a card's 22, a tile's 14 |
| `pace` | 60 to 160: 100 as built, 120 a fifth faster |
| `screens` | the same for one screen alone, by its name: `letters` (whatever the voice), `gaps`, `margins`, `light`, `dark`; and `page`, below. Its sizes are what the rest of this file makes of them, so say the size that is seen |

A screen is called by the name it is measured by. To see them all, and to see
what one is set in:

```
python3 tool/remote/look.py
python3 tool/remote/look.py saved
```

The checker refuses a size nothing is set in, a letter under 12, a size changed
by more than twice, and colours that cannot be read on one another. What a
native view of the phone draws by itself (the home screen's widgets, the
system's own sheets) has its own numbers, `widget.*`, or none.

**A whole screen redone.** `"page": "<id>"` puts a page of ours in the place of
the build's own screen, for as long as the document says so: a page that opens
over the others, never a tab, never a sheet, and never what is bought or the
reader's own settings (`kNeverStoodIn`, lib/screens/remote_page_screen.dart).

## Whole screens and games of ours (`remote/pages/`)

A folder is a screen the app has never seen: `page.html`, made with the card
kit, `page.json`, and `assets/` for its pictures and sounds. Phones fetch every
page as the document arrives, so nothing that opens one is shown until it is
there; it works with no network after that.

```json
{"title": {"en": "Trust your eyes", "it": "Fidati dei tuoi occhi"},
 "bar": true,
 "ground": {"light": "#F5F3EE", "dark": "#000000"},
 "asks": {"square": 3}}
```

| Key | |
|---|---|
| `title` | what a screen reader calls it, by language |
| `bar` | whether the app lays its own way out over it (left out: yes). A page that draws one calls `Astute.close()` |
| `ground` | what stands there before its first frame, behind the app's own bar too; left out, the app's. `Astute.ground(colour)` changes it from the page |
| `asks` | what it asks in front of everybody, each question with how many answers it has |

**Where one can stand:** a step of a path (the kind `page`, above), a section of
Explore (the block `web`, `page` for `html`), what a message opens (the style
`page`, or the action), and a screen of the build's (`style.screens`).

**What it can do** (docs/cards/kit/astute-bridge.js; a page to start from,
docs/cards/kit/template-screen.html):

| It says | |
|---|---|
| `Astute.ready()` | its first frame is drawn |
| `Astute.at(n)` | so many of its things are behind the reader: the bar over a step |
| `Astute.done(right)` | it is over, with how many were right where any can be. In a step the app's own way on comes up at the foot; `Astute.done(right, {foot: false})` for a page that draws its own, whose button calls `Astute.close()` |
| `Astute.ground('#FFB000', 140)` | the whole screen takes the colour, in so many thousandths of a second, behind the app's own bar and to the phone's edges, and what the app writes on it takes the ink that reads there; no colour, and it is the app's again |
| `Astute.keep(value)` | up to 4,000 letters of JSON kept on the phone, in `Astute.env.kept` the next time |
| `Astute.go('card', id)` | another place of the app, named as a message's button names one: `go('book', id)`, `go('cards', [ids], {at: 2, title: 'Saved'})` a whole deck from its third card on, `go('path', 'economics/prices')` a path at a chapter, `go('step', 'economics/' + step.id)`, `go('tab', 'today')` |
| `Astute.close()` | the way out |
| `Astute.haptic(kind)` | a tap of the phone under the finger |
| `await Astute.say('square', 2)` | the reader's answer, counted once, and what everybody else said: `{n, at: [how many at each answer], enough}`, or null |

**What it can ask for** (`await Astute.get(what, {…})`, answered by
lib/remote/page_answers.dart; null for whatever the build on the phone does not
have, so a page always has something to show without it):

| It asks | and is given |
|---|---|
| `'cards', {of, subject, count, from}` | `of` is `saved`, `liked`, `read` (the newest first), `today`, `back` (due again) or `new` (not read, the best first): `{id, subject, colour, onColour, question, answer, read, saved, liked, right}`, the answer only of one they have read |
| `'subjects'` | in the app's order: `{id, name, colour, onColour, mark, mine, read}`, the mark as a path on a grid of 24 |
| `'books', {of, subject, count, from}` | `of` is `week` (the free ones), `mine`, `begun`, `done`, or all: `{id, title, author, year, subject, colour, onColour, ideas, read, minutes, parts, part, done, mine, free}` |
| `'courses', {of, subject}` | `begun`, `done`, or all: `{id, title, line, subject, colour, onColour, minutes, lessons: [{id, title, minutes, done}], done}` |
| `'paths', {of, id}` | `subjects`, `skills`, `begun`, or all, or the one `id`: `{id, name, line, colour, onColour, steps, done, next, chapters: [{id, title, colour, steps: [{id, title, kind, done, waits, locked}], done}]}` |
| `'people'` | the founders: `{id, name, role, books}` |
| `'record'` | the reader's own numbers: `{score, week, days, streak, best, finished, read, saved, liked, answered, right, held, skills: [{id, name, colour, score, week, mine}]}` |
| `'picture', {book: id}` | its picture as an address an `<img>` can have, or null; so `{course: id, head: true}`, `{path: id}`, `{person: id}`, `{card: id, side: 'back'}` |
| `'others', {id: 'square'}` | what everybody else said to one of its own questions, without answering |

It is told, in `Astute.env`: the theme, the language, whether less motion was
asked for, whether sound is on, the room the phone's bars take (`safe`), where
it stands (`place`), how far the reader is (`reader`: `plus`, `trial`, `days`,
`streak`, `read`, `subjects`), and the app's colours, which are in its
stylesheet too: `var(--app-surface)`, `--app-raised`, `--app-ink`,
`--app-muted`, `--app-faint`, `--app-line`, `--app-line-strong`,
`--app-inverse`, `--app-on-inverse`, `--app-link`, `--app-alert`;
`--app-colour` and `--app-on-colour`, a step's chapter's; `--app-text`, how
large the reader has the phone's letters. Set in those, a page changes with the
rest of the app.

It has no road to the network, is never told who the reader is, asks for no
permission, and sells nothing: the checker refuses one that tries.

```
node tool/remote/page_shots.cjs my-page /tmp/seen --press "Left;Next"
node tool/remote/page_shots.cjs my-page /tmp/seen --step --subject psychology
python3 tool/remote/check.py && python3 tool/remote/bundle.py
```

A changed `asks` needs the server's own copy of the document, which every
deploy of the functions takes with it: until then a new question counts nobody.

**What the stores ask.** These are pages of the app's own, made by us, in what
the app is already for: things to read and to play on the same subjects. Apple's
rules take in content and small games in HTML that are not in the build
([4.7](https://developer.apple.com/app-store/review/guidelines/#third-party-software)),
so long as nothing is sold there, and refuse an app that changes what it is
after it was approved (2.5.2, 2.3.1). So: never a page that makes the app into
something else, never one a reviewer was not told such pages exist for, and
the note for review says so (store/GUIDA.md).

## What always needs a build

- a gesture or a movement of the app's own that no page can do as well: the
  deck's throw, the way a page opens;
- what the phone itself draws or asks: permissions and their words, the icon,
  the launch screen, the home screen's widgets beyond `widget.*`, the
  notifications' kinds;
- what is bought: the paywall's plans are the stores' and RevenueCat's, its look
  and words are `paywall`;
- the bridge and the kit's libraries: a page can use what the build on the
  phone has;
- a switch, a number or a kind of step nobody has made yet. When something new
  is built, whatever may want tuning later goes here with it (CLAUDE.md).

## What founders read (`remote/people.json`)

The people of Explore's row, their photo and the books they recommended. A
person the build has is changed by naming their id and only what changes; a
new one has a name, a role by language and at least one pick, with where they
said it. `hide` leaves people out, `order` puts some first. A photo goes in
`web/cards/people/`, free to use, with who took it, its licence and its page;
**a new picture takes a new file name**, as phones keep the old one by name.
Copy `remote/examples/people-changes.json`.
