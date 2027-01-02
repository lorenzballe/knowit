/// What the server can tell anew of the start (docs/REMOTE.md, "The start"):
/// its pages and their order, what each of them offers, the cards it shows,
/// and the numbers it moves by. The build's own value stands wherever the
/// document says nothing it can use, so the start is never broken by it.
library;

import '../data/skills.dart';
import '../remote/knobs.dart';
import '../state/personal_answers.dart';

/// The pages, in order. `promised` always follows the goal held, and `gift`
/// the offer declined, so neither is a name of the list. A page that has
/// nothing to show this reader is passed over whatever the list says: the
/// level with nothing loved, the offer with no free days at the store.
const RemoteParts kStartPages = RemoteParts(
  'start.pages',
  fallback: [
    'why',
    'three',
    'level',
    'cards',
    'kept',
    'book',
    'skills',
    'brake',
    'when',
    'goal',
    'ready',
    'save',
    'offer',
  ],
);

/// The reasons offered, in order.
const RemoteParts kStartReasons = RemoteParts(
  'start.reasons',
  fallback: ['curiosity', 'work', 'impress', 'social'],
);

/// The skills offered, in order (lib/data/skills.dart).
const RemoteParts kStartSkills = RemoteParts(
  'start.skills',
  fallback: [
    'decisions',
    'critical',
    'people',
    'talk',
    'money',
    'focus',
    'fakes',
    'persuade',
    'numbers',
    'science',
    'lead',
    'culture',
  ],
);

/// What usually stops a reader, in order.
const RemoteParts kStartBrakes = RemoteParts(
  'start.brakes',
  fallback: ['time', 'where', 'stop', 'forget'],
);

/// What the offer says Astute+ opens, in order; what stops the reader moves
/// its own answer to the head of it.
const RemoteParts kStartPerks = RemoteParts(
  'start.perks',
  fallback: ['cards', 'books', 'paths', 'ask', 'freezes', 'misses'],
);

/// How many of them it says.
const RemoteNumber kStartPerksMost = RemoteNumber(
  'start.perksMost',
  fallback: 4,
  min: 2,
  max: 5,
);

/// The most skills picked.
const RemoteNumber kStartSkillsMost = RemoteNumber(
  'start.skillsMost',
  fallback: 3,
  min: 1,
  max: 6,
);

/// How many real cards are played: the first of the day's five.
const RemoteNumber kStartCards = RemoteNumber(
  'start.cards',
  fallback: 3,
  min: 1,
  max: 4,
);

/// How many covers stand on the book's page: a row of three, or two.
const RemoteNumber kStartBooks = RemoteNumber(
  'start.books',
  fallback: 6,
  min: 3,
  max: 6,
);

/// How long the goal's button is held, in milliseconds.
const RemoteNumber kStartHold = RemoteNumber(
  'start.holdMs',
  fallback: 1350,
  min: 400,
  max: 4000,
);

/// How long the reader's start takes to be put together, in milliseconds:
/// each of its four pieces lights in its turn. 0 shows it done at once.
const RemoteNumber kStartMaking = RemoteNumber(
  'start.makingMs',
  fallback: 3300,
  min: 0,
  max: 9000,
);

/// The welcome's height of cards, as a share of the screen in hundredths.
const RemoteNumber kStartShade = RemoteNumber(
  'start.shade',
  fallback: 62,
  min: 40,
  max: 80,
);

/// How strongly the pages are lit by the reader's own colours, in
/// hundredths: at 0 the light, the glass and the pass are white, as before
/// anything is said.
const RemoteNumber kStartColour = RemoteNumber(
  'start.colour',
  fallback: 100,
  min: 0,
  max: 130,
);

/// The light from above while it is white, in hundredths.
const RemoteNumber kStartLight = RemoteNumber(
  'start.light',
  fallback: 26,
  min: 0,
  max: 60,
);

