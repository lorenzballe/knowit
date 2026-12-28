# The site's chrome

`chrome.py` writes the nav and the footer onto every page under `site/`,
between the markers each page carries — `<!-- @header -->` … `<!-- /@header -->`,
and the same for the footer — so that the pages cannot drift apart. Run it
after changing either:

    python3 tool/site/chrome.py

The deploy runs it with `--check` and stops if a page has drifted.

It writes them in the page's language: English on the landing page and
`/get`, Italian on their twins (below), and on every other page both, one
shown (`.l-en`, `.l-it`). Its other markers: `@lang`, the few lines at the
top of the head that choose the language and mark the device (`.android`,
`.ios`, `.desktop`) before anything is drawn; `@alternates`, the twins named
to search engines; `@notify`, the list for the iPhone on `/get`; `@iphone`,
the same list and Today's challenge under the first screen's badges; and
`@slimbar`, the bar a phone gets once past the first screen.

It also writes every link to the App Store, in the chrome and in the pages
alike, as the one URL it builds: with `APP_STORE_PROVIDER_TOKEN` set, each
carries the provider token Apple's campaign links need, beside the campaign
(`ct`) that `site/assets/main.js` adds as the page loads. The token is not in
the repository; the comment above it says where in App Store Connect to find
it. Set it, run the script, and every page has it.

