# The launch film

100 seconds, 1920x1080, 30 fps, 120 beats a minute. Every frame is a function of time, so a render is always the same.

| File | What it makes |
| --- | --- |
| `onboarding_film.dart` | the real welcome, frame by frame: `FILM_OUT=dir flutter test tool/film/onboarding_film.dart` |
| `cards.cjs` | cards of the app playing themselves, frame by frame |
| `objects.py` | the twenty objects, one to a subject, photographed in Blender: `RES=80 SPP=14 python objects.py <subject> clips/d_<subject>` (needs `pip install bpy`) |
| `film.js`, `film.css` | the film itself: scenes, words, the tree of light |
| `build.py` | puts icons, sprite and scripts into `film.html` |
| `score.py` | the music and sounds, written on the film's own cuts: `python score.py <folder of sound effects>` |
| `shot.cjs` | single stills, to look before rendering: `node shot.cjs 4.8,51 out` |
| `render.cjs` | a piece of the film, with motion blur: `node render.cjs <from> <to> piece.mp4` |

Work in a folder outside the project holding `clips/` (JPEG frames) and `a/` (GSAP with
its plugins, the two fonts, the site's `sprite.svg`, the launch A and the store
screenshots). Render in pieces, join them, then add `score.wav`.

The objects are scans of real things from Poly Haven (CC0), kept beside `objects.py` as
`m/<name>/<name>.blend` with their textures, and lit by its studio light `h/studio_small_09.hdr`.
The Moon is NASA's own map (`moon.png` and `ldem.png`, from SVS 4720, the CGI Moon Kit). No real
brand may show: the watch's dial was cleaned, and the camera was left out for its name.

What the film says must stay true: every question comes from a card of the app, "95% of its
dry mass" is the card `nature-trees-from-air`, and the only store named is Google Play.
