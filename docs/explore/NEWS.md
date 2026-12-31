# News in Explore

## Built (December 2026)

The flow prototyped in `tool/news_flow_shots.dart`
(`assets/brand/review/news-flow.png`) is in the app:

- **Explore's news row**: the `row` look of the `news-today` block
  (`NewsCarousel` in `lib/widgets/news/news_field.dart`): compact cards on
  their desk's colour field with a small drawing (no photos), the next one
  peeking, dots, Listen on each card, and "All of today" in glass beside
  the section's name. On in `remote/explore.json` and the build's own list.
- **All of today** (`lib/widgets/news/news_today_page.dart`): the date,
  the desks as chips, the lead large, a row per desk with See all; a desk's
  page ("Economy today") lists every story of the desk, chips to move on.
  Listen to all, in glass at the top. Stories come from `NewsPaper.today()`.
- **The story page**: Overview / Explain simply / Two sides in a glass
  segmented control (Two sides only when contested), How we got here as a
  timeline, sources as chips, Listen and Share in a glass bar at the foot,
  and a discreet Less / More when the app answers it
  (`NewsStoryPage.moreLess`; TODO: wire to `PersonalAnswers.moreLess`).
- **The pipeline** writes two more fields per story in the same Haiku call:
  `simply` (at most 220 characters) and `context` (0-4 `{when, text}`
  steps, oldest first), held to the articles by the same checker. A desk is
  the story's `topic` (or `world`), as before. A paper written before them
  reads as before: no timeline, and Explain simply shows the answer behind
  the news. Writer output cap 2,000 to 2,400 tokens: under a cent a day more.

- **Photographs (20 December 2026, the owner's ask)**: a story may carry
  `scene.picture` (`url` https, `credit`, `licence`, `page`, and `at` if
  need be: which part of it is kept where there is no room for all of it,
  in hundredths from its top); the card
  stands on it, light words on a dark foot in both themes, and the story's
  page shows it at its head with the credit under it. Without a credit no
  picture is shown; without a picture, or if it does not load, the drawn
  field stands as before. Only pictures the paper may show: Wikimedia
  Commons and public bodies' own, never an outlet's. Knobs:
  `news.pictures`, `news.pictureScrim`, `news.pictureLift`,
  `news.pictureTint`, `news.pictureFade`, `news.pictureTop`,
  `news.pictureTall`,
  `news.storyPicture`, `news.storyPictureAt`.
- **The photograph is seen (31 December 2026)**: the card stood on a foot
  tinted with a fifth of the subject's colour from its middle down, which
  hid the face of the story behind its headline and turned a yellow desk's
  photographs olive. Now the words bring their dark foot with them
  (`NewsFoot`): above them the picture is left as it was taken, whatever the
  card's height and the headline's lines. The foot is near black, and a card
  with a photograph stands taller, in a row, alone and on the news page.
  The photograph takes the card's upper three quarters and no more: filling
  the card, a wide one showed its sky and kept its city behind the headline.
- **The server's pictures** (`functions/src/newsPicture.ts`): the writer
  names three Wikipedia articles, the best first (never a country: its
  article opens on its flag), the last of them always the plain thing the
  story is about ("Snow", for a storm that stops the trains), and the first
  whose lead photograph may be shown is the story's. None stands on two
  stories of a paper. All a paper names is asked for together, in two
  questions: asked one by one, Wikipedia turned us away after a few stories.
  It is waited for when it says so, a minute and a half in all; a phone
  never waits. A story with none takes one of its subject's, another than
  its neighbours' while there is one, from a table the remote document can
  change (`news.photos`). Now that the photograph is seen, that table was
  gone through one by one (a storm in America had stood under the Amazon),
  and its photographs are kept as they were that day in
  `functions/src/newsPhotos.ts`, written by `tool/news/photos.mjs`: nothing
  is asked for them, and an article edited since changes nothing.

Not built from the proposal below: the map, the region bar of outlets.

## The proposal (November 2026)

A study, not a build. Picture: `assets/brand/review/news-proposal.png`
(made by `tool/news_proposal_shots.dart`). The owner's Particle screenshots
are in `docs/explore/particle/`.

## What already exists

Most of the machine is built and running:

- **The morning paper** (`functions/src/news.ts`, `newsMorning`): from 06:00
  in Rome it reads the RSS feeds of about fifteen outlets (BBC, Guardian,
  NYT, NPR, DW, France 24, Le Monde, Al Jazeera, Sky, Euronews, ANSA, Il
  Post) for the last 36 hours, keeps stories at least two outlets report,
  reads up to three articles per story, writes it, then a checker lists
  every claim, in the story's own words, and what the articles say of it. Up
  to 8 stories, 5 on the front page. Model: `claude-haiku-5-5`, the cheapest.
- **What a fault is (31 December 2026)**: two stories of eight were printed
  that morning, most of the others turned back for something they left out or
  never said. A fault now counts only where the story has the words it is
  laid to (`readCheck`), and the code, not the checker, works out whether a
  story passes. Lengths are brought to measure by whole sentences before the
  check (`fitted`, `functions/src/newsMend.ts`). The writer mends a story
  once; from the second try on, the faults still there are cut out where they
  stand (`cutOut`) and what is left is checked again as it stands. Nothing
  unchecked is printed. The day's log says of each story: kept, cut (which
  parts), out of shape, or dropped and why.
