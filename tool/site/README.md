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

The phone at the top of the landing page is played, as the app is: five of
the drawn cards the owner kept, in a pile, touched and thrown away, and after
the fifth the card that says so. The owner asked for it on 29 December 2026:
no section to try the cards in, but the phone itself, "exactly as in the
app". Until then the phone showed cards in words that went on by themselves,
and a section under it, "Play one now", dealt six drawn ones.

`site/assets/pile.js` does all of it, and says at its top how. Each card is
the bank's own page (`/cards/pages/<id>.html`) in a frame, spoken to through
the bridge as the app speaks to it: woken when it is in front and in sight,
held still when it is not. Until its page is drawn it is its colour, its
subject and its question, set where the page sets them; if the page does not
come, it is its picture. How far and how fast a card has to go to leave, and
how the next one rises, are the app's own numbers
(`lib/widgets/pill_card_stack.dart`).

Which five is chance, at every visit: five colours that do not look alike,
none dealt twice until most have been seen, the first from the nine marked
`first`. `/?card=<id>,<id>` deals those, in that order: to look at one, or to
photograph it.

`python3 tool/site/hero_pool.py` holds the list and writes it, with the
bank's own words, into `pile.js` between `// @pool` and `// /@pool`; its top
says which kept cards are left out and why. To change the list, change it
there and run it; a new card also says what a finger moves on its page
(`tap`, `x` or `xy`), so that the phone knows whose the finger is and where
the site may still be scrolled. `--check` fails when the words are not the
bank's, and `test/web/site_hero_test.dart` checks each against the app: dealt,
drawn, and named, coloured and inked as the app has it. The cards stay in
English on the Italian page, as the app deals them.

Nothing the site shows of a card scrolls inside it: neither a card of the
first screen nor a card of Today's challenge opened on its own page
(`/c/<id>`), on a phone or a computer. `node tool/site/fit_check.js <served
site> <its five/>` opens every one and fails on any that would (it needs
Playwright; how to run it is at its top).

# The rest of the page

`#learn` shows two rows of covers on arcs that turn a little as the page goes
by, one against the other: the six courses in front, eleven of the app's books
behind, their feet hidden by the courses. `python3 tool/site/covers.py` makes
both again, lighter, from the app's own (`web/cards/courses/covers/` and
`web/cards/covers/`, the publishers' covers), into `site/assets/covers/`.
Which books and in what order is `BOOKS` there; the page names the same ones,
and its footer says whose the covers are.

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
    git rm site/assets/ribbon.css site/assets/ribbon.js site/assets/pile.js

then the checks above, and publish as usual.
