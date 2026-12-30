# The launch film

108 seconds, 1920x1080, 30 fps, 120 beats a minute. Every frame is a function of time, so a render is always the same.

| File | What it makes |
| --- | --- |
| `onboarding_film.dart` | the real welcome, frame by frame: `FILM_OUT=dir flutter test tool/film/onboarding_film.dart` |
| `new_cards/make.py` | the bank the film is shot from: the app's cards, six drawn for the film (`new_cards/*.js`) and a slower gesture for eight |
| `cards.cjs` | one card playing itself, frame by frame: `BANK=<that bank> SHORT=1 SC=3.5 PRE=h_ node cards.cjs <card id>` |
| `faces.dart`, `faces.py` | the app's own card, both sides, tap by tap: `FILM_OUT=faces flutter test tool/film/faces.dart`, then `python faces.py` in the working folder |
| `pages.patch` | the cameras for Explore, the twenty pages, the paths and a book's page, and the deal without delicate cards. Never commit it applied: `git worktree add ../shots && cd ../shots && git apply tool/film/pages.patch`, then `SHOTS=<working folder>/pg MODE=all R=2 H=4000 flutter test --no-pub tool/film_pages.dart --update-goldens --dart-define=SEED=b` for Explore, `MODE=subjects SUBJ=space,art,... R=0.8 H=5120` and `SEED=film` for the pages, `MODE=paths` for `paths.json`; `tool/film_book.dart` with `SHOTS=<working folder>/pg/book` for the book |
| `rest.py` | those photographs, the paths and the covers made ready for the film (`a/pg/`, `a/bk/`), and `rest_data.js`: the lines `ROADS`, `CHAPTERS`, `BOOKS`, `SWAN` of `film.js` |
| `reels.py` | the real films of the opening, fetched and cut to the shape of a phone (`r/`) |
| `film.js`, `film.css` | the film itself: scenes, words, the wall of cards, and the picture in depth (`GL`, WebGL2 in plain Chromium) |
| `build.py` | puts icons, sprite and scripts into `film.html` |
| `score.py` | the music and sounds, written on the film's own cuts: `python score.py <folder of sound effects> C`, after `shot.cjs`, which writes the film's own times in `times.json` |
| `wall.py` | the 80 pictures of the wall (53 cards, two of them hard ones with their ring): only cards whose drawing the owner kept, each at its cleanest moment, in the order of the colour wheel (`a/x/`, `wall.json`, whose order is `DB` in `film.js`). It reads his choices from `../oggi/scelte.json`, a copy of `docs/cards/scelte-owner.json`, and stops if a card he threw comes back |
| `new_cards/page/maths-dots.js` | the card behind the first question, written for the page of the twenty-one prototypes of 29 December (`carte/` in their folder) |
| `near.py` | the same for the bigger faces of the falling cards (`a/near/`) |
| `dial.py` | Caesar's dial going dark, twenty frames after the card's own 130: the way into the Sun (`clips/h_film-caesar/`) |
| `mark.py`, `icon.cjs` | the app's A cut out of its icon, and the tile behind the last card (`a/mark-a.png`, `a/icon.jpg`) |
| `prev.sh`, `prev.cjs` | a quick look at the whole film in about six minutes: `bash prev.sh 108` |
| `shot.cjs` | single stills, to look before rendering: `node shot.cjs 4.8,51 out` |
| `render.cjs` | a piece of the film, with motion blur: `node render.cjs <from> <to> piece.mp4` |

Work in a folder outside the project holding `clips/` (JPEG frames in `h_<id>`, and the same at 520x861 in `s_<id>` for the scenes with many cards), `r/` and `a/` (GSAP with
its plugins, the fonts (Fraunces, Figtree, Homemade Apple, all open licence), the site's `sprite.svg`, the launch A, the store screenshots and
`x/`, the stills `wall.py` picks). Render in pieces, join them, then add `score.wav`.

Only cards the owner chose are shown. Of the six in `new_cards/` three are still in the film (Cinema, Language, Pop
culture: he kept no drawing for those subjects) and they are not in the app's bank yet: they have to go in before the
film goes out. The Language one he has not judged yet: the word for crisis taken apart. Its question is already in the
bank (`language-chinese-characters-9`), its characters are outlines of Noto Serif SC Black (open licence).

What the film says must stay true: every question comes from a card of the app.

