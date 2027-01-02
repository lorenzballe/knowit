# The launch film

82 seconds, 1920x1080, 30 fps, 120 beats a minute. Every frame is a function of time, so a render is always the same.

| File | What it makes |
| --- | --- |
| `onboarding_film.dart` | the real welcome, frame by frame: `FILM_OUT=dir flutter test tool/film/onboarding_film.dart` |
| `new_cards/make.py` | the bank the film is shot from: the app's cards, six drawn for the film (`new_cards/*.js`) and a slower gesture for eight |
| `cards.cjs` | one card playing itself, frame by frame: `BANK=<that bank> SHORT=1 SC=3.5 PRE=h_ node cards.cjs <card id>`; with `HAND=slide` a finger moves its slider, then says how sure |
| `faces.dart`, `faces.py` | the app's own card, both sides, tap by tap: `FILM_OUT=faces flutter test tool/film/faces.dart`, then `python faces.py` in the working folder |
| `pages.patch` | the cameras for Explore, the twenty pages, the paths and a book's page, and the deal without delicate cards. Never commit it applied: `git worktree add ../shots && cd ../shots && git apply tool/film/pages.patch`, then `SHOTS=<working folder>/pg MODE=all R=2 H=4000 flutter test --no-pub tool/film_pages.dart --update-goldens --dart-define=SEED=b` for Explore, `MODE=subjects SUBJ=space,art,... R=0.8 H=5120` and `SEED=film` for the pages, `MODE=paths` for `paths.json`; `tool/film_book.dart` with `SHOTS=<working folder>/pg/book` for the book |
| `rows.py` | `python rows.py <folder of the photographs>`: the rows of Explore at their full length, cut into tiles, and the page they stand on (`a/pg/row_*.jpg`, `a/pg/explore_E.jpg`, `a/pg/all_E.jpg`, and `rows.js`: the line `ROWS` of `film.js`), from `MODE=rows H=5200 FOLLOW=<paths in order> LIMIT=27` of the patched `film_pages.dart`, with `KEPT=true`. It leaves out the coins, which the owner does not like |
| `rest.py` | those photographs, the paths and the covers made ready for the film (`a/pg/`, `a/bk/`), and `rest_data.js`: the lines `ROADS`, `CHAPTERS`, `BOOKS`, `SWAN` of `film.js` |
| `roads.cjs` | the app's own drawn roads taken apart in layers, so that they can move (`a/rd/`): `APP=<a checkout of main, where tool/paths/art is> node roads.cjs <working folder>/a/rd`, a few minutes; a last word such as `money` makes only the files that match it. It runs the app's drawing code and stops if that code has changed where it is cut |
| `reels.py` | the real films of the opening, fetched and cut to the shape of a phone (`r/`) |
| `phone.cjs` | what the phone of the opening shows, as clear pictures over the films (`a/ph/`): `node phone.cjs` in the working folder, once `film.html` is there |
| `ideas/` | the ideas of 2 January 2027, filmed apart and not in the film yet (below) |
| `film.js`, `film.css` | the film itself: scenes, words, the wall of cards, and the picture in depth (`GL`, WebGL2 in plain Chromium) |
| `build.py` | puts icons, sprite and scripts into `film.html` |
| `score.py` | the music and sounds, written on the film's own cuts: `python score.py <folder of sound effects> F`, after `shot.cjs`, which writes the film's own times in `times.json` |
| `wall.py` | the 76 pictures of the two belts (`a/xd/`, `wall.json`), in the order of the colour wheel: mostly the older cards the owner kept, 16 in the new style, never the same card twice side by side. It stops if a card he threw comes back |
| `middle.js`, `score_middle.py` | a separate piece of 15 s, the proposal for the middle of the film (below): `sed 's/film.js/middle.js/' film.html > film-M.html`, and `python score_middle.py <folder of sound effects> M` with the page's own times in `times_M.json` |
| `check.py` | on a finished file: jumps where the pieces join, pictures that stand still too long, sounds against their picture |
| `new_cards/page/maths-dots.js` | the card behind the first question, written for the page of the twenty-one prototypes of 29 December (`carte/` in their folder) |
| `near.py` | the same for the bigger faces of the falling cards (`a/near/`) |
| `dial.py` | Caesar's dial going dark, twenty frames after the card's own 130: the way into the Sun (`clips/h_film-caesar/`) |
| `mark.py`, `icon.cjs` | the app's A cut out of its icon, and the tile behind the last card (`a/mark-a.png`, `a/icon.jpg`) |
| `prev.sh`, `prev.cjs` | a quick look at the whole film in about seven minutes: `bash prev.sh 82` |
| `shot.cjs` | single stills, to look before rendering: `node shot.cjs 4.8,51 out` |
| `render.cjs` | a piece of the film, with motion blur: `node render.cjs <from> <to> piece.mp4`. Where the pages of the book run, 52 to 56, they want twice the looks: `M=6 node render.cjs 52 56 piece.mp4` |

