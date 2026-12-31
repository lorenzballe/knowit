# Writing a step of a path

A chapter of a path is a handful of steps, taken one after the other. Some are ten
cards to turn. The others are **told**: a few screens, one at a time, with something to
look at, something to guess before it is said, and what to keep at the end. The chapter
closes on **questions** of its own. Beside it stand a course and a book, for who wants
more; nobody has to take them.

All of it is written in `remote/steps.json` and `remote/paths.json` and reaches every
phone without a build. This page says how to write one that belongs in Astute; the
fields are in `docs/REMOTE.md` ("Steps") and in `tool/remote/parts/steps.py`, which
refuses what does not fit.

## A chapter, whole

- It has a name that says what the reader will be able to do ("Never overpay"), and
  every step in it goes there. Write that sentence first, and the steps after.
- Three to five steps, then the questions. Each step answers **one** question, and the
  next one starts where it left off: what tricks a price plays, why the first number
  wins, what is not on the tag, where the money goes.
- No fact is told twice in a chapter. Two steps do not open the same way, and two
  pictures are never of the same thing nor made the same way.
- `walk` in `paths.json` is this order. `steps` stays under it for the builds that came
  before: ten cards and readings, never only told steps.
- `beside` puts a course after the step it goes with best.

## What a told step is for

- It opens a question the reader did not have, and closes it. Somebody who stops half
  way should mind.
- It takes one to three minutes: six to ten screens, two or three questions, three
  things to keep.
- Every screen says one thing, and fits the smallest phone without moving.

## Where the facts come from

- Only from cards of the bank, which have been checked: `python3 tool/paths/facts.py
  <chapter>` prints them, the best first. Name the ones used in `cards`.
- Say what the card says and no more. A number is the card's number, a name the card's
  name, "about" stays "about", "in one study" stays "in one study". What the card does
  not say is not added, however true it sounds. Plain common knowledge (a week has seven
  days) needs no card, and neither does a sum the reader can do.
- Never a real company, product or living person in an invented text. Invent a plain
  name nobody has: "The Sofa Room", "Green Morning".

## How it speaks

The voice of the cards: a clever friend who has read the study.

- Short sentences. Plain words. Second person. Concrete things, names, figures.
- A `why` says **how it works**, never "because it is right", and never repeats the
  words it explains.
- No hype and no school: not "Did you know", "fascinating", "mind-blowing", "delve",
  "Let’s explore", "In this lesson", "Remember:", "Congratulations".
- No "It’s not X, it’s Y". No three adjectives in a row. No question asked only to be
  answered in the next sentence. No dash used as a comma: use a full stop.
- Typographic marks: ’ “ ” and never ' ". Money and units as the card has them, with a
  plain space between a number and its unit: the app keeps the two on one line.
- British spelling, as in the cards.
- `title`: what the step is about, two to four words, in the thirteen languages (en it
  de es fr ja ko nl pl pt ru tr zh), informal, natural in each and not word for word.
  Portuguese is European.
- `ask`: one question that makes a reader want to go on, in the thirteen languages too.
  It stands under the step's name on the chapter's page, and the step before ends on it.
  Nothing in it says whether the reader is a man or a woman.
- Everything else is in English, as the cards are.

## The kinds

### `story`: told a screen at a time

What a step should be, whenever there is something to find out. In this order, more or
less:

1. **The way in.** A picture, the name of the step, and two or three sentences that
   leave something open: "One of them isn’t really there to be bought. By the end you’ll
   know which."
2. **A guess.** The question comes *before* what answers it, always. Somebody who has
   said a number wants to know theirs.
3. **What it is.** A figure as large as the page, a comparison (`parts`), or a picture:
   the answer seen before it is read. `yes` and `no` open it for who had it right and
   for who had not, and both say what the answer is.
4. **How it works.** The one screen to take away. A headline that could stand alone.
5. Once more, from another side: a second guess, a card to turn, somebody's words.
6. **What to keep**, `points`: two or three things to *do*, in the imperative, that work
   tomorrow. "Three options? Cover the dearest and choose again."

A picture and a figure never share a screen. Not every screen has something to look at:
one of words alone, after two that show, is a rest. Where it comes from goes in
`source`, small, on the screen that says the fact.

### `read`: the same, as pages

Three to seven pages, a line that says it and two or three sentences under it, for what
is better told straight on. `asks` are its questions, each `before` the page that
answers it; `points` what there is to keep.

- The first page puts the idea down whole, in words of its own. Not a teaser, not a
  definition.
- One page has a **figure**, as large as the page: a number that surprises, with what it
  is under it. A page may be somebody's own words (`quote`), if a card has them.
- The last page is what to do with it tomorrow: one thing, concrete.

## The questions

The same rules in the middle of a step and at the end of a chapter.

- They are for somebody clever. Not "what did the text say": a **case nobody has told
  them**, where the thing they learnt decides the answer. "A lamp costs €60 all autumn.
  For ten days it costs €90. Then the shop writes ‘33% off, now €60’. What is the real
  discount?"
- `question` is the case, `then` what is asked, short and large. Both fit in two breaths.
- Two to four answers, three as a rule. The wrong ones are what a sensible person would
  say, and each is wrong for a reason; none is a joke, none is longer than the right one.
- The right one can be **reached by thinking**, by somebody who has done the chapter.
  Where a sum is needed it is one to do in the head.
- The right one is not always in the same place.
- `why` says it in two or three sentences: the sum, or how it works.

