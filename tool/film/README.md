# The launch film

86 seconds, 1920x1080, 30 fps, 120 beats a minute. Every frame is a function of time, so a render is always the same.

| File | What it makes |
| --- | --- |
| `onboarding_film.dart` | the real welcome, frame by frame: `FILM_OUT=dir flutter test tool/film/onboarding_film.dart` |
| `new_cards/make.py` | the bank the film is shot from: the app's cards, six drawn for the film (`new_cards/*.js`) and a slower gesture for eight |
| `cards.cjs` | one card playing itself, frame by frame: `BANK=<that bank> SHORT=1 SC=3.5 PRE=h_ node cards.cjs <card id>` |
| `reels.py` | the real films of the opening, fetched and cut to the shape of a phone (`r/`) |
| `film.js`, `film.css` | the film itself: scenes, words, the wall of cards |
| `build.py` | puts icons, sprite and scripts into `film.html` |
| `score.py` | the music and sounds, written on the film's own cuts: `python score.py <folder of sound effects>` |
| `wall.py` | the 70 cards of the wall, only those the owner kept, in the order of the colour wheel (`a/x/`, `wall.json`) |
| `prev.sh`, `prev.cjs` | a quick look at the whole film in about a minute: `bash prev.sh 86` |
| `shot.cjs` | single stills, to look before rendering: `node shot.cjs 4.8,51 out` |
| `render.cjs` | a piece of the film, with motion blur: `node render.cjs <from> <to> piece.mp4` |

Work in a folder outside the project holding `clips/` (JPEG frames in `h_<id>`, and the same at 520x861 in `s_<id>` for the scenes with many cards), `r/` and `a/` (GSAP with
its plugins, the fonts (Fraunces, Figtree, Homemade Apple, all open licence), the site's `sprite.svg`, the launch A, the store screenshots and
`x/`, the stills `wall.py` picks). Render in pieces, join them, then add `score.wav`.

Only cards the owner chose are shown. The six in `new_cards/` (Art, Cinema, Music,
Language, Pop culture, Nature; Nature is no longer shown) are not in the app's bank yet: they have to go in before
the film goes out.

What the film says must stay true: every question comes from a card of the app, and the only store named is Google Play.

The hard cards of the double row are the ringed pictures in `web/cards/thumbs/large` (`hard.py`). The four cards seen from inside (straw, eclipse, jerks, one word) are filmed five times their size: `SHORT=1 SC=5 PRE=x_ node cards6.cjs <id>`, with `pointerdown` taken out of the events that draw a finger.

## The cut of 28 December 2026 (86 s)

A tree is built from what it takes in, and so are you: the tree of light goes into the air, then grows back with five
lines the cards leave ("move" of `life-kindness-4`, `psychology-sunk-cost-10`, `psychology-comparison-2`,
`psychology-book-stumbling-on-happiness-1`, `thinking-two-four-seven`), under the last one
(`philosophy-past-and-future-selves-1`), and its dust lands on the app's own A (`mark.py` makes the letter and its
points from the iOS icon). The music: `score.py <sfx folder> A`. `WARP` in the clock says how the scenes' own times
become the film's: that is where a scene is made quicker. The end shows both stores: publish it only when the app is
on the App Store too, or take that badge out.
