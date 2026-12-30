# Astute's server

What the server does for a reader, and nothing else: reads what they did,
works out what they know and like, deals their day, assembles Explore. It
runs as Cloud Functions for Firebase (2nd gen, Node 22) in `europe-west1`,
against the same Firestore the app writes to.

    src/bank.ts      the bank as the phones download it, and the calendar
    src/rng.ts       the phone's hashes, bit for bit, and a seeded generator
    src/profile.ts   the reader: the backup, the trace and the presence read
                     into a level per subject, a taste, and the mix as leaned
    src/deal.ts      the day, by the phone's own rules, from that profile
    src/place.ts     where a reader lives, and which cards belong there: the
                     twin of lib/models/place.dart, held to tool/places/
    src/explore.ts   Explore for everybody, and the shelves that are one reader's
    src/search.ts    the pool asked a question
    src/scorecard.ts how every card does with the readers: counted, flagged,
                     and the cards readers say are untrue held out of the deal
    src/daily.ts     the day's games: a play judged as the phone judges it,
                     and counted once with everybody's who played its cards
    src/doors.ts     the functions a phone calls by name, knocked on after a
                     deploy, and one found shut opened
    src/tts.ts       the voice: Google Cloud Text-to-Speech as the service
                     account, long texts in pieces joined into one MP3
    src/listen.ts    the day's five read aloud: what a card says, ElevenLabs,
                     the clips kept in Storage by hash, the characters it may
                     read, and who may hear what
    src/invite.ts    Invita un amico: a reader's code, a friend's code used,
                     and a week of Astute+ each through RevenueCat once the
                     friend has finished a first day
    src/serve.ts     one reader against Firestore: read, deal, write, forget
    src/plan.ts      the reader's plan as the server knows it: RevenueCat
                     asked, and the gift's window opened once
    src/meter.ts     what one account and one network address may take in
                     a day, counted in transactions
    src/address.ts   where a call comes from, kept only as a salted hash
    src/knobs.ts     the server's numbers, read from the remote document the
                     phones read (docs/COSTS.md, docs/REMOTE.md)
    src/index.ts     the functions themselves, and when they run
    src/*.test.ts    node:test, against the bundled bank; no project needed

## What runs

| Function          | When                     | What                                                                 |
|-------------------|--------------------------|----------------------------------------------------------------------|
| `dealDay`         | a phone asks (callable)  | deals `date` for the caller, writes `readers/{uid}/days/{date}`, returns it |
| `search`          | a phone asks (callable)  | the pool searched, up to 30 cards whole                              |
| `playDaily`       | a phone asks (callable)  | a play of Today's five or a subject's three, each answer judged by its card; added once to `daily/{day~game~cards}` (how many played, each score in tens, each card's rights, picks and guesses, nothing about who), the reader's mark at `readers/{uid}/daily/{day~game}`; the counts returned |
| `sayDaily`        | a phone asks (callable)  | what a reader says on a thing of the day, a claim, a guess or the week's question (`says.ts`): added once to `daily/{kind~id}.at.{place}` (how many at each place, nothing about who), the reader's own at `readers/{uid}/says/said`; a claim moved is moved in the counts; refused for anything the remote document does not hold; the counts returned |
| `nightly`         | every hour               | every reader here in the last 14 days: their local today (and from 17:00 their tomorrow) dealt if missing; their own shelf once a day; the trace older than 21 days, and the marks of the day's games older than 3, cleared |
| `buildExplore`    | every hour at :05        | `explore/latest` from the counts: today's shelf, the top of the week and month (closed days), loved since the start — real readers' counts only, each list empty until it is worth showing, and `readersOnly: true` to say so |
| `onReaderDeleted` | `readers/{uid}` deleted  | everything under it, `presence/{uid}`, and the reader's invitations (`invites/{uid}`, their code, `invited/{uid}`) deleted |
| `scorecard`       | every day at 04:20 UTC   | the closed days of everybody's trace added to each card's totals; reports read; flags and the quarantine written to `quality/latest`, readers' notes to `quality/notes` |
| `cardStats`       | HTTPS GET                | `quality/latest` as JSON — numbers per card, nothing about who — for `tool/quality/` |
| `listenCard`      | a phone asks (callable)  | a card of the reader's day read aloud: the addresses of its two clips (question, answer) in Storage, made by ElevenLabs the first time anyone asks and kept under the hash of their words (`listen/{hash}`); the first card of a day for everybody (`readers/{uid}/listen/{date}`), the rest Astute+'s; "not configured" without a key, "unavailable" (and why) when the characters are spent or ElevenLabs will not read |
| `listenAhead`     | 03:35 and 18:35 UTC      | the readers who listened in the last week (`listeners/{uid}`): their today and tomorrow, as dealt, made ahead (all five on Astute+, the free card otherwise), a quarter of the day's characters at most |
| `inviteState`     | a phone asks (callable)  | Invita un amico for the caller: their code (`make: true` makes it), the weeks friends earned them in the last 365 days and the cap, and whether a friend's code may still be used or where the one used stands — the two weeks given here, once the first day it waited for is in the backup; `{ none: 'unconfigured' }` without RevenueCat's key |
| `redeemInvite`    | a phone asks (callable)  | a friend's code used: refused with the reason (`unknown`, `own`, `used`, `late`, `plus`), or taken, waiting on the first day, and given at once when that day is already done; `{ none: 'unconfigured' }` without the key |

The rules (`../firestore.rules`) let no phone write a day, a profile,
Explore or the day's games' counts, nor read or write anything of the
invitations. What the server dealt is what the server dealt.

## What it reads

- `readers/{uid}` — the backup the phone keeps (`lib/sync/reader_snapshot.dart`),
  and in it `place`, where the reader lives (`Place.toJson()`): the day's
  card about it and Explore's "Where you live" are dealt from that, and a
  search reads that field alone. Missing or malformed, there is no place.
- `readers/{uid}/activity/{UTC day}` — the trace (`lib/sync/trace.dart`): the
  gestures, compacted. The last 21 days.
- `presence/{uid}` — when the reader was last here, their clock's offset,
  whether they hold Astute+.
- `tallies/{day}`, `totals/{shard}` — the counts, for Explore.
- `listeners/{uid}` — when a reader last listened, written by `listenCard`;
  what `listenAhead` reads to know whose next days to make.
- `readers/{uid}/reports/{card}` — what a reader said is wrong with a card
  (`lib/sync/reports.dart`): a reason, and a note if they wrote one.
- The bank: `data/bank.json`, copied from `web/cards/cards.json` at build,
  and the site's newer one when `cards/version.json` names it.
- For an invitation: `invites/{uid}` (the reader's code, the weeks friends
  earned them, when the last week ends), `inviteCodes/{code}` (whose it is),
  `invited/{uid}` (the code the reader came with and where its week stands),
  the account's creation time from Firebase Auth, `completedDates` alone from
  the backup, and from RevenueCat whether the customer holds or ever held
  `astuto_pro` (REST API v1, `GET /subscribers/{uid}`). It writes the three
  collections, and grants each week with `POST
  /subscribers/{uid}/entitlements/astuto_pro/promotional` and `end_time_ms`:
  the end, rather than RevenueCat's own `duration`, because a week given
  while another runs must start where that one ends, and because an end sent
  twice is taken as the same.

## Running it

    npm install
    npm test                       # builds, then node --test
    npm run serve                  # the emulators, functions and Firestore

The tests need no project: `data/bank.json` and `data/remote.json` (the
remote document, for the server's knobs) are copied from the repository by
`npm run data`, and `data/genres.json` is dumped from
`lib/data/genres.dart` by `tool/cards/genres.py`. The `*.emulator.test.ts`
files run against the Firestore emulator and are skipped without one; each
says how to run it (the counts and the windows: `meter.emulator.test.ts`).

## The numbers

Every constant is one line with its reason beside it, in the source. The
ones that shape a reader's day:

| Where        | Number                 | Why                                                                                    |
|--------------|------------------------|----------------------------------------------------------------------------------------|
| profile.ts   | `TASTE_LEAN` ±0.08     | a like or a throw on: one gesture moves a tag by less than a tenth, ten of them by most of the clamp |
| profile.ts   | save/said/share +0.05, open +0.03, read +0.02, flip +0.01 | the smaller the gesture, the smaller the move: a flip is curiosity, a save is a decision |
| profile.ts   | dwell +0.02 / −0.03    | a card held past twice the median took; one thrown on in under a third did not — and a throw says more |
| profile.ts   | unopened −0.01         | shown on a shelf and never opened: the weakest signal, but the most frequent            |
| profile.ts   | `DWELL_FLOOR` 5        | under five timed cards the median is a coin; dwell says nothing until then              |
| profile.ts   | `RECENT_MS` 14 days    | the second week of the trace counts half; the first week is what the reader is now      |
| profile.ts   | `CLAMP` 0.6            | no tag ever more than ±0.6: a hundred likes must not make one strand the whole deck     |
| profile.ts   | `RECENT_STRAND_DAYS` 7 | a strand looked at this week is met again later, not tomorrow                           |
| deal.ts      | `RECENT_STRAND_WEIGHT` 0.5 | ...at half its weight, not none: a liking is still a liking                          |
| deal.ts      | `EXPLORER_SHARE` 0.5   | about every other day that has one of the reader's own reads — on the free plan, the morning after a week kept — that read is from a strand never met, on level alone; seeded by reader and date, so every server agrees |
| deal.ts      | fit 1.5/1.0/0.7, 0.5–3.0 | the phone's own ladder (`lib/data/pills_repository.dart`): a read below the level first, a hard ask only once the level is there |
| deal.ts      | `OWN_FREE` 2, `OWN_REWARDED` 3 | the free day from the first morning, and the morning after a week kept; the rest of a free day at random (`dealRandom`, see the root README) |
| deal.ts      | `OWN_SUNDAY` +1        | on the reader's own Sunday (their date, so their clock) one card at random becomes one of their own; Astute+, all five their own already, gets nothing more |
| deal.ts      | `localCard`, one a day  | the card about where the reader lives (docs/PLACES.md §5): city, then region, then country, never one read; it takes a slot at random, or on Astute+ the last of the reader's own |
| serve.ts     | `TRACE_DAYS` 21, `ACTIVE_DAYS` 14, `PREPARE_TOMORROW_FROM` 17 | three weeks of trace kept, two weeks of absence before a reader is left alone, tomorrow dealt from five in the afternoon |
| explore.ts   | `LIST_READERS` 3, `LIST_CARDS` 5 | a list for everybody is real readers' counts alone: a card is on it from three readers, and the list is shown from five such cards; until then it goes out empty and the phone shows Astute's picks, said to be Astute's. The phone's `Tallies.listReaders` and `listCards` (`lib/sync/tally.dart`) |
| invite.ts    | `CODE_LENGTH` 6 of `CODE_ALPHABET` (28) | a code read out or typed: no vowel, so no word, and nothing that reads as another; some 480 million codes |
| invite.ts    | `NEW_FOR_DAYS` 7       | a friend's account is new for its first week: a code is for someone arriving, not a reader of a year |
| invite.ts    | `WEEK_MS` 7 days, `WEEKS_A_YEAR` 8 | each of the two is given a week, starting where the Astute+ they hold ends; an inviter at most eight in any 365 days, and past that the friend still has theirs |

The draw itself is an exponential race (`-ln(u) / weight`), so every card
keeps a chance in proportion to its weight and no two readers with the same
profile get the same day. Nothing is a hard rank.

## Deploying it

Once, in the Firebase console, put the project on the **Blaze** plan —
functions do not run on Spark — and enable Cloud Functions, Cloud Build and
Artifact Registry when the first deploy asks.

**From GitHub** (`.github/workflows/cloud-deploy.yml`): add one repository
secret, `FIREBASE_SERVICE_ACCOUNT`, holding the JSON key of a service
account on the project (Firebase console → Project settings → Service
accounts → *Generate new private key* gives the default one, which has
enough), then run *Cloud deploy* from the Actions tab. It runs the tests
first and deploys the functions, the rules and the indexes; nothing
deploys on a push. Invita un amico wants one more, optional:
`REVENUECAT_SECRET_KEY`, a RevenueCat secret key (`sk_…`, API version V1,
from *Project settings → API keys → + New secret API key*), which each
deploy keeps in Secret Manager as it keeps `ANTHROPIC_API_KEY`. Without it
the deploy goes on, keeps a stand-in there (a function cannot be deployed
naming a secret Secret Manager has never had), and the two invitation
functions answer "not configured", so every phone hides the invitation.

Listen, the books, the news and the courses are read by Google Cloud
Text-to-Speech (`src/tts.ts`) as the functions' own service account: no
key, only the API switched on in the project, which the workflow does when
its account may (and otherwise names the console link), and a check after
the deploy reads three words and says in the summary whether Google reads.
ElevenLabs is the alternative, used only while the server switch
`audio.elevenlabs` is on: it reads with `ELEVENLABS_API_KEY`, another repository secret: the
workflow checks it by reading three characters in Listen's own voice, keeps
it in Secret Manager, and says in the run's summary what ElevenLabs made of
it (works, no credit yet, or not a key). Without it, or with a key that is
not one, a stand-in is kept in its place so the deploy goes on, and the
functions answer "not configured". Listen keeps its clips in the project's
Storage bucket: if the console's Storage page offers *Get started*, press it
once; the Storage rules (`../storage.rules`) are deployed after the rest, and
a project without Storage gets a warning, not a failed deploy.

After the functions, *Check the doors* (`src/doors.ts`) knocks on every
function a phone calls by name, as a phone with no account would, and opens
one it finds shut. Firebase lets everybody reach a callable when it makes it
and never looks again, so one made by a deploy that stopped halfway stays
shut (HTTP 403 from Google, before the function) and no later deploy says
so: `dealDay` and `search` were, from 27 September to 30 December 2026. The
run's summary lists the doors.

**From a machine** that is logged in (`firebase login`):

    npm --prefix functions run build
    firebase deploy --only functions,firestore:rules,firestore:indexes,storage

`firebase.json` at the root names the codebase, the runtime and the rules.
The first deploy of a scheduled function also creates its Cloud Scheduler
job. The workflow `cloud-check.yml` runs the tests on every push but does
not deploy.

## The scorecard

Once a day `scorecard` takes the day before yesterday — closed: the phone
files an event under the UTC day it happened, and one that was offline
sends it late — for every reader here since, adds it card by card to the
running totals in `scorecard/{shard}`, and marks the day counted in
`quality/ledger`, so a run that is retried counts nothing twice and one
that was missed is caught up within the week. Every number is a count of
reader-days (a card opened three times in a day was opened once that day),
and the first answer is counted apart from reviews.

From the totals and the reports it writes `quality/latest`:

- **flags** — `tooEasy` / `tooHard`: thirty answers or more, and the 95%
  Wilson interval of the right-rate wholly outside the band its label
  allows (easy 55–100%, medium 30–90%, hard 0–70%: wide, because a trap is
  meant to catch); `keySuspect`: on a three-option card, fewer than 15% can
  be right while one other option takes 60% of the answers; `thrown` and
  `kept`: thirty readers or more, and at least 10% throwing it down, or 20%
  keeping it (liked, saved, shared, said); `reported`, and `disputed` when
  two readers or more say it is untrue.
- **the quarantine** — three readers saying a card is untrue (wrong fact,
  wrong answer, a source that does not say it), or one when the crowd's
  answers already make the key suspect. Every function that deals, searches
  or lists reads it (at most ten minutes old) and treats those cards as
  retired. A card's `checked` date — set when a person publishes it from
  the review, or the monthly re-check finds it holds — answers every report
  made before it, so a card that was fixed or confirmed comes back.
- **cards** — the numbers per card, for cards five readers have met.

Readers' notes go to `quality/notes`, which no phone may read and the tools
never see: they are for the person fixing cards, in the Firebase console.
`cardStats` serves `quality/latest`, and `tool/quality/stats.py` prints it
for a person. The thresholds are constants at the top of `scorecard.ts`.

## What it costs

Per active reader per day, roughly: three reads to build the profile plus
one per day of trace (about 15), one day written, one shelf written, and a
function invocation or two. At ten thousand daily readers that is well
inside the free quota for invocations and a few dollars a month for
Firestore; at a hundred thousand, a few hundred. Nothing here reads the
whole reader base except the hourly `presence` query, which is one query.

docs/COSTS.md has every path that spends, who can make it spend, what holds
it and the worst one person could cost in a day.

The AI (the morning's news, the questions about a card, the coach's notes)
has one budget for all of it, the knobs `ai.dayCents` and `ai.monthCents`
(src/knobs.ts, from the remote document; `src/limits.ts` holds $1 a day and
$15 a month without one), the least that keeps it working on Claude Haiku.
Every call holds back the most it could cost before it is made and is counted
after, in `ai/spend-{month}` and `ai/spend-{day}`; once the day is spent the
answers are "back tomorrow", once the month is spent "not available right
now", and the news keeps the paper it has. Each plan the server gives a
reader (src/plan.ts) has so many questions a day, and every network address
so many for all its accounts together (src/meter.ts).

Listen is held the same way in characters, which is how ElevenLabs charges
($0.08 a thousand on Eleven v4): `listen.monthChars` (250,000, under the
Creator plan's 275,000) and `listen.dayChars` (25,000), counted in
`listenSpend/{month}` and `listenSpend/{day}`. A card's two clips are held
together, both or neither. A clip is made once for everybody, so what is
spent is new cards, not readers: about 390 characters a card, the whole live
bank about 2.1 million. One reader hears the plan's cards a day (5 on a
trial, 15 on Astute+), and one network address has 30,000 characters of new
audio a day, with the books.

## What it does not do yet

- **Learn from everyone.** The profile is the reader's own doing. "Readers
  who kept this also kept that" needs co-occurrence over every reader's
  kept cards, which is a nightly aggregation into a `cokept/{card}`
  collection and a term in `ownCards`' weight. The trace and the totals
  already hold everything it needs; it is worth building once there are a
  few thousand readers to learn from.
- **Verify Astute+ for the deal.** The calls that spend money ask RevenueCat
  (src/plan.ts), but the dealer still reads the plan from the presence: a
  phone that lied would get four more of its own cards, which cost nothing.
