# The paths' pictures

One for every subject and every skill (33), all with one idea: **a road made
of its own thing, going up to its own sun**. Music's is piano keys and goes to
a record, economics' is a till receipt and goes to a coin, philosophy's is the
steps out of the cave. The app sets a path's chapters on the road
(lib/paths/path_road.dart), and cuts its cards from the same picture.

- `road.js`: the size (800 by 1300, drawn at 1.2) and the road, the same in
  every picture; `whereRoad()` is what the app is told (`road` in
  remote/paths.json).
- `land.js`: what they share: the grain, the stars, the folds of land, the
  light round the sun, words set along the road.
- `subjects.js`, `skills.js`: a picture each.
- `figures.js`, `earth.js`: outlines.
- `draw.cjs`: draws them. `../pictures.py` puts them on the site and names
  them in the document.

Since 31 December 2026 a path goes by its **sign** (`../signs/README.md`), on its card,
in Your paths and on Every path; these roads are what it is shown by with
`path.signCards` off, from remote, and on the builds before that one.

They are drawn in the hand of the courses' covers
(`tool/courses/art/covers/hand.js`), so a path, a course and a lesson look
like one maker's.

**What a new one must keep.** The top third is calm and dark: the path's
promise stands there in white. The road is where the others have it. The sun
stands where the road ends, a third down, and is known from afar. The foot can
be busy: a panel covers it. Then look at it small, as a card, and at the
size of the phone.

## Where the outlines come from

All in the public domain or CC0.

| Figure | From | In |
|---|---|---|
| `knight` | Openclipart 253889 | thinking |
| `head` | Openclipart 314399 | psychology |
| `man` | Openclipart 314397 | philosophy |
| `hand` | Openclipart 190777 | human_body |
| `mister` | Openclipart 291183 | skill.talk |
| `miss` | Openclipart 331565 | skill.talk |
| `EARTH` | Natural Earth, through the `world-atlas` package | space |