Work in a folder outside the project holding `clips/` (JPEG frames in `h_<id>`, and the same at 520x861 in `s_<id>` for the scenes with many cards), `r/` and `a/` (GSAP with
its plugins, the fonts (Fraunces, Figtree, Homemade Apple, all open licence), the site's `sprite.svg`, the launch A, the store screenshots and
`x/`, the stills `wall.py` picks). Render in pieces, join them, then add `score.wav`.

Only cards the owner chose are shown. Of the six in `new_cards/` three are still in the film (Cinema, Language, Pop
culture: he kept no drawing for those subjects) and they are not in the app's bank yet: they have to go in before the
film goes out. The Language one he has not judged yet: the word for crisis taken apart. Its question is already in the
bank (`language-chinese-characters-9`), its characters are outlines of Noto Serif SC Black (open licence).

What the film says must stay true: every question comes from a card of the app.

## The cut of 2 January 2027, evening (82 s): the opening made again

The owner asked for the opening to be refined, and for Persuasion to leave the road: it stood next to another violet. To go
back, take `film.js`, `score.py` and `roads.cjs` from 67ef8e5ad. What is different:

| From | What happens |
| --- | --- |
| 0 | the phone is a solid one (`PH3`: metal, glass, lamps): a line of light turns and is the phone, it wakes for a notice, it is opened and swiped, and its films go on outside the glass |
| 3.4 | the films are thirteen turning drums (`COL`: laid out so that no two alike touch where they stop), and the clock runs through the hour over them |
| 5.2 | the drums stop one after the other, and at 5.86 so does the music: only a room and a clock are left |
| 8.4 | under "Name one thing you learned." the films turn away one by one; the cat stays |
| 10.7 | the cat turns on its edge and is a line; the line writes "So we built an app that makes you think."; then it is the edge of the deck that opens into the fan. Nothing is cut away |
| 38.9 | the road has eight hills: Persuasion is out, and Space and Food stand where Cinema and Music were, two more violets side by side. Six worlds instead of seven, with more time each |

### Ideas, still to be decided

Filmed apart so that the owner could choose by number; none of them is in the film. `ideas/ideas.js` and `ideas/cats.js` go
into `film.js` before its last lines (`window.DUR`), with a longer `DUR`; they write their seconds as the film's own.

1. The cat of the phone is grey and the one that is left at the end of the hour is orange (`ideas/greycat.py` makes `r/cat2/`
   out of `r/cat/`; the phone takes it in `look`). After the name: "What colour was the cat?", "Orange.", the two cats, "Did
   you notice?", and the line with which the film begins, so that it can start again without a cut.
2. The last question over the cards, which light up where the films went out.
3. One card played for real: `psychology-spotlight`, filmed with `PRE=q_ HAND=slide node cards.cjs psychology-spotlight`.
4. The first joke of `middle.js` (below).
5. The message on the lock screen, "Call me when you can", gets its answer after "Fifteen minutes went by."

`ideas/score_cats.py` and `ideas/score_ideas.py` write their sound with the instruments of `score.py`.

## The cut of 2 January 2027 (82 s): the skills on top, a world for each

The owner kept the cut below and asked for the skills at the top of the road, each with a path of its own and its little
sign, and for the whole film to be refined. To go back, take `film.js`, `score.py` and `check.py` from 8b1d3b361. What is
different:

| From | What happens |
| --- | --- |
| 38.9 | the road has nine hills: near, the subjects (sport, cinema, music, life); above them the skills (focus, money, communication, understanding people, persuasion); its sun is Critical thinking. On each hill stands the sign of its path (`SIGN`) |
| 40.6 | the sign of Life leaves its hill for the top of the picture, and we are in the first world |
| 41 | seven worlds instead of three, each with its sign and its name above (`MARK`): "Take back your time. Your attention. Your money." (the vault locks), "Choose your words." (two people talk), "Read the room." (the heart beats), "Change their mind." (the spiral turns), "Make up your own mind." |
| 49.5 | the road of books, and the rest four seconds later than before |

