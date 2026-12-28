# The launch film

84 seconds, 1920x1080, 30 fps, 120 beats a minute. Every frame is a function of time, so a render is always the same.

| File | What it makes |
| --- | --- |
| `onboarding_film.dart` | the real welcome, frame by frame: `FILM_OUT=dir flutter test tool/film/onboarding_film.dart` |
| `new_cards/make.py` | the bank the film is shot from: the app's cards, six drawn for the film (`new_cards/*.js`) and a slower gesture for eight |
| `cards.cjs` | one card playing itself, frame by frame: `BANK=<that bank> SHORT=1 SC=3.5 PRE=h_ node cards.cjs <card id>` |
| `faces.dart`, `faces.py` | the app's own card, both sides, tap by tap: `FILM_OUT=faces flutter test tool/film/faces.dart`, then `python faces.py` in the working folder |
| `reels.py` | the real films of the opening, fetched and cut to the shape of a phone (`r/`) |
| `film.js`, `film.css` | the film itself: scenes, words, the wall of cards, and the picture in depth (`GL`, WebGL2 in plain Chromium) |
| `build.py` | puts icons, sprite and scripts into `film.html` |
| `score.py` | the music and sounds, written on the film's own cuts: `python score.py <folder of sound effects> A`, after `shot.cjs`, which writes the film's own times in `times.json` |
| `wall.py` | the 70 cards of the wall, only those the owner kept, in the order of the colour wheel (`a/x/`, `wall.json`) |
| `mark.py`, `icon.cjs` | the app's A cut out of its icon, and the tile behind the last card (`a/mark-a.png`, `a/icon.jpg`) |
| `prev.sh`, `prev.cjs` | a quick look at the whole film in about six minutes: `bash prev.sh 84` |
| `shot.cjs` | single stills, to look before rendering: `node shot.cjs 4.8,51 out` |
| `render.cjs` | a piece of the film, with motion blur: `node render.cjs <from> <to> piece.mp4` |

Work in a folder outside the project holding `clips/` (JPEG frames in `h_<id>`, and the same at 520x861 in `s_<id>` for the scenes with many cards), `r/` and `a/` (GSAP with
its plugins, the fonts (Fraunces, Figtree, Homemade Apple, all open licence), the site's `sprite.svg`, the launch A, the store screenshots and
`x/`, the stills `wall.py` picks). Render in pieces, join them, then add `score.wav`.

Only cards the owner chose are shown. The six in `new_cards/` (Art, Cinema, Music,
Language, Pop culture, Nature; Nature is no longer shown) are not in the app's bank yet: they have to go in before
the film goes out.

What the film says must stay true: every question comes from a card of the app.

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
The bigger faces of the falling cards (`a/near/`, 1281 pixels wide) are the last frame of the cards named in `DOM`.

Three things to settle before it goes out: the store badges (publish only when the app is on the App Store too, or
take that badge out); the cards of `new_cards/`, still not in the bank; the card about the Sun, which in the app is read
and does not ask how sure you are.