At the end of a chapter (`asks`, by the chapter's id) there are eight or more, so that a
second go has others: the app asks five (`path.questions`). Among them, at least one that
joins two steps of the chapter, one with a sum, and one where the first answer that
comes to mind is the wrong one. None is one of those already asked on the way.

## The pictures

Things, not scenes, and never letters: what somebody would point at (a till roll, a
broken chain, an anchor). Made of light alone, so that the app gives them the chapter's
colour by day and by night. **No two in one way**: carved, woven, inflated, wire,
liquid, folded paper, beads. How they are made is in `tool/paths/signs/README.md`.

### `page`: anything else

When there is something to do that no question can ask (a picture to look at twice, a
machine to work with a finger, a small game), it is a page of ours:
`remote/pages/<id>/`, drawn as it likes in the kit's letters and the app's
colours (docs/REMOTE.md, Whole screens and games of ours). The step only says
which, and what the path has to know:

- `page`, its id; `count`, how many things there are in it (the bar at the top
  moves as it says `Astute.at`); `minutes`; `scored`, whether some are right
  and some wrong (`Astute.done(right)`);
- `says`, what the row calls it, in 13 languages ("Look twice"); left out,
  "Try it"; `sign`, which of the small drawings it wears (`spot` for looking,
  `guess` for a number, …).

A page is worth its trouble when the hand or the eye finds out something no
sentence can say. If the same thing works as a question, it is a question. It draws no bar of its own: the step has it. The last button is the
step's too, and comes up at the foot when the page says `Astute.done(right)`; a
page that fills the screen to its edges draws its own instead, says
`Astute.done(right, {foot: false})`, and that button calls `Astute.close()`.
The chapter's colour is `var(--app-colour)`, and means what it means in the
others, right or done. A page in a colour of its own gives it to the whole
screen, the step's bar included, with `Astute.ground(colour, 140)`
(`remote/pages/trust-your-eyes/`, three things to set by eye, is the one to
look at).

## The seven games, kept aside

Until 30 December 2026 the chapters had things to do with the hands as well. The owner
did not like how they looked, and they are out of the paths, with every word of theirs, in
`tool/paths/games.json`; the app still plays them. `python3 tool/paths/put_steps.py
tool/paths/games.json` puts them back where each was. These are the rules they were
written by.

### `match`: what goes together

Five or six pairs. On the left a name (one to three words), on the right what it is in
real life: an example, not a definition.

- Every right side fits one name only. No word of the name is in it, or it gives itself
  away; no two pairs are about the same thing.
- The `why` adds something that was not on either side.

### `order`: first to last

Five things on a scale the reader can **reason** on: older to newer, lighter to heavier,
cheaper to dearer, weaker proof to stronger.

- At least one is not where people think.
- No near ties: whoever thinks well can get them all.
- `from` is what the top one is ("Oldest"), `to` what the bottom one is ("Newest"),
  each thing with its value ("1843", "3 g", "40%"). `why` is the story behind the one
  that surprises.

### `sort`: one side or the other

Six things to throw left or right, as the cards are. The two sides are two words each at
the most ("Holds up", "Myth"; "Rome", "Middle Ages").

- Half and half, or nearly, and mixed. At least two that most people get wrong.
- Each is a whole sentence that needs nothing before it.
- The `why` opens with the fact, not with "True" or "False": the card says that by itself.

### `guess`: a number on a line

Three questions with a number for an answer nobody has in mind, and everybody can come
near to by thinking.

- The line's ends are round and leave room on both sides; the answer is never at an end
  or in the exact middle.
- `line` says what the number means, in one or two sentences, and does not repeat it.
- `unit` is a sign ("%", "€") or a word ("kg", "years"); with a sign of money before the
  figure, say it in the question instead.
- `id`: the step's name and a number: `li-hours-1`.

### `side`: where do you stand

Two or three claims on which two thoughtful people disagree. Never a party, a war, a
religion, a living politician.

- The claim is one sentence, eighty letters at the most, that somebody would really say.
- The two sides are both at their strongest: written so that who holds that view would
  sign it. First the one for (`label` "Agree"), then the one against ("Disagree").
- `ask` is the question that decides it for oneself.
- `id`: the step's name and a number.

### `spot`: what is wrong here

An ad, a mail, a post, a piece of news or a letter, as they really look, with four or
five things in it that give it away.

- It must be believable: the kind of thing that got through to you this month.
- The words to find are three to twenty-five letters or so, exact, each in the text
  once, in their order. What is not to be found must be innocent.
- The `why` says what the trick does to who reads it.

### `talk`: what do you say

A scene in three or four turns with somebody you know: a flatmate, a boss, a doctor, your
mother. They say something, you choose among three replies.

- The best one is not the kindest nor the longest. The other two are what people really
  say, and you can see why.
- What comes of a reply is **told**, as a scene ("She nods, and goes back to her phone"),
  with the reason in it. Nobody is told off.
- The best reply is not always in the same place.

## Before it goes in

1. `python3 tool/remote/check_steps.py <file>` is all clear.
2. Read it aloud. Would a clever friend say it? Would you send it to somebody?
3. Play it: is there one right answer, and can it be reached by thinking?
4. Open each card named in `cards` and compare every figure, name and "about".
5. Look at every screen, by day and by night, on the smallest phone:
   `OUT=/tmp/seen FILE=<file> AT=all flutter test tool/act_shots.dart --update-goldens`.