- **A thin paper** (fewer stories than the server's `news.least`, 5) is added
  to by the next hours' runs, three a day in all; a story is told once: the
  editor is given the paper's headlines, and those of the last days, which
  it chooses again only for something new.
- **The story** (`lib/models/scenes/news.dart`): headline, two-line summary,
  3-4 points, the why, two sides when contested, "it happened before",
  sources with links, outlets counted. Also dealt as a news card in Today,
  expiring after 3 days.
- **On the phone**: `lib/data/news_paper.dart`, the `news-today` Explore
  block with three looks (`front`, `lead`, `pager`) in
  `lib/widgets/news/news_looks.dart`, and the story page
  `lib/widgets/news/news_story_page.dart`. Shots: `tool/news_shots.dart`.
- **Cost today** (docs/COSTS.md): about **$0.03 a morning**, inside the AI's
  shared daily budget; reading it costs no AI.

So the proposal is not "add news": it is to make what exists as good as
Particle at the things Particle does well, in Astute's own way.

## Particle: what to take, what to avoid

Seen in the owner's screenshots and in reviews (App Store ~4.7):

| Good, take it | How in Astute |
|---|---|
| Stories clustered from many outlets, "75 articles" | We already count outlets; show it on every card ("7 outlets") |
| Overview / **Explain like I'm 5** / **Opposite sides** tabs | Front of the card = overview; the back = how we got here, ELI5 line, two sides at their strongest |
| Key names coloured in titles | Subject colour on one key word, sparingly |
| Ask a question about the story | Our existing Go deeper (`askCard`, Haiku, cached per card) |
| Audio with a "playing next" queue | Listen already exists: the day's 5 stories as one queue |
| "Less / More of stories like this" | A two-button tuner at the end of a story, by subject |
| Browse by topic with sub-chips | A subject's page already shows its own stories |

| Bad, avoid it | Why |
|---|---|
| Photos everywhere | We cannot license them; use subject colours and our drawings (maps, timelines) |
| Celebrity and gossip stories rank high | Our editor keeps stories that can be *explained* |
| AI errors (reviewers say "double-check") | We keep the claim checker and always show sources |
| Left/right labels on outlets | Contestable; we show **where** the coverage comes from (region), not a political verdict |
| Infinite feed, paywalled extras | Five stories a day, finished; that is the point of Astute |

## The proposal

1. **A row in Explore, "Today in the world"**: the `pager` look, a story to a
   card, swiped, five a day. Each card: desk in subject colour, how long ago,
   headline (Fraunces), two lines, outlets counted. Already drawable today
   by switching `look` in `remote/explore.json` - no build needed.
2. **The story card (front)**: what happened, why it matters, the number it
   turns on. Exists.
3. **Its back (new)**: one tap flips or scrolls to
   - *How we got here*: a 3-5 step timeline (year + one line), drawn;
   - *a map* for geopolitical stories (country outlines in subject colour);
   - *Who reports it*: a bar by region of the outlets;
   - *Two sides, at their strongest*: each in its own words, same length;
   - *In one line, simply* (the ELI5);
   - sources, and "every claim checked against them".
4. **Listen to today's five** as one queue, and **Less / More** per subject.

New fields on the scene: `context` (list of `{when, what}`, ≤ 5),
`simply` (≤ 120 chars), `places` (ISO country codes for the map). Written
in the same writer call, checked by the same checker.

## Sources, legally

- Only **public RSS feeds** the outlets publish for this purpose; we store
  headline, link and our own summary, never their text or photos.
- Every story links to its reports; short original wording, no quotes
  beyond a few words. This is how aggregators (Google News, Particle) work;
  still, a lawyer should read the terms of the Italian outlets before launch
  (EU press publishers' right, art. 15 DSM directive, covers more than very
  short extracts).
- Context and timeline come from the model's own knowledge **only** when
  the checker can confirm them from the articles or from Wikipedia's page
  for the topic (free licence, cite it); otherwise the step is dropped.

## Pipeline and cost

Same pipeline, one more section per story in the writer's output:

| Step | Calls/day | Tokens (in/out) | Cost |
|---|---|---|---|
| Pick (effort medium) | 1 | 15k / 1.5k | ~$0.02 |
| Write story + back | 8 | 6k / 1.2k each | ~$0.02 |
| Check | 8 | 7k / 0.6k each | ~$0.02 |
| Rewrites (about a quarter) | 2-4 | | ~$0.01 |

About **$0.05-0.07 a day, under $2.50 a month**, Haiku only, held by the
existing daily AI budget. Per-language translation of the 8 stories adds
about $0.01 per language per day. Go deeper answers stay cached per card,
so readers asking questions add pennies. Listen: 5 stories x ~600
characters = 3,000 characters a day, about $0.25, made once for everyone.

## Risks

- **Accuracy**: a wrong fact in news hurts trust more than anywhere else.
  Keep the checker, the two-outlet rule, sources on every story, a "report
  a mistake" button, and drop rather than guess.
- **Bias**: the feed list leans Western/European; add outlets from Asia,
  Latin America and Africa (e.g. The Hindu, SCMP, AP) and show the region
  bar honestly. Sides are written at their strongest and the same length.
- **Tragedy and war**: no numbers set large for deaths (already a rule),
  no images, sober tone.
- **Legal**: RSS terms and EU press publishers' right (see above); no photos.
- **Staleness**: the paper is daily; breaking news is not our job, the
  reasoning is.
