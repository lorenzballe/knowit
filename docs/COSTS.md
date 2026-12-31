# What costs money, and what holds it

Astute spends money in three places: Claude (the answers in Go deeper, the
weekly coach, the morning's news), the voice (Listen, the books, the news
and the courses read aloud: Google Cloud Text-to-Speech, or ElevenLabs with
the server switch `audio.elevenlabs` on), and Google Cloud (Firestore, Cloud
Functions, Storage). This page lists
every path that spends, who can make it spend, what holds it, and the worst
one person could cost in a day; then how to change the numbers.

The short of it:

- **Every paid call is held to the plan the server knows**, not the plan the
  phone says (`functions/src/plan.ts`). The phone writes `presence.plus` and
  can write anything there; the server now asks RevenueCat.
- **Every paid call is counted per account and per network address, per
  day** (`functions/src/meter.ts`), and the network address is kept only as
  a salted hash (`functions/src/address.ts`).
- **The day's and the month's spending have hard ceilings** that nothing
  passes (`budget.ts`, `listen.ts`, `books.ts`), and when the AI's day is
  spent the phone says the answers are back tomorrow.
- **All of these numbers are knobs** in the remote document, so they change
  without a release or a deploy (`functions/src/knobs.ts`, docs/REMOTE.md).
- **App Check** is in the app from build 6, and the server asks for it once
  `appCheck.enforce` is switched on, after the consoles below.

