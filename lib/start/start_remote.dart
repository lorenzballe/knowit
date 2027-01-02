/// What the server can tell anew of the start (docs/REMOTE.md, "The start"):
/// its pages and their order, what each of them offers, the cards it shows,
/// and the numbers it moves by. The build's own value stands wherever the
/// document says nothing it can use, so the start is never broken by it.
library;

import '../data/pill_bank.dart';
import '../data/skills.dart';
import '../models/pill.dart';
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

/// The cards of the welcome's wall, each shown as its picture: four columns,
/// filled in order from the left.
const RemoteCardList kStartWall = RemoteCardList(
  'start.wall',
  fallback: [
    'history-caesar-cipher-wheel',
    'maths-stack-the-books',
    'thinking-eyes-dont-tell',
    'technology-induction-magnetic-field',
    'philosophy-erase-the-dream',
    'food-cut-the-farmland',
    'music-piano-1',
    'economics-home-or-office',
    'space-gravity-delay',
    'art-turn-the-ambassadors',
    'medicine-headline-18-percent',
    'science-knotted-molecule',
    'human_body-dream-switch',
    'sport-ancient-2',
    'psychology-e-on-forehead',
    'nature-longest-straw',
  ],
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

/// The questions the level's page shows: three cards a subject, in the
/// order of its three levels, from zero to a lot. Real cards of the app,
/// each with a question that stands without its picture.
const RemoteCardList kStartLevelCards = RemoteCardList(
  'start.levelCards',
  fallback: [
    'economics-home-or-office', 'economics-4', 'economics-aid-3', //
    'sport-scoring-4', 'sport-marathon-3', 'sport-book-moneyball-2',
    'nature-longest-straw', 'nature-coral-4', 'nature-clouds-3',
    'science-6', 'science-gravity-4', 'science-quasi-crystal-icosahedrons',
    'maths-sandpile-any-size', 'maths-knot-tricolorability',
    'maths-two-tiles-never',
    'language-irregular-verbs-8', 'language-4',
    'language-book-the-language-instinct-5',
    'technology-2', 'technology-induction-magnetic-field', 'technology-3',
    'space-3', 'space-distances-2', 'space-before-the-big-bang-2',
    'philosophy-2', 'philosophy-3', 'philosophy-4',
    'pop_culture-3', 'cinema-foley-6', 'cinema-new-wave-5',
    'psychology-midas-touch', 'psychology-seven-percent',
    'psychology-self-deception-3',
    'music-techno-1', 'music-book-this-is-your-brain-on-music-3',
    'music-piano-1',
    'weird_facts-air-holds-you-up', 'weird_facts-tallest-1',
    'weird_facts-twins-10',
    'technology-4', 'art-marble-6', 'art-what-artists-hide-3',
    'pop_culture-1', 'pop_culture-swooshes-1',
    'pop_culture-book-amusing-ourselves-to-death-4',
    'human_body-smell-1', 'human_body-dream-switch',
    'human_body-circulation-7',
    'medicine-book-the-immortal-life-of-henrietta-lacks-1', 'science-3',
    'medicine-book-bad-science-4',
    'food-chilli-5', 'food-yeast-2', 'food-meat-3',
    'history-book-guns-germs-and-steel-4', 'history-daily-rome-2',
    'history-the-fall-1',
    'life-rest-1', 'life-family-3', 'life-kindness-2',
  ],
);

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

/// The card that asks a question of [subject] (by its name on the cards) at
/// [level], 0 to 2: the list's own, or the shortest question the bank has of
/// that difficulty, or of any.
Pill? startLevelCard(String subject, int level) {
  final List<Pill> of = [
    for (final String id in kStartLevelCards.value)
      if (PillBank.byId(id) case final Pill p when p.topic == subject) p,
  ];
  if (of.length > level) return of[level];
  const List<Difficulty> steps = [
    Difficulty.easy,
    Difficulty.medium,
    Difficulty.hard,
  ];
  Pill? best(bool Function(Pill p) where) {
    Pill? short;
    for (final Pill p in PillBank.live) {
      if (p.topic != subject || p.question.length < 20 || !where(p)) continue;
      if (short == null || p.question.length < short.question.length) short = p;
    }
    return short;
  }

  return best((p) => p.difficulty == steps[level]) ?? best((p) => true);
}

/// The skills the page offers, those this build knows.
List<Skill> startSkills() => [
  for (final String name in kStartSkills.value) ?Skill.of(name),
];
