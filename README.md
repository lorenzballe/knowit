# Astute

Five AI-written "pills" a day — bite-size facts across science, history, psychology,
economics, tech, weird facts, the human body, philosophy, pop culture, nature and
language — each with a **Bar move** line (the reason to bring it up) and a source.
Swipe sideways to move to the next pill, tap to flip and reveal the answer.

Today is the full-bleed treatment from the original mockups — dark chrome, the
card filling the screen. Saved and Profile keep the light editorial chrome.
Type is Fraunces over Figtree, both bundled with the app rather than fetched
from Google at runtime.

## The site, and the live preview

Every push to `main` builds and publishes **https://astutetheapp.com** from
GitHub Pages (`.github/workflows/deploy.yml`):

- `/` is the landing page, designed in Claude Design and written out as
  plain HTML in `site/index.html`, on classes rather than inline styles,
  with its sections laid out in `site/assets/landing.css`: the first screen
  with its phone — an iPhone drawn in CSS, island, status bar and titanium,
  with the app's Today screen laid out in the app's own points rather than
  pictured — and four hard cards from the bank around it, today's question,
  the day's row, the two cream sheets laid on the night paper (calibration,
  the science), the cards that flip, Explore and Your journey, the subjects
  going by both ways, the app's screens in a row, the widgets, the plans,
  the questions and the last word. `site/assets/main.js` adds what moves: the
  menu, the nav that floats and frosts and its progress line in the three
  lights' colours, things that come into view as they are reached, numbers
  that count up, a light that follows the pointer across a card, the phone
  that turns towards the pointer and faces whoever reaches for it, five hard
  cards on it that play as in the app (an answer, how sure, the card turned
  over with the answer arriving word by word, and after the fifth how sure
  against how right), the first of them playing itself once for anyone who
  has not touched it, the cards around it that turn over under the pointer,
  the rows that scroll with their dots, the calibration chart you can drag,
  the cards that flip, the plan picker and the questions. Today's question
  is shown live from `/widget/days.json`, the file the widget reads, with
  the edition in the first screen's kicker and the time to the next one. It
  presents Astute on Google Play and on the App Store, each with the store's
  own badge. The Play listing is live; the App Store's is made but not live
  yet, so until `APP_STORE_OPEN` in `tool/site/chrome.py` says it is (one
  line to change at launch) Apple's badge is marked "Coming soon" and leads
  to the list for the iPhone (below), every line that says where the app is
  says "Free on Android · coming to iPhone", and no button anywhere leads to
  the store's empty page. An Android phone's Download goes to Google Play, a
  computer's to a code to scan with the phone, and an iPhone's, like the
  code, to `/get`: from there an Android phone goes on to Google Play, and an
  iPhone, until the listing is live, stays on a page that says the app is on
  its way and offers the two things to do meanwhile: leave an email to be
  told the day it is there, or play Today's challenge in the browser
  (`/sfida`). The first screen offers the same two to anyone not on Android.
  On a phone, once the first screen is behind, a slim bar at the thumb holds
  the prices, the questions and the store (on an iPhone, the list), and goes
  as the last word comes up; the twenty subjects' names, which only said
  again what the rows above them had shown, are left to screen readers
  there. Every page has its own title and description, and Open Graph tags
  for a shared link. It reads fully without JavaScript, and without motion
  for anyone who has asked their system for less. The phone pictures in
  `site/assets/` are taken by `tool/site_shots.dart`, the app on an iPhone
  16 Pro at night in English with cards from the bank, and made WebP at
  840×1826 by `tool/site/shots.py`; the Italian pages' are the same app
  speaking Italian (`LANG_SHOT=it`), in `site/assets/it/`. Nothing on them
  is made up about other readers.
- **In Italian too.** The landing page and `/get` have Italian twins, `/it/`
  and `/it/get`, written by `tool/site/i18n.py` from the English pages and
  `tool/site/lang/it.json`, every run of the English page's text said in
  Italian by hand, in the app's own words (`lib/l10n/app_it.arb`): Oggi,
  Esplora, la sfida di oggi. The deploy stops if a twin is not what the
  script writes, if a line of an English page has no Italian, or if the
  table says a line no page shows any more. The other pages (the legal
  pages, the 404, `/sfida`, `/invito`, a friend's card under `/c/`, the
  card pages under `/q/`) hold both languages and show one. A few lines at
  the top of every page choose, before anything is drawn: the language
  picked with the switch in the nav (EN/IT), kept on the device under
  `astute.lang`, or else the browser's (`navigator.language`), or else
  English; `?lang=en` is the switch's own link. The twins name each other to
  search engines (`hreflang`, English for everyone else). A card's own
  words stay in English, as the app deals them, marked so. Another
  language is a table beside `it.json`, its column in the chrome's and the
  scripts' words, and its code in `chrome.LANGS` (`tool/site/README.md`).
- **The list for the iPhone.** `/get#notify`, where every Apple badge leads
  while the listing is not live, takes an email to be told, once, the day
  Astute is on the App Store. `site/assets/notify.js` writes it straight into
  Firestore through its REST API, with the site's own web config
  (`keys.js`, as the account page), as a new document of `waitlist`: the
  address, the page's language and the server's time, nothing else.
  `firestore.rules` let anyone create one such document under a fresh
  random id, well formed (an address's shape, at most 254 characters, a
  two-letter language, the time the server stamps), and nobody read, change
  or delete one; `tool/rules/rules.test.mjs` holds them to it. The privacy
  policy (`/privacy#iphone-list`) says what is kept, why, and how to come
  off it: the owner reads the list in the Firebase console, sends the one
  email the day the app is there, and deletes the list. Without JavaScript
  the form is an email link.