It writes where the app can be had, too. `GOOGLE_PLAY_OPEN` and
`APP_STORE_OPEN` at the top of the script say which listings are live (today
Google Play is, the App Store is not), and from them it writes the store
badges (Apple's marked "Coming soon" and leading to the list for the
iPhone, `/get#notify`, while its listing is not live), where every Download
button leads (`/get` until the App Store is
live, never the store's empty page), the line between `<!-- @where -->` …
`<!-- /@where -->`, the FAQ's answer between `<!-- @where-faq -->` …
`<!-- /@where-faq -->`, the switch in `/get` that sends an iPhone to the App
Store only once it is live, the list itself (gone once the store is live,
and the line under the first screen's badges down to Today's challenge),
and the operating systems the landing page names to search engines. Each challenge page (`tool/cards/challenge_pages.py`)
reads the same switch for its footer and its buttons. The day the App Store
listing is live, set `APP_STORE_OPEN = True`, run `chrome.py` and then
`i18n.py`, and commit what they rewrite: that one line is the whole change.

# The site in other languages

The landing page and `/get` are written in English, in `site/`; their
Italian twins, `site/it/index.html` and `site/it/get.html`, are written from
them by `i18n.py`, which reads every run of the English page's text, the
words in its attributes (`alt`, `aria-label`, `title`, `placeholder`, the
`data-t-*` a script reads) and its meta descriptions, and puts each one's
Italian from `lang/it.json`, a table keyed by the English. Entries that
start with `#` replace an element by its id whole, for markup the runs
cannot carry (the first screen's title, word by word). It links the twin to
the Italian pages, gives it its own address, `lang` and Open Graph locale,
and the app's pictures in Italian where `site/assets/it/` has them.

    python3 tool/site/i18n.py            # write the twins
    python3 tool/site/i18n.py --missing  # the English runs the table lacks
    python3 tool/site/i18n.py --check    # what the deploy runs

The deploy stops if a twin is not what the script writes, if a run of an
English page has no Italian (a word changed on the English page is caught
here), or if the table holds a run no page shows any more. The Italian is
written by hand, in the app's own words (`lib/l10n/app_it.arb`): Oggi,
Esplora, la sfida di oggi, Il tuo viaggio. Card questions in the page stay
in English, as the app deals them, and are marked `lang="en"`.

A page in both languages carries its words twice (`.l-en`, `.l-it`, or a
section each with `lang`), and `site/assets/site.css` shows the one in
`<html data-lang>`. `site/assets/main.js` says its own words from a table of
both (`WORDS`). The switch in the nav goes to the twin, or, on a page in
both, shows the other half; the choice is kept on the device
(`astute.lang`), the one thing the site keeps there.

Another language takes: its code in `chrome.LANGS` and its words in
`chrome.WORDS`, a table `lang/<code>.json` (start from `--missing`), its
words in `main.js` and in the generated pages' tables
(`tool/cards/sfida_page.py`, `card_pages.py`, `challenge_pages.py`,
`tool/site/invito_page.py`), a half of each legal page, and the switch made
a menu of more than two.

# The site's pictures of the app

The phones on the landing page are the app itself, shot on an iPhone 16 Pro
in English, dark, with real cards, by `tool/site_shots.dart`. Shoot them and
copy them into `site/assets/` at the size and quality the page uses:

    SHOTS=/some/folder flutter test tool/site_shots.dart --update-goldens
    python3 tool/site/shots.py /some/folder

The Italian pages show the same app speaking Italian (the cards in English,
as it deals them), from `site/assets/it/`; `i18n.py` puts them on the twins:

    SHOTS=/other/folder LANG_SHOT=it flutter test tool/site_shots.dart --update-goldens
    python3 tool/site/shots.py /other/folder it
    python3 tool/site/i18n.py

A picture's `alt` says what it shows; a picture retaken on another day may
show another card, and its `alt`, in the page and in `lang/it.json`, goes
with it.

The camera says in its header what each picture shows.

# The cards on the first screen

The phone on the landing page holds five of the bank's questions on its
shelf, going on by themselves, and four more stand around it. They are a
new nine every day, the same for everyone that day, never a card two days
running: the page's own script (`site/index.html`, after the phone) deals
them from the date, out of a pool written into it, and `site/assets/main.js`
moves them.

They are set in type: the owner found the drawn ones looked cheap beside
the phone (December 2026) and asked for questions that make a reader sharp,
set like a magazine's cover. The card on the phone is the app's own card in
words, drawn to its measures (`lib/widgets/pill_card.dart` and Today on a
402 by 874 phone, the card 18 points under the Today row, 366 wide, the
next one peeking 6 points under it): the subject, the question as large as
its room holds, the three answers in the app's boxes, how hard it is. A pick
keeps the answer taken and asks How sure are you? from 50 to 90 per cent, as
the app does; a level turns the card over to Right or Not quite, the answer,
its chart where the card has one, and the line to keep, the answer set no
larger than the card holds. The four around it turn over to the answer, and
a card with a chart shows it there, turning by itself. No subject mark sits
large behind any of them: the owner saw it run over the words (December
2026).

The pool is 72 questions that ask (pickOne), three or four for each of the
21 subjects, chosen by eye for what makes a reader stop and want to answer
(a surprising figure, a fact that runs against intuition, an everyday
mystery, a what happens if), never rote trivia (no what year, who
invented, where was it founded: the owner wants questions to reason out,
not to remember), leaving out war, politics, death and the grim. Thirteen carry a
chart the app draws on the card turned over (bars or a split, in the bank's
own figures): one leads the phone every day, and the ring shows at most one
more. `tool/site/hero_pool.py` holds the list and copies each card's words,
answer and chart from the bank into the page, between `// @pool` and
`// /@pool`; nothing is written by hand. The cards stay in English on the
Italian page, as the app deals them.

`python3 tool/site/hero_pool.py --check` fails when the page's words are not
the bank's, and `test/web/site_hero_test.dart` checks that every card is in
the bank, dealt, a pick of three, with the bank's question, answers, right
answer, difficulty, line to keep, answer and chart, and named, coloured and
inked for its subject as the page expects. To change the pool, change the
list in `hero_pool.py` and run it.

Nothing the site shows of a card scrolls inside it: neither a card of the
first screen, picked and turned over, nor a card of Today's challenge opened
on its own page (`/c/<id>`), on a phone or a computer. `node
tool/site/fit_check.js <served site> <its five/>` opens every one, in both
languages, and fails on any that would (it needs Playwright; how to run it
is at its top).

# Play one now

Under the river of cards, `#play` deals six of the app's drawn cards in a
pile. The one in front is played on the page: its own page
(`/cards/pages/<id>.html`) comes up over its picture once it is in sight, the
button names its subject and goes on to the next, and on a touch screen a
first tap wakes it, so that a thumb scrolling by is never caught. A card is a
`figure.play-card` in `site/index.html`, with its page, its subject and its
colour; to change the six, change those lines and say their `alt` in
`tool/site/lang/it.json`. They are cards the owner has kept
(`docs/cards/scelte-owner.json`, `loved`).

`#learn` shows the six courses' covers on an arc that turns a little as the
page goes by: `python3 tool/site/covers.py` makes them again, lighter, from
the app's own (`web/cards/courses/covers/`), into `site/assets/covers/`.

The picture a link to the site shows, `site/assets/og.png`, is made by
`node tool/site/og.cjs`, from the same words and three kept cards.

# Today's challenge

Under the first screen the site shows Today's challenge: the five questions
at the top of Explore in the app, the same on every phone that day. The deploy
deals them with the app's own deal (`DailyDeal.five`) for every day from the
day before it to four hundred days after, `flutter test tool/todays_five.dart`
writing `five/days.json` (each day's five ids and its edition) and
`five/cards/<id>.json` (what the page shows of each card). The page picks the
reader's own date and links each question to its card's page (`/c/<id>`).
`test/web/todays_five_test.dart` checks what the script writes against the
deal itself, date by date.

# The landing page before the ribbon

Until 25 December 2026 the first screen had the phone with four floating
cards, and no cards behind the page. To go back to it, whole:

    git checkout 04a986596 -- site tool/site
    git rm site/assets/ribbon.css site/assets/ribbon.js

then the checks above, and publish as usual.
