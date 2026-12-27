# Courses

The long courses (Explore → Learn, a subject's page, the Courses index) are
not in the app's code. Each course is one JSON file in this repository; the
bundler checks it and publishes it with the site; every phone downloads the
newest courses from the site, and the voice reads lessons from the same
published document. **Adding or changing a course needs no app build and no
functions deploy**: write the file, run the bundler, merge to `main`.

## How it travels

```
tool/courses/src/<id>.json          one file per course (you write these)
        │  python3 tool/courses/bundle.py
        ├─ web/courses/courses.json      published at astutetheapp.com/courses/courses.json
        ├─ web/courses/version.json      its hash, asked first by phones and server
        ├─ lib/data/embedded_courses.dart  built into the next build (offline, first launch)
        └─ functions/data/courses.json     the copy the functions were deployed with
```

- **The app** (`lib/courses/course_catalog.dart`) starts with the courses
  built in, takes up the ones it downloaded last time, then asks
  `version.json` at every launch and return to the app (at most twice a
  minute). When the hash is new it downloads `courses.json`, keeps it in a
  file, and every list of courses redraws at once.
- **The voice** (`functions/src/voice.ts`, `currentLessons`) starts from
  `functions/data/courses.json` and asks the site's `version.json` at most
  every ten minutes, so a lesson published after the last functions deploy is
  read aloud too. A phone only sends a lesson's id; the words always come
  from the server's copy.
- With **no course at all**, nothing about courses is shown: Learn shows the
  mini-courses and the books, with no "See all" to the courses; a subject's
  page has no Courses row; the Courses index (only reachable if a page was
  already open) says "Courses are on their way". A course with no lesson is
  never shown.

## Add a course, step by step

1. **Write the file** `tool/courses/src/<id>.json`. The file name is the id.

   ```json
   {
     "id": "economics-how-money-works",
     "subject": "economics",
     "title": "How money works",
     "line": "From barter to banks to the coins in your phone.",
     "themes": ["economics.money_and_banks"],
     "order": 0,
     "parts": [
       {
         "title": "The basics",
         "lessons": [
           {
             "id": "economics-how-money-works-barter",
             "title": "Before money: barter",
             "kind": "read",
             "minutes": 4,
             "paragraphs": [
               "First paragraph of the lesson…",
               "Second paragraph…"
             ],
             "sources": [
               { "title": "David Graeber, Debt: The First 5,000 Years (2011)" },
               { "title": "Bank of England, Money in the modern economy", "url": "https://www.bankofengland.co.uk/…" }
             ]
           }
         ]
       }
     ]
   }
   ```

   | Field | Rules |
   |---|---|
   | `id` | lowercase letters, digits, dashes; equal to the file name; **never change it once published** |
   | `subject` | one of the app's subjects (`lib/screens/mix_screen.dart`, `kMixSubjects`): economics, sport, nature, science, maths, language, technology, space, philosophy, cinema, psychology, music, weird_facts, art, pop_culture, human_body, medicine, food, history, life |
   | `title`, `line` | the course's name and the line under it |
   | `themes` | optional: mini-course themes (genre ids, `tool/cards/genres.py`) this course continues; their mini-course ends on "Continue with the course" |
   | `end` | optional: what the reader can do once it is read, large on the last page |
   | `flat` | optional: `true` for a cover of its one `color`, flat, as a poster; without it, the cloth with its lights and pattern |
   | `cover` | optional: the object on its cover and its page's head, as `art` but square, with no ground; without it, the subject's mark |
   | `color` | optional: its own colour, `"#3A0CA3"`; without it, the subject's |
   | `order` | optional whole number: order among the subject's courses (lower first, then by id) |
   | `draft` | optional: `true` keeps the course out of the published document while it is written and reviewed |
   | `parts[].title` | the part's name; each part has at least one lesson |
   | `lessons[].id` | lowercase letters, digits, dashes; unique across **all** courses; **never change it once published** (reading progress and listening position are kept by it). Convention: `<course id>-<slug>` |
   | `lessons[].hook` | optional: the line that makes a reader want this lesson, under its name on the card at the foot of the lesson before (so a course's first needs none). One line, at most 90 characters: a question left open or a concrete surprise, always true |
   | `lessons[].kind` | `read`, `listen` or `watch` (how the lesson page presents it; every lesson but a Check can be heard) |
   | `lessons[].minutes` | 1–60 |
   | `lessons[].paragraphs` | the lesson's text, one string a paragraph. Title + paragraphs ≤ 9000 characters (what the voice reads in one clip): split a longer lesson |
   | `lessons[].heads` | optional headings, by the paragraph each stands over, from 0: `{"2": "Why it works"}`; not read aloud |
   | `lessons[].ask` | optional question half way: `{"after": 4, "q": …, "options": [2 to 4], "answer": 1 (from 0), "why": …}` |
   | `lessons[].rule` | optional: the one line the lesson leaves, large at its foot and on the last page |
   | `lessons[].art` | optional: its scene, an SVG as text (390 by 430, shapes and gradients of its own, no filters or links; drawn by `tool/courses/art/`); the object stands between 100 and 340 from the top, on a ground that is not paper: it has no edge on a white page. Or a picture, `courses/<name>.webp`, put in `web/cards/courses/` (400 KB at most) |
   | `lessons[].stops` | optional: everything else that stands between the paragraphs, as many as wanted, see below |
   | `lessons[].sources` | at least one `{ "title": …, "url": "https://…" }`; shown at the end of the lesson. `url` is optional: give it only once opened and seen to be that very work. Only a Check may have none (below) |

   **The pictures** are made by `tool/courses/art/posters.py`, one function a
   lesson and one a cover: the lesson's own thing (the cup, the bed, the tap
   that leaks), cut out in flat inks: the course's colour, the dark of the same
   hue (black beside red looked like horror), paper, one warm yellow. Clean
   edges, true proportions, the shaded side dark, and fine regular detail (the
   milled edge of a coin, a bar code) so it looks engineered; no gradients,
   no faces, nothing cute (owner, 26 December 2026: soft objects "look like
   toys", shapes alone "have nothing to do with it"; he wants the halfway).
   The grounds take turns down a course: its colour, its dark, its yellow. A
   Check's picture is its course's four on one sheet (`four`). A drawing that
   explains (`EXPLAINS`) stands between the paragraphs, as an `art` stop: 342
   wide, as the words are, so a unit is a point; two grounds, the facts in
   paper, the point of it in yellow, and nothing written in it: its words are
   the stop's `line`, which is also what a reader who can't see it hears.
   `python3 tool/courses/art/draw.py` writes them all into the courses' files
   (of an `art` stop only `art` and `shape`: where it stands and its `line` are
   the course's), then `bundle.py`; to see them in the app,
   `tool/course_art_shots.dart`.

   **Between the paragraphs** (`stops`): a list, each with `after` (how many
   paragraphs stand before it, from 0) and a `kind`. None is read aloud.

   | `kind` | What it is | Fields |
   |---|---|---|
   | `ask` | a question, judged at once | `q`, `options` (2 to 4), `answer` (from 0), `why` |
   | `guess` | a number to guess on a line | `q`, `min`, `max`, `answer`, `why`; may have `step` (1) and `unit` (`"€{n}"`, `"{n}%"`) |
   | `art` | a drawing or a picture | `art` (as the lesson's); may have `shape` (width to height, 1) and `line` under it |
   | `figure` | a number as large as the page | `big`, `line` |
   | `quote` | somebody's own words | `text`; may have `by` |
   | `card` | a card of the app, opened over the lesson | `card`, its id |

   A build older than a kind passes over it.

   **The Check** ends a course: a lesson `<course id>-check`, titled "Check",
   of one short paragraph and four `ask` that put the lessons' ideas in cases
   the lessons never used, each with a `why` that teaches. It is not read aloud,
   it leaves no `rule`, and it needs no `sources` unless it says something the
   lessons before it have not sourced. Only a lesson made this way (one
   paragraph, more than one `ask`) may go without, and never as a course's
   first.

   **The questions are weighed together**, over all the published courses, so
   that nobody can guess without reading: no place may hold more than half of
   the right answers, and the right one may be the longest in half of them at
   most. A number to guess must not be right before it is moved: the line starts
   half way from `min` to `max`, and a tenth of its length either side is right.

   Stand-in words (`sample lesson`, `placeholder`, `lorem ipsum`, `TODO`…)
   are refused: only real lessons are published.

2. **Run the bundler**:

   ```sh
   python3 tool/courses/bundle.py
   ```

   It checks every course and prints each problem (file, part, lesson, what
   is wrong); nothing is written until all pass. When they do it writes the
   four copies above. `python3 tool/courses/bundle.py --check` only checks
   (the deploy runs it, with `python3 -m unittest discover -s tool/courses`).

3. **Commit** the course file and the four written files together, and
   **merge to `main`**.

4. The **site deploy** (`.github/workflows/deploy.yml`) runs on every push
   to `main`: it checks the courses again and publishes `web/courses/` at
   `astutetheapp.com/courses/`. From then on:
   - phones pick the new courses up at their next launch or return to the
     app (after the site's cache, about ten minutes at most);
   - the voice reads the new lessons within ten minutes, with no functions
     deploy.

No app build is needed. The next build simply carries the newest courses
built in, for phones that open it offline the first time.

## Change or remove a course

- **Edit** the file and repeat steps 2–4. Fixing words is safe; keep the
  lesson ids. A lesson's audio is cached by the hash of its words, so a
  changed lesson is read again once, then kept.
- **Hide** a course for a while: `"draft": true`, then steps 2–4.
- **Remove** it: delete the file, then steps 2–4. Progress kept on phones for
  its lesson ids is simply never shown again.

## Tests

- `python3 -m unittest discover -s tool/courses -p "test_*.py"`: the checks.
- `flutter test test/course_catalog_test.dart test/explore/learn_test.dart`:
  loading, fallback, the empty state.
- `cd functions && npm test`: the voice reads the published document and
  takes up a newer one from the site.

The Dart tests never use the courses the build ships: they start from
`test/data/courses_fixture.json` (test text only, never published), set in
`test/flutter_test_config.dart`.
