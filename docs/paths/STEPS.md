# Writing a step of a path

A chapter of a path is not only cards. Between one ten of cards and the next there
is something to **read** or something to **do**: join what goes together, put things
in order, tell one kind from another, guess a number, take a side, find what is wrong
in a text, choose what to say. They are written in `remote/steps.json` and reach every
phone without a build. This page says how to write one that belongs in Astute; the
fields are in `docs/REMOTE.md` ("Steps") and in `tool/remote/parts/steps.py`, which
refuses what does not fit.

## What a step is for

- It makes the reader **use** what the cards told them, or want what the next ten will
  tell them. It is never a quiz about the cards just read, in the same words.
- It takes one to three minutes, stands on one screen of the smallest phone, and is
  understood without instructions.
- A chapter goes: ten cards, something to do, ten cards, something to read, ten cards,
  something to do, the questions. The first thing to do is free for everybody, so it is
  the liveliest of the three.
- The three things to do or read of a chapter are of three different kinds, and about
  three different things.

## Where the facts come from

- Only from cards of the bank, which have been checked: `python3 tool/paths/facts.py
  <chapter>` prints them, the best first. Name the ones used in `cards`.
- Say what the card says and no more. A number is the card's number, a name the card's
  name, "about" stays "about", "in one study" stays "in one study". What the card does
  not say is not added, however true it sounds. Plain common knowledge (a week has seven
  days) needs no card.
- Never a real company, product or living person in an invented text (`spot`, `talk`).
  Invent a plain name nobody has: "The Sofa Room", "Green Morning".

## How it speaks

The voice of the cards: a clever friend who has read the study.

- Short sentences. Plain words. Second person. Concrete things, names, figures.
- A `why` says **how it works**, never "because it is right", and never repeats the
  words it explains.
- No hype and no school: not "Did you know", "fascinating", "mind-blowing", "delve",
  "Let’s explore", "In this lesson", "Remember:", "Congratulations".
- No "It’s not X, it’s Y". No three adjectives in a row. No question asked only to be
  answered in the next sentence. No dash used as a comma: use a full stop.
- Typographic marks: ’ “ ” and never ' ". Money and units as the card has them.
- British spelling, as in the cards.
- `title`: what the step is about, two to four words, in the thirteen languages (en it
  de es fr ja ko nl pl pt ru tr zh), informal, natural in each and not word for word.
  Portuguese is European. Everything else is in English, as the cards are.
- `ask`: one question that makes a reader want to go on. The step before ends on it,
  large. On a step to do, it is also the headline of the page.

## The kinds

### `read`: a short lesson

Four to six pages, one idea on each, turned with a thumb. It is the lesson somebody
clever would give you while you wait for the lift.

- The first page puts the idea down whole, in words of its own. Not a teaser, not a
  definition.
- One page has a **figure**, as large as the page: a number that surprises, with what
  it is under it. A page may be somebody's own words (`quote`), if a card has them.
- Each page has a headline that could stand alone, and one to three sentences under it.
- The last page is what to do with it tomorrow: one thing, concrete.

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

### `page`: anything else

When the thing to do is none of these eight (a picture to look at twice, a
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
sentence can say. If the same thing works as one of the eight, it is one of
the eight. It draws no bar of its own: the step has it. The last button is the
step's too, and comes up at the foot when the page says `Astute.done(right)`; a
page that fills the screen to its edges draws its own instead, says
`Astute.done(right, {foot: false})`, and that button calls `Astute.close()`.
The chapter's colour is `var(--app-colour)`, and means what it means in the
others, right or done. A page in a colour of its own gives it to the whole
screen, the step's bar included, with `Astute.ground(colour, 140)`
(`remote/pages/trust-your-eyes/`, three things to set by eye, is the one to
look at).

## Before it goes in

1. `python3 tool/remote/check_steps.py <file>` is all clear.
2. Read it aloud. Would a clever friend say it? Would you send it to somebody?
3. Play it: is there one right answer, and can it be reached by thinking?
4. Open each card named in `cards` and compare every figure, name and "about".