The signs are the app's own: glyphs and hues of `lib/data/skills.dart`, icons and colours of the subjects. "Take back your
time" and "Choose your words" are chapters of the app; the other lines are written for the film.

Refined: the wall of films goes dark under "An hour went by."; the figures of the two clocks have air between them (the two
dots that fall were measured again, `DOTS`); "Your journey" stops where nothing is half out of the picture; its words keep
clear of the sun and of its rings. The line of the page after "56% right." is covered: it speaks of other answers, and next
to those numbers it reads as a contradiction.

## The cut of 1 January 2027 (78 s): one road, and every subject's score

A trial the owner asked for after the cut below, and kept (8b1d3b361). To go back, take `film.js`,
`score.py` and `check.py` from 39cb7f116. What is different:

| From | What happens |
| --- | --- |
| 34 | the page goes on to "Keep exploring" and stays there for a second; only at 36 does it run on and the glass open on the twenty pages (two seconds later than before) |
| 38.9 | "Pick a path." is one road (`RD`), no longer dotted lines: it builds itself hill after hill, from the least to the most important (sport, books, cinema, music, life, focus), up to its sun, Critical thinking |
| 41 | the world around it changes on the beat and the road stays: "Take back your time." (the hour of the opening runs back on the clock), "Take back your attention." (the arrow), "Make up your own mind." (the piece that was missing) |
| 45.5 | the road is made of books, and the books stand up |
| 61.4 | the wheel of the subjects comes out of the journey page, empties, and fills again, one subject after the other (`WH`, read off the page's own photograph: examples, like the rest of that page) |
| 65 | the rest, four seconds later than before |

"Take back your time" is a chapter of the app, and "Take back your attention" is its "Get your attention back"; "Make up
your own mind." is written for the film.

## The cut of 30 December 2026, night (74 s): only what he passed, in his order

The parts the owner had said yes to, each of them done again, in the order he asked for on the evening of the 30th:
Explore first, the score after the books. The four questions, the falling cards and "1, 2, 3, 4" are out: nobody should
have to work anything out while he watches.

| From | What happens |
| --- | --- |
| 0 | a light draws the phone, and in one move it becomes the wall; an hour goes by |
| 8.1 | "Name one thing you learned." and somebody types "There was a cat" at once, then three dots, one at a time: Figtree, a soft grey, on a thin line, like a form (`answer`) |
| 13.5 | the fan, the ribbon, the two belts. The ribbon shows no card of the fan |
| 27.5 | the belts part like a curtain, and there is the phone: "Scroll this instead." It stays whole and in the middle, never a close-up |
| 31 | the rows of Explore come out of the glass on both sides, one on every beat: paths, top ten, courses, and then the books (`MOVE`, `ROWS`). Inside the glass and outside it is one row |
| 35 | the glass opens on the twenty pages, "Pick a path.", Critical thinking, the books, fifteen minutes |
| 49 | the two dots of the clock over the book run into one, fall and open: the sun of "Your journey." (`DOTS`), its seven names, the app's own page, "68% sure. 56% right.", and the phone goes dark |
| 63 | "Fifteen minutes went by.", the question of the beginning, and somebody types "Which subject?" |
| 69 | the logo |

The blocks keep the seconds they were written in and are moved as a whole: `moved(d)` in `film.js`. The cut before this
one (78 s, the journey before Explore, a guess played with the finger, "Just one?") is a98187a64.

The pages were photographed on b2200b930 with `pages.patch` and `KEPT=true` (it reads `kept_film.json`, the ids he kept,
from the folder it runs in) and `LIFT`, which lifts the shown score of the journey page.

Not in the app's bank yet, and they have to be before the film goes out: `language-boa`, `cinema-notorious`,
`pop_culture-spaghetti`, `sport-kanakuri`, `music-koln`, `art-daguerre`, `history-yamaguchi`, `life-tail-end`,
`new-crisis`, `new-cinema`, `new-pop`, and the new ones of the belts.

### For the middle, still to be decided (15 s)

`middle.js`, after "One sharp mind." and before "Scroll this instead.". The owner put it on hold on the 30th. The line somebody typed on at the beginning comes back,
sharper: five stars, "From how many?"; $200 struck out, "Was it ever $200?"; a line that shoots up, "Where does it
start?"; one man in the light, "And the others?", and the lights come on over a hundred thousand people. Then "Get harder
to fool." Marco and his pizza are invented, and so are the price and the growth. The people are three outlines in the
public domain (Openclipart 188548 and 334410).

## The cut of 30 December 2026 (108 s): four questions

Commit 0aae193a6.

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