## The cut of 30 December 2026 (108 s): four questions

The idea: Astute is the second in which you stop and think. The questions are hard because of the reasoning, never
because of a fact, and a circle leads from each to the next: the disc of a card, a road sign, the knob of a scale, a
head in a crowd. The last question is as easy as they come, and you notice that you hesitate.

| From | What happens | What must stay true |
| --- | --- | --- |
| 31 | dots on a circle joined to each other: 1, 2, 4, 8, 16 pieces, and then 31 (`DISC`, `TRAP`). The mesh stops the film if the count is ever another | Moser's circle problem; 57 with seven dots |
| 45.2 | there at 30, how fast back to average 60? No speed is enough (`ROAD`) | the mean is 2 / (1/30 + 1/v): 45 at 90, 58 at 1,000. Einstein fell for it in a letter of 1934 to Max Wertheimer (Gigerenzer, Risk Savvy) |
| 57 | should the same fine cost a rich driver more? The app's own scale, the best case for the other side, and a changed mind | |
| 64 | a camera right 99 times in 100 and one wanted man among 100,000 people, all drawn (`CROWD`) | 999 false alarms and him: 1,000 |
| 72.9 | the rest of the app, ten seconds later than before (`RE`), with Explore as it was on 29 December | |
| 90.9 | Your journey: the app's own sun, level by level | the names and scores of the levels |
| 96 | 1, 2, 3, 4. What comes next? | |

`score.py` counts with the picture: every piece is a semitone, and the count stops one note before the one you expect.

Not in the app yet, and it has to be before the film goes out: `maths-dots`, the question about the average speed, the
twenty-one cards of 29 December. Whether Einstein's name can stand in an advertisement is still to be checked.

## The cut with the cards kept on 28 December 2026 (102 s)

That day the owner went through all 1,272 cards and kept 515; 29 of the cut below were among the thrown ones. Commit 327263a82. This is the
same film, second for second, with only cards he kept. The cut below is commit 3edc77143, whole, if he wants it back.

The five that turn over (`HERO`) are new, and the words beside each do what its card does: "Erase everything." is rubbed
out down to the i, "Hang a book in mid-air." slides out book by book, "Crack Caesar's code." runs back through the
alphabet, "Slice up the Earth." is cut in two, "Find the skull." is a smear until it is seen from the right place.
`score.py` plays each of them, under the beat. The lens then goes into Caesar's dial, which is the eclipse.

The five cards are in `main` from c5f0c60e4 on: run `faces.dart` there. The pages were photographed on e2037c362, the
first app with that day's choices; there the path Critical thinking has eleven steps, and the film still walks the ten it
had, because the walk is on the beat.

## The cut of 28 December 2026, evening (102 s)

Eighteen seconds more, from 62.9 to 80.9 (`REST`): the rest of the app, all of it real. Explore scrolls in the phone of
the opening ("Scroll this instead."); the phone opens on the twenty pages side by side; the pages turn over into the 33
paths of the app, and one of them, Critical thinking, is walked step by step; the books stand along the road, The Black
Swan opens, and fifteen minutes go by where at the start an hour did. The covers are their publishers'.

At 29.6 the seventy-three cards become one, round the wheel of colours: the last is the first card that turns over (`T` in the
belts). At 59 the lens moves on the verdict. Everything from "Name one thing you learned." on is 18 s later (`MORE`).

## The cut of 28 December 2026 (84 s)

The card turns over: that is the app, so it is the film. Five real cards show their question, turn on the beat and do
what the words beside them say (`HERO`); one is played whole, from the question to "90% sure" to the verdict on its
back (`ASK`, with `SKY`, the Sun and the wait of the light); the answer typed at the end falls on the next word, the
word on a card, and the cards fall one after the other up to the last (`DOM`): that one does not fall, a finger taps it,
it turns over, and behind it there is the app.
"There was a cat..." and that answer are the same line: white, straight, Figtree, typed, never deleted (`keyed`).

`WARP` in the clock says how the first scenes' own times become the film's. After 31 s everything is written in the
film's own seconds.

The Moon, Earth and star pictures (`a/sky/`) are NASA's, from the npm package three-globe 2.45.7 (MIT).

Three things to settle before it goes out: the store badges (publish only when the app is on the App Store too, or
take that badge out); the cards of `new_cards/`, still not in the bank; the card about the Sun, which in the app is read
and does not ask how sure you are.