/// The welcome's twenty real cards, in the order of the wheel: the first is
/// what Economics turns over to, the last what Life does. The bank draws none
/// for language, cinema and pop culture: a card of the next colour stands in.
const RemoteCardList kStartWall = RemoteCardList(
  'start.wall',
  fallback: [
    'economics-home-or-office',
    'sport-ancient-2',
    'nature-longest-straw',
    'science-knotted-molecule',
    'maths-stack-the-books',
    'technology-louvre-blind-spots',
    'technology-induction-magnetic-field',
    'space-gravity-delay',
    'philosophy-erase-the-dream',
    'psychology-e-on-forehead',
    'psychology-midas-touch',
    'music-piano-1',
    'weird_facts-marble-football-fields',
    'art-turn-the-ambassadors',
    'human_body-dream-switch',
    'human_body-egg-breaks-spell',
    'medicine-eclipse-blind-spot',
    'food-cut-the-farmland',
    'history-caesar-cipher-wheel',
    'life-jerks-dont-climb',
  ],
);

/// How long the welcome's ring is looked at before it lets go and becomes the
/// wall, in milliseconds.
const RemoteNumber kStartOpenMs = RemoteNumber(
  'start.openMs',
  fallback: 600,
  min: 0,
  max: 8000,
);

/// How long the ribbon flows before it settles into the twenty names, in
/// milliseconds.
const RemoteNumber kStartRibbonMs = RemoteNumber(
  'start.ribbonMs',
  fallback: 700,
  min: 0,
  max: 8000,
);

/// The three cards that come up with each reason.
const Map<LearnWhy, RemoteCardList> kStartWhyCards = {
  LearnWhy.curiosity: RemoteCardList(
    'start.cards.curiosity',
    fallback: [
      'space-gravity-delay',
      'philosophy-erase-the-dream',
      'nature-longest-straw',
    ],
  ),
  LearnWhy.work: RemoteCardList(
    'start.cards.work',
    fallback: [
      'economics-home-or-office',
      'psychology-midas-touch',
      'thinking-eyes-dont-tell',
    ],
  ),
  LearnWhy.impress: RemoteCardList(
    'start.cards.impress',
    fallback: [
      'history-caesar-cipher-wheel',
      'art-turn-the-ambassadors',
      'sport-ancient-2',
    ],
  ),
  LearnWhy.social: RemoteCardList(
    'start.cards.social',
    fallback: [
      'human_body-dream-switch',
      'music-piano-1',
      'maths-stack-the-books',
    ],
  ),
};

/// The books the book's page chooses from, by id, two a subject: those of
/// the subjects loved come first, in turn, and the others fill what is left,
/// in this order. An id of no book in the app is passed over.
const RemoteParts kStartBookIds = RemoteParts(
  'start.bookIds',
  fallback: [
    'the-psychology-of-money',
    'rich-dad-poor-dad',
    'moneyball',
    'the-sports-gene',
    'the-selfish-gene',
    'silent-spring',
    'the-double-helix',
    'the-structure-of-scientific-revolutions',
    'how-not-to-be-wrong',
    'humble-pi',
    'because-internet',
    'the-language-instinct',
    'zero-to-one',
    'weapons-of-math-destruction',
    'cosmos',
    'a-brief-history-of-time',
    'mans-search-for-meaning',
    'justice',
    'in-the-blink-of-an-eye',
    'adventures-in-the-screen-trade',
    'atomic-habits',
    'thinking-fast-and-slow',
    'musicophilia',
    'this-is-your-brain-on-music',
    'a-short-history-of-nearly-everything',
    'the-disappearing-spoon',
    'the-story-of-art',
    'ways-of-seeing',
    'hit-makers',
    'amusing-ourselves-to-death',
    'gut',
    'the-man-who-mistook-his-wife-for-a-hat',
    'the-immortal-life-of-henrietta-lacks',
    'bad-science',
    'salt-fat-acid-heat',
    'the-omnivores-dilemma',
    'sapiens',
    'guns-germs-and-steel',
    'deep-work',
    'quiet',
    'factfulness',
    'thinking-in-bets',
  ],
);

/// The skills the page offers, those this build knows.
List<Skill> startSkills() => [
  for (final String name in kStartSkills.value) ?Skill.of(name),
];