Prices used here, as the code has them: Claude Haiku 5.5 is $0.10 a million
tokens read and $0.50 a million written (`budget.ts`); Google Cloud
Text-to-Speech, the voice (`tts.ts`), reads Chirp 3: HD's first million
characters of a month free and $30 a million after (Neural2 a million free,
then $16; Standard four million free, then $4), and the three months of the
voice together (950,000) stay inside the free million (`limits.ts`);
ElevenLabs, with `audio.elevenlabs` on, is about $0.08 a thousand characters
on Eleven v4 (Listen) and $0.04 on Eleven v4 Turbo (books), within the plan
bought. Firestore's free quota is
50,000 reads, 20,000 writes and 20,000 deletes a day; past it, cents per
100,000 operations ([the price page](https://cloud.google.com/firestore/pricing)).

## The plans, as the server tells them apart

| Plan | Who | What it gets |
|---|---|---|
| free | the phone says nothing is held | no answers by Claude; one card a day heard (by design); the first part of any book and the week's book, 12 parts a day |
| trial | RevenueCat says the store's free trial or a week given (a friend's week, a promotional grant); or the phone says Astute+ and RevenueCat holds nothing, which is the gift, a reviewer's code, a developer's build or a phone that lies | 10 questions a day; the day's five heard; 24 parts a day |
| plus | RevenueCat says Astute+ bought | 30 questions a day; 15 cards heard; 60 parts a day |

A phone that says Astute+ with nothing RevenueCat can show gets a window of
fourteen days, the longest gift the server covers, and one day of grace
**once**, from the first time the server sees it (`readers/{uid}/plan/gift`); after that it is the free plan, whatever
the phone goes on saying. RevenueCat's answer is kept with the account
(`readers/{uid}/plan/store`) for six hours while Astute+ is held and for a
minute while it is not, so a purchase is heard of on the next ask. When
RevenueCat does not answer, the last answer stands; with none, that one call
is a trial's. Without RevenueCat's key (the deploy's stand-in), the phone's
word is taken, as before.

## Every path that spends

| Path | Who can make it spend | Model and caps | Held by | Worst one person, one day |
|---|---|---|---|---|
| **Go deeper's answers** (`askCard`): the card said simply, its two sides, an example, a new case to answer (`quiz`), the reader's reasoning looked at (`take`), a question (`ask`) | a signed-in account the server gives a trial or Astute+ | `claude-haiku-5-5`, thinking off, effort low, `max_tokens` 800, the reader's words cut to 600 characters, the card's words from the bank only; at most $0.0006 a call | the answers alike for everybody (simply, sides, example, new case) asked once per card and language and kept (`askCache`); 10 a day on a trial, 30 on Astute+, 100 a day for every account on one address; everybody's day and month in dollars | one account: 10 × $0.0006 = **$0.006** (trial) or $0.018 (plus). Many accounts in one place: **$0.06** (the address's 100). Everybody together: the day's budget, **$1** |
| **The coach's note** (`coachWeek`) | the same | the same model, `max_tokens` 600, numbers and short names only; at most $0.0004 | one note per reader, week and language, kept; counted with the questions of the day | inside the questions' numbers above |
| **The morning's news** (`newsMorning`) | nobody: the server, from 06:00 in Rome | the same model; pick at effort medium with 1,500 tokens, write at low with 2,400, check at low with 3,000; three runs a day at most | the paper made once a day, and added to while it has fewer stories than `news.least`; the AI's day and month | four to nine cents a run (8.8 on 31 December 2026); never past the day's budget |
| **The latest news, read** (`newsToday`) | anyone, signed in or not | no AI: Firestore, up to 7 reads | kept in each instance's memory for a minute | a few reads a minute, whatever is asked |
| **Listen** (`listenCard`) | a signed-in account; the free plan one card a day, a trial five, Astute+ fifteen | ElevenLabs Eleven v4, the bank's own words only (390 characters a card on average, 867 at most); nothing a phone sends is read | every clip made once for everybody and kept by the hash of its words (`listen/{hash}` in Storage); the plan's cards a day; 30,000 new characters a day for one address (Listen and books together); 25,000 a day and 250,000 a month for everybody | one account: its plan's cards, if never made: **about $0.35** (trial). One address: 30,000 characters, **about $2.40**. Everybody: 25,000 characters, $2 |
| **Listen ahead** (`listenAhead`) | nobody: the server, twice a day | the same | a quarter of the day's characters a run; the plan each listener had when they last listened | at most 12,500 characters a day, inside the day's 25,000 |
| **Books read aloud** (`bookClip`) | a signed-in account; the first part of any book and the week's free books for everybody, the rest on a trial or Astute+ | ElevenLabs Eleven v4 Turbo, the summary the bank names only (a part at most 6,000 characters, a book about 13,500) | every part made once for everybody (`books/{hash}`), never two readers paying for the same part at once; 12, 24 or 60 parts a day by plan; the address's 30,000 new characters; 120,000 a month for everybody, and a book begun only when all of it fits | one address: 30,000 characters, **about $1.20**. Everybody: the month's 120,000, about $4.80 |
| **Invita un amico** (`inviteState`, `redeemInvite`) | off on the phones (`invite`: false, Challenge a friend instead); the functions still answer a direct call | RevenueCat's REST API, which costs nothing; a week of Astute+ each, given as a promotional entitlement | a new account, one code, at most eight weeks a year for an inviter; a week given is a trial's caps here | no money directly; the trial's caps for a week per new account |
| **The day dealt** (`dealDay`) | a signed-in account | Firestore: one read for a day already dealt; about 23 reads and two writes for a new one | the dates near today only; a day dealt again on request (`force`, which the phone never sends) three times a day | a few dozen reads |
| **Every reader's next day** (`nightly`, hourly) | nobody: the server, for every reader seen in two weeks | Firestore: two reads an hour for a reader with nothing to deal, the reader's two dozen only when there is | reads a reader only for a missing day or a day-old shelf | about 120 reads a reader a day, where it was about 600 |
| **Search** (`search`) | a signed-in account | the bank in memory, one read | the query cut to 80 characters | one read a call |
| **The day's games** (`playDaily`) | a signed-in account | Firestore: a mark and a count, a transaction | counted once per game per day per account | a few reads and writes |
| **What everybody says** (`sayDaily`: a claim to stand on, a number to guess, the week's question) | a signed-in account | Firestore: one count and the reader's own mark, a transaction | only what the published document asks for that day; each thing counted once per account, a claim movable | two reads and two writes an answer; a card looked at reads its counts again every `daily.live` seconds, one read each |
| **The first run's steps** (`countStep`) | anyone, no account | Firestore: one write | 60 steps an hour for one address, in memory (a phone sends five in its life) | a few dozen writes an hour per address |
| **The scorecard** (`cardStats`) | anyone | one read | kept in memory for ten minutes | one read per ten minutes |
| **What the phones read and write directly** | a signed-in account, under `firestore.rules`: the backup, the trace, Explore, the counts of what readers keep, the day's games | Firestore reads and writes, one each | the rules: one's own documents, counts that move by one | not held by the server: see *What is still open* |
| **The clips, downloaded** | anyone with a clip's address | Storage download traffic, by the gigabyte | an address only comes from a call above | not held: see *What is still open* |

Before this build, a phone that wrote `plus: true` into its own presence
was Astute+ to every paid call, and accounts cost nothing to make: 20
questions an account, as many accounts as a script could make, until the
day's dollar was gone and the answers stopped for every real reader; and
fifteen cards and every book's every part an account, until the month's
characters were gone.

## The breaker

What all the AI may spend is `ai.dayCents` a day and `ai.monthCents` a month
(US cents, $1 and $15 as built). Every call holds back the most it could cost
before it is made (its prompt counted at a token every two characters, and
every token it may write) and is counted after from what the API says it
used (`ai/spend-{day}` and `ai/spend-{month}` in Firestore, with the tokens
and the calls by what asked). Past the day, Go deeper and the coach say
**"The answers are paused for today. They're back tomorrow."**, the parts the
card has written keep showing, and the answers already kept are still given;
past the month, **"Not available right now. Please try again later."** The
news keeps the paper it has.

Listen has the same in characters (`listen.dayChars`, `listen.monthChars`,
counted in `listenSpend/`), and the books their month (`books.monthChars`,
`bookSpend/`), and the news and the courses theirs (`voice.monthChars`,
`voiceSpend/`), together inside Google's free million characters a month, so
the voice costs nothing until a knob is raised. Past the day, the player says **"That's all the listening for
today: more tomorrow."**; past the month, that listening is not available
right now. What was made before still plays.

Setting `ai.dayCents` to 0 switches every answer by Claude off at once, for
everybody, until it is set back.

## Per account, per address

Each plan's numbers are counted with the account, `readers/{uid}/meter/{day}`,
in a transaction, so calls side by side never take more than the allowance.
They go with the account, and are cleared after three days.

The same calls are counted for the network address they came from,
`addresses/{hash}`: so many questions a day (`ai.perAddressDay`) and so many
characters of new audio (`audio.perAddressDayChars`) for every account in one
place together. An account costs nothing to make; an address does.

- **Which address.** Google's front end adds the address it saw at the end
  of `X-Forwarded-For`, after anything the caller wrote there, so the last
  entry is the one to trust (a caller can only add entries in front of it).
  An IPv6 address is taken by its first half, the /64 one phone holds.
- **What is kept.** Never the address: an HMAC of it with the day (or the
  month), under a random salt only the server holds
  (`secrets/address-{month}`, closed to every phone by the rules' last
  match). The salt is new each month and deleted after the next, so last
  month's hashes can never be matched to an address again, by anyone. An
  address's counts hold a number and the day, nothing else, and are deleted
  after two days.
- **Shared addresses.** A home or an office shares one address, and on a
  phone network an IPv4 address can be shared by many strangers. The
  numbers are set well above what a household reads (100 questions a day,
  where an account on Astute+ has 30). If readers who share nothing are ever
  turned away together, raise the number, or set it to its top to switch it
  off; the per-account and the daily limits still hold.
- **The privacy policy** says all this (`site/privacy.html`: the assistant,
  listening, the gift, the first run's steps, and how long).

The first run's steps (`countStep`) are sent with no account at all: one
address may send 60 an hour, counted in the instance's memory under a hash
with a salt that never leaves it, and nothing of it is written down.

## The gift

The new reader's gift lives on the phone: Astute+ for `trial.giftDays` days
(seven since 28 December 2026, fourteen before), with nothing bought, its
first day and its length kept in the account's backup, and the phone
remembering that it gave one (`giftGiven`, kept through a sign-out). With
`trial.firstDay` it goes, on the first day, to every reader who says no to
the trial; with `trial.reverse` alone, to some of them. What that means,
until this build:

- the server could not tell the gift from Astute+ bought, nor either from a
  phone that only says so;
- reinstalling the app, or a new phone, or clearing the app's data, gave a
  new anonymous account and a new gift, and nothing on the server stopped it.

The cheapest sound fix, now in place: the server opens a gift's window
itself, once per account, the first time it sees that account use a paid
call while holding nothing (`readers/{uid}/plan/gift`), for fifteen days, and
counts it for the address it was first seen from, that month
(`giftAddresses/{hash}`). Past `gift.perAddressMonth` windows from one
address in a month (30 since 28 December 2026, `remote/app.json`: nearly
every new reader is given the days now, and a school, an office or a phone
operator is one address; 5 where the document says nothing), a new account
there gets no window: its answers and its audio are the free plan's, and Go
deeper says "With Astute+". Deleting the account takes its window with it, as
privacy requires, but not the address's count, so starting again is counted
against the address like any new account. The phone keeps its gift as it
always did (a gift given is never taken back), and nothing it holds that
costs nothing changes.

What it does not do. A phone's own id is lost with the app on a reinstall,
so a limit "per phone" that the phone sends would add nothing to `giftGiven`;
someone who reinstalls from a new network each fortnight still gets a gift
each time, at a trial's caps, under a cent a day of answers. The sound next
step is the
platforms' own memory of a device across reinstalls: Apple's DeviceCheck
bits and Google's Play Integrity device recall, both behind App Check's
attestation, worth building once the gift is worth that much to someone.

## Audio is made once, and only the bank is read

Every clip is named by the hash of its words and of how they are read (the
voice, the model, the format, the settings), kept in Storage and indexed in
Firestore (`listen/`, `bookClips/`); a clip already made is given to anyone
at no cost, and a new voice or model would make every clip again, which the
tests hold. A phone sends only a card's id or a book's id and a part: the
words come from the bank and from the summaries the bank names by hash, so
no call can make ElevenLabs read anything else. Two readers asking for the
same new part at once pay for it once (`bookClips/{hash}.making`). What a
reader can make new is held by their plan's cards or parts a day, their
address's new characters, and everybody's day and month.

What a book costs to hear: each part of a summary is one ElevenLabs clip,
made the first time any reader asks for it and served from Storage to
everyone after. A summary is about 2,000 to 2,500 words, some 13,000 to
15,000 characters, so the 36 summaries come to roughly half a million
characters once, about one month of a Creator plan, and nothing per
listen after that. On-device text-to-speech would cost nothing but sounds
far below a premium audiobook; the one-time clip is the cheapest voice
worth paying for. Speed and the sleep timer are the phone's, at no cost.

## App Check

From build 6 the app starts App Check when Firebase starts (`lib/cloud.dart`):
Play Integrity on Android, DeviceCheck on the iPhone (which needs no new
capability in the build), the debug provider in a debug build. Every call
then carries a token saying it comes from this app on a real phone.

The server asks for it only once `appCheck.enforce` is on: then Go deeper,
the coach, Listen, the books read aloud and the invitation refuse a call
without a valid token ("This copy of the app could not be checked."). Until
then nothing changes, and every one of those calls says in its log line
whether a token came (`appCheck: vouched` or `none`), so the share of calls
that would be refused can be read in the logs before switching it on.

Switch it on only when:

1. the consoles are set up (the owner's steps, in the report);
2. build 6 or later is what nearly every reader uses: a build before 6 sends
   no token, and its paid calls would be refused (the gate's `suggestBuild`
   and then `minBuild`, docs/REMOTE.md, bring readers up);
3. the logs show `appCheck: vouched` on nearly every paid call.

Then `"flags": {"appCheck.enforce": true}` in `remote/app.json`. Setting it
back to `false` undoes it within ten minutes. The web preview has no Firebase
and calls nothing, so it is not affected. Firestore and Storage can enforce
App Check too, in the console; that is a later step, once every phone sends
it and the site's list for the iPhone (which writes to Firestore from a
browser) has a reCAPTCHA key of its own.

## The numbers, and how to change them

All of them are in docs/REMOTE.md (the server's own numbers), declared with
their defaults and ranges in `tool/remote/parts/server_knobs.json` and
`functions/src/knobs.ts`:

| Knob | As built | Protects |
|---|---|---|
| `ai.dayCents` | 100 | the AI's day, for everybody (the breaker) |
| `ai.monthCents` | 1500 | the AI's month |
| `ai.trialPerDay` | 10 | one account on a trial |
| `ai.plusPerDay` | 30 | one account on Astute+ |
| `ai.perAddressDay` | 100 | every account on one address |
| `listen.dayChars` | 25000 | Listen's day, for everybody |
| `listen.monthChars` | 300000 | Listen's month, inside Google's free million with the two below |
| `listen.trialCardsPerDay` | 5 | one account on a trial |
| `listen.plusCardsPerDay` | 15 | one account on Astute+ |
| `books.monthChars` | 300000 | the books' month |
| `books.freePartsPerDay` | 12 | one account on the free plan |
| `books.trialPartsPerDay` | 24 | one account on a trial |
| `books.plusPartsPerDay` | 60 | one account on Astute+ |
| `news.least` | 5 | stories in the morning's paper under which the next hours' runs add to it, three runs a day in all; 1, only a paper with none is tried again |
| `news.photos` | the table in newsPicture.ts | the photographs of the news by subject, for a story without one of its own; they cost nothing: the table's are kept, others Wikipedia is asked for |
| `voice.monthChars` | 350000 | the news' and the courses' month read aloud (voice.ts) |
| `voice.freePerDay` | 5 | clips of the news and the courses for one account on the free plan, or one the server cannot tell |
| `voice.trialPerDay` | 30 | the same on a trial |
| `voice.plusPerDay` | 60 | the same on Astute+ |
| `audio.perAddressDayChars` | 30000 | new audio for every account on one address |
| `gift.perAddressMonth` | 5 (30 set in `remote/app.json`) | gift windows from one address in a month |
| `deal.serverTaste` | 12 | no money: how far a reader's taste moves the cards dealt (docs/REMOTE.md) |
| `deal.serverBest` | 12 | no money: how many times more one of the best cards is dealt (docs/REMOTE.md) |
| `deal.serverGood` | 6 | no money: the same for a good card |
| `deal.serverDrawn` | 3 | no money: the same again when the card is a drawing |
| `deal.serverLoved` | 1 | no money: how many loved cards a day holds (docs/REMOTE.md) |
| `deal.serverPace` | 10 | no money: over how many days the last good cards are spread |
| `deal.serverAway` | 3 | no money: after how many days away the next day is an easier one |
| `deal.serverVariety` | 100 | no money: how far a card like the day's others waits, in percent |
| `deal.serverTrialEvery` | 4 | no money: one day in how many has a card for readers to judge |
| `deal.serverGoodFirst` | on | no money: a good card always comes before one nobody has judged |
| `audio.elevenlabs` | off | the voice: off, Google Cloud Text-to-Speech (no key); on, ElevenLabs with its key and plan |
| `appCheck.enforce` | off | the paid calls ask for App Check |

To change one, put it in `remote/app.json` (the app's own tunables sit beside
it), then run `python3 tool/remote/bundle.py`, `python3 tool/remote/check.py`
and `python3 tool/remote/bundle.py --check`; once that reaches `main`, the
site publishes it and the server takes it within ten minutes, with no deploy.
For example, three dollars a day and a smaller trial:

    "tunables": {"review.streakDays": 3, "ai.dayCents": 300, "ai.trialPerDay": 6}

A number out of its range is refused by the checker, and if one reached the
server anyway it would keep its own value.

## Where to look

In the Firebase console's Firestore:

- `ai/spend-{yyyy-mm-dd}` and `ai/spend-{yyyy-mm}`: what the AI spent, in
  dollars, the tokens, the calls by what asked, and the calls refused;
- `listenSpend/` and `bookSpend/`: the characters read aloud;
- `ai/{yyyy-mm-dd}`: everybody's questions that day;
- the logs of the functions (`asked`, `coached`, `listened`, `book heard`,
  with the plan and `appCheck`; `ask refused` with the allowance spent; `plan`
  with why a plan is what it is).

## What is still open

- **What a script reads and writes in Firestore directly**, with an
  anonymous account: the rules hold it to the documents it may touch, not to
  how often. The cure is App Check enforced on Firestore, once every phone
  sends it; until then, the budget alerts.
- **The clips' downloads.** A clip's address plays for anyone who has it,
  as often as they like, and Storage bills the traffic. Clips are 128 kbps
  MP3: 64 kbps would halve it at a quality a single voice barely loses, but
  every clip would be made again; worth deciding before Listen and the books
  are switched on, when there are few clips to remake.
- **Anonymous accounts** cost nothing to make, and Firebase's own limits on
  making them are the only ones; everything above is held per account and
  per address for that reason.
- **The site's list for the iPhone** takes an address from anyone, one
  document at a time: a few cents for a million.
- **The morning's news** picks its stories at effort medium, where the rule
  for the app's AI is low; it is not a reader's to trigger, and it is about
  three cents a morning.
- **Google Cloud budgets only warn.** They do not stop spending; the
  ceilings above are what stop it.