- **A page for every card**, `/q/<id>`, written by `tool/cards/card_pages.py`
  when the site is put together, for every card the app deals (books in
  pills, which Astute+ gives whole, and the cards kept from a family setting
  have none): the question as its title, the short answer and the why, the
  source linked, the drawn card to play in place, four more to read next
  (its strand's, its kind's, its subject's), and "Five like this every
  morning" over the stores. Each says its
  question and answer to search engines as Google documents them
  (`FAQPage`; `QAPage` is for questions readers answer), is about 10 kB, and
  is listed in the sitemap: `sitemap.xml` is an index of files of at most
  50,000 addresses each, written from the bank at the same time.
  `robots.txt` points to it and keeps the bare drawn pages
  (`/cards/pages/`) and the web preview (`/app/`) out of searches.
- **What the site measures**: the pages read and the store buttons pressed,
  `$pageview` and `store clicked` (`store`, `page`, `ref`), into the same
  PostHog project as the app, from `site/assets/main.js`. Nothing is kept on
  the device: persistence is in memory, so there is no cookie and no
  storage, and every page is a new anonymous visitor; no autocapture, no
  replay, no flags or remote settings. A browser sending Do Not Track or
  Global Privacy Control does not even fetch the library. posthog-js is the
  slim build, vendored at a pinned version under `site/assets/vendor/`
  (Apache-2.0 and MIT, its source-map comment dropped), so the site talks to
  no PostHog host but `eu.i.posthog.com`. The app's share links carry
  `?ref=share_day`, `share_card` or `share_record`: the ref goes on every
  event, on the links to the site's other pages, so a visit keeps it, and
  onto the store links as their campaign — `ct` on the App Store's, the
  page's name when there is no ref, and the install referrer on Google
  Play's, once there are any. Apple counts a `ct` only beside the account's
  provider token, `APP_STORE_PROVIDER_TOKEN` in `tool/site/chrome.py`, which
  is empty until the owner sets it; the comment there says where it is. The
  web app under `/app/` has its own PostHog, below, and none of this.
- `/sfida` is Today's challenge in the browser (`/it/sfida` in Italian),
  written by `tool/cards/sfida_page.py` when the site is put together: a
  friend sent
  "Challenge a friend" from the app opens `sfida?d=2026-11-27&s=4` — the day
  the five were dealt and how many the reader got right, nothing else — and
  plays the same five in the browser, one at a time, each in its subject's
  colour, then sees "You 3 · Your friend 4" with every answer, the right one
  and its why, and "Five new ones tomorrow" over the stores as they stand.
  It reads `five/` as the landing page does, and judges each answer from the
  card's file there, which says what the app judges by: a pick's right
  option, and for a share every guess on the track the card counts right. A
  link without a score is the five alone; a day the site no longer has falls
  back to today's and says so. The app does not claim the address, so a
  friend with the app installed plays on the page too, where the two scores
  are.
- `/invito` is where a friend lands from "Invita un amico", written by
  `tool/site/invito_page.py` when the site is put together: the link,
  `invito?c=K7MQ2P`, carries the reader's code and nothing else. The page
  says, in Italian or in English as the browser asks, what the friend gets
  (a week of Astute+, theirs and the inviter's, once the first day is read)
  and how: get the app, then open the link again from the message, where the
  phone hands it to the app, or type the code in Profile under "Have a
  code?". It shows the code with a button to copy it, and on Android one
  more that opens the app on the code, or Google Play when it is not there.
  The code leaves the address before anything is counted. Unlike `/sfida`,
  the app claims this address (`site/.well-known/`, the manifest), so a
  friend who has the app opens it there.
- `/privacy`, `/terms` and `/support` — the pages the stores ask for — share
  its nav, footer and `site/assets/site.css`: night paper, cream ink,
  Fraunces and Figtree served from the site itself, and on a wide screen a
  rail of the page's sections beside it. The nav and the footer are written
  once, in `tool/site/chrome.py`, and stamped onto every page between the
  markers each page carries; the deploy stops if a page has drifted. Astute
  is published by TheBaleCompany, and every page says so.
- `robots.txt`, `manifest.webmanifest` (which names both store listings,
  the Play one ahead of its day) and `assets/og.png`, the picture a shared
  link shows.
- `/app/` is the app, built for the web: the live preview.
- `/cards/cards.json` is the card bank the app refreshes from, and
  `/widget/days.json` the day's cards the iPhone widgets fall back on, with
  the question of the day beside it. Both stay at the paths the app reads,
  and the old
  `lorenzballe.github.io/knowit/` addresses redirect to the domain.

The domain is set in the repository's Settings → Pages → Custom domain, and
at the registrar with four `A` records for `@` — 185.199.108.153,
185.199.109.153, 185.199.110.153 and 185.199.111.153 — and a `CNAME` for
`www` to `lorenzballe.github.io`. HTTPS is enforced there once GitHub has
issued the certificate.

## The mark

The icon is the A with the two cards behind it, in two versions — cream ground
and near-black. The mark carries its own background rather than being a
transparent glyph, so which one is shown matters: the light one on a dark
screen is a pale tile. `BrandMark` picks from the theme, and the web favicon
swaps on `prefers-color-scheme`.

A home-screen icon does not follow the phone's theme on either platform, so the
launcher icon is the light one everywhere. `tool/icons/` holds the supplied
artwork and the script that resizes it to all 25 sizes.

## Running locally

```sh
flutter pub get
flutter run -d chrome   # web
flutter run              # any connected device/simulator
```

## Motion

Three pieces in `widgets/motion.dart`, used everywhere something appears:
`RiseIn` (fade and lift, with a staggered constructor for lists), `CountUp`
(a number climbs rather than landing) and `PopIn` (an overshoot for the
instant something lands — a verdict, a finished day).

Their delays are intervals inside one animation controller, not
`Future.delayed`. A pending timer outlives a disposed widget and hangs
`pumpAndSettle`, and anything that only works outside tests is a thing nobody
can check — so there is a test that asserts the entrances settle and leave
nothing running.

All of it defers to the reduce-motion setting: whoever asked for less gets
the finished state.

One move is the shell's: the profile's Today tile opens Today out of itself
(`widgets/tab_zoom.dart`). Today is two tabs from the profile, so a slide
would drag Explore across the screen, and the cut it replaced read as the app
jumping. The profile is pictured for half a second while the tile grows into
the screen with Today inside it, its contents gone before Today's arrive, and
the bar's light travels to Today with it. With less motion asked for it is a
dissolve of a fifth of a second, which moves nothing; tapping another tab
lands it at once.

The long pages reached from the others (Your journey, Tune your mix, a
subject's home, an area, a path, a news story) keep their way back as
Instagram keeps its own (`widgets/quick_return.dart`). It is part of the
page: going down, it goes up and away with the page, point for point, with
the small line beside it where there is one, and the page is all content;
going back up even a little, it comes straight back over the page, softly;
at the top it stands where it always stood, with nothing behind it. What has
to stay, Save at the foot of Tune your mix and a path's way on, stays. With
less motion asked for nothing slides: it fades out where it stands and back
in. With a screen reader on it stays put. It reads only the page's own
scrolling and takes no touch, so the swipe back from the edge of the screen
works whatever it is doing; and it is never laid inside the list, where
Apple's own glass button, a native view on iOS 26, is drawn away from its
place. Out of sight it waits in its own place, unseen: iOS lays that button
out in the safe area of wherever it is put on the screen, and put back under
the status bar it is drawn a status bar lower.

Every one of those pages runs on under the status bar, as Explore does, and
has one top edge (`widgets/top_edge.dart`), the scroll edge of iOS 26: what
passes under it is blurred, most at the top of the screen and less and less
further down, under the page's own colour, nearly whole at the top and gone
at the foot. The page goes soft and dissolves rather than being cut by a
line, and it is never a band of colour: the page always shows through. At
rest the edge is the status bar's room; when the way back comes back it
grows down with it, past its foot, strong enough behind it that the way back
and the words beside it are read on the page, and back up when it goes. The
blur is a handful of thin slices sharing one picture of the page, so it is
one backdrop for the whole edge. The screens whose bar stays where it is
(the archive, the shelves, the week, the path, the notes, how the cards are
written, the skills, the topics, a card's page, a game's page, a book, the
library, a founder) let what scrolls up dissolve the same way as it comes to
the bar, and the profile runs on under the status bar as Explore does.

## One palette

The app used to paint Today dark and the other tabs on paper, which meant it
changed skin between tabs — the sort of thing that reads as unfinished.

There is now a single semantic `Palette` (a `ThemeExtension`) with light and
dark values, named for the job each colour does rather than what it looks
like: `surface`, `surfaceRaised`, `ink` / `inkMuted` / `inkFaint`, `line`,
`inverse` / `onInverse`. Every screen reads from it through `context.p`, and
the only raw colours left outside `theme.dart` are on a pill card, which is
the same lime whichever ground it sits on.

Light, dark or system is one choice, made once, under **Appearance** in the
profile. It is stored, it is read above `MaterialApp` so the whole tree
repaints at once, and the status bar follows it.

## Screens

**Free** — first run (the welcome, three scenes that say what Astute is —
five real cards a day from twenty subjects, how sure against how often
right, the source every card names — in one of three looks the developer
tools try, the deck of five real cards as it ships, with Start reading the
one way on; then the one question, up to three subjects the reader loves,
which can be skipped and is changed later in Profile, under Your topics;
Your mix is no longer asked there, and waits in Profile's fine-tuning),
Today with
the card stack and, once the five are done, the shelf, Explore (shelves of
cards nobody dealt you, with a search over the whole pool), Saved with its
empty state, Profile (the Astute score with the way into the journey under
it, the week that goes back to Today's five, appearance, topics, where you
want to see more clearly, how well you know yourself, daily nudge), the
come-back screen after a lapsed streak, and the disclosure page on how pills
are written.

**The welcome** (`lib/screens/intro_screen.dart`, its pictures in
`intro_scenes.dart`) is three scenes, each one thing Astute is, over the
subjects' colours drifting on black: five cards a day from twenty subjects,
every card a question and many drawn; say how sure you are, and see how
often you are right when you are that sure (a card asks, ninety is chosen,
ten answered at ninety turn over and seven were right); and every card
names its source, with the honest line that the cards are written with AI
and checked and How we write the cards a tap away. Only the first scene's
picture differs between the three looks the developer tools try, by the
letter the owner knows them by: A, the name over the mark in two orbits,
the outer the twenty subjects as a ring of their colours, five small cards
on the inner; B, the name over five real cards from the bank, fanned, dealt
out from the opener of a first day; C, the twenty fanned from the mark like
a book of colour swatches, five standing out, another five every few
seconds. B ships: it is the product itself, drawn cards and their
questions, where A and C are signs of it. The five cards are the bank's
photographs of their fronts, made small by `tool/intro_cards.py` and
shipped in `assets/welcome/`, so the welcome needs no network. Its titles
are set in Fraunces now, as the name over it is. The server can give a
reader another look (`intro.look`), and the server counts the welcome left
(`intro_done`) beside the first open and the first run done. Still for a
phone that asks for less motion: every scene drawn as it rests.

**Where you want to see more clearly.** Under the subjects on the profile,
for every reader, the question B first asked at the end of the first run
(`lib/widgets/aim_picker.dart`): *Dove vuoi vederci più chiaro?* and the six
areas a card can be useful for, each a row with its mark, its name and what
it covers, one of them picked. Down the page rather than in a row that turns
sideways: the lines are what a reader chooses by, a sideways row would show
one and a half of them with the pick perhaps out of sight, and the tabs
already slide under the finger. Each area has its subject's colour
(`goalTone`): its glyph in a thin ring of it, and the row picked washed,
edged and ticked in it; the rest is the page's ink. On paper the six hues
are deepened to one lightness, so Economics' yellow and Life's peach still
read on white. The pick is the reader's goal (`setGoals`), which everything
that leans to a goal reads, so each follows at once: the cards dealt for
the reader lean to its subjects and say so, Explore has its shelf every day
after Today's five (`withAimShelf`), the coach writes towards it, and the
paywall that ships opens on it. The profile is the one place it is picked:
the skills on What to learn give their areas as the goal only until the
reader picks one here, and B's question uses the same rows. The six names
are set at one size and so are the six lines, the largest at which no word
breaks; on the 320-wide phone at a large text size the words go under the
mark rather than shrink. A pick is `goal set` (docs/TRACKING.md).

**Astute+** — three things, all delivered, and everything else the same on
both plans. **Five cards a day, all yours**: on the free plan two of the
five are chosen for the reader and three are dealt at random from the
subjects they kept on, and with Astute+
all five are the reader's own, at the level the app has measured, with a
card that came due for review. **Your journey**: the level and the numbers,
every subject opened strand by strand, what stayed when a card came back,
and the moves you keep missing — the screen is Astute+; the profile keeps
the record itself free, and where the server has the preview on, a free
reader sees their own journey veiled with one figure of it in the clear a
week (below, *Your journey*). **Your whole archive**: the free plan keeps a week. €3,99 a month, €29,99 a year with
fourteen days free, the only free trial there is. It is never offered in
the first run: a new reader goes from the subjects to their first cards
with no screen and no tap in between, and has not yet seen anything a plan
would add to. The card after the fifth offers it every evening, the
profile keeps the plans, and the features it opens offer it where they are
locked.
The paywall is sheet 111a; its button
says the free days the store gives this reader (`Subscription.trialDays`):
as many as the year's introductory offer holds, none for a reader Apple
says has had them, and "charged today" otherwise. The card after the fifth
says them the same way, and plainly *Get Astute+* to a reader past the
trial. The mix, the streak, the freezes, the sharing and the search are
free: they are how the app spreads.
The paywall opens on the door it was reached from (`PaywallVariant`): the
journey on the record — whether the gap between sure and right is
closing, told in the reader's own two numbers once twelve answers said
how sure; the card after the fifth on all five being theirs, against the
free day's two; the archive on the days read, newest first; every other
door on what the habit adds up to. 'paywall shown' carries the variant
and whether the reader has those numbers. The perks lead with the record,
which only the journey shows, then five of your own cards, then every
path whole (on the paths' own door, whose headline says them, what you've
read instead). Each is a card of its own in one of the headline's three hues,
with its thing drawn, not an icon: the gap closing on a chart, five cards
fanned, ten steps climbing, drawn in once as the paywall opens. The
three cards share the room the rest of the screen leaves them, each a third
of it up to a limit, so the room is filled by the perks rather than by air;
their lines are shown on all three, at one size, or on none. Under the button a trial is told as its days — today, the
reminder two days before it ends where the phone lets the app deliver it,
the day the store charges its own price and that it renews until it is
cancelled — and under them where and by when to cancel. A short phone
takes the headline and the perks down a size, and leaves out today, which
the button already says, rather than scroll; at the larger text sizes the
page scrolls, everything at its full size.
No price is shown until the store has given one. While it is being asked
the paywall says so; when it cannot be reached it says that, with Try
again (the store is asked again by itself after 3 s, 10 s, 30 s and two
minutes, and whenever the app comes back). Restore purchases, the terms —
Apple's licence on an iPhone, the site's own on Android — and the privacy
policy are on screen either way. Only a debug build, which has no store to
ask, shows the plans as sold (`Subscription.previewWithoutStore`). A free
trial ends on "Free trial started.", not on a purchase.

**The first run's trial, a prototype behind a switch.** Most trials in this
category start on the day of the install, and Astute never offers one in
the first run. Behind the server's switch `trial.firstRun`
(`AppState.kFirstRunTrialFlag`, off as built; docs/REMOTE.md) the first run
ends otherwise. After the genres the reader plays one real card, the
opening's best for them (`AppState.firstRunCard`, lib/data/first_days.dart),
read outside the day as a card opened in Explore is. Then one calm screen
offers the year's free days (`TrialOfferScreen`, lib/screens/trial_offer.dart,
drawn with the paywall's own pieces): today everything opens and nothing is
paid; on day 12 a notification, promised only where the phone can show one
(`AppState.kTrialWarningDays`, the warning that already exists); on day 14
the year starts at the store's own price, the largest figure on the screen,
renewing until cancelled, and nothing charged to a trial cancelled 24 hours
before. Under the headline, the five, the assistant and every path and book;
at the foot, "Start the free trial" and "Continue for free" as two buttons
of one size, and restore, the terms and the privacy policy. After it, the
day's five, dealt as on any first day, without the card already played. It
is never put during the five, never twice in a day (`knowit.trialOfferedOn`,
kept across a sign-out), never to a reader who already has Astute+ (asked
before the card, after it, and while the offer is up), and never without the
store's own year with free days for this reader (`trialOfferDue`): no price
written into the app stands in. `tool/trial_day_shots.dart` photographs it
with a stand-in store at the owner's prices.

**The first week, and the first month.** Readers of apps like this one start
many trials late, a quarter of them a month or more after the install. So at
the end of the seventh day the five are finished, a reader on the free plan
who never had a trial sees, once, a page of their own: "Your first week",
over the days read, and their own numbers from what the app already keeps —
the cards read, how often they were right when they said 80% sure or more,
the subject they answer best, the days in a row, and the week's best card if
there is one (the card they told somebody about, else one they liked, saved,
or that changed their mind). Under them, "Astute+, free for 14 days", what
the free days open, and the days themselves as the paywall's rail shows
them, each with its date — the reminder two days before the charge where the
phone can show one, the year at the store's price — then two buttons of one
size: the paywall's own "Try 14 days free, then €29.99/yr", so what pressing
it costs is on what is pressed, and "Not now". It is one screen on every
phone, made a little smaller where it nearly fits; the smallest leaves out
the line on what the free days open, which the rail and the button say,
rather than scroll the days out of sight. A month after the install comes
its twin, "Your first month". Behind the server's switches `offer.firstWeek` and
`offer.firstMonth` (off as built, on in `remote/app.json`; docs/REMOTE.md),
and every rule in one place, `lib/state/first_offers.dart`, the page in
`lib/screens/first_offer.dart`:

- the week is seven days with the five finished, not seven in a row: the
  streak is the crueller number, a missed day does not make a week less
  read, and the rating prompt already waits for a week in a row. An evening
  taken by something else moves it to the next day finished, up to the
  tenth; past that it is gone;
- the month is a day finished 30 to 44 days after the install, with seven
  days of reading at least, and two weeks at least after the week's page;
- right after the five, once the shelf has landed (`TodayScreen`), never
  during them, and only the evening the day was finished on this phone;
- never on Astute+, never to a reader the store ever held Astute+ for (a
  trial or a plan, running or over: `Subscription.everHeldPlus`), and never
  unless the store sells the year with free days to this reader. A reader the
  store will not give them to sees no page at all, rather than the page
  without its trial: at the end of a first week the page is an offer of free
  days, and a price to pay today in their place would be a paywall wearing
  the reader's numbers;
- once each, kept for the phone through a sign-out
  (`knowit.firstWeekOfferedOn`, `knowit.firstMonthOfferedOn`): "Not now"
  closes it for good;
- one full-screen moment a day: not on the day the first run offered the
  trial, a level rose (`LevelMemory.roseOn`) or the other page rose. When a
  level and the page fall on the same evening the level wins — it is the
  reader's, the page is the app's, and the page can come the next day
  finished — and a level reached later on a day the page rose waits for the
  next calm moment;
- one question an evening: never on the evening of the reminder sheet or the
  store's rating prompt, and on its own evening the account's, the place's
  and the widget's sheets wait for another.

The debug section of the profile previews both pages with sample numbers
("Preview: your first week", "Preview: your first month"), on any plan,
counting nothing; `tool/first_offer_shots.dart` photographs them.

## Today, done

The finished day is artboard 66a. The tab at rest is a shelf: the day's five
come back as a real carousel — swipe through them, tap one to turn it over
and read the whole reveal again — so "review" is the screen itself rather
than a button. The glow behind everything, the dot in the header and the
long dot under the carousel all take the colour of the card at the front.
Under the dots the app names what opens tomorrow: the deck is dealt from
the date and the reading history, both settled by tonight, so the subject
it names is the one that will actually be on top in the morning. A card
that came due and found no room in the five waits here too. The way on is
**Your journey** — the day just went somewhere on the ladder; Explore is a
tab already. Beside it, on the same row so the cards keep their room,
**Share day** sends the day as five squares, on either plan: it used to
wait only at the foot of the journey, which the free plan never reaches.
The evenings there is something to say about the plan, it is said on the
card after the fifth rather than on this screen (see *The sixth card*):
the shelf is the day's five, and a line added over them would take room
from the cards. The cards on the shelf keep the mark they carried in the
deck, beside the subject: *For you* on the free plan's own, *Again* on a
card back for another go. One card, marked one way, whether it is being
answered or read again.

## The sixth card

The one card in the app that is not a card. On the free plan it is the
last card in the deck: it peeks from under the fifth like any next card,
comes to the top when the fifth is thrown, and is thrown the same way — a
rim of every colour the deck has, turning, with its light spilling onto
the table, and one true thing about the reader's own day, set large, with
what Astute+ would have done with that day under it. The button is the
paywall. Nothing times out and nothing says skip; a throw is the way past
it, as it is past every other card. With Astute+ there is no sixth card at
all: the five were all the reader's own, and there is nothing left to sell.

**One true thing a day** (`lib/state/sixth_line.dart`, said by
`lib/widgets/sixth_card.dart`). The same sale every evening, word for word,
was a card readers learnt to throw unread, and "free against Astute+" was
never felt. So the card says what is true tonight, read off the day as it
was dealt and answered, and what Astute+ would have done with it: how many
of tomorrow's five will come at random ("With Astute+, all five chosen for
you: from your mix, at your level"); how many of today's did; a card missed
today at 80% sure or more ("With Astute+ it comes back in your five"); the
cards got wrong that are back and waiting in Explore, where Astute+ deals
them in the five, one a day; a subject the reader's answers measure a level
above the one the free plan deals it at. A thing not true tonight is not
said. The kinds come round in a turn, the first true one after the one the
last day said, so no two days running say the same; once said, it is the
day's, on the deck and on the shelf, through a relaunch
(`AppState.sixthSaid`). A test holds every one of them to fitting the card
on an SE in every language, the week's note over it.

**Once an evening.** Dealt after the five, it is not met again on the
finished day's shelf that day (`AppState.sixthDealtOn`): the shelf is the
five. It ends on the offer only on a day the deck did not deal it — opened
onto a day finished with no card after its five — with the counter giving
way to the plan's name and a dot of every colour under it.

It is dealt only when the day is finished *in this session* — opening the
app onto a day already done goes to the shelf. `MagicCard`
paints the rim itself, from the palette's own spectrum, so it takes the
card's size; a phone that asked for less motion gets the rim standing
still. `PillCardStack` takes it as `trailing`, one card after the deck
with no back and nothing to answer; the shell keeps the tabs locked while
any deck is on the table, the sixth card included, because a throw and a
swipe to the next tab are the same gesture and the deck has to win it.

It is also where the week is said, under its eyebrow, once the day is done
(`weekNoteOf`): the evening a week is kept, that tomorrow three of the five
are the reader's own instead of two, said once, the night before, where it
reads as a reward rather than a rule. The offer and where the week has got
to are the same subject, so they share a card, and a test holds the
longest of it to fitting in every language on a small phone.

On a reader's first finished day it waits on the table under the
celebration of that day, and comes when the celebration goes (*The first
day's end*).

## The first day's end

The end of a reader's first day decides whether they come back, and it
used to end on the sale: the card after the fifth at once, and then, on the
first evenings the server's experiment asks on (`push.firstAsk`, all of them
now), the reminder sheet over the shelf. An analysis of the first day
concluded, and the owner agreed, that it is celebrated first: the streak,
the points and how sure against how right, then the reminder and the way
on; the sale after it, never instead (`lib/widgets/first_day.dart`).

The first time a reader with no day finished before finishes one, in this
sitting, a screen of its own rises right after the fifth card is thrown,
before anything else the evening has (TodayScreen, `firstDayDue`). Black at
night and paper by day, as the app is and as the first week's page is,
which this is the first of: the day's date, and "Your first day is done" in
the display face; between two hairlines the streak, its flame and its one
lit in the streak's orange as the profile lights them — the screen's one
colour — and what the day's answers added to the Astute score
(`scoreBookOf(app).overall.today`), counting up from nothing; then one plain
line, how sure against how right: "You were 70% sure, and got 4 of 5
right", the average of what the reader said where a card asked how sure
(`Judgement.confidence`), against every graded answer given that day — the
five's, and any card answered before them, as the score counts them; "You
got 4 of 5 right" alone on a day no card asked, and nothing on a day with no
answer, when the day's cards stand in the points' place. Nothing bounces
and nothing falls from the sky: the lines rise into place one after
another, and for a reader who asked for less motion everything is where it
ends.

At its foot "Remind me tomorrow", and Today's challenge, the five questions
everyone gets that day at the top of Explore, which the report on new
readers found the part of the app most worth sending a friend, and which the
day's end never used to lead to; the way out quietly in the corner, as on a
level reached. The button raises the reminder sheet down the shell's own
road (`_offerReminder`, main.dart, with `from: celebration`): the same sheet
and the same system prompt behind it as at the end of any day, asked once
and counted once, and the time chosen takes the button's place ("We'll
remind you tomorrow at 19:00"). It is there exactly when the shell would
have put the sheet that evening — the prompt unspent, the nudge on,
`AppState.shouldAskForPush` — and never where the phone already lets the app
notify. The celebration is that evening's ask: used or passed over, the
shell puts no sheet of its own that evening (`AppState.celebratedToday`),
and a reader who passed it over is asked on a later evening, as ever, with
nothing spent. Today's challenge closes it onto Explore, put back the way
the tab opens (every subject, no search, at its top, `showBest`), where the
challenge is the first thing; the card after the fifth stays on Today's
table.

After it, on the free plan, the card after the fifth, as it always was;
with Astute+, the shelf. A friend's week given on that first day (*Invita
un amico*) rises after it, once the shelf has landed, and never over it. A
level reached that evening — rare, with ten answers needed behind the score
— is not folded into it: it waits for the next calm moment, the next day
finished or Your journey opened, as it waits on the evening of the first
week's page; so does the day's own moment. Once on a phone
(`knowit.firstDayCelebratedOn`); never on opening the app onto a day already
finished, never on day two; a reader who signs out leaves it behind for
whoever reads next.

The developer tools put the end back as it was (*First day's end:
Celebration / As before*; Celebration ships) and preview the screen with
sample numbers. `tool/first_day_shots.dart` photographs both ends at night
and on paper, the reminder rising from the celebration and the smallest
phone in German; what it says is in docs/TRACKING.md (§6.3).

## Your journey

Artboard 137a: tiles, two to a row, the score first.

`JourneyScreen` opens on **the score** — the record as one number, where
four things are worth what they cost: a card read is one, a card still with
you weeks later three, a move you can spot ten, a week kept five — with
what the last four weeks added to it in green, and a **line of weeks**: the
score at the end of each week since the first day, a point a week. Tapping
a point moves the pink ring to it and the sentence under the chart says
what that week earned and how many cards were first read in it ("This week
so far, you earned 27 points."). Then **the level**: its name set large,
how far the next one is ("2 points from Sharp") and the ladder as seven
bars that grow, the next one dashed; it opens the path.

Then the tiles. **Worth**: the cards read as books, fifty to a book, and
hours of documentary, with the book under way drawn as far as it has got.
**In a row**: the streak, the best run, the days read of the days since the
first, and the last two weeks as squares; it opens the week read back in
full. **The subjects**: every subject round a wheel in the order of its
colour, the shape the cards read in each make, and the same at the end of
the first month dashed under it; a subject's mark opens the cards read of
it. **How hard** the cards opened are, easy one to hard three, and **reading
time** as far as the app has timed it, with minutes a week lately against
the start. **Points off**: how far the reader's confidence runs off their
results, week by week, against the green band the top level asks for
(until twelve answers are said how sure, a dash and how many more).
**Right when sure** — at 80% or more, over the last four weeks — and the
**moves** they can spot, with the newest. **What stayed**: the cards still
with them, and how the cards went when they came back after each wait on
the review ladder — two days after a miss, a week after the first right
answer, three weeks after the second — now, against four weeks ago. **The
days**: thirteen weeks, a square a day, as dark as the cards read on it,
and when most are read. And how far it reaches: **in time** (from the
oldest era a card read is set in to this year), **in place** (the regions
of the world), **topics** (the strands inside the subjects) and **words**
(the terms the bank uses on three cards or more, the three met last).
A tile with nothing to show yet says, in one line, what will be there and
how it comes, in place of a dash or a nought set large over an empty chart;
a pair of tiles with nothing at all is left out, and so is a chapter left
with none. The thirteen weeks of days wait until the record is longer than
the two weeks the days in a row already show.

**Review the week** ends the page: the cards first read this week, Monday
on, played again full size in the viewer from the first, each card that
asks asked again before it turns. Over its one button stand the first three
of the week's questions; on the free plan the first five are gone over, and
the rest of the week is behind Astute+, said under the button. With nothing
read since Monday, a line says the week's cards come back there. What is
answered in it is the reader's alone (`DeckViewerScreen.records` false):
the back says how this answer went, and the record never hears of it, so a
card's first answer, its place on the review ladder and when it is due back
stand as they were. `recordAnswer` would not do: it drops a second answer
to a card not yet due, and the back would show the first; and it would take
one to a card that is due, or was never answered, as its real answer, out
of turn. It replaced the week's questions listed under the week's headline,
which asked nothing of anybody. That headline, when the week is told in
cards read, counts them with the week past the first day: "32 cards read,
9 this week."
Once the day is done, the day as five squares to send sits at the foot (the
finished day sends it too, on either plan).

**On the free plan, the preview** (`journey.preview`, off as built:
`lib/screens/journey_preview.dart`). Without it, every way into the journey
opens the plans, and a reader who does not pay never learns what they are
missing. With it, the same doors — the finished day's button, which loses
its lock, the profile's way in, the looks of What to learn — open the
reader's own journey, worked out from their answers exactly as for
Astute+: every chapter under its clear name, its body behind a soft blur
(still, unread by a screen reader, a tap on it the plans). Over the
chapters one figure is in the clear, a different one each week in turn —
the blind spot, the strong point, how sure against how right, what they
still remember when cards come back — and under it one quiet line, the
lock and the link's colour of the journey's other doors: "A different
figure each week. Astute+ opens the rest." It opens the plans on the
journey's own door. The week's figure is its own in the turn while it can
be said, or else the first after it that can, and once shown it is kept
for the week (`journeyClear`, on the phone), so it does not change under
the reader; where none can be said yet, the card names the week's figure
and says what it takes ("Six answers in two subjects, and this shows the
one you miss most"), never a sample. Nothing the preview veils is written
down as seen, so a trial taken from it opens the journey counting from the
start; taken there, the page turns into the journey at once.
`journey preview opened` says which figure was in the clear.

**The first reading.** How sure against how right is measured from twelve
answers said how sure; until then the profile said "Not enough answers yet"
and asked for ten more after two. From the second answer
(`kEarlyReadingFrom`) it says what they came to so far, marked as a first
reading, and how many more it takes: "So far: you said 80% twice, and you
were right twice." — the level said most often, the higher of two said as
often (`AppState.earlyReading`). The profile's How well you know yourself
says it on either plan, and so does the journey under How you reason;
`calibration.early` holds it back, on as built. The answers given in
Today's five on Explore are never said how sure: the game asks for a pick
or a share and nothing more, so they count for the levels and the
subjects, and not here.

Everything is counted from what the app writes down, with a date where it
has one (`JourneyRecord`, in `lib/state/journey_record.dart`):
`readDays`, the cards first read each day, and `dayLog`, what each day came
to — the score at its end, the seconds on its cards (a card of the day from
coming up to being thrown, a card read in the viewer while it is in sight;
five minutes at most a card) and the cards read in each part of the day.
Time on a card read in Explore, a path, a book or the week's review used to
count for nothing. Both travel in
the snapshot: a card was first read on whichever phone read it first, and a
day's counts are the larger of each. A phone that read before this was
written down gets its days from what each day dealt (`deckHistory`), and the
cards no record dates count as older than any that are. A day before the
log is counted again from the dated record — the cards read by then, the
dated answers replayed for the cards held and the moves, the weeks kept —
and what nothing recorded is not worked out: it shows as a dash and says
why ("Counted from today").

The **path** — the seven rungs one under the other on a trail, each with
the day it was first reached, the one the reader stands on with the bar
and the single next step, the ones ahead faint — is one tap under the
level, in `PathScreen`. The rung dates are written the moment a rung is
cleared (`rungDates`, in the snapshot, earliest date winning in a merge)
and never moved.

Once the day is done, its header is the shelf's first row: "Day 6", where
Today's own name stood while the five were read, and, small under it, what
has been liked; at the far end a small pill, ▶ See again, and the day sent.
See again opens the five at full size in the viewer, always from the first
card whichever one the shelf has at its front, exactly as Explore's "Your
five from today" does (`openTodaysFive`). The day's name gives a point or
two before See again gives up its word for its mark alone. The developer
tools can take the row away to set the bigger card beside it on a phone:
then See again and the day sent stand at the two ends of the row of dots.

## Explore, and the archive

The middle tab is called Explore rather than Search, after what is on it
rather than after the field at the top of it, and it carries a compass. The
finished day's button puts it back the way it opens, whatever it was left on.

What was on it was a leaderboard — a ranked list, two rows of chips, and
every card reduced to a thin grey row. Nothing about it looked like this
app: the colour, the card as an object and the question are the product,
and a ranked list throws all three away. It is artboard 72a now, which is
shelves, each with a reason for existing written under its name, and the
cards on them are cards. A subject row across the top narrows every shelf at
once.

Two of the three shelves say what the canvas said. The middle one does not:
the canvas ranks it by what everyone saved, and saving is counted now, but
by the top list. Its rows were "the ones that ask the most", hardest first,
which nobody could read and which For the sharpest already is further
down; they are **a question from every subject** now — cards with a right
answer, one subject after another, the same for everyone and for good, so
a row read is the only thing that moves it. The third one the app can say
for real, because the mix is the reader's own: **Because Space sits at
full**, from the subject they pushed furthest up.

**Read or not.** A card read anywhere is read: a card opened in Explore
and turned past, or open when the viewer closes, counts like one read in
the day (`markReadElsewhere`), so the day never hands it back as a daily
card months later. Explore then treats its shelves by what they are for.
The top list is one list for everybody, so a card the reader has read stays
on its place, with a tick and *Read* under it. The shelves for finding
things — today's, *loved since the start*, a question from every subject,
*because Space* — hold only cards the reader has not read, because a card
already read is not a find. Somebody who arrived late finds the best of
what came before them; somebody who has been here two years finds the next
one they missed, never a list of old news.

**Loved since the start** sits under the top list: the cards readers held
on to most over all time — the counts kept for good at `totals/{shard}`
(the part of a card's id before its first dash), real readers' and
nothing else — minus what the reader has read. It is not closed day by day
like the top list: it is a shelf for finding what you missed, not a
ranking to quote. It keeps to the top list's two numbers (below), judged on
the list for everybody before the reader's own reading is taken out of it,
and until they are met there is no such shelf.

**The top of the week and of the month** sit under today's shelf: the cards
readers liked, saved and said most in the last 7 or 30 days, with a Week /
Month switch level with the name, narrowed by the subject row like every
other shelf ("Top in Economics"). It is the one ranking that came back,
because it is the one with something true to rank by. It is numbered — a
top that does not say which is first is not one — but the cards stay cards,
each standing over the edge of its number, cut out of it by a ring of the
page's colour, the number fading down behind it. How many readers kept a
card orders the list and is not printed on it.

How it counts (`lib/sync/tally.dart`): the first time a reader likes, saves
or says a card, their phone adds one to that card's count for the day, at
`tallies/{UTC day}` in Firestore — a number per card and nothing about who.
Once per card per phone, ever, so a count is a count of readers, and
liking, unliking and liking again is not a way up the list. Explore reads
the last 30 days, at most every ten minutes; days older than three are
settled and read once, then kept on the phone. Until the counts have been
read — or where they cannot be, offline, on the web preview, or before the
rules are published — nothing is ranked, and Astute's picks stand in the
list's place (below).

**One list, fixed for the day.** The list counts closed days only: the
rules take a count for a day until two days after it began, so from
midnight UTC the day before yesterday is final, and the week is the seven
days up to it. That makes it the same list on every phone, and one that
does not move from one midnight UTC to the next — a list that counted today
would shift under the reader all day, and differently on each phone, since
a phone sees its own like at once and everybody else's only on its next
reading. Two days of lag is the price, and a top of the week can pay it.

**Real readers only, and Astute's picks until there are enough.** For its
first weeks the list was seeded: a launch crowd, a believable following
made up from the card ids and the day, laid under the real counts so the
list was never empty. A list that says it is what readers liked most
cannot be partly invented — an app about not being fooled least of all,
and presenting made-up popularity as real is an unfair practice under EU
consumer law — so the crowd is gone, on the phone and on the server alike:
every list counts real readers and nothing else, and only cards dealt to
everybody (never a card about a place, a retired one, or one idea of a
book, which is read whole from its own row).

A list is shown once real readers make one worth showing: at least **five
cards, each held by at least three readers** in its window, the cards
fewer readers held left off it (`Tallies.listCards` and
`Tallies.listReaders` on the phone, `LIST_CARDS` and `LIST_READERS` on the
server, one rule, `worthShowing`, on both). Three because a count is of
readers, and fewer is one person's taste or a household's; five because a
top of one or two is not a top. A subject's list is held to the same
numbers on its own. When only the month has a list, the shelf is the
month's, with no switch to an empty week.

Until then the shelf is **Worth your time**, *Picked by Astute while the
readers' list fills up*: the cards that ask the most, one subject after
another, the same for everybody and turning over with the week
(`ExploreShelves.picked`, from `pickedPills`), less what the reader has
read. It stands in the same frame and the same row, at the same height,
with the switch's room kept in its head, so nothing moves when the real
list takes its place. It carries no numbers — a number says which card
readers put first, and on these no reader put any card anywhere — and it
always says its own name, whatever title a section gives the readers'
list. Before the crowd the list was three numbered, empty places, and
before that it was hidden until the counts were read: one looked broken,
the other was a feature nobody could find. The picks are neither, and say
what they are.

The server's Explore (`explore/latest`) says `readersOnly: true` beside its
lists. A build that knows the field takes the server's lists only from a
document that says so, and otherwise ranks the phone's own counts, so a
seeded list is never shown whichever reaches the reader first, the build or
the server. An older build reads the same lists as before, in the same
shape: empty while they are thin, so it leaves the shelf out (or, older
still, shows its empty places and the line that says what puts a card
there), and the real list once there is one.

`firestore.rules` holds every write to one card, plus one, on a day that is
today on some clock, and lets nothing be taken back. **The rules have to be
published for the list to fill**: Firebase console → Firestore Database →
Rules → paste `firestore.rules` → Publish (or `firebase deploy --only
firestore:rules`). The write is anonymous but not unforgeable — someone with
a script could add to a card over and over — which at this scale is a risk
the list can carry; per-reader limits would need a server.

**What is online, and what is on the phone.** The way the apps that feel
like they know you do it, in proportion. *The server decides.* What the
reader does is written down with their account (the trace, below), the
server reads it and deals their day and their Explore shelf from it, and
the phone reads one document for each. *Only what is needed travels.* A day
is five cards whole; Explore is the shelves whole; the search is asked on
the server. The phone still carries a bank, but downloads a new one only
when `cards/version.json` names it, and uses it for the one thing the
server cannot do — deal a day when it is not there. *Offline shows what
was last read.* The server's day is kept on the phone the evening it
arrives; Explore as last read is shown with a line saying so, and the
counts the phone keeps are the closed days only, so nothing offline is a
guess. What the server cannot do in time, the phone does as it always did:
the morning waits four seconds for the day, eight for one dealt on the
spot, and then deals from the same calendar. See *The server*, below.

The **Archive** is artboard 70e — its head too: the name, the lens on the
right and the count under it, with the way back beside the title, which is
the one thing the canvas had no need for and a screen reached from the
profile does. Under the subject chips that were already there and are
untouched, left alone it is the days — every day the reader has finished, most
recent first, five cards each, today already open. Ask it something, by
typing or by picking a subject, and it becomes the list of what matched. A
search field over an empty screen is a question with no reason to be asked;
the days give it one. Only days the reader was here for: a run of empty rows
back to the launch date would be a longer list saying less. Today's five are
the real deck; an earlier day is dealt again from its own date, which is
deterministic, because a finished day's cards have never been stored. On the
free plan the days go back a week, counted on the calendar so a change of
the clocks cannot stretch it. Both ways in, the profile's row and the link
on Saved, open it on either plan; the row after the week names the days
before it, counted, with the lock, and is the one place here that opens the
plans (`source: archive`).

The three tabs slide under the finger, the way they do in every app with
three of them side by side; the bar is the other way to the same place.
Each tab is clipped to its own page: a screen is free to paint past its
edges — the shelf lets a card's glow bleed — and without the clip the bleed
lands on the tab beside it and rides there until the next repaint.

Tapping the tab beside this one slides, because there is nothing in between
to drag across. Two tabs apart the page cuts instead, because a slide would
haul the middle screen over the glass on its way past. The bar carries that
move on its own, crossing from the tab you left to the tab you asked for
without lighting the one between them. It follows a number per tab rather
than the page index — the index changes once, in the middle of a move, and
two tabs apart that meant two overlapping animations, which is what read as
a stutter. Nothing else on the screen rebuilds while that number changes,
and the tab is only written down once a move has settled: doing it
mid-gesture swapped the page physics under a finger that was still dragging.

The body runs the whole height, under the tab bar, and each screen puts the
bar's height back as padding — so nothing moves, and a card thrown downward
is not sliced off at the top of a bar that has already faded out of its
way. Behind the card being read there is one other card and no more: a
stack that fades everything it holds shows four questions at once, which is
three more than anybody asked for and a spoiler of the rest of the day.

Except while the day is running. Today is then a screen with one thing on
it, and every sideways drag on it belongs to the card being thrown — a page
that slid instead, depending on where the finger landed, was the worst of
both. The five are a screen you finish, not one you slide off, so the page
is locked until they are read. The bar still goes anywhere, so nobody is
held there. Once the day is done the shelf slides like every other screen,
and the carousel keeps the drags that land on it.

What the shelf takes from the canvas and what it does not: the card is
324 × 452 with its 28-point padding, the heading, the dots and the two
lines under them sit at the canvas's own margins, and the button is the
canvas's flat one rather than the app's chunky one — a door out of a
finished screen is not a commitment. The type stays Fraunces, because the
canvas's Outfit would have made this the one screen in the app set in
another face. The back of a card is the canvas's four things — the question
again small, the answer, a hairline, the line to bring it up with — and not
the deck's full reveal, which belongs to the card being answered for the
first time. Real answers run longer than the ones the canvas was drawn
around, so the block is set down a size or two until it fits rather than
having its last line sliced in half.

Sharing is deliberately *not* a paid perk. A card in someone's chat or story is
the only free distribution the app has, so charging for it would mean charging
readers to advertise it. Every shared link says which share it left in —
`https://astutetheapp.com/?ref=share_card`, `share_day` or `share_record`,
all three in `ShareRef` (`lib/utils/share_link.dart`) — so the site can count
what each one brings back.

### The mix: a form for every kind of card

Under the shelves that were always there (today's, the top list, loved since
the start, a question from every subject, the reader's own), Explore used to
turn over themes that all looked the same: a name, a line, a row of small
cards. They are gone. In their place each kind of card has a shelf laid out
like what it holds, from artboards 131–141 (`lib/data/explore_mix.dart`
deals them, `lib/widgets/explore/` draws them), dealt for the day from what
the reader has not read, each card on one shelf only.

The order is fixed, and reads in three movements, with something to use
before tonight at the very end.

**Cards to read.**

1. **A month of one subject** (131f's bento). The subject's mark is drawn
   large on the lead cards: a star for Pop culture, a planet for Space. The
   subject turns on the first of the month, through every subject but
   Thinking before one comes back.
2. **Numbers that surprise** (the figure itself).
3. **Pick a side** (two halves). The "or" between the two sides is a
   handle: drag it towards a side and the side fills behind it, four steps
   from a little to all the way. Let go past the middle and that is the
   card's answer: the side, as the card's own buttons record it, and how
   far, kept as how sure on the app's own scale (60 to 90; it never enters
   calibration, which counts only cards with a right answer). The card
   says the lean back, on the shelf and on its own reveal. There are no
   counts of what other readers chose, so none is shown.
4. **For the sharpest** and **Where it came from** (133e).
5. **True stories** (133e), which play as stories now: a tap on one and it
   grows out of its tile to the whole screen, on the card's own colour,
   with its subject's mark and name at the head as on the card's front.
   Bars across the top fill as each beat plays; a beat stays up as long as
   it takes to read unhurried, a tap on the right goes on and on the left
   back, a finger held down stops it, and a pull down sends it back into
   its tile. The beats are the card's question, then its answer a sentence
   at a time; a card written with a story to play (`story` scenes) plays
   that instead — its scenes, its drawings turning one into the next, the
   question it stops on, which waits for the reader's pick, and what
   happened and why. It ends on the line to keep, with keeping the card,
   sharing it and opening it whole. Opening a story is reading its card.
   With animations off or a screen reader on, nothing moves on by itself.
   The shelf deals the stories written to be played first, then cards
   whose hook is a story set in an age (none timeless, no debates)
   (`lib/widgets/explore/story_player.dart`).

There was a deck of **Myths, busted** here, one claim at a time; True or
false, further down, already asks the reader to call a claim, so it went.
**Seen, not read**, cards with a little chart drawn at their foot, went too:
Unmask the chart is the shelf of pictures, and it plays them.

**Cards to play.**

6. **True or false** (133e), answered on the shelf. The answer is kept like
   any other, and the card counts as read. Under the row, **spot the false
   one**: four claims from cards not read, three true and one false, from
   four subjects, dealt for the day. A tap chooses, a second word confirms;
   then the false one is struck out and each claim opens its card. Only the
   claim picked is answered — "false", which is that card's own answer —
   and all four count as read, so the day never deals one whose answer the
   reveal has already given away.
7. **Do you still remember?** (133d): the cards answered days ago, back to
   see if the answer stuck, each saying how long it waited and how it went
   last time. Only there when something is due.
8. **Who's missing from the data?** and **A lot, or a little?**: two of the
   questions that catch a trick in a number (138b), named like every other
   shelf, with what the reader has done with the move level with the name.
   The first is about who a statistic left out, which can flip its answer;
   the second asks what a change is set against, since "up 30%" means
   nothing until you know compared to what. They were called "Who got
   counted?" and "Compared to what?", which said the move to someone who
   knew it already and nothing to anyone else; before that, a move's name
   set large in a box of its own.
9. **Work it out** (133b). Every way of putting a number on something, on
   one row: pick one, move it and check (138d), closer and closer (139d),
   which is bigger (139c), bet a range (139a), place your bet (139b). Two
   of each, in an order drawn for the day — a round of every way, then
   another, never two of a kind side by side — every card the same size and
   saying in its corner which game it is. There is no choosing a way first.
   Bets come out of a hundred points a day. The figures are the cards' own
   answers.
10. **Unmask the chart** (138d). A real chart from a card plays its trick,
    and then is redrawn honestly.
11. **How sure am I, and why** (138c) and **What if it's true?** (138a).

**Ways in by time.**

12. **In a few cards** (140d's series, odds that lie among them).
13. **Sixty seconds** (140d): eight claims against the clock, the same
    eight for everybody that day, and the score and the misses at the end.
14. **Your mood, your minutes** (140b). Pick a tone and the time you have;
    the cards are from the bank, not the reader's own.
15. **Did you know?** (141b): a pile to turn over, new to me or knew it.
16. **Not sure where to start** (138f): one card from anywhere.

**To end on.**

17. **Use it today** (131's list), the last thing on the page: something to
    try, or to drop into a conversation, before tonight. Each row is the
    thing itself and opens its card. The rings to tick one off as tried are
    gone: nobody could tell what they were for.

The whole of Explore is free. It is what brings a reader back every day.
The paid perks stay the three they are: five cards all the reader's own,
the journey and the whole archive.

## Accounts, and what crosses to a new phone

The app works signed out and always did. An account only decides whether the
phone's work also lives somewhere that survives the phone.

Every phone is given an anonymous account the first time it opens, because
the app asks for a real one late on purpose — and until there is one, a
reader has nowhere to keep a backup and no address a notification could be
sent to. Signing in with Apple or Google **links** that account rather than
opening a second one, so the uid does not move and nothing has to be carried.
Where the identity already has an account of its own, the uid does change,
and the merge below is what brings this phone's week across.

Signing in asks the phone, not a browser. Firebase will run the whole flow
itself, and for a while this app let it: a browser sheet titled
`astuto-3d398.firebaseapp.com` rather than Astute, opening a session that
knows none of the accounts the phone is signed into, so it asks someone to
type an email address and a password on the second screen of an app they have
not decided to keep. Nobody finishes that. Apple's own sheet is a glance at
Face ID and Google's lists the accounts the phone already holds, so those are
asked first, and Firebase's browser flow is kept for the places with no sheet
of their own — Apple on Android, a phone the Google sheet cannot run on, a
build whose signing fingerprint was never registered. Apple's token is bound
to a nonce we draw per attempt: Apple is handed the hash and Firebase the
string it was made from, so a token lifted off the wire is no use to whoever
has it.

On an iPhone there is **no** browser fallback, deliberately. Both sheets exist
there, so landing in Safari means the build is wrong — and falling back would
hide that behind the exact experience the sheets were brought in to replace.
It says what went wrong instead. The profile's debug section names the
sign-in implementation the build carries and which road the last attempt took,
because working out whether a build even contained the new code cost two
rounds of TestFlight once.

Sign in with Apple also needs the entitlement in `ios/Runner/Runner.entitlements`
and the matching capability on the App ID, or the sheet comes back with error
1000 and nothing to explain itself. The Codemagic workflow enables the
capability before it mints a profile, because a profile that predates it will
not sign the build.

Signing in is not a restore. It happens after the reader has used the app, so
both sides are real and neither may be dropped:

- streaks and counts take the better of the two — losing a streak for owning
  a second phone would be the app punishing someone for its own design;
- completed days, saved pills, seen cards and push tokens are unions: a day
  either was done or was not, and a reader with two phones should be
  reachable on both;
- a card both sides know keeps the answer that climbed further up the review
  ladder, which is "your first answer stands" seen from the other end;
- the mix is a decision rather than a score, so the one made on this phone
  wins;
- and the judgement log is never cut. It carries no id and no timestamp, so
  two lists cannot honestly be interleaved — the longer one is the more
  complete record, because on one device it only grows. Ids would let this be
  exact, and should come before anyone runs two phones in earnest.

Not synced, deliberately: the theme, the reminder, today's deck and how far
through it the reader is. Those describe a device, and copying them would
have a phone pick up half of another phone's day. Nor the plan — a
subscription the client writes to itself is a wish, not an entitlement.

Backing up runs four seconds after the app goes quiet, so five cards are one
write, and flushes when the app leaves the screen, which is the last moment
anything is certain to run.

Notifications are asked for once, after a first day is finished. iOS gives an
app one prompt and no second chance, so spending it on a launch screen throws
the channel away on someone who does not yet know what the app is. The app's
own sheet asks first, and asks *when* rather than whether
(`lib/widgets/reminder_ask.dart`): morning 08:30, lunchtime 12:30, evening
19:00 or a time of the reader's own, starting on the time already set. At
its head it draws the notification itself, as the phone will show it at the
time picked: the app's icon and name, that time, "Your five are ready" and
the question the nudge will carry (`AppState.firstNudgeAt`, `leadOn`), on a
ground of the time's colour, an iPhone's shape on an iPhone and Android's on
Android; it changes the moment another time is picked. Under it the four
times are tiles in the goal sheet's language — amber, yellow, violet, and
the page's ink for a time of one's own — and the two answers stay in view
while the rest scrolls. `tool/reminder_shots.dart` photographs it. It
rises at a quiet moment — the shelf, once the card after the fifth has been
thrown (straight after the fifth on Astute+), a launch onto a finished day,
or the screens of a trial's purchase closing — and never over an offer or a
paywall. A time chosen, the system's prompt follows; "Not now" spends
nothing, and the sheet comes back after the next finished day, twice more at
most.

## Project structure

```
lib/
  analytics.dart  what is measured, and whether anything is
  data/        topic palette, the bank (embedded + downloaded), the calendar,
               the dealer, and the genres under each subject
  models/      Pill, Reminder
  state/       AppState — streak, shelves, history, the ladder (persisted)
  sync/        the account, the snapshot and its merge, boards
  utils/       reminders, the widget channel, sharing — each web-safe
  widgets/     card stack, share sheet, shared UI, the Astute+ gate
  screens/     the screens listed above
tool/
  cards/         the bank — one JSON file per card — and the generator that grows it
  content/       the brief: what to write next, by genre, worked out from the bank
  icons/         the supplied artwork, and the script that resizes it
  illustrations/ the figures a card can carry — Python, run on a server
  marketing/     a drawn card as a video for TikTok, Reels and Shorts
store/           the store listing, its checker, and the Play screenshots
web/cards/       cards.json, the bank as the site serves it
```

## Where the cards come from

Cards are not code. Each is a JSON file under `tool/cards/bank/<topic>/`,
and `lib/data/card_json.dart` is the one place the field names are decided —
the round trip is a test. The app holds the bank twice: baked in at build
time as `lib/data/embedded_bank.dart` (generated; `tool/cards/bundle.py`
writes it and CI checks it is current) so the first day works offline, and
downloaded as `cards.json` from the same site that serves the preview, kept
in the phone's own storage and adopted the next time the app starts — never
mid-day, so a deck on the table is not re-dealt under the reader. A phone
with no signal keeps what it has. `PillBank` is that one static.

The bank grows at night. `.github/workflows/cards.yml` borrows a machine at
02:17 UTC, once a nightly count is set (`CARDS_PER_NIGHT`, with a budget
in dollars beside it), and `tool/cards/generate.py` asks for what the bank is short of —
every strand towards two cards, every subject towards forty reads, twenty
graded questions and three debates, every principle towards eight — with
`tool/cards/RULES.md` as the whole of the writer's instructions. A card is
**written from a page that was read**, not from memory: a scout searches
the open web for three finds the card could be built on, from three sites
and three kinds of source; a reader opens the first find's page and copies
the passage that states the claim, verbatim, and a program checks the
passage is on the page; the writer writes from that passage and nothing
else, so every figure on the card is in it. A gate (`check.py`) refuses
anything mis-shaped, a twin of a card already there, anything on the
blacklist, a reference that is not the page, a site cited twice on one
strand; the critic, with the opposite brief, search and the page, redoes
the numbers against the passage and tries to defend the wrong options.
What survives arrives as a pull request, one file per card, with the
cards, their sites and the receipt in its body. The deploy then publishes
the new `cards.json`, and every phone picks it up. Every stage runs through
the Batches API at half the token price. `tool/cards/README.md` has the
loop in full, the cost of a card, and how to retire one.

**How good they are** (`tool/quality/`). Not every card waits for a
person, and not every card goes out without one. Each new card is scored on
how it got through — the critic passing it first time, the quote found on
the page by a program, a fact that will not change — and the doubtful ones,
with one in ten of the rest, leave the bank for `tool/cards/review/`, listed
in an issue with **Publish** and **Drop** under each; a tick does the rest.
Readers can say a card is wrong (*Report a problem*, off the card's face
and in the app's own sheets, so a drawn card has it too: under the source
in Go deeper, in the share sheet or in Go deeper's head, the four ways
being tried in `lib/widgets/source_foot.dart` with the card's foot, which
leads with Go deeper and brings Why this card back to every card of the
day); the server adds up every day how each card does — right and wrong
and how surely, the options picked, likes, throws, reports — flags a card
far easier or harder than its label, or whose marked answer the crowd
overwhelmingly rejects, and takes a card three readers say is untrue out of
the deal until it is checked. Once a month the cards that are out are
checked again, the reported ones first and then the ones whose answer can
change; and the critic itself is measured on good cards and cards with an
error planted in them. `tool/quality/README.md` has the loop and the knobs.

**Tags.** Every card carries what it is about and like, beyond what it
asks: its genre and strand (`space.the_moon.tides`), three to six keywords,
an era, a region, a hook (a belief to overturn, a thing to work out, a
story, a figure, a mechanism, a paradox, something to use, an origin), a
mood, how much number-sense it wants, whether it is a thing or an idea, how
soon its answer could go stale, whether it is mature, its language, the
cards it builds on, and the picture that would help. The tags are the
levers the dealer pulls for one reader and not another, so each is a claim
about the card and is checked like one: the vocabulary lives in
`tool/cards/schema.json`, the gate holds every card to it, the writer
describes a new card with them and the critic reads them against it. The
plan reaches for the thinnest strand under each subject before any strand
gets a third card, and offers the writer the three thinnest principles
rather than one, so the principle fits the strand instead of being forced
onto it. The 170 cards written before the tags existed were tagged by hand
and sit under the nearest strand; `tool/cards/tag.py` asks the model to tag
whatever has none. In September 2026 the bank was grown by hand to at least
five cards on every strand (see *The first hand-written set* in
`tool/cards/README.md`).

On the phone the tags are read three ways. A genre or strand the reader
turned off in the mix goes behind every card that is on, never out of the
pool. What they hold and what they throw down moves a **taste**, a lean on
every trait of that card — its genre, strand, era, hook, mood, numeracy —
and a card sharing several traits with what was liked is dealt sooner,
one like what was thrown down later, between a fifth and three times the
draw. And no two of a day's cards share a strand while the same tier of
the pool can help it; a card that builds on another waits for it.

The question of the day travels with the bank as a calendar, edition to
card id, with the edition's eight reads beside it, frozen when written and
extended a year ahead every night. No day deals them any more (see *The
day, and whose it is*); the site reads the question, and the phone and the
server keep reading the same calendar. Before
the calendar existed it was computed from the pool on the fly, and a card
added anywhere re-dealt every day since the epoch; now the app only
computes past the calendar's end.

**Figures.** `tool/illustrations` draws the picture that sometimes goes
with a question: a hundred dots with one of them filled, a circle inside
another circle, a curve that doubles. It is Python, it is not wired into
the app yet, and it exists now because the constraint it has to meet is
already fixed: the app paints a figure with `BlendMode.srcIn`, so a figure
has one colour and no background, and a library's default output has both.
Its README says which libraries were chosen and what manim actually costs.
The figures are checked from `test/figures_test.dart`, in this suite,
because a picture produced in another language by a program running
somewhere else is otherwise nobody's to break.

**Diagrams.** A handful of cards, the ones whose point is a quantity the
eye grasps faster than the sentence, carry a `diagram`: a few numbers and
labels, never pixels, that the reveal draws live in the card's own ink
and animates the way someone at a whiteboard would explain it — the frame,
then the thing, then the comparison that is the point, with strokes laid
down by a pen and figures counting up as the shapes that carry them grow.
Tap it to watch again; with reduced motion it shows the last frame. There
are eight kinds (`dots`, `bars`, `scale`, `area`, `split`, `line`,
`timeline`, `tree`), in `lib/models/diagram.dart` and
`lib/widgets/diagram_view.dart`, and every layout decision (where a label
goes so that no label, leader or curve crosses another) is made in the
painter, not by whoever writes the card. They are deliberately few: each
was chosen because it shows the thing intuition gets wrong, and each
number in it is the card's own. `tool/cards/diagrams.py` is the gate for
them, run by `check.py`, and `test/diagram_preview_test.dart` renders them
for a person to look at (three moments side by side, or every frame with
`DIAGRAM_FPS` for a video). A native painter rather than rendered video:
it follows the theme, stays sharp at any size, costs a few hundred bytes a
card and works offline.

Today's deck is dealt deterministically from the date and the reading
history, so it does not reshuffle mid-day, and it is stored by id so a
restart resumes the same five — a card retired from the bank since still
opens in a deck that holds it. Pills already read are kept out of later
days until the pool runs dry.

## The day, and whose it is

A day is five cards on both plans.

**No welcome.** The first days read used to be a welcome, four of the
five the reader's own with no card asked for. Beside Astute+'s free trial
it was a second free thing, and two free things read as one too many: the
one way to try all five is now the trial, and the free day is the same
from the first morning, so what Astute+ adds is there to see from the start.

**The opening.** A new reader's first three days open on cards chosen by
hand for a first impression (`lib/data/first_days.dart`): a question that
stops you in two seconds, a big drawing on both sides, a real source,
nothing dark. Fifteen are the three days of a reader who leaned nowhere,
five a day, read in their order; for a reader who held some subjects above
the rest, the best of those come first, and a subject turned off never
comes. Three of each day's five ask and two are to read (`opening.asks`):
a first day of two questions gave the calibration record, the app's
promise, two answers to start from, and on those three days every card
with a right answer asks how sure every time, never by its odds
(`SureAsk.always`). Two of the questions are the reader's own on the free
plan, a review comes on Astute+, the card about home keeps its place, and
what the opening cannot fill, the reader's own dealer fills, never with a
card marked dark or for adults. The first morning was dealt when the app
opened, before the first run had asked anything, so every new reader of a
date met the same five; it is dealt again when the first run ends. The
opening is the phone's, whatever the server holds. Readers who were past
the first run before it existed are dealt as they always were.

**The rest of the first week.** After three days of drawings, a fourth of
whatever the mix dealt was felt as a drop. So days four to seven are the
phone's too (`firstWeek.drawn`, `dealFirstWeek`): four, four, three and
three of their five are drawings, from the strongest the bank has — the
ones judged good or excellent in the pass over every drawing, and every
card redrawn since (`lib/data/drawn_ranks.dart`), then the acceptable
ones, never the weak — one subject before any has two; the rest is the
reader's own dealer's, so the cards of words come in a little at a time.
From the eighth day the server deals as it does for everyone.

**The second and third mornings, and the streak told.** The second day
opened exactly as the first. Now Today says, over the cards, which day it
is, how the day before went in its own numbers and the subject met for
the first time ("Day 2. Yesterday 2 of 2, and you were 80% sure. Today,
your first card in Space."), only where yesterday was read
(`opening.dayLine`, lib/widgets/today_line.dart). The freeze that keeps a
streak over a missed day was never told: the morning after one did, the
same place says so first ("You skipped yesterday: your streak is
safe."); from a streak of two the finished day says that a missed day is
covered and how many freezes there are; and a streak reaching two, three
and seven days rises once, small, after the five, in the manner of a
level (`streak.told`, lib/widgets/streak_moment.dart), never on an
evening that had its moment already.

On the free plan two of the five are the reader's own —
dealt from the mix, from the subjects and strands they kept on, at the
level the onboarding was read to start them at (see *Reading the
onboarding*) — and three are dealt at random (`pillsAtRandom`): from the
subjects they kept on, as much of each as the mix as they set it asks for,
never a genre or a strand they turned off, never a card already read, and
a subject the day already holds only when every other subject on the mix
is in it too. Nothing else about the reader goes into those three: no
level, no taste, no review. The morning after the streak reaches a
multiple of seven, three of the five are the reader's own — nothing to
redeem, the deck simply has one more (`ownCardsFor`). On the reader's
Sunday (their date, so their clock) one more again: a card that would have
come at random is chosen for them, inside the five, and Today says so in a
line under the day's name. A reader who has said where they live also gets
at most one card a day about it, in place of one at random
(docs/PLACES.md §5). With Astute+ all
five are the reader's own: at the level the app has measured rather than
the one they said, leaned by what they held and threw down, with a card
that came due for review in an asking slot. `dealDay` returns a `Deal`:
the cards, and which of them are the reader's own, which the free day
marks on the card ("FOR YOU") so the difference is visible every morning
rather than described once on a paywall.

Nothing in a day is everybody's any more. There used to be a question of
the day, the same Thinking question on every free phone, and three reads
from the day's edition beside it; with Astute+ all five were the reader's
own, so the one card two friends could compare was the one a subscriber
never saw, and the free plan had a feature that paying took away. The
calendar is still kept — `editions.json` and `commons.json`, frozen by
`bundle.py`, read the same way on the phone and the server — because the
site shows its question, and a card of the day may come back in Explore. No
day deals it. The reminder quotes the first question of the reader's own day
instead (`leadOn`), dealt the way the morning will deal it for a reader who
has been away; the widget shows the next card of that day to read, which is
the card a tap on it opens.

**Two of five ask.** It was four, on the evidence that only answering
trains anything, and the evidence has not changed — but a day that is four
decisions long is a day that gets put off, and a day put off trains
nothing. Two questions is still two judgements with a confidence on each,
which is what the calibration record is made of; the other three are the
reason to open the app before coffee. The ladder is paced to that. The
asking slots go to the reader's own before they go to chance, on both
plans: a question at the reader's level trains, and one drawn at random
only quizzes. So on the free plan both questions are the reader's own and
the three at random are reads. With Astute+ a card that came due for review
takes an asking slot before any fresh question does — one at most, so a
day always has one question it has never asked. What came due and found
no room waits after the five, on the finished day, on either plan.

**Share my day.** A picture of the day's five, as a cover, a list or a
story — no score, and no answer, because it is sent to show the cards that
came out, not how the reader did. It is black, lit from its corners by the
day's own colours (the first card's, the last card's, the middle one's), each
card its subject's mark on a disc of its colour beside its question in
Fraunces, the first set large on the cover and the story; every question
whole, never cut, the type coming down a step at a time where a day runs
long (`lib/widgets/share_looks.dart`, C). The developer tools still show A,
the picture as it was, each drawing cut down to a square, and B, the day's
first drawn card whole and lit by its colour, and the five cards whole in a
row on the list (*Share picture*, below); `tool/share_day_shots.dart`
photographs all three. On a phone it goes to the share sheet; in a browser
it is copied. It is sent from the finished day, beside the journey's
button, or from the foot of the journey, and `day shared` says which
(`from`).

**Share a card.** A card leaves as a line and a link, never as its answer:
what is asked of the friend (answering it, or taking a side), its question,
and its own page on the site, `/c/<id>.html`, written for every card when
the site is put together (`tool/cards/challenge_pages.py`). A card with a
drawing is played there in the browser; a card in words is drawn in its
subject's colour, with its options to pick from or a tap to see the answer,
then what to keep and the source, then the way to the app. A chat draws the
link's preview from the page: the card's drawing, or its subject's picture
(`tool/cards/og_images.py`, kept in `web/cards/og/`). The card can still go
as a picture, for a story or a feed — its question, never its answer — or
as its link alone. It used to go as a picture with the whole answer under
it, the steps, the other side, the bar move and the source: in a chat, a
wall of words that spoiled the one thing worth sending.

**Challenge a friend.** Today's challenge on Explore is the one thing
every reader shares that day, and the site has it too, so they can be a
challenge for two without an account or a board: a line in the reader's
language — "I got 4 of today's 5 on Astute. Can you beat me?" — and a link
to `/sfida`, where the friend plays the same five in a browser and sees both
scores (see *The site, and the live preview*). It is sent from the end of
the five, in place of the score as squares, and under the finished day's
share, where before the five are played it sends them alone, without a
score. The score is the five's own count of right answers, each card's test
as the game kept it; the site judges the friend's from the same rule. Behind
`share.challenge` (docs/REMOTE.md), off as built and on from the server;
counted as `five challenge shared`.

The archive keeps what each day was actually dealt: the calendar is
re-dealt from the start whenever the pool grows, and a day dealt again from
the same date is only most of the truth.

## Listen: the day's five, read aloud

*Ascolta le cinque di oggi*: a quiet pill at the end of Today's header while
the five are read, and a small player over the day. For each card, its
question; a pause of about four seconds to think, opened by a soft tone;
then the answer and its why, the card's own words as its back has them (a
debate with its other side); a breath; the next card. The card being read is
lit in the list, the others quiet, and a line across the top fills as each
is heard. It goes on with the screen locked: the day is one queue the phone
walks through itself (just_audio, with the session told it is speech, and
the `audio` background mode in `ios/Runner/Info.plist`), so the app is not
woken between one sound and the next, and the pause is a sound
(`assets/audio/`, `tool/media/listen_tones.py`), not a timer.

Everybody hears the first card of the day that can be heard, so they know
what it is; on the free plan the player then stops on the offer of the
rest, which opens the paywall (`requirePlus`, source `listen`), and with
Astute+ taken there the rest follow at once. A drawn card is read from its
words in the bank, less the sentences about its page ("Drag the slider to
zero…"), which mean nothing heard; one left with less than a sentence is
passed over and the player says so. In the bank as it ships, 934 drawn
cards are live, 93 lose a sentence or more, and none is left with nothing
to hear.

The voice is Google Cloud Text-to-Speech now (`functions/src/tts.ts`):
Chirp 3: HD Charon, read as the functions' own service account with no key,
the first million characters of a month free and $30 a million after; the
months of Listen, the books and the news together stay inside the free
million. The *Cloud deploy* workflow switches the API on when it may and
says after the deploy whether Google reads; otherwise switch it on at
https://console.cloud.google.com/apis/library/texttospeech.googleapis.com?project=astuto-3d398 .
With the server switch `audio.elevenlabs` on (docs/REMOTE.md) the voice is
ElevenLabs' again, as described below.

The ElevenLabs voice (`functions/src/listen.ts`): Finley, "Articulate
Anchor", a calm, crisp British voice made for explainers, on Eleven v4, its
newest model. Each clip is made once, for every reader alike, kept in
Firebase Storage under the hash of its words and voice, so a card whose
words change is read anew and nothing else is ever paid for twice; the
readers who listen have their next days' cards made ahead of them twice a
day (`listenAhead`), so playing starts at once. ElevenLabs charges by the
character ($0.08 for a thousand on v4): a card is about 390 characters, about
three cents, so a day of five read for the first time is about sixteen
cents, and the same cards read to a thousand readers cost nothing more; the
whole bank, read once, would be about 2.2 million characters.
What it may read is held to so many characters a month and a day
(`functions/src/limits.ts`, under the plan's own allowance), with a hard
stop; past it, what was made still plays and the rest is "not available
right now".

The key is the Actions secret `ELEVENLABS_API_KEY`, kept in Secret Manager
by the *Cloud deploy* workflow, which checks it by reading three characters
in Listen's own voice and says in its summary what ElevenLabs made of it.
Without a key the functions answer "not configured" and the app hides
Listen; with a key but no credit bought yet, Listen is calmly "not available
right now" until the plan is bought, with nothing to deploy again. The
switch `listen` (docs/REMOTE.md) is off in the build and in
`remote/app.json`, and goes on once the key and the plan are in. Counted as
`listen started`, `listen card heard`, `listen finished` and `listen
stopped` (docs/TRACKING.md).

## Books, read and heard

The day's cards are made to be looked at, and read aloud they lose what
makes them cards, so Listen stays off. A book is different: people read
fifteen minutes of one on the page, and listen to it walking or driving.
So a book of Books in pills has a longer way in beside its cards: its
summary, the real argument and the real examples of the book, about 2,200
words in five to eight parts, each with a title, in the cards' plain voice
(`tool/cards/summaries/<book>.json`, held to its rules by
`tool/cards/summaries.py`: the lengths, the edition its cards' cover is of
named first in its sources, short quotations, no dash joining two clauses,
no "it's not X, it's Y", none of the stock phrases). Five ship: the week's
free book when they were written, The Structure of Scientific Revolutions,
then the founders' most-recommended picks, Sapiens, Guns, Germs, and Steel,
Influence and Business Adventures. The bundler publishes each as a file of
its own, `web/cards/summaries/<book>.json`, named in the bank by the hash
of its bytes, and builds them into the app
(`lib/data/embedded_summaries.dart`), so the five open on a phone that has
never been online; a summary added or revised later is fetched when its
book is opened, and kept.

**Read.** The book's page opens on "Read in 15 minutes" (the minutes are the
summary's own, at 150 words a minute), then "Listen", then the summary's
parts in order, each read, still to read or for Astute+; its cards follow,
as they were. The reader (`lib/books/summary_reader.dart`) is a page of a
book: a bar with the title and the contents, a stroke a part that fills as
the reader goes, and a part to a page, its place in the book, its title,
its paragraphs in Figtree at 17.5 points with room between the lines, and
at its foot the next part's title. A swipe turns the page. Where the reader
stopped, and how far down, is kept on the phone (`SummaryShelf`), and the
next opening goes straight back there; the last page is the book read, and
its cards offered to make its ideas stay.

**Heard.** The same page reads the summary aloud (`lib/books/`): each part
is one clip, its title and then its paragraphs, asked of the server one
ahead of the voice and played through Listen's own queue (just_audio,
speech, the `audio` background mode), so it goes on with the screen locked.
The player is a sheet over the page: the parts, the one being read lit,
a stroke a part that fills as each is heard, the minutes left, back fifteen
seconds, play and pause, on to the next part, and Stop listening. Closed,
it leaves a small player over every screen, a tap from the whole one and a
cross from stopping; it steps aside while Today's deck is on the table,
while a screen of cards is open, and under any sheet, because nothing
covers a card. A part heard is a part read: the reader opens where the
voice stopped.

**Who gets what.** The week's free book (worked out on the server exactly
as the phones work it out, `bookOfTheWeek`, with a day's grace where a
phone's clock turns the week later) is free to read and to hear, and so is
the first part of any book. The rest is Astute+, through `requirePlus`
with the source `book summary` for a part read and `book audio` for a part
heard; with Astute+ taken there, the reader goes straight on.

**The voice, and what it costs.** ElevenLabs reads it
(`functions/src/books.ts`, the callable `bookClip`), in Listen's voice,
Finley, "Articulate Anchor", which a new account can use through the API
on any paid plan, on **Eleven v4 Turbo**: at $0.04 for a thousand
characters it costs half of v4, and of the models at that price it is the
most expressive by ElevenLabs' own account, the real-time twin of v4, where
Flash, the other, is made for speed. A summary is about
13,200 characters read aloud, so about **53 cents a book, once**; the five
together are 66,000 characters, $2.64. Each clip is kept in Storage
(`books/{hash}.mp3`, indexed in `bookClips/{hash}`) under the hash of its
words, its voice, its model and its settings: every reader after the first
hears the same file, a changed summary reads only the parts that changed,
and two readers asking at once wait for one reading. The book audio keeps
to its own month, `BOOK_AUDIO_MONTH_CHARS` (120,000 characters) in
`functions/src/limits.ts`, counted in `bookSpend/{month}`, under the 150,000
that ElevenLabs' Starter plan ($6 a month, $1 the first) includes on v4
Turbo; a book is begun only when every part of it still to be read fits in
what the month has left, so none is left half read. The server reads the
summary the bank names, from the copies the functions are deployed with
(`npm run data` copies `web/cards/summaries/`) or, for one revised since,
from the site, and only when its hash is the one named: the phone sends a
book and a part, never words.

The key is Listen's, `ELEVENLABS_API_KEY`: without it the function answers
"not configured" and the app hides listening for the sitting; with a key
but no credit, the player says calmly that listening is not available right
now, with the way to try again. The switch `bookAudio` (docs/REMOTE.md) is
off in the build and in `remote/app.json`: off, the summaries are read and
not heard. Counted as `summary opened`, `summary part read`, `summary
finished`, `book audio played`, `book audio finished` and `book audio
stopped` (docs/TRACKING.md).

## Liked, saved, and less like this

The heart and the bookmark used to be one gesture doing two jobs. A card
held down is now *liked* — a shelf of its own on the profile, and the thing
the personal deals lean towards, one like or one throw moving its subject's
weight by fifteen percent. The bookmark on the card *saves* it, to find
again. And a card thrown straight down, hard, is *less like this*, said
once with the way back; a throw that drifts downward on its way sideways is
not it. Likes and throws travel with the account.

## Friends, taken out

There were friends: a code to give and one to type, and a board each reader
published with every backup — the streak, the weeks kept, how far off the
confidence ran, the day's five as squares — for the friends who had the
code. They came out before the launch: a board with nobody on it makes the
app look empty, and comparing needed an account. They may come back as a
private challenge for two, through an invite link.

So the profile has no row for them, there is no friends screen, and backing
up publishes no board. The codes a reader added stay on the phone and in the
backup (`friendCodes`), shown nowhere. A board an older build published
stays at `boards/{code}` in Firestore (the code is `friendCodeOf`, six
letters worked from the account id) until its reader deletes the account,
which still takes it down.

## Invita un amico

A reader sends a friend a week of Astute+ and has one too, once the friend
has read a first day. It is behind the server's switch `invite`, off as
built and off in `remote/app.json` until RevenueCat's secret key is
deployed; even on, nothing shows while the server answers "not configured",
nor on a build that cannot show Astute+ (the web app).

- **Inviting.** In the profile, a box of its own between the reader's cards
  and the account: *Invite a friend — a week of Astute+ for you both*. It
  opens a sheet with the reader's code, made on the server the first time,
  the year's weeks so far, and *Send the invitation*: the system's share
  sheet with a line in the reader's language and
  `astutetheapp.com/invito?c=<code>` (copied where there is no sheet). The
  code is six characters drawn at random from digits and consonants with no
  vowel and nothing that reads as another (no 0/O, 1/I/L, U/V): it spells no
  word and says nothing about anyone.
- **Using a code.** The phone hands the link to the app on iPhone and Android
  (the site's `apple-app-site-association` and the manifest name `/invito`;
  `ios/Runner/AppDelegate.swift` and `MainActivity.kt` read the code as
  `WidgetOpen.inviteCodeOfLink` does), and the code waits, kept on the phone,
  for the first run to end and the switch to be on; then its sheet rises with
  the code in it. Or it is typed under *Have a code?*, which the profile shows
  to an account the server calls new that has never held Astute+.
- **The rules** (`functions/src/invite.ts`): one code per account, never
  one's own, an account made in the last week that has never held Astute+ in
  RevenueCat; nothing given until the friend's backup has a finished day;
  then a week each, through RevenueCat's REST API v1 as a promotional
  `astuto_pro`, each starting where the Astute+ already held ends, so a
  second friend's week is a week more. An inviter has eight weeks in any 365
  days; past that the friend still has theirs and the inviter's message says
  so. The friend's week is the evening's moment, on the purchase's own
  screen in its own words (given, until when, nothing to pay or cancel), and
  the card after the fifth offers nothing that evening; the inviter is told
  on the profile the next time it asks. The customer is read again at once
  (`Subscription.refreshCustomerInfo`), so Astute+ shows without waiting.
- **What is kept**: the code and its weeks (`invites/{uid}`), whose code it is
  (`inviteCodes/{code}`), the code a reader came with (`invited/{uid}`),
  written only by the functions and read by no phone, all of it gone with the
  account. Never in PostHog: the events say what happened, not with which
  code (docs/TRACKING.md §6.14).
- **To turn it on**: the owner makes a RevenueCat secret key (Project settings
  → API keys → + New secret API key, API version V1) and adds it in GitHub
  as the Actions secret `REVENUECAT_SECRET_KEY`; the *Cloud deploy* workflow
  keeps it in Secret Manager. Then `"invite": true` in `remote/app.json`, or
  for Android first `{"on": true, "audience": {"platforms": ["android"]}}`.
- **Apple.** The reward is free time and nothing else — no money, nothing
  asked about ratings or reviews — and the copy says so. But a code that
  opens Astute+ is close to what guideline 3.1.1 forbids ("their own
  mechanisms to unlock content or functionality, such as license keys"),
  which is why Google Play's reviewers' code is never offered on an iPhone
  (*Selling Astute+*). Referral weeks are common on the App Store; if App
  Review objects, the switch's audience turns it off for iPhone alone.

`tool/invite_shots.dart` photographs it in the app; the page is
`tool/site/invito_page.py`.

## The home-screen widgets

Four, drawn in the app's own type and colours. Every one of them is cards —
today's five, or the day's cards from Explore, the same for everyone — and
every card on one opens that very card in the app:

- **Today's card** — the next of today's five to read, which is the card
  Today opens on, drawn as the app draws a card: its subject's colour for a
  ground, the subject's mark and name over the question, a hard one dark and
  ringed, and at the foot the streak and the day's five as dots. Once the
  five are read it turns to cards from Explore, one at a time, moving on
  every third hour so it is not the same card all day, and the foot says
  where it is from. Small, medium, large, and the lock-screen rectangle on
  iOS 16+.
- **Today's five** — the day's five in their colours, in the order they are
  read, each with its subject's mark, solid with a tick once read, and how
  far the day has got; each card its own tap. Medium; and large, the five one
  above the other, each with its question.
- **Explore** — cards from Explore, the same for everyone and only today:
  two side by side, or four on the large one, moving on every third hour.
  Medium and large on iOS; resizable on Android, two or four as it is tall.
- **Streak** — the days in a row, large, and the week under it: seven dots,
  filled for a day read through, today's ringed. It keeps its number for as
  long as the app would, the freezes counted. Small, and on the lock screen a
  ring for the week round the number, and a line.

**No question cut.** A question is set as large as its words leave room for
(`Typeset`, on both phones), and where it needs more the foot goes first,
then a little of the margin, then the mark and the name; it is never set
under 12 points, and never broken in the middle of a word. The few that
cannot stand whole even so — fewer than one in a hundred on a small widget,
and one in eight on the lock screen of the smallest iPhones — end on a whole
word, and Explore's widget leaves them to another day.

**Moved from the server.** The sizes, the lines' height, the margin, the row
at the top and the one at the foot, the colour of a card still to read, the
hours from one card to the next, and whether the card widget turns to
Explore's: the numbers called `widget.` in docs/REMOTE.md, which the app
hands the widgets with everything else (`lib/remote/widget_knobs.dart`). A
widget the app has not spoken to yet has the build's own, which are the same.

**Where a tap goes.** A widget opens the app on a link that names it, and
on a card the card and where it lives:
`astute://widget?from=card.systemSmall&card=<id>&in=today` (or `in=shelf`)
on iOS — the whole widget's `widgetURL` on the small ones and the lock
screen, a `Link` per card on the medium and large — and the same three as
intent extras on Android, with a pending intent per card. The app asks for
it at launch, every time it comes back to the foreground, and when the phone
says a tap has just come in, since a tap on a running app and its return to
the foreground arrive in no promised order; asking clears it, so it is
followed once. The tabs land on it (`AstutoShell._land`):

- a card of today's five not read yet → Today, in front of the deck,
  wherever in the five it was; the others keep their order behind it
  (`AppState.bringForward`);
- a card of today's five already read → Today, with that card open over it
  in the viewer among the cards read so far, read back — the ones still to
  come are not turned over from there;
- one of Explore's → Explore, put back the way it opens, with that card
  open in the viewer among the day's, as a tap on it there opens it — first,
  when Explore no longer holds it;
- a card from a day that is over → Today, with that card open over it, on
  its own;
- the streak → Today.

Whatever was open over the tabs gives way, and a tap that comes in on the
splash, through the first run or on the come-back screen waits for the tabs.
Each is measured as `app opened from widget`, with the widget, the card and
where it lives. On iOS the link's listener is registered before every
plugin, because a launch's links are shown only to the first listener that
claims them, and it claims a widget's link so that Flutter does not also try
it as a route.

The widgets are native — WidgetKit on iOS, `AppWidgetProvider`s on
Android — and neither can run Dart, so the app hands over what they will
need through the `astut/widget` channel (`homeWidgetData`), at launch, on
coming back to the foreground, after every card and on leaving: today's next
card with its id, its colour and ink, and its subject's name as the reader
reads it; today's five, each with its id and question; for each of the next
fourteen mornings its five and the one it opens on; the streak, the last day
it stands with nothing more read, and the week; the day's cards from Explore
and each of those mornings' — the server's for today once it has answered,
and otherwise the phone's own pick, which is the server's too, less whatever
the reader has read; the widgets' own numbers; and every line they can say,
already in the reader's language. So they turn over at midnight whether or
not the app is opened — the week rolls a dot on, the five turn to the new
morning's, all still to read, Explore's to the new day's — and go quiet after
a fortnight rather than lying.

On iOS, before the app has ever handed anything over — or while the App
Group below is missing — today's card and Explore's are not blank: they read
the day's cards from `widget/days.json`, which the web deploy publishes
beside the app (`tool/widget_days.dart`, two months of it, every card with
its id, so a tap still opens that card, and the subjects' names in every
language of the app), and keep the last copy for when the phone is offline.

**Android** is `AstutWidget.kt`, `AstutStreakWidget.kt`,
`AstutFiveWidget.kt` and `AstutShelfWidget.kt` over what they share: one
widget at every size the launcher may show it at (`DrawnWidget.kt`), the
cards and how one is laid out (`Cards.kt`), and the type (`Type.kt`). A
launcher cannot load an app's typefaces — Android leaves them out of what a
`RemoteViews` may ask for — so the app draws the words itself, in its
Fraunces and Figtree, and hands them over as a picture (`Sheet.kt`), with a
description for whoever has the screen read out. The grounds are drawn white
and tinted by the provider, since `RemoteViews` cannot recolour a shape. The
receivers are in the manifest, named in the widget picker in all thirteen
languages; the picker shows a sample of each (`drawable-<language>-nodpi`,
and on Android 15 and later the reader's own cards), and so does the dialog
that adds one from the app. `MainActivity` is single-top, so a tap on a
running app arrives in `onNewIntent`. `.github/workflows/android-check.yml`,
run by hand, builds a debug APK and draws the widgets.

**iOS** is the `AstutWidgetExtension` target in `Runner.xcodeproj`, built
from `ios/AstutWidget/`: the four widgets in one `WidgetBundle`
(`AstutWidget.swift`), the views they draw (`AstutWidgetViews.swift`),
their names in the widget gallery in every language
(`Localizable.xcstrings`), the fonts, taken from `assets/fonts/`, its
`Info.plist`, its entitlements, and an xcconfig that reads Flutter's
`Generated.xcconfig` so the extension carries the same version and build
number as the app — App Store Connect refuses an upload where they differ.
The target was written into the project file by hand, and Runner embeds it
as a foundation extension and depends on it, so `flutter build ios` builds
both. Both the app and the widget carry the App Group
`group.com.astuto.app` in their entitlements: `AppDelegate.swift` writes
the hand-over into the group's defaults and asks WidgetKit to reload; the
widgets' timeline providers read them back.

**Drawn once, copied by a tool.** The subjects' marks are the app's
(`lib/data/subject_icons.dart`), written down for both phones by
`tool/widget_marks.py`; the words an Android widget says on its own are the
iPhone's (`Localizable.xcstrings`), by `tool/widget_words.py`. The sheet that
offers the widget (`lib/widgets/widget_ask.dart`) draws the very one that
arrives, line for line (`lib/widgets/home_widget_face.dart`).
`test/widget_marks_test.dart` fails while any of them differs from the app.

**Seeing them without a phone.** `flutter test tool/widget_samples.dart`
writes what the app hands over for a few readers, short and long questions,
in English, German, Italian, Japanese and Russian
(`tool/widget_previews/samples.json`). From those and the widgets' own code:

- `tool/widget_previews/draw.sh`, on a Mac, draws the iPhone's on the home
  screen by day and by night, tinted, in StandBy, at every size an iPhone or
  an iPad has, the days the reader is away, and before the app has run; and
  counts the questions each size would cut, over a twelfth of the bank, or
  all of it with `EVERY=1`.
  `.github/workflows/widget-previews.yml` runs it on every change and
  publishes the pictures on the `widget-previews` branch; the `widgets` job
  of `ios-check.yml` does from any branch, by hand.
- `tool/widget_previews/android/draw.sh`, on anything with Java and the
  Android SDK, does the same for Android's, in the phone's own drawing code
  without an emulator, and with `gallery` makes the picker's samples again.

Two things the tree cannot do by itself:

- **The group has to exist.** The App Store Connect API can turn the App
  Groups capability on — `codemagic.yaml` does, on both App IDs, before it
  mints the profiles — but has no call that registers a group or ticks it
  on an App ID. That is done once at developer.apple.com → Certificates,
  Identifiers & Profiles → Identifiers: register the App Group
  `group.com.astuto.app`, then on each of `com.astuto.app` and
  `com.astuto.app.AstutWidget` (the build registers the second if it is
  missing) open App Groups → Configure and tick it. Until then the build
  checks the profiles, leaves the group out of both entitlements instead of
  failing at signing: today's card and Explore's show the day's cards
  from the web, still opening the card tapped, and the streak and the five
  ask for the app to be opened.
- **Compiling it needs a Mac**, so `.github/workflows/ios-check.yml` runs
  `flutter build ios --release --no-codesign` on a GitHub macOS runner, by
  hand, and lists what was embedded. It signs nothing and uploads nothing; it
  only says whether the project as checked in still compiles, which a phone
  cannot. Its `widgets` job builds the extension by itself in a minute, beside
  its pictures.

## Selling Astute+

The app sells one entitlement through RevenueCat and knows nothing about
product ids: it asks the current offering for a yearly and a monthly package
and believes the store about who has paid. So the whole setup lives in two
dashboards, and has to agree with three names here.

- **App Store Connect**, app Astute: a subscription group *Astute+* with
  two auto-renewable subscriptions, `com.astuto.app.plus.yearly` (a year,
  €29,99, an introductory offer of two free weeks) and
  `com.astuto.app.plus.monthly` (a month, €3,99, no offer). The ids carry
  the bundle id so they can never meet another app's in the same account.
  The app says the free days the store reports, so a trial changed here is
  said right without a new build; before the store answers it says
  `kTrialDays`, fourteen, which is what the offer should be set to. Google
  Play's year carries the same two weeks as an offer on its base plan, for
  new customers.
- **RevenueCat**, in a project of Astute's own: the App Store app with
  bundle `com.astuto.app` (its public key is `REVENUECAT_IOS_KEY` in
  `codemagic.yaml`), the account's In-App Purchase key uploaded to it, both
  products imported, one entitlement named exactly `astuto_pro`
  (`kPlusEntitlement`) with both attached, and the `default` offering, set
  as current, holding an *Annual* package for the year and a *Monthly* one
  for the month.
- **Beside the price**, Apple wants a way to restore and links to the terms
  of use and the privacy policy, in the app and in the listing (3.1.2). The
  paywall's last line carries all three; the terms are Apple's standard
  licence and the privacy policy is `site/privacy.html` on this site
  (`lib/legal.dart`), in English and Italian, naming every service that
  handles a reader's data — a test holds it to that list. The listing's
  description needs the terms link too.
- **Google Play's reviewers** must see what is sold, may not pay and may
  not use a free trial, and Astute has no sign-in to lend them. So the
  Android app takes one code, written only into Play Console → App content
  → App access: long-press the ASTUTE+ badge on the Astute+ screen, type it,
  and Astute+ is on for that phone (`lib/sync/review_access.dart`). Only
  its SHA-256 ships; the code is in Play Console and not in this
  repository. An iPhone never asks — Apple's reviewers buy in the sandbox,
  and Apple does not allow codes that open what the app sells.
- **Nothing to sell is not Astute+ for nothing.** When the store has put no
  plan on sale, a store build shows no plan and no price at all, only that
  the store could not be reached and a way to try again; only a debug
  build shows the plans as sold and unlocks locally, so its gated screens
  can be seen. And the developer tools at the foot of the profile, which
  can switch Astute+ on, are in no build that does not ask for them with
  `--dart-define=DEBUG_TOOLS=true`: not the App Store's, not Google
  Play's, not the site's. Only the TestFlight builds ask, and an iPhone
  shows them only on an install from TestFlight or Xcode. Apple's
  reviewers install with a sandbox receipt too, so the build sent for
  review comes from the other Codemagic workflow, *iOS · App Store (for
  review)*, which does not ask (see *Debug tools*, under *What is not real
  yet*).
- **A way out of the account**, which Apple requires inside any app that
  makes accounts (5.1.1(v)): *Delete account* at the foot of the profile's
  account rows. Whoever signed in with Apple or Google confirms with the
  same sheet — Firebase deletes a sign-in only on a fresh session, and
  Apple's fresh authorisation is what revokes the app's access to the Apple
  ID (that needs Apple's key on Firebase's Apple provider; without it the
  account is still deleted). Then the backup and the board go, the sign-in,
  the store's hold on the account, and everything on the phone. A board the
  deployed rules will not let its owner delete is emptied instead.

**Checking it from the phone.** The debug section at the foot of the
profile reads back what the store answered: whether it did, the offering,
the product, price and free days of each plan as the store priced them, and
whether the entitlement is active. A plan that reads "not in the offering"
is a RevenueCat package missing; one whose price never arrives is an App
Store product not yet *Ready to Submit*. The first subscriptions go to App
Review with an app version, attached on the version's page.

**The paywall's two lines.** Under what Astute+ is, the evidence, only
as far as it holds up: calibration — how sure you are against how often
you are right — can be measured and trained with feedback, as forecasting
research does (Tetlock, Mellers), and Astute measures yours. No percentage:
the Good Judgment Project's training effect is disputed (Hauenstein et al.,
*Psychological Science*, 2025). And under the button, beside "Cancel any
time", that the app warns two days before the charge — the warning it
arms (`AppState.trialWarning`, a notification at the reader's hour two days
before the store's trial turns into the year, whatever the daily nudge's
switch says), said only on a plan that starts with free days and to a
reader it can notify. The price, the month the year comes to, the saving
("SAVE 37%") and the free days are all the store's own: a price changed in
App Store Connect or Play Console is said right with no new build
(`yearlySaving`, from the store's two prices). The site's plan picker is
written by hand and is not.

**The web's word.** The web app sells nothing; its paywall says where
Astute+ is, as the stores stand (`kAppStoreOpen`, `kGooglePlayOpen` in
`lib/store_links.dart`, held to the site's switches by
`tool/remote/test_app.py`): on Android now, the iPhone app on its way.

## The new reader's gift

Behind `trial.reverse`, off as built (`lib/state/gift.dart`, the screens
in `lib/screens/gift_pages.dart`). What Astute+ adds is only understood by
using it for days; the first run's offer asked for it after one card. With
the switch on, where the first run would offer the store's trial — after its
one card — a new reader is *given* Astute+ for fourteen days instead: "Astute+
is yours for 14 days. No card, nothing to cancel.", the days on the trial's
own rail (today, the thirteenth's note where it can reach them, the
fifteenth: the free plan again, nothing charged), and one button to the
five. Nothing is bought and the store knows nothing of it: it is held on the
phone (`AppState.giftFrom`, its first day), and `isPlus` is the plan or the
gift while `paidPlus` is the plan alone, which the paywall sells against —
so a reader in their gift can still buy, and the profile's plan row says
"Astute+ · a gift until …" and opens the paywall, not the store's screen.
The server is told the plan as each morning has it, and a day it dealt the
night before as Astute+'s is not taken for a free reader's.

- **Who.** A new reader, in the first run: never one the store ever held
  Astute+ for (a trial or a plan, running or over), never twice on a phone
  (a sign-out takes the gift with the reader, and the phone remembers it
  gave one), never on the web's preview. A gift given is never taken back by
  the switch.
- **Honest on every phone.** The first day travels in the account's backup
  (`ReaderSnapshot.giftFrom`), and a merge keeps the earlier: signing in on
  a new phone keeps the days the first one gave and gives no more. A phone
  reinstalled without signing in keeps nothing, as with everything else the
  app keeps; the store's word that it once held Astute+ for the reader is
  the one memory left, and it is honoured.
- **The last two days.** One quiet line under the finished day's name
  ("Astute+ is yours for 2 more days.", then "Last day of Astute+."), and on
  the thirteenth, for a reader with the nudge on, that morning's nudge says
  it in its title: the gift's one notification.
- **The morning after.** Before the five are begun, once, within two weeks
  of the end, and once the store has answered: "Your 14 days of Astute+.",
  the reader's own numbers — cards read, days read of fourteen, points off
  and where they started, moves missed and then got right — then what goes
  back to the free plan (three of the five at random, misses waiting in
  Explore rather than coming back, the assistant), "Keep Astute+", which is
  the paywall in its place, and "Continue for free".
- **The store's own trial on top.** RevenueCat sells the year with the
  store's introductory offer; a reader who never had it is still eligible
  after the gift, so buying the year on the fifteenth starts the store's
  fourteen free days, and the paywall says so at the store's own terms.

## Explore's end, for the free plan

Behind the number `explore.freeCards`, nought as built (no end;
`lib/explore/blocks/core/feed_cap.dart`): with a number, once the cards a
free reader has read today beyond the day's five reach it, Explore's endless
flow lays no more bands and a calm card stands where the next would have
been — "That's Explore for today.", how many were read, more tomorrow, and
"With Astute+, Explore has no end." with the door to the paywall. Soft:
what is on the page stays open, the shelves above it are as they were, and
nothing is taken away under the reader's finger.

## Being found: the store listing, and a card a day

The words in the stores are kept beside the app, in `store/listing.md`, in
English and Italian, and `store/check_listing.py` holds them to the app as
it is: every number they say (the twenty subjects, the five cards a day and
the two a free day chooses, the fourteen free days, the two minutes, the
thirteen languages, the cards drawn) is read from the code and compared,
each Google Play description has to say the first of them and that the
cards are in English, and a feature behind a switch that is off in
`remote/app.json` may not be named at all. Google Play's own rules for the
title and the short description are held too, and `store/play_it_en.md`,
the page the owner fills the Play Console from, has to carry every field
word for word (`python3 -m unittest store/test_check_listing.py`).

The listing's pictures are the app itself: `tool/store_shots.dart`
photographs five screens on an Android phone (its status bar, the camera's
hole, the gesture bar), in the language `LANG_SHOT` names, with the drawn
cards as `tool/cards/card_check.cjs` photographs them bare in the same
language; `store/compose_shots.py` sets each in a plain Android phone under
a caption written by hand, as the 1080 × 1920 pictures in `store/play/`.

`tool/marketing/card_video.cjs` makes a drawn card into a vertical video
for TikTok, Reels and Shorts, about twenty seconds, and
`tool/marketing/README.md` says how one is made and posted each day. The
drafts for the launch the owner sends himself (Show HN, Product Hunt,
LessWrong and the forecasting forums, the creators the cards come from, a
message asking friends for the first reviews) are in `docs/launch/`, each
with what has to be true before it goes.

## Astute+ on the web, and the account page

`/account` is a reader's Astute on the web: the same account as the app,
signed in with Apple or Google through the same Firebase project; the
record from the backup the app keeps at `readers/{uid}`, and the gap from
the board it publishes; the plan from RevenueCat; and Astute+ for sale
through RevenueCat's **Web Billing**, which charges through Stripe and
writes the same entitlement, `astuto_pro`, to the same customer. The app
identifies readers to RevenueCat by their uid, so a subscription bought on
the site is the app's own at its next launch, and one bought in a store
shows on the site. Apple lets an app honour what was bought elsewhere as
long as the same thing is sold in-app and the app never sends anyone
elsewhere to buy it (3.1.3(b)); Play is the same in spirit. So the site
sells, and the app does not mention it.

The page is `site/account.html`, `site/assets/account.css` and
`site/assets/account.js`; Firebase's SDK comes from Google's CDN, and
RevenueCat's is vendored under `site/assets/vendor/` (MIT), served from the
site like the fonts. The two public keys it needs are in
`site/assets/keys.js`, and with either empty the page says accounts on the
site are not connected yet. There is no server: RevenueCat's SDK talks to
RevenueCat, Firebase's to Firebase, and Stripe's webhooks are RevenueCat's
to answer. Deleting an account from the page does what the app does — a
fresh sign-in, Apple's token revoked, the backup and the board removed, then
the account — and, like the app, does not cancel a subscription.

The page reads the same without a script, and is `noindex` until the first
purchase has gone through end to end; then the pricing section's Download
links on a computer can point at `/account?plan=yearly` instead of the code
to scan.

**Setting it up**, in the dashboards, once:

- **Stripe**: an account for TheBaleCompany, activated (business details,
  IBAN), with Stripe Tax on so VAT is collected where it is due.
- **RevenueCat**, project Astute: *Apps & providers → + New → Web Billing*,
  connected to that Stripe account. Two products, `plus_yearly` (a year,
  €29.99, fourteen days free; a Web Billing product's trial cannot be
  changed once it is made, so a new length is a new product) and
  `plus_monthly` (a month, €3.99), both
  attached to the `astuto_pro` entitlement, and packaged as *Annual* and
  *Monthly* in the offering the web app sees as current. The web app's
  public API key goes into `keys.js` as `REVENUECAT_WEB_KEY`: the sandbox
  one (`rcb_sb_…`) first, which charges Stripe's test card 4242 4242 4242
  4242 and makes the page say *Test mode*; the production one when it is
  time.
- **Firebase**, project `astuto-3d398`: *Project settings → Your apps → Add
  app → Web*, named *Astute site* — its `apiKey` and `appId` go into
  `keys.js`. *Authentication → Settings → Authorized domains* gains
  `astutetheapp.com`. *Sign-in method → Google* wants a web client, which
  Firebase makes. *Sign-in method → Apple* wants, in the Apple developer
  portal, a Services ID (say `com.astuto.app.web`) with Sign in with Apple
  on for the domain `astutetheapp.com` and the return URL
  `https://astuto-3d398.firebaseapp.com/__/auth/handler`, entered on the
  provider beside the key it already has.
- **The app**, to be complete: an entitlement whose store is `rc_billing`
  is managed on the site, and the Astute+ screen should say so instead of
  pointing at the App Store or Play. Nothing else changes.

## What the app measures

Nothing, unless a key was built into it. `lib/analytics.dart` is the one place
that decides, the way `lib/cloud.dart` is for Firebase: no `POSTHOG_KEY`, no
measurement — not "measurement into a project that does not exist", but every
call returning without doing anything. That is what a fork gets, what a
checkout gets, and what all 266 tests run under, which is why none of them
reaches the network.

    flutter build ipa      --dart-define=POSTHOG_KEY=phc_xxx
    flutter build appbundle --dart-define=POSTHOG_KEY=phc_xxx

The key is public in the same way the RevenueCat keys are: it names the
project to write into and reads nothing back. `POSTHOG_HOST` picks the region
and defaults to the EU one; a project made in the other region and pointed at
from here accepts nothing and says nothing, which is a long afternoon. The
TestFlight build takes it from `codemagic.yaml`, beside the RevenueCat keys;
a build made anywhere else has none. Astute's project sits in a PostHog
organization of its own: the free plan allows one project per organization,
and the account's other app has the first.

**Three rules hold at every call site.** It never throws and never blocks —
measurement is not a feature the reader asked for, so it may not cost them a
frame. It is off until told otherwise. And it carries no prose: ids, counts
and enums go out; the name the reader typed, their email, their friend code,
the text of an answer and the reason they wrote beside it do not. A card is a
pill id and a subject. What a reader *said* is theirs, and there is a test
that types a sentence into an answer and fails if it appears anywhere in what
was sent.

**The funnel is the app's own shape.** A day dealt, with how much of it is a
re-asking. A card advanced, with its place in the five, so the drop-off inside
a day reads as a curve rather than one completion rate. A card answered, with
the confidence but never the reason. The day finished, with what it was worth
rather than what the reader now holds. Then the things that decide whether
there is a second week: a rung reached, a freeze earned and spent, a plan
changed — and `pill said`, a card that left the phone and was said to
somebody, which is the one number this app is actually for.

The paywall takes the gate that opened it as a required argument rather than a
defaulted one, so `sixth card`, `journey`, `archive`, `see the plans` and
`calibration` can be told apart. A default is how a fifth of the traffic ends
up labelled `unknown` by the end of the first week.

**Screens are named by hand.** The three tabs and the steps of the first run
are one route and the rest are unnamed pushes, so a navigator observer
reporting routes would say `/` and call it a session. `ScreenView`
(`lib/measure/screens.dart`, exported by `lib/widgets/ui.dart`) names each
one where it is built, which means a screen reachable from two places is
still one name; a `ScreenObserver` on the navigator only tells each screen
when something has been pushed over it. A visit sends `$screen` as it begins
and `screen left` as it ends: the time in front, how far down it was
scrolled, the drags and taps, and where the reader came from and went.

**Nothing is measured before a yes.** Nothing is asked before a card. At
the end of the first day — after the day's celebration and after the
reminder's question, which goes first — a calm card on the finished day's
shelf asks whether Astute may measure how the app is used: "Help make Astute
better? We count how the app is used, with no advertising and never your
name", with No, thanks and Yes, share side by side and of one size, in all
thirteen languages (`lib/widgets/consent_card.dart`). It is not in the way:
the shelf is all there around it, and no answer is a no. It stays on the
shelf, day after day, until it is answered. PostHog is not even set up until
the answer is yes: nothing is captured, queued or sent before it, and
nothing after a no. What is stamped on every event, where the install came
from and who the reader is are kept on the phone and said the moment a yes
starts it.

**The first steps, counted without knowing who.** Whether the start of the
app works is counted on our own server, as Today's five counts its crowd:
five steps of a phone new to the app — the first open, the welcome left for
the first run's question, the first run's questions answered, a first day
read, and a return the day after the first open — each sent once as a plain request with the step and the date and
nothing else, no account and no id of the phone, and added to that day's
total in `steps/{day}` (`lib/measure/first_steps.dart`,
`functions/src/steps.ts`). Only from an install the App Store or Google
Play made. They say nothing about anyone, so they are counted whatever the
answer about usage data, and the privacy policy says so.

**The reader's switch** in the About box of Profile is the same answer, off
until the reader has said yes. It is applied the moment it moves, and
written back after a sign-out — sign-out clears every key the app holds,
and a choice a wipe undoes is a delay rather than a choice. It turns off
everything below as well.

**No replays.** Session replay is off: a recording of a reader's screen is
more than the count of what they did that they agreed to. A build can turn
it on with `--dart-define=REPLAY=true`, and none does; it then records only
after a yes, with every word and every picture hidden, under
`PostHogWidget`.

**Errors.** Every error the app does not catch — Flutter's, Dart's, the
isolate's and the phone's own — goes to PostHog's error tracking with the
steps that led to it. The ones the app catches and carries on from (a backup
that failed, a store that would not answer, a sign-in or a purchase that
broke, an account that would not delete) are sent with `Analytics.error` and
where they happened.

**What else is measured, and how finely.** Every card event carries the
card's own tags (`AppState.cardFacts`): its subject, genre and strand, the
principle it teaches, its difficulty and kind of question, era, region, hook,
mood, numeracy, abstraction and shelf life — and, when it is one of today's,
its place in the five and why it was dealt (the reader's own, at random, or
a review). A card is *viewed* when it comes
up and *advanced* with how long it held the reader; answered with how long it
took. The day says which slot each card fills; the end of the day how many
were right and wrong. A streak that breaks is said once, milestones and
records when they happen. The first run is measured step by step and scene by
scene, with how long each held the reader and the scene Start reading left
from (`intro skipped`, `at_scene`). The
paywall says which plan was picked, how long it was open, how it was left and
which link was opened; the store says what it put on sale and every change to
the subscription — trial, renewal switched off, billing issue, expiry. Then
the health of the app: the time to the first frame, Firebase starting, the
store answering, the cards refreshing from the site, backups failing, and
which reminder or widget brought the reader in — for a widget, the card
tapped and where it lives — and which widgets they have placed. The
profile in PostHog is kept to counts and choices — plan, streak, rung, what
is set up — and a handful of them ride on every event.

How each card was read is said as it leaves: the time on its front and its
back, the turns, the hint, an answer taken back before it was committed, how
much of the back was in sight. Explore says which shelves were actually on
screen and for how long, not only which cards were opened. Each sitting is
summed up as the app leaves the screen, with how it was opened and how
smoothly the phone drew; and every install says where it came from, so the
review and test phones can be filtered out. Every event, its properties,
where it goes and what it costs in PostHog's quota is in
`docs/TRACKING.md`.

On the web the plugin brings no library of its own, so
`lib/utils/analytics_boot_web.dart` puts posthog-js on the page and starts it.
Nothing waits on it: a blocked CDN or a dead network costs the preview its
numbers and not its first paint.

**What the App Store is told.** `ios/Runner/PrivacyInfo.xcprivacy` says the
same in Apple's terms, for the privacy report Xcode makes from an archive and
the answers App Store Connect asks for: the account id; a device id (the
notification token, and PostHog's id for the install); the email and the
name a sign-in brings, and the name chosen in the app; the friend codes,
which Apple counts as contacts; what the reader does, for the backup, the
dealer and PostHog; the reasons written on cards and the notes on reports;
purchases; coarse location — where the reader lives, to the city, when they
allow it (docs/PLACES.md), and the country and city PostHog works out from
the IP address; and crashes, timings and other diagnostics. All of it is linked to the account,
and none of it is used to track. It also says why the app reads
`UserDefaults`: its own, through shared_preferences (`CA92.1`), and the App
Group it writes the widget's data into (`1C8F.1`). The widget has a manifest
of its own, which collects nothing and gives the same two reasons. Something
new sent anywhere goes into the manifest and into `site/privacy.html`
together.

## The mix, one layer down

Artboard 86a, and the third screen of the onboarding. A subject is too coarse
to pick with: two readers both ask for Space and one of them means rockets
while the other means how big the thing is. The wheel before it cannot tell
them apart, and a day dealt from "Space" serves neither.

So every subject carries six **genres**, and every genre three **strands**
under it — 108 and 324 of them, in `lib/data/genres.dart`. They are in
English, like the cards: these are names of things to write about rather than
words the app says for itself, so the chrome around them is translated
thirteen ways and a genre is content.

The screen is a reading of the wheel rather than a second, unrelated list.
The subjects are in the order the reader just put them in, and one asked for
more is **drawn larger** — the planet runs from 26 to 61 points across, off
the same number the wheel wrote down. A subject dragged to nothing keeps a
dimmed line at the foot of the list rather than vanishing, because a subject
that disappears reads as one the app does not have.

Everything starts on, as the wheel does: the reader is turning things down,
not building a deck out of nothing. A tap skips a genre. A **hold** opens its
three strands *in place*, on a line under the row rather than in a sheet over
it — there is no backdrop and no Done button, and the list keeps its position,
so the six a reader is comparing against stay on screen. A genre with some of
its three turned off carries a small count; one with all three carries
nothing, because a badge on every genre says nothing at all.

It is also the last thing the onboarding asks. There used to be a third
screen after it — *what you already know*, three answers a subject — and it
has gone. It asked the reader to rate themselves before they had seen a
single card, at the one moment they had least to go on, and then never asked
again: the answer aged from the first morning and nothing updated it. The
app already knows what it was trying to find out, and knows it from what
actually happened — which subjects the reader gets right, and how sure they
said they were. `topicLevels` still reaches the dealer and still travels in
the backup, so a reader who set it keeps it; what is gone is the screen that
asked. And the measurement now fills it: `measuredLevels` takes a subject's
last eight judgements, once there are four, and sets its level from them —
three in four right is solid, two in five or fewer is curious — over
whatever the reader said. A subject they have never been asked about keeps
what they said, or the middle.

The choice is stored as what was turned **off**, not what was left on. A genre
added in a later build then reaches everybody, instead of being hidden from
every reader who chose before it existed. It travels in the backup under the
same rule as the mix — the decision made most recently wins — because a union
would quietly resurrect a genre this phone turned off.

## What is not real yet

These are declared in the UI rather than faked:

- **Notification delivery.** The permission is asked for and the token is
  registered, so a phone can be reached — but nothing sends yet. Deciding who
  gets what, and when in their own timezone, is the work that remains.
- **Email sign-in.** Not offered. Apple and Google are wired, behind the
  intro's quiet *Sign in* under Start reading, rather than an email button
  with nothing behind it; nobody is asked to make an account before a card. Firebase's email link needs a domain
  of ours with universal links, since Dynamic Links was retired.
- **The nightly pipeline has not run for real.** The pipeline that grows
  the bank is built and tested against a canned model; the first real night
  needs an `ANTHROPIC_API_KEY` in the repository's secrets and Actions
  allowed to open pull requests. The bank itself no longer waits on it: in
  September 2026 it was grown by hand to 3,410 live cards, at least ten on
  every one of the 324 strands — five from a first round, and five from a
  second, harder one written for a reader who has already read the first
  five (ids `-6` to `-10`, written 2026-09-27; 40% of its cards that ask are
  `hard`). Every half-subject of the second round was checked by a critic;
  the claims nobody could confirm from a source are listed in
  `tool/cards/UNVERIFIED.md`, to be checked first.
- **The kept signing key.** Optional. Without it `codemagic.yaml` signs as it
  always has: it revokes every distribution certificate in the account and
  mints a new one, which needs nothing set up but fails, with ITMS-90035,
  any build of any app in the account that is still waiting for App Review
  (Improvy 1.16.0 (40) and 1.17.0 (49) were refused that way). With a key
  kept in Codemagic as `CERTIFICATE_PRIVATE_KEY`, group `signing`, Secret,
  the same certificate is reused and nothing is revoked.
- **A build started from here.** Optional. The builds are started by hand on
  Codemagic; with its API token kept as `CODEMAGIC_API_TOKEN` in the
  repository's Actions secrets, *App build (Codemagic)* in the Actions tab
  starts the same one, from main, and is green once it is on TestFlight
  (`.github/workflows/app-build.yml`, `tool/release/codemagic.py`).
- **The App Group in the developer portal.** The widget target, its
  entitlements and the signing are all in the tree, but the group
  `group.com.astuto.app` has to be registered and ticked on both App IDs
  by hand, as described under *The home-screen widgets*. Until it is, the
  build leaves the group out rather than failing at signing: today's card
  shows the question of the day from the web instead of the reader's own,
  and the streak and the five ask for the app to be opened.
- **Depth under every strand.** Every strand now holds at least ten live
  cards, so a reader who turns everything off but *Space · Rockets* is dealt
  ten of their own before the dealer reaches for whatever is nearest. Ten
  is a floor, not a library: a strand that narrow still runs dry in a
  couple of weeks, and the generator writes towards the thinnest strands
  first.

Since the sections above were first written, three of the things listed here
stopped being true and are now real: accounts (anonymous, Apple, Google, with
the merge described above), the backup, and the plan, which comes from the
store through RevenueCat rather than from a bool the app wrote to itself.

**Debug tools.** The foot of the profile carries a temporary section — wipe
and restart, toggle the plan, and a readout of what the app knows about
itself: whether Firebase started and why not, the account id, the last auth
error, whether the store answered, and whether PostHog is sending, opted out
or not running at all. At its head are the looks to try on the phone itself
(`lib/state/debug_looks.dart`): *Today, day read: no top row*, the finished
day without the row over its card, so the card is bigger; *Today, day read:
share the day*, where the finished day is sent from — A as it ships, See
again and the share's mark over the shelf; B the mark alone; C the day's own
moment, a black screen right after the five with the day's picture, "Share
your day" and "Later", once a day and never over anything else asked that
evening (`lib/widgets/day_moment.dart`), with a way to see it at once; D the
day as a card after the five on the shelf, where the shelf lands the evening
it is finished; *Profile top*, Auto (A free · C Astute+), A, B or C; and
*What to learn*, five answers to the skills beside the way they ship, now
that the question of the aim is every reader's (above), each what becomes
of the skills beside it (`lib/widgets/learn_looks.dart`, what they read
from the answers in `lib/data/learn_reading.dart`) — A the Astute score
alone, no picker, no marks, no skill scores, nothing under the question,
Your journey opening on the score and its level; B the aim alone, asked at
the end of the first run too, nothing under the question, a line on the
cards dealt for it, and Your journey opening on its week in words and
counts; C nothing to pick, the skills ranked from the reader's answers,
right answers out of those given, the weakest to practise on five cards,
Your journey opening on the ranking and the free plan's profile on the
strong point alone; D the aim read: the four skills the aim takes
(`aimSkills`), ranked from the answers, where the reader sees clearly and
their blind spot under the question on either plan, and in Your journey,
Astute+, all four with five cards on the blind spot and the rest of the
profile; E a focus a week: one of the aim's four, Monday to Sunday, in turn
on the free plan and the one the reader slips on most on Astute+, its mark
on the cards that train it, a shelf of it among Explore's first (the
`focus` block, drawn in E alone), the day's own cards leaning to its genres
where the phone deals the day (the server's day does not know the week's
skill yet), its days on the profile and in Your journey, and on Sunday how
the week went and the next. B, D and E ask for the aim at the end of the first run.
In every look but Now an answer moves the Astute score alone. The camera is
`tool/learn_shots.dart`;
and *Card foot*, A line, B two lines, C buttons or D links
(`lib/widgets/source_foot.dart`), on cards in words and on drawn ones,
whose page is told it as `foot` as it was told the build's `SOURCE_FOOT`,
which still sets the way when none is picked; D ships, since the owner chose
it on 29 November 2026; *Share
picture*, the picture the day is sent as, A as it was, B the cards, C light,
which ships (Share my day, above); and *Hard cards*, ringed, which ships
since the owner chose it on 28 November 2026, or as today
(`lib/widgets/hard_ring.dart`): a hard card, wherever it is read — Today's
deck and shelf, the deck viewer, Explore's cards — front and back, dark,
ringed in its subject's colour, its subject's name in it and HARD in its
head, as Explore's shelf of the hardest draws them; on the day paper the
raised paper, a pale colour taken to its darker tone. A card in words is
drawn in those colours; a drawn card's page is told them as `hard`, and the
kit draws itself in them (its ground, its subject's colour as its ink, the
question in the light ink; on the day paper the ink taken down until small
words read in it, 4.5 to 1), while a page told nothing draws as it always
has. Every hard drawn page draws in the kit's ink and ground (`--k`, `--c`,
`--edge`), or in colours of its own that it lights up on the night ground
or takes down on the paper (`.kit-hard[data-theme=…]`), so it is right as
it was, ringed at night and ringed on paper: a new hard page is checked in
all three (`node tool/cards/card_check.cjs`, then `HARD=1` and `HARD=day`).
Its pictures are taken ringed too (`tool/cards/thumbs.cjs`, the colours
from `tool/cards/hard_env.cjs`), at night and on the day paper, beside the
ones of the card as it was, and named with a hash of their own
(`RINGED`, in `bundle.py` and `thumbs.cjs` alike, bumped in both when the
ring's look changes; `test_pages.py` holds them together): the finished
day's shelf, Saved, the archive and a card's page show the one for the
reader's paper inside the ring (Explore shows its cards in words), and a
hard card with none taken yet in words, ringed; the picture of the day sent
away keeps each card's own. The cameras are `tool/hard_card_shots.dart`,
`tool/hard_picture_shots.dart` and `HARD=1 node tool/cards/card_check.cjs`.
Under the looks, beside *Open the paywall*, *Preview: your first week* and
*Preview: your first month* open those two pages with sample numbers, on
either plan, keeping and counting nothing (`lib/screens/first_offer.dart`).
Each look shows at once and is kept on the
phone, through the wipe too; a build without the tools never reads them, so
a look kept by a TestFlight build is nothing to the App Store build
installed over it. It is needed in release builds, because TestFlight
builds are release builds, and the build testers get is the very binary then
submitted to the App Store. So an iPhone decides at launch (`readDebugTools`
in `lib/debug_flags.dart`, from `main()`): it asks `AppDelegate.swift` on
`astut/install` whether the install carries a sandbox receipt, which
TestFlight's and Xcode's do and the App Store's does not, and shows the
section only if it does. No answer within 300 ms is a no. Apple's reviewers
install with a sandbox receipt as well, which is why `codemagic.yaml` has a
second workflow, `ios-app-store` (*iOS · App Store (for review)*): the same
build made without the tools, the one to submit. No build has the section
unless it is made with `--dart-define=DEBUG_TOOLS=true` — only the
TestFlight workflows are, and a developer running the app passes it too —
except that the site, built without it, still shows it for a visit whose
address says `?debug`. Android asks nothing, so a Google Play build is
simply made without the flag. The decision itself is `debugToolsFor`, a
pure function tested case by case in `test/debug_tools_test.dart`.

## What the evidence says, and what follows from it

The app is built on three findings, not on a hunch about what feels useful.

**You cannot train general intelligence.** The large review of brain training
([Simons et al., 2016](https://journals.sagepub.com/doi/abs/10.1177/1529100616661983))
found gains only on the exact tasks practised. So the app does not claim it,
and reading facts is not treated as training.

**You can train away specific biases, and it transfers.** A single
interactive session reduced confirmation bias, the bias blind spot and the
fundamental attribution error for 8–12 weeks
([Morewedge et al., 2015](https://journals.sagepub.com/doi/abs/10.1177/2372732215600886)),
and trained students were 19% less likely to take the hypothesis-confirming
answer on an unannounced business case
([Sellier, Scopelliti & Morewedge, 2019](https://journals.sagepub.com/doi/abs/10.1177/0956797619861429)).
The interactive version beat the video. The ingredients that carried were
naming the bias, practice in varied contexts, and feedback on your own
errors.

**You can train calibration.** An hour of probabilistic-reasoning training
improved forecasting accuracy by around 10% on Brier score, sustained across
four years of tournament
([Mellers et al., Good Judgment Project](https://www.cambridge.org/core/journals/judgment-and-decision-making/article/developing-expert-political-judgment-the-impact-of-training-and-practice-on-judgmental-accuracy-in-geopolitical-forecasting-tournaments/123EB18425391D05FA6581FDBB3F309F)).
A 2025 re-analysis of the same data found the effects of training and teams
shrank, vanished or reversed once the questions forecasters chose to answer,
and when, were accounted for
([Hauenstein et al., Psychological Science, 2025](https://doi.org/10.1177/09567976241266481)),
which Mellers and colleagues dispute; so the site states no figure, says what
the 2014 study found, and links both.

### Three things that follow

**A day is mostly asking.** Four of the five cards ask something. One fact
opens it — a fact is a reason to come and it opens up a subject, but it is
not the training.

**A principle, not a card, is the unit.** `Principle` is what a card is an
instance of. Meeting base-rate neglect once, in a medical test, teaches
medical tests; meeting it in facial recognition and in hiring teaches base
rates. New contexts deliberately avoid the textbook version — the famous one
is the one people already have an answer for.

**A review is a new context, not the same card.** When a card comes due, the
deck brings back a *different instance of the same principle* where one
exists. Repeating the identical card tests whether you remember that card.

The journey reports **the moves you keep missing** — per principle, across
every context of it you have met, only the ones missed at least once —
because naming the move and showing your own record on it is the part that
carried to a real decision.

## How a card asks

A card either tells you something or asks you something first, and that is
modelled as a sealed `Challenge` rather than a kind flag with a drawer of
nullable fields:

| Challenge | The front of the card | Graded |
|---|---|---|
| `NoChallenge` | the question, tap to turn it over | — |
| `PickOne` | the options | index matches |
| `TypeNumber` | a number field and a unit | value within tolerance |
| `Estimate` | the same field, judged loosely | within a factor |
| `TakeASide` | two positions | **never** |

Each case carries only the data it needs and grades its own answers, so adding
a way to ask means a new subclass — and the switch that picks a card's face
stops compiling until that case is handled. Answers are stored as the raw
string the reader committed, so one store serves every kind.

`TakeASide` is ungraded on purpose. A debate card asks for an opinion, and
scoring an opinion would be telling the reader theirs is wrong; ungraded cards
stay out of the tally entirely.

Committing is what turns the card over; a stray tap will not, or the answer
could be reached without ever guessing. Getting it wrong on purpose is the part
that teaches, so the reveal names the trap before it explains. Your first
answer stands. A wrong pick is said the way a wrong number is — what was
picked, and what it is — and never as what other readers did: how each card
is answered is counted on the server, for the tools that check cards, and
none of it reaches the phone.

## What you got wrong comes back

An app that never re-asks what you missed is entertaining, not teaching.
Every graded answer schedules the card to return: wrong knocks it to the
bottom of a ladder — **2 days, 7, 21** — right moves it up one, and past the
top it retires. Two of the five cards a day are given over to cards coming
back, marked **AGAIN** so a repeat reads as deliberate. A card that has come
back has to be answered again; tapping will not open a reveal the reader has
to re-earn. Debates never return: there is nothing to get right.

## Calibration

After committing to a graded answer the card asks one more thing: how sure
are you? Five levels, 50 to 90, in one row where they fit. The answer taken
stays on the card while it asks: filled with the card's ink the instant it
is tapped, with a tick, a press and a light tap felt, the other options
dimmed and then folded away, nothing more taken until the card turns, which
it does as soon as the level is said. A drawn card does the same through
the kit (`Kit.sure`, docs/cards/kit). Each level said is appended to a judgement log
that is never rewritten — calibration is a track record, so answering a card
again months later is another data point, not a correction of the first. The
profile reports the only number in the app that says something about the
reader rather than the cards —

> You are overconfident by 17 points

— broken down by level: what you claimed against what actually happened.
Being right is a fact about one card. Knowing how often you are right is a
fact about you, and it is one of the few reasoning skills with evidence that
training transfers.

A debate card never asks, because an opinion is not something to be sure
about, and ungraded answers stay out of the buckets.

## Thirteen languages

The app speaks the phone's language. Every string a screen shows lives in
`lib/l10n/app_<locale>.arb` — English is the template, and Italian,
Spanish, French, German, Portuguese, Dutch, Polish, Russian, Turkish,
Japanese, Korean and Chinese carry every key it has; a test refuses a
language that falls short. Plurals are real plurals (Polish and Russian
have their `few` and `many`), and the numbers the canvas spells out —
"five read" — are spelled in each language rather than pasted from
English. `flutter gen-l10n` turns the files into `AppLocalizations`, and
`context.l10n` is the way to it from any screen.

The cards are not translated here. They are content, written by the model,
and they will be translated where they are written; the same goes for the
subject names, which are data the dealer matches on. The debug panel stays
English on purpose; the page on how cards are written is translated, like
the rest.

A phone set to a language the app does not have gets English. A string a
language has not translated yet gets English on its own, so a language can
arrive half done without a screen going blank.

## The path, and the week

Retention in an app that promises sharper thinking cannot be bought with
the usual machinery — a random reward, an infinite feed, a counter that
shames you. Those work on somebody who wants to be entertained, and this
app is for somebody who wants to be right more often. So the reasons to
come back are all evidence:

**The ladder.** Seven rungs, in `lib/state/progress.dart`, and not one of
them is about a subject. The five cards a day are mixed on purpose, so a
path made of chapters — fifteen cards on probability, then fifteen on
incentives — would have to break the deck to exist. Instead each rung is a
claim about the reader: *Reading*, *Answering* (you commit before turning
the card over), *Saying how sure*, *Calibrated* (what you say you know,
you know), *Holding* (it is still there weeks later), *Sharp*. Any five
cards at all carry somebody up it. The journey shows the rung, one bar
held to whichever requirement is furthest behind, and the single next
step — telling somebody four things at once is telling them nothing.
On the free plan the profile opens on the Astute score, read as the journey
reads it, with its week and its month, and under it the way into the journey,
"All your scores, week by week" — marked Astute+ but never locked: the score
above it is already the reader's own. On Astute+ it opens on the board: the
score, the days in a row and the cards read side by side, the days in a row
lit while they run, the number in the streak's orange with its flame
(`widgets/profile_top.dart`, `profileTopFor`, where the third top is kept for
comparison).
Lower down it keeps how well you know yourself: the level, the moves you keep
missing, whether the gap is closing and the week to go over again are all
the journey's.

**Weeks kept.** Five days out of seven keeps a week, and the record counts
the weeks in a row. The daily streak is the sharper number and the crueller
one: a flight or a fever, and two months are gone. Both are shown; only one
of them survives a life.

**The week.** `WeekScreen` reads the week back: days kept, how sure against
how right, whether the gap closed on last week, and the cards the reader was
sure about and wrong about. That last list is the page in this app most
worth going back to. It is reachable from the record and from the profile,
and on Sunday the finished day offers it directly, which is the one moment
a reader is already looking at what a day came to.

**Sunday's week, free** (`week.sunday`, off as built:
`lib/state/your_week.dart`, `lib/widgets/your_week_sheet.dart`). On Sunday,
once the five are read, a reader on the free plan is shown their week in a
sheet: the cards read, the right answers, how sure against how right (over
how many answers, said under it), the days in a row and the subject they did
best in, two to a row between hairlines; under them one figure only Astute+
shows, its name clear and the reader's own figure blurred — where they trust
themselves too much, else their blind spot, else what they still remember,
and none at all rather than a sample — a tap on it the plans; then "Review
the week", the week's first five gone over again as the journey's foot goes
over them, answered for the reader alone, and Close. A reader who missed
Sunday gets the week gone by on Monday morning, before noon, at a calm
moment: Today before its first card is thrown, or the day done. Once a week
(`weekShownFor`), never on Astute+, the first day or a week with nothing
read, and never on an evening something else has: a level, the first week's
page, the trial's offer, the reminder sheet or the store's rating sheet. The
shell raises it after the reminder's, the consent's and the account's own
sheets, in a sitting nothing else has asked in. To a reader without an
account it offers one in one line, "Keep your week on every phone", which
opens the sign-in sheet with Apple and Google under that title — the way back
to a reader who uninstalls, with no address of the app's own collected or
written to. The line is offered three weeks at most, never again once its
sheet is closed without an account, and never while `account.offer` holds
the account back. `week sheet shown` and `week sheet closed` count it.

**The nudge carries the question.** Not "three days in a row, keep it up" —
that is a message about the app's counter. The reminder is the first
question of the deck waiting, which is a message about the reader's own
head. The app plans a fortnight of them at a time (`reminderPlan`), each
with the first question of the morning it lands on, which on either plan is
the reader's own, dealt the way that morning will deal it for a reader who
has been away. On the days a lapse reaches it says something about the reader
instead of the app — day two, that the freeze is holding; day seven, the
card they were sure and wrong about; day fourteen, what two weeks came to —
never "we miss you", and after a fortnight it stops. Re-planned at every
launch, in the phone's language.

**The trial says when it charges.** A reader in the year's free trial, set
to renew, has one more notification in the plan: two days before the trial
ends, at their hour — "Your Astute+ trial ends in 2 days." — with the date,
the store's own price for the year and the way to stop it, Profile → Manage
subscription (`AppState.trialWarning`). It is re-planned whenever the
store's word moves: a trial started, cancelled or turned into the year. It
stays when the daily nudge is switched off, is given once, and comes late
rather than never when its hour has passed and the trial has not. A reader
it cannot reach gets one quiet line under their plan on the profile in the
trial's last two days instead, which opens the store's own screen.

**The stars, asked once.** The store's own rating sheet (`in_app_review`)
is asked for one time ever: at the end of a seventh day in a row, a moment
after the shelf lands, never in the session the question about
notifications was put — the app's sheet or the system's prompt — nor while
that question waits to come back (`AppState.shouldAskForReview`). Nothing
of the app's is asked first — Google forbids a question before its sheet,
Apple allows only its own — and Apple decides whether to show it at all.
Without it, the stars of a launch week come mostly from the readers who
left.

**The rung, where the day happened.** The ladder lives on the profile,
where nobody looks at the end of a day. So the finished day's one button
opens the journey, where the rung climbed today has today's date on it.

Judgements are dated and carry the card they were made on, so the week can
be read apart from the run, and a miss can be opened again. Both fields are
absent on judgements recorded before the app kept them, and everything that
reads them treats absent as unknown rather than as a reason to throw the
judgement away.

## What a card can offer on the reveal

- **A hint**, asked for without giving up and without turning the card.
- **A worked solution** as numbered steps, because a derivation nobody can
  follow is not an explanation.
- **Put simply** — a second way in for the ideas that genuinely have one: a
  concrete image, not the same words made smaller. Deliberately absent where
  the main explanation is already the simplest true version, since a button on
  every card becomes an excuse to write the first one badly.
- **What the other side says** — on a debate, the strongest case against
  whichever side you took.

## Reading the onboarding

The onboarding asks two things — how much of each subject (a handle per
subject, pushed up or down) and, one layer down, which genres and strands
to leave out — and never what the reader knows. `ReaderProfile`
(`lib/data/reader_profile.dart`) reads those two answers the way a person
would, rather than at face value:

- **The gap, not the number.** A mix left at the top everywhere says
  nothing. One subject held at the top while others came down says *this
  one is mine*: the subject is **claimed**.
- **Pruning is expertise.** Somebody who opens Space, turns off the Moon and
  keeps black holes knows the field well enough to have an opinion inside
  it. A subject pruned from inside is claimed too, and the strands left on
  in a pruned genre are the most precise thing the reader has said.
- **How many stayed.** Four subjects or fewer is a specialist, who wants
  depth, and every one of them counts as chosen; twelve or more is a
  generalist, who wants range.
- **Whether anything moved.** A reader who walked straight through told the
  app nothing, and it does not pretend they did.

Three things follow, on both plans:

1. **Everybody starts a notch above.** Nobody starts as a beginner: every
   subject in the mix starts at *some*, and a claimed one at *solid*. The
   dealer pitches each level above itself (`_fit`): at *some* a hard
   question is as welcome as a medium one; at *solid* hard comes well
   before medium; only a subject measured *curious* is mostly told and
   asked at medium. The first card an app puts in front of somebody decides
   whether it is taken seriously — a stretch reads as respect, an easy
   quiz as a toy. The measured level (`measuredLevels`) replaces the start
   as soon as a subject has four judgements.
2. **Hand-picked strands lean the draw** — the strands kept in a pruned
   genre by as much as about four likes, the genres kept whole in a pruned
   subject a little — from the first card, not the tenth.
3. **The first week opens on what they came for.** The first three days
   sharpen the mix towards its top (the weights cubed, squared, then to the
   power 1.5); from the fourth day the mix is exactly what was set, and the
   range they asked for arrives. A reader who said nothing opens instead on
   the subjects that hook most people — the mind, space, the body, the
   strange, the past — then gets the whole spread. That list is a
   judgement; replace it with what `mix set` shows readers push up.

The cards a free day deals at random follow the mix too: from the subjects
kept on, as much of each as the mix as it was set asks for, so somebody who
dragged Sport to nothing is not handed a Sport card at random, and somebody
who turned it down meets it less.

`onboarding completed` carries the reading's shape — how many subjects were
claimed and started solid, how many strands were picked by hand — never
which.

## The server

The phone dealt its own day from what the reader *said* — the mix, what
was pruned, what they liked — and read Explore off the bank it carried. It
never used what the reader *did*: how long a card held them, what they
threw on in a second, what a shelf showed them that they never opened. The
apps that feel like they know you are built on exactly that record, kept
where the thing that decides can read it. So:

**The trace** (`lib/sync/trace.dart`). Every gesture the app already
measures passes through `Analytics.capture` with its facts; the trace keeps
the ones that matter — card shown, opened, turned (and how long the front
held them first), a hint asked for, answered with its confidence, its time
and *which* option or number (the shape of the wrong answers tells a trap
from a slip), liked, saved, said, shared, thrown down, the shelves looked
at and how far down, the day started and finished, how long the app was
open — compacts them, and writes them in
batches to `readers/{uid}/activity/{UTC day}`, with the reader's presence
(their clock, whether they hold Astute+) at `presence/{uid}`. It is
batched (25 events or 20 seconds, and when the app leaves the screen), it
waits offline, and it carries no prose: never a reason typed on a card, never
a search. It is the reader's: nobody else may read it, it is cleared after
three weeks, and it goes with the account.

**The profile and the day** (`functions/`, Cloud Functions in
europe-west1). The server reads the backup, the trace and the presence into
the same three things the phone's own reading produced, only sharper: a
level per subject, measured where there is something to measure; a taste
over every tag, moved by likes and throws and — new — by dwell (a card that
held the reader twice their median is a card that took; one thrown on in a
third of it did not) and by cards shown and never opened; and the mix as
leaned. Two things keep that taste honest. A strand looked at within the
week is dealt at half its weight, so a liking is met again later rather
than tomorrow; and on about every other day (a coin seeded by reader and
date, the same on every server) one of the day's reads is an *explorer*: a
card from a strand the reader has never met, chosen on level alone with
the taste set aside, and named in the day (`explorer`), so the next
morning's trace says whether it took. A taste that only confirms itself
narrows to nothing; the server can only learn from what it showed.

The cards with a drawing — a page made with the card kit, to be played —
are the app at its best, and dealt like the rest they were rare: one day in
two held none, and two new readers in five met no drawing on their first
morning (a simulation of the server's own deal, 300 readers over a week).
Inside each subject a drawn card now weighs twice one of words alone, and
eight times in the reader's first seven days (`DRAWN_WEIGHT`,
`SHOWCASE_WEIGHT`, `SHOWCASE_DAYS` in `functions/src/deal.ts`, the same in
`lib/data/pills_repository.dart`) — with a subject's cards together
weighing what they did, so the mix stays the reader's and a subject is not
dealt more for having more drawings. A day opens on its drawn read when it
has one. The first week then holds about two drawn cards a day, where it
held fewer than one, and one new reader in twelve starts on a morning
with none, where it was two in five. A subject without drawings stays as
it was: art, cinema, language, music, philosophy, pop culture and sport
have none yet. Every
number in this is one line with its reason beside it — the dwell signals
are trusted only from five timed cards, the taste never moves past 0.6 on
one tag, the trace of the last three weeks with the second week at half —
and `functions/README.md` lists them. From that it deals the day by the
phone's own rules — the reader's own first, then on the free plan the rest
at random from the mix as it was set, seeded by reader and date so every
server agrees with itself — and writes it whole to `readers/{uid}/days/{date}`. A phone asks for
tomorrow the evening it finishes today, and the nightly pass deals every
active reader's local today and tomorrow ahead of them; the morning reads
one document, from the phone's own cache in milliseconds. `dealt_by` on
`day started` says who dealt it.

**Explore** is assembled once an hour for everybody (`explore/latest`:
today's shelf, a question from every subject, the top of the week and the
month over closed days, loved since the start, per subject) and once a day
for each reader (`readers/{uid}/explore/current`: the subject that is theirs,
and *For you* — what the profile puts first, one card per strand, at most
two per subject). The search runs on the server over the newest bank; the
phone answers from its own first and swaps in the server's.

**The scorecard** (`functions/src/scorecard.ts`). Once a day the server
adds a closed day of everybody's trace to each card's totals — answers right
and wrong and how surely, the options picked, the time on it, kept and
thrown — reads the reports readers made (`readers/{uid}/reports/{card}`),
and writes the flags and the quarantine to `quality/latest`: a card three
readers say is untrue is dealt, searched and listed by nobody until a
person or the monthly re-check has checked it. The numbers go to the tools
through `cardStats`, per card and nothing about who; readers' notes stay in
Firestore. `functions/README.md` has every threshold.

**The hashes are the phone's, bit for bit.** The crowd under the top list
and the order the shelves turn in are computed on both sides from the
same functions (`functions/src/rng.ts` against `lib/sync/tally.dart` and
`lib/data/pills_repository.dart`), and a test holds the server to numbers
the phone printed.

**What is not built yet** is in `functions/README.md`: learning from
everyone ("readers who kept this also kept that"), which the trace and the
totals already hold everything for, and a store webhook so the server is
sure of Astute+ rather than told.

**To turn it on:** with the Firebase project on the Blaze plan, run the
*Cloud deploy* workflow from the Actions tab (it needs one repository
secret, `FIREBASE_SERVICE_ACCOUNT`, the JSON key of a service account on
the project — `functions/README.md` says which), or `firebase deploy
--only functions,firestore:rules,firestore:indexes` from a machine that is
logged in. The privacy policy is already updated for it. Until then every phone deals for itself, as it did,
and writes its trace for the day the server reads it.

## The shape of a day

Sorting the day by difficulty looked sensible and was not. Facts are easy and
anything that asks is not, so every day came out as all the reading first and
then a pile of work at the end, when attention is lowest.

A day is now arranged rather than sorted:

- it opens on something to read, so there is no cost to starting;
- reading and answering alternate, so attention is not spent three cards in a
  row and then asked for twice;
- the hardest card lands early, while there is attention to spend on it;
- a debate closes, because it is the one card meant to be carried away rather
  than finished.

Two of the five ask, and at least one of those can be marked: a debate is
ungraded on purpose, so a day of opinions would measure nothing. The
reasoning is under *The day, and whose it is*.

Every puzzle is either arithmetic the reader can redo or a result that has held
up under repeated testing. Famous psychology that failed replication — ego
depletion, power posing, priming — is deliberately absent, and so are the
textbook instances people already have an answer for: the principle is met in
a context you did not expect it in, because that is what transfer means.

## Who else is in this market, and what that changed

The direction of this app was set by looking at what already ships, not by
reasoning about it. Three findings mattered.

**The concept is not a moat.** [Fallacy][fallacy] does almost exactly this —
cognitive biases, thirty logical fallacies, a debate mode, real headlines. It
is rated 4.5 stars and has roughly [500 Android downloads][fallacy-play].
Shipping the idea first protects nobody, so nothing here is built on being the
only one to have thought of it.

**The money in this category is in daily content, not in judgement.**
[Imprint][imprint] takes about 300k downloads and $400k a month for
illustrated two-minute lessons. [Blinkist][blinkist] does roughly $2M a month
on book summaries. Neither promises better reasoning. Meanwhile the platforms
with real rigour — [Metaculus][metaculus], Manifold, Good Judgment Open — are
free, and Metaculus runs on [philanthropy][metaculus-funding].

**Its users named the gap.** The most common complaint about Fallacy's debate
mode is that it is multiple choice and never lets you build your own
reasoning.

### What follows

The daily cards are the reason to open the app; the record is the reason to
keep it and the only thing here that a better-funded competitor cannot copy.
So:

- **Sharing is the record, not a card.** A fact posted into a chat competes
  with apps that spend far more on illustration. `RecordSummary` — what you
  said, what actually happened, and the distance between them — is the one
  asset this app owns. It leaves as a lime card, in the app's own colour,
  because a near-black square is what everything else in a feed already looks
  like.
- **Debates ask you to write first.** Taking a side now opens a one-line
  "why?" before the counter-argument can be read. Committing to a reason in
  your own words is what stops the other side being explained away on sight.
  Skipping is allowed: a reader made to type before they may read on stops
  reading on.
- **Astute+ sells the reader's own day, not more of it.** More cards is
  the pitch every rival makes better, and the day stays five cards on both
  plans. What is sold is whose they are — five from the reader's mix at the
  level the app has measured, against two — and then what the app knows
  about the reader: the journey — the level, the numbers, every subject
  opened strand by strand, what stayed — and whether the gap is closing
  over time (`Trend`). The measurement itself stays free on the profile,
  because a reader has to see it before they will pay to keep it.

The promise on the welcome screen changed with it. "Five a day" was a claim
about volume. What the evidence actually supports is narrower and more
useful: most people are more sure than they are right, and this can be
measured.

[fallacy]: https://apps.apple.com/us/app/fallacy-brain-training-logic/id6743923575
[fallacy-play]: https://play.google.com/store/apps/details?id=com.spotthefallacy.fallacygame
[imprint]: https://app.sensortower.com/overview/1482780647?country=US
[blinkist]: https://app.sensortower.com/overview/568839295?country=US
[metaculus]: https://predictionmarketsreviews.com/reviews/metaculus
[metaculus-funding]: https://ea-crux-project.vercel.app/knowledge-base/organizations/metaculus/
