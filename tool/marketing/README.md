# A card a day, as a video

`card_video.cjs` turns one of Astute's drawn cards into a vertical video
for TikTok, Instagram Reels and YouTube Shorts: 1080 × 1920, H.264, about
20 to 25 seconds, silent unless a voice or a track is asked for. Every video
has the same beats:

1. the card's question on the night paper, under a first line that stops the
   thumb (the hook) and over a count from three, so the viewer answers first;
2. the card itself, played as a reader plays it, with a finger where it
   taps;
3. the answer the card ends on, held long enough to read;
4. the why in one line, with the card's source;
5. the same close every day: «Cinque così ogni mattina · Astute» (or
   "Five like this every morning · Astute") and where to get the app;
6. the question again, for a moment, so a video that loops runs straight
   back into its start.

The card is the real page from the bank, drawn by the same kit the app
uses, so what people see in the video is what they get in the app.

## Making one

Once, on a computer with this repository: Node, Playwright with Chromium,
and ffmpeg (all already there in a Claude session).

```sh
node tool/marketing/card_video.cjs nature-half-mountain-tsunami --lang it --out ~/Videos/astute --frames
```

- The first word is the card's id: the name of its file in
  `tool/cards/bank/<subject>/`, without `.html`.
- `--lang it` asks for Italian. The video is always in the card's own
  language, so as long as the cards are in English the videos are too, and
  the tool says so; when a card is written in Italian, its video will be.
- `--out` is the folder the video goes in; `--frames` also saves a still of
  each beat beside it, to look at before posting.
- It takes about a minute or two. The card is filmed once and one video is
  made per hook, `<id>-<lang>-<hook>.mp4`.
- `--hooks sure,count,wrong` picks the first lines (all that can be made, by
  default):
  - `sure`: «How sure are you?» / «Quanto ne sei sicuro?»;
  - `count`: «Answer before the count ends» / «Rispondi prima che finisca il
    conto»;
  - `wrong`: «68% of Astute players get this wrong», only with `--wrong 68`,
    the share PostHog counts for that card. Never a number made up; skip it
    when the card has too few answers for the share to mean anything.
- `--voice` reads the hook and the question aloud through
  `tool/media/gemini.py voice`. It needs the Gemini key; without it the video
  is made silent and the tool says why.
- `--music track.mp3` lays a track under it, quietly (louder when there is no
  voice). Use only music you have the rights to, or add the platform's own
  sound when posting.
- `--carousel` also makes five slides, 1080 × 1350, in
  `<id>-<lang>-carousel/`: the question with «Swipe for the answer», the card
  before and after, the why, the close. For an Instagram carousel or a TikTok
  photo post.

## One a day

1. **Pick the card.** Drawn cards only (the ones with an `.html` page and
   something to tap or drag). The best first: the opening of a new
   reader's first days, listed in `lib/data/first_days.dart`, then the
   rest. Never the same card twice; keep a list of the ones posted.
2. **Make it** with the line above, and look at the stills.
3. **Post it** on TikTok, Reels and Shorts, the same video on all three.
   Post the other hooks of the same card on the next days, or as a second
   account's post, and after 48 hours keep the hook with the fewest people
   swiping away (TikTok's 3-second retention, YouTube's "Viewed vs swiped
   away", Instagram's skip rate).
   - The caption: the card's question, then one line of your own, then
     where the card comes from (for example «Fonte: Geopop, YouTube»).
     Two or three plain hashtags at most: #curiosità #scienza.
   - The cover: the first second, the question.
   - Sound: the video has none. A quiet track from the app's own library is
     fine; nothing that talks over the question.
4. **Answer the comments** in the first hour: that is when the apps decide
   whether to show it to more people.

Posting at the same time every morning matters more than the time chosen.

## Notes

- The why and the source come from the card's file (`move` and `source`).
  A card whose source is a creator's video names that creator on screen
  and in the caption, always.
- The bottom fifth of the frame is left empty on purpose: TikTok, Reels and
  Shorts put their own buttons and captions there.
- Playwright's own video recorder records a page at its size in CSS pixels
  (366 × 606 for a card), too coarse for a 1080-wide video, and drops the
  frames where nothing moves. So the card is filmed a frame at a time on the
  page's own clock instead, sharp and complete however busy the computer is.
- The card kit has no sound of its own: the voice and the track are laid
  over the whole video by ffmpeg.

## Posting to TikTok (`tiktok.py`, workflow `TikTok`)

Posts to @astutetheapp through the Content Posting API v2 (sandbox app,
client key `sbawoopwy4eexd1nc7`). Tokens live in the admin-only Firestore
doc `ops/tiktok`; nothing prints them.

1. Connect once (and again if the refresh token lapses after 180 days):
   `python3 tool/marketing/tiktok.py authorize-url` prints the link. Open it,
   sign in as @astutetheapp, allow; the callback page shows a code. Run the
   **TikTok** workflow with `action=connect`, `code=<that code>` within a few
   minutes.
2. Post: run the workflow with `action=post`, `video` (a repo path or an https
   URL to an mp4), `caption`, and `mode`:
   - `draft` sends it to the TikTok inbox to finish in the app (the API takes
     no caption for drafts);
   - `direct` publishes it with `privacy` (default `SELF_ONLY`, the only
     level a sandbox/unaudited app may use).

Tests: `python3 -m unittest tool/marketing/test_tiktok.py`.
