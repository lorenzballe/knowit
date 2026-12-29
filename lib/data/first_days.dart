/// The first three days: the cards a new reader meets first, chosen by hand.
///
/// A new reader's first mornings used to be dealt like any other: the hooks
/// sharpened, drawn cards weighed eight times, and the rest left to chance.
/// Chance put an encyclopaedia question with a weak drawing on the first
/// card of a first morning, and three cards of words beside it. And the
/// first day was dealt before the onboarding had been answered, so every
/// new reader of a date got the same five whatever they had chosen.
///
/// These are the cards the owner kept, one by one, when every drawn card of
/// the bank was put to them on 28 December 2026
/// (docs/cards/scelte-owner.json, `loved`): a card thrown out there never
/// stands here, however it scores against docs/cards/CRITERI.md. Fifteen make the opening a
/// reader who leaned nowhere is dealt, five a day in the order read; the
/// others are the best of a subject, for a reader who held that subject
/// above the rest.
///
/// Dealt to readers whose first run is on a build that has this
/// (`AppState.firstDays`), on their first [kOpeningDays] days, counted by
/// the days finished before. A reader's own subjects come first; a subject
/// they turned off never comes at all; anything read is not dealt again;
/// and what the opening cannot fill — a mix that keeps few of these
/// subjects — the reader's own dealer fills, as on any day.
///
/// The subjects the reader said they love come first of all, one card each
/// on every day of the opening: the opening's own card of the subject while
/// it has one left, and then the reader's own dealer's best card of it, a
/// drawn one where there is one ([dealOpening]). A reader who picked the
/// three they love and found none of them on the first morning would
/// conclude the question was for show.
///
/// Three of an opening day's five ask ([kOpeningAsks], `opening.asks`): a
/// new reader's first answers are what the calibration record, the app's
/// promise, is made of, and two a day made it start slowly. And the rest of
/// the first week stays mostly drawn ([dealFirstWeek], `firstWeek.drawn`):
/// after three days of drawings, a fourth day of words was felt as a drop.
library;

import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/pill.dart';
import '../remote/remote_screens.dart' show OnboardingRemote;
import '../models/place.dart';
import 'daily.dart';
import 'day_rules.dart';
import 'local_cards.dart';
import 'pill_bank.dart';
import 'pills_repository.dart';
import 'topics.dart';

/// How many of a reader's days open on these cards: the first three.
const int kOpeningDays = 3;

/// How many of an opening day's five ask, where the opening's own shape is
/// on (`opening.asks`): three, one more than any other day has. A first day
/// of two questions and three cards to read gave the calibration record,
/// which is the app's promise, two answers to start from.
const int kOpeningAsks = 3;

/// How many of the day's five are drawn on the rest of the first week,
/// days four to seven (`firstWeek.drawn`): most of the day still, and the
/// cards of words let in one at a time. On the fourth day the opening's
/// three days of drawings used to give way to whatever the mix dealt.
const List<int> kFirstWeekDrawn = [4, 4, 3, 3];

/// How many drawn cards the first week deals on the reader's [day], 0 for
/// their first: [kFirstWeekDrawn] on days four to seven, none on any other.
int firstWeekDrawnOn(int day) {
  final int i = day - kOpeningDays;
  return i >= 0 && i < kFirstWeekDrawn.length ? kFirstWeekDrawn[i] : 0;
}

/// One card of the opening, and why it is there.
@immutable
class FirstCard {
  const FirstCard(this.id, {required this.day, required this.why, this.twin});

  /// The card's id in the bank.
  final String id;

  /// The day of the opening it is dealt on to a reader who leaned nowhere,
  /// 1 to 3; 0 for a subject's own, dealt to a reader who held that subject
  /// highest.
  final int day;

  /// Why this card, in a line.
  final String why;

  /// A card telling the same story another way: a reader meets one of the
  /// two, never both.
  final String? twin;
}

/// The opening, in the order it is dealt.
///
/// Each day is two cards to read and three that ask, two of those with a
/// right answer, five subjects, read in this order: a drawing first, then
/// a question, by turns. With the opening's
/// own shape off (`opening.asks`), a day takes two that ask and three to
/// read, from the same list in the same order. The subjects' own close the
/// list. Every one was clear in tool/cards/card_check.cjs on three phones
/// when chosen; a card whose drawing is redone should be looked at again
/// before it stays.
const List<FirstCard> kFirstDays = [
  // Day 1.
  FirstCard(
    'nature-longest-straw',
    day: 1,
    why:
        'Nobody sucks a drink up a straw: the air pushes, and gives up '
        'at 10.3 m.',
  ),
  FirstCard(
    'history-caesar-cipher-wheel',
    day: 1,
    why:
        'A wheel to turn, and a message two thousand years old comes '
        'out in Latin everyone knows.',
  ),
  FirstCard(
    'psychology-midas-touch',
    day: 1,
    why:
        'A waiter\'s hand on a shoulder, and the bill: a question about '
        'everyday life with an answer nobody expects, on the drawing '
        'the owner put on the first day.',
  ),
  FirstCard(
    'maths-mercator-russia',
    day: 1,
    why:
        'The map on every classroom wall is wrong, and it is felt with '
        'a finger: Russia slid over Africa shrinks to its true size.',
  ),
  FirstCard(
    'technology-messina-record-span',
    day: 1,
    why:
        'One leap of 3,300 metres beside the longest bridge there is: a '
        'number in the news, turned into something to measure by eye.',
  ),
  // Day 2.
  FirstCard(
    'thinking-random-end-cooperation',
    day: 2,
    why:
        'Why people keep their word when nobody knows which round is '
        'the last.',
  ),
  FirstCard(
    'art-turn-the-ambassadors',
    day: 2,
    why:
        'A smear on the floor of a famous painting that turns into a '
        'skull: the reader\'s own hand finds it.',
  ),
  FirstCard(
    'technology-induction-magnetic-field',
    day: 2,
    why: 'The hob in the kitchen, explained: the pot is the heater.',
  ),
  FirstCard(
    'science-kepler-water-units',
    day: 2,
    why: 'A snowflake read two centuries before atoms were known.',
  ),
  FirstCard(
    'weird_facts-marble-football-fields',
    day: 2,
    why:
        'The strange: a city clad in marble, and why 692 football '
        'fields is a square only 26 a side.',
  ),
  // Day 3.
  FirstCard(
    'human_body-egg-breaks-spell',
    day: 3,
    why:
        'What the egg does the moment one sperm is in: a beginning '
        'everyone had, and few have seen.',
  ),
  FirstCard(
    'philosophy-erase-the-dream',
    day: 3,
    why:
        'Rub out the whole room with a finger, and find the one thing '
        'that will not go. Descartes felt before he is named.',
  ),
  FirstCard(
    'sport-ancient-2',
    day: 3,
    why:
        'Olympic long jumpers who jumped with stones in their hands, '
        'tested in Nature (2002).',
  ),
  FirstCard(
    'technology-louvre-blind-spots',
    day: 3,
    why:
        'The Louvre after the theft: most of a wing with no camera, '
        'guessed first.',
  ),
  FirstCard(
    'maths-two-tiles-never',
    day: 3,
    why: 'Two tiles that can cover a floor for ever and never repeat.',
  ),
  // The subjects' own.
  FirstCard(
    'economics-home-or-office',
    day: 0,
    why:
        'Work: home or office, a side to take, with a good study on '
        'each.',
  ),
  FirstCard(
    'maths-stack-the-books',
    day: 0,
    why:
        'Maths by hand: books slid over the edge until the top one '
        'hangs in mid-air.',
  ),
  FirstCard(
    'psychology-spotlight',
    day: 0,
    why:
        'The embarrassing T-shirt: about half as many people notice as '
        'you think.',
  ),
  FirstCard(
    'life-jerks-dont-climb',
    day: 0,
    why:
        'A bet on people at work, settled by a 14-year study (PNAS, '
        '2020) with its limits said.',
  ),
  FirstCard(
    'medicine-eclipse-blind-spot',
    day: 0,
    why:
        'Six seconds of looking at an eclipse, and the black spot it '
        'left.',
  ),
  FirstCard(
    'space-gravity-delay',
    day: 0,
    why: 'The Sun gone, and eight minutes in which nothing changes.',
  ),
  FirstCard(
    'space-gps-relativity-clocks',
    day: 0,
    why: 'The clocks that find your street are set wrong on purpose.',
  ),
  FirstCard(
    'space-graphene-space-elevator',
    day: 0,
    why: 'A cable to the sky, and the one material that might hold it.',
  ),
  FirstCard(
    'thinking-eyes-dont-tell',
    day: 0,
    why:
        'The rule about eyes and lies that everyone has heard, and that '
        'fails every test.',
  ),
  FirstCard(
    'human_body-dream-switch',
    day: 0,
    why:
        'The place at the back of the brain that comes on with every '
        'dream.',
  ),
  FirstCard(
    'food-shark-fin-soup',
    day: 0,
    why: 'The price of one bowl of soup, and what it does to the sea.',
  ),
  FirstCard(
    'weird_facts-air-holds-you-up',
    day: 0,
    why: 'The air under you weighs in too: a pump, a jar and a scale.',
  ),
  FirstCard(
    'psychology-seven-percent',
    day: 0,
    why:
        'The 93% of every body-language course, and the two small '
        'studies it was made from.',
  ),
  FirstCard(
    'psychology-effort-means-learning',
    day: 0,
    why:
        'The mind: the video that felt harder taught more, which is how '
        'Astute means to teach.',
  ),
  FirstCard(
    'maths-knot-tricolorability',
    day: 0,
    why:
        'Maths as play: a three-colour test that tells two knots apart, '
        'on a big red knot.',
  ),
  FirstCard(
    'music-piano-1',
    day: 0,
    why:
        'Music: a piano tuned well is tuned wrong on purpose, because '
        'its strings are stiff.',
  ),
  FirstCard(
    'psychology-slot-reward-loop',
    day: 0,
    twin: 'economics-slot-payback',
    why: 'The slot machine from the inside: why the lights keep you there.',
  ),
  FirstCard(
    'economics-slot-payback',
    day: 0,
    twin: 'psychology-slot-reward-loop',
    why:
        'Money: how much of what goes into the slot machines comes '
        'back, guessed with a finger, from the state\'s own figures.',
  ),
];

/// The opening this reader is dealt from: the server's list where it names
/// one (`onboarding.opening`, docs/REMOTE.md) and this build has enough of
/// its cards for three days of five, else [kFirstDays]. So a card of the
/// first impression can be changed, added or put in another place without a
/// build.
List<FirstCard> get firstDays {
  final List<(String, int)>? said;
  try {
    said = OnboardingRemote.opening();
  } catch (_) {
    return kFirstDays;
  }
  if (said == null) return kFirstDays;
  final List<FirstCard> known = [
    for (final (String id, int day) in said)
      if (PillBank.byId(id) != null)
        FirstCard(id, day: day, why: "The server's list."),
  ];
  return known.length < kOpeningDays * 5 ? kFirstDays : known;
}

/// The two of a pair, each way round.
final Map<String, String> _twins = {
  for (final FirstCard c in kFirstDays)
    if (c.twin case final String t) ...{c.id: t, t: c.id},
};

/// Whether [p] may be dealt to anybody today, as the bank's own list has
/// it, and still carries the drawing it was chosen for.
bool _showable(Pill p, DateTime date) =>
    !PillBank.isRetired(p.id) &&
    !p.isAboutAPlace &&
    !p.needsLaterKit &&
    p.book == null &&
    drawnForFirstDays(p) &&
    dealableOn(p, date);

/// The opening's cards this reader may still be dealt, in the order they
/// come: the ones in a subject the reader loves first, in the order they
/// picked them, then in a subject they claimed, the subject held highest
/// first, then the opening as it is listed.
///
/// Never a card already read ([exclude]), the twin of one, a subject the
/// reader turned off ([topics], by key; Thinking is always on), a card
/// whose every strand is off, or a card the bank no longer deals or
/// draws.
List<Pill> openingFor(
  DateTime date, {
  Set<String>? topics,
  Set<String> claimed = const {},
  List<String> loved = const [],
  Map<String, double> mix = const {},
  Set<String> genresOff = const {},
  Set<String> strandsOff = const {},
  Set<String> exclude = const {},
}) {
  final Set<String> wanted = {
    for (final String key in topics ?? const <String>{}) ?kTopics[key]?.name,
  };
  final Map<String, String> keyOf = {
    for (final e in kTopics.entries) e.value.name: e.key,
  };
  bool strandOn(String strand) =>
      !strandsOff.contains(strand) &&
      !genresOff.contains(strand.substring(0, strand.lastIndexOf('.')));
  final List<(int, Pill)> found = [];
  final List<FirstCard> listed = firstDays;
  for (var i = 0; i < listed.length; i++) {
    final String id = listed[i].id;
    final Pill? p = PillBank.byId(id);
    if (p == null || !_showable(p, date)) continue;
    if (exclude.contains(id) || exclude.contains(_twins[id])) continue;
    if (wanted.isNotEmpty && !wanted.contains(p.topic)) continue;
    if (p.strands.isNotEmpty && !p.strands.any(strandOn)) continue;
    found.add((i, p));
  }
  // A subject loved is above any handle the wheel can set, the first of
  // them highest.
  double held(Pill p) {
    final String? key = keyOf[p.topic];
    if (key == null) return -1;
    final int love = loved.indexOf(key);
    if (love >= 0) return 10.0 - love;
    return claimed.contains(key) ? (mix[key] ?? 1) : -1;
  }

  found.sort((a, b) {
    final int byClaim = held(b.$2).compareTo(held(a.$2));
    return byClaim != 0 ? byClaim : a.$1.compareTo(b.$1);
  });
  return [for (final (_, p) in found) p];
}

/// A day of the reader's opening: the opening's cards first ([openingFor]),
/// then what the reader's own dealer gives for the slots they leave. Null
/// when not one of the opening's cards is left for this reader, and the day
/// is dealt as any other ([dealDay]).
///
/// The shape of the day is the shape of every day, but for how many ask
/// ([asking]): one of those with a right answer when the opening has one; a card
/// that came due for review takes an asking slot first, on Astute+ (pass
/// [reviews] only there); a card about where the reader lives takes a slot
/// as it does on any day; at most one debate. The first [own] are the
/// reader's own, the asking ones first, as a free day marks them.
///
/// The five are as varied as the reader's mix allows: one card of a
/// subject before any subject has two, and never three.
///
/// [weights], [levels] and [taste] are the reader's own dealer's, as
/// [dealDay] takes them, for the slots the opening leaves.
///
/// [asking] is how many of the five ask: [kOpeningAsks] where the opening's
/// own shape is on, the day's usual [asksInADay] where it is not.
Deal? dealOpening({
  required DateTime date,
  Set<String>? topics,
  Set<String> claimed = const {},
  List<String> loved = const [],
  Map<String, double> mix = const {},
  Map<String, double> weights = const {},
  Map<String, int> levels = const {},
  Map<String, double> taste = const {},
  Set<String> genresOff = const {},
  Set<String> strandsOff = const {},
  Set<String> exclude = const {},
  List<Pill> reviews = const [],
  int count = kPillsPerDay,
  int own = kOwnCardsFree,
  Place? home,
  int? asking,
  DayRecipe recipe = const DayRecipe(),
}) => _dealFrom(
  (Set<String> taken) => _withLoved(
    openingFor(
      date,
      topics: topics,
      claimed: claimed,
      loved: loved,
      mix: mix,
      genresOff: genresOff,
      strandsOff: strandsOff,
      exclude: taken,
    ),
    date: date,
    loved: loved,
    levels: levels,
    taste: taste,
    genresOff: genresOff,
    strandsOff: strandsOff,
    taken: taken,
    recipe: recipe,
  ),
  most: count,
  asks: asking ?? asksInADay(count),
  date: date,
  topics: topics,
  weights: weights,
  levels: levels,
  taste: taste,
  genresOff: genresOff,
  strandsOff: strandsOff,
  exclude: exclude,
  reviews: reviews,
  count: count,
  own: own,
  home: home,
  recipe: recipe,
);

/// The drawings the rest of a reader's first week is dealt from
/// ([dealFirstWeek]): the best ones first, then the good ones
/// ([Pill.pick]), never any other; each shuffled for the date,
/// so no two days lead with the same, and the subjects the reader claimed
/// before the rest, as the opening has them.
///
/// Never a card already read ([exclude]) or the twin of one, a subject
/// turned off ([topics]), a card whose every strand is off, one the bank
/// no longer deals or draws, or one it marks dark or for adults.
List<Pill> firstWeekFor(
  DateTime date, {
  Set<String>? topics,
  Set<String> claimed = const {},
  Map<String, double> mix = const {},
  Set<String> genresOff = const {},
  Set<String> strandsOff = const {},
  Set<String> exclude = const {},
}) {
  final Set<String> wanted = {
    for (final String key in topics ?? const <String>{}) ?kTopics[key]?.name,
  };
  final Map<String, String> keyOf = {
    for (final e in kTopics.entries) e.value.name: e.key,
  };
  bool strandOn(String strand) =>
      !strandsOff.contains(strand) &&
      !genresOff.contains(strand.substring(0, strand.lastIndexOf('.')));
  bool fits(Pill p) =>
      _showable(p, date) &&
      !p.mature &&
      p.mood != 'dark' &&
      !exclude.contains(p.id) &&
      !exclude.contains(_twins[p.id]) &&
      (wanted.isEmpty || wanted.contains(p.topic)) &&
      (p.strands.isEmpty || p.strands.any(strandOn));
  double held(Pill p) {
    final String? key = keyOf[p.topic];
    return key != null && claimed.contains(key) ? (mix[key] ?? 1) : -1;
  }

  final Random rng = Random(editionOf(date) * 7907 + 13);
  List<Pill> tier(int pick) {
    final List<Pill> cards =
        [
            for (final Pill p in PillBank.cards)
              if (p.pick == pick && fits(p)) p,
          ]
          ..sort((a, b) => a.id.compareTo(b.id))
          ..shuffle(rng);
    final List<(int, Pill)> order = [...cards.indexed];
    order.sort((a, b) {
      final int byClaim = held(b.$2).compareTo(held(a.$2));
      return byClaim != 0 ? byClaim : a.$1.compareTo(b.$1);
    });
    return [for (final (_, p) in order) p];
  }

  return [...tier(2), ...tier(1)];
}

/// A day of the rest of the reader's first week, days four to seven: most
/// of it still drawn ([firstWeekDrawnOn]: four, four, three, three), from
/// the strong drawings ([firstWeekFor]), and the rest what the reader's own
/// dealer gives, so the cards of words come in a little at a time. The
/// day's shape is any day's: [asksInADay] ask. Null on any other day, or
/// when no drawing is left for this reader, and the day is dealt as any
/// other ([dealDay]).
///
/// [day] is which of the reader's days this is, 0 for the first.
Deal? dealFirstWeek({
  required DateTime date,
  required int day,
  Set<String>? topics,
  Set<String> claimed = const {},
  Map<String, double> mix = const {},
  Map<String, double> weights = const {},
  Map<String, int> levels = const {},
  Map<String, double> taste = const {},
  Set<String> genresOff = const {},
  Set<String> strandsOff = const {},
  Set<String> exclude = const {},
  List<Pill> reviews = const [],
  int count = kPillsPerDay,
  int own = kOwnCardsFree,
  Place? home,
  DayRecipe recipe = const DayRecipe(),
}) {
  final int drawn = firstWeekDrawnOn(day);
  if (drawn == 0) return null;
  return _dealFrom(
    (Set<String> taken) => firstWeekFor(
      date,
      topics: topics,
      claimed: claimed,
      mix: mix,
      genresOff: genresOff,
      strandsOff: strandsOff,
      exclude: taken,
    ),
    most: drawn,
    asks: asksInADay(count),
    date: date,
    topics: topics,
    weights: weights,
    levels: levels,
    taste: taste,
    genresOff: genresOff,
    strandsOff: strandsOff,
    exclude: exclude,
    reviews: reviews,
    count: count,
    own: own,
    home: home,
    recipe: recipe,
  );
}

/// A day dealt from [poolOf] (what is left of it once [exclude] and the
/// reviews are taken), at most [most] of its cards, [asks] of the day's
/// five asking, the rest from the reader's own dealer: the body of
/// [dealOpening] and [dealFirstWeek].
Deal? _dealFrom(
  List<Pill> Function(Set<String> taken) poolOf, {
  required int most,
  required int asks,
  required DateTime date,
  Set<String>? topics,
  Map<String, double> weights = const {},
  Map<String, int> levels = const {},
  Map<String, double> taste = const {},
  Set<String> genresOff = const {},
  Set<String> strandsOff = const {},
  Set<String> exclude = const {},
  List<Pill> reviews = const [],
  int count = kPillsPerDay,
  int own = kOwnCardsFree,
  Place? home,
  DayRecipe recipe = const DayRecipe(),
}) {
  asks = asks.clamp(0, count);
  final int ownCount = own.clamp(0, count);
  // As on any day: a review is the reader's own coming back, one at most.
  final List<Pill> review = reviews
      .where((p) => dealableOn(p, date))
      .take(min(ownCount, max(0, asks - 1)))
      .toList();
  final Set<String> taken = {...exclude, ...review.map((p) => p.id)};
  final List<Pill> pool = poolOf(taken);
  if (pool.isEmpty) return null;

  final Pill? local = localCardFor(
    date,
    home: home,
    exclude: taken,
    topics: topics,
    genresOff: genresOff,
    strandsOff: strandsOff,
  );
  final int slots = count - review.length - (local == null ? 0 : 1);
  final int askSlots = min(
    slots,
    max(0, asks - review.length - (local?.asksSomething ?? false ? 1 : 0)),
  );

  final List<Pill> picked = [];
  final Map<String, int> bySubject = {
    for (final Pill p in [...review, ?local]) p.topic: 1,
  };
  int asking() => picked.where((p) => p.asksSomething).length;
  bool gradedIn(Iterable<Pill> cards) =>
      cards.any((p) => p.asksSomething && p.isGraded);
  final bool gradedLeft = gradedIn(pool) && !gradedIn(review);
  // One card of a subject first, then a second, and an asking slot kept
  // for a card with a right answer until nothing else can fill it.
  final int fromPool = min(slots, most);
  for (final (int cap, bool keepGraded) in [(1, true), (2, true), (2, false)]) {
    for (final Pill p in pool) {
      if (picked.length >= fromPool) break;
      if (picked.contains(p) || (bySubject[p.topic] ?? 0) >= cap) continue;
      if (picked.any((q) => _twins[q.id] == p.id)) continue;
      if (p.asksSomething) {
        final bool reserve =
            keepGraded && gradedLeft && !p.isGraded && !gradedIn(picked);
        if (asking() >= askSlots - (reserve ? 1 : 0)) continue;
      } else if (picked.length - asking() >= slots - askSlots) {
        continue;
      }
      picked.add(p);
      bySubject[p.topic] = (bySubject[p.topic] ?? 0) + 1;
    }
  }
  // Read in the opening's order, whichever round took them.
  picked.sort((a, b) => pool.indexOf(a).compareTo(pool.indexOf(b)));

  // What the opening left, from the reader's own dealer: never a card the
  // bank marks dark or for adults on a first day, and the best cards
  // weighed as the first week weighs them.
  final int missing = slots - picked.length;
  final List<Pill> more = [];
  if (missing > 0) {
    final Set<String> held = {...taken, ...picked.map((p) => p.id), ?local?.id};
    bool unfit(Pill p) => p.mature || p.mood == 'dark';
    more.addAll(
      pillsForDate(
        date,
        topics: topics,
        weights: weights,
        levels: levels,
        taste: taste,
        genresOff: genresOff,
        strandsOff: strandsOff,
        strandsDealt: {
          for (final Pill p in [...review, ...picked, ?local])
            if (p.strand.isNotEmpty) p.strand,
        },
        exclude: {
          ...held,
          for (final Pill p in PillBank.cards)
            if (unfit(p)) p.id,
        },
        count: missing,
        asking: max(0, askSlots - asking()),
        debatesDealt: local?.challenge is TakeASide ? 1 : 0,
        day: 0,
        recipe: recipe,
        held: [...review, ...picked, ?local],
      ).where((p) => !held.contains(p.id) && !unfit(p)),
    );
    // A bank too small to fill the day is no bank to open on.
    if (more.length < missing) return null;
  }

  List<Pill> asksOf(Iterable<Pill> cards) => [
    for (final Pill p in cards)
      if (p.asksSomething) p,
  ];
  List<Pill> readsOf(Iterable<Pill> cards) => [
    for (final Pill p in cards)
      if (!p.asksSomething) p,
  ];
  final List<Pill> mine = [
    ...review,
    ...asksOf(picked),
    ...asksOf(more),
    ...readsOf(picked),
    ...readsOf(more),
  ];
  return Deal(
    cards: arrangeOpening([
      ...readsOf(picked),
      ...readsOf(more),
      ...asksOf(picked),
      ...asksOf(more),
      ...review,
      ?local,
    ]),
    own: {for (final Pill p in mine.take(ownCount)) p.id},
    local: local,
  );
}

/// [opening], with each subject the reader loves given what it lacks of a
/// card to read and one that asks, from the reader's own dealer's best two
/// of it ([_bestOf]), after its opening cards or in the place they would
/// have stood: the day takes one of them, as it takes one of any subject
/// loved.
List<Pill> _withLoved(
  List<Pill> opening, {
  required DateTime date,
  List<String> loved = const [],
  Map<String, int> levels = const {},
  Map<String, double> taste = const {},
  Set<String> genresOff = const {},
  Set<String> strandsOff = const {},
  Set<String> taken = const {},
  DayRecipe recipe = const DayRecipe(),
}) {
  if (opening.isEmpty || loved.isEmpty) return opening;
  final List<Pill> pool = [...opening];
  final Set<String> inPool = {...taken, ...opening.map((p) => p.id)};
  int at = 0;
  for (final String key in loved) {
    final String? name = kTopics[key]?.name;
    if (name == null) continue;
    final List<Pill> held = [
      for (final Pill p in pool)
        if (p.topic == name) p,
    ];
    if (held.isNotEmpty) at = pool.indexOf(held.last) + 1;
    // One to read and one that asks, so that whichever place the subjects
    // before it have left, there is a card of it to take it: three loved
    // subjects with a card to read each used to lose the third.
    final bool reads = held.any((p) => !p.asksSomething);
    final bool asks = held.any((p) => p.asksSomething);
    if (reads && asks) continue;
    final List<Pill> own = [
      for (final Pill p in _bestOf(
        date,
        key: key,
        name: name,
        levels: levels,
        taste: taste,
        genresOff: genresOff,
        strandsOff: strandsOff,
        exclude: inPool,
        recipe: recipe,
      ))
        if (p.asksSomething ? !asks : !reads) p,
    ];
    pool.insertAll(at, own);
    inPool.addAll(own.map((p) => p.id));
    at += own.length;
  }
  return pool;
}

/// The reader's own dealer's best cards of the subject [key] (named [name]
/// on the cards), for a day of the opening that lacks one of its own: one to
/// read and one that asks, a drawn one first, and never one for grown-ups
/// or a dark one, a card about a place or a book's idea.
List<Pill> _bestOf(
  DateTime date, {
  required String key,
  required String name,
  Map<String, int> levels = const {},
  Map<String, double> taste = const {},
  Set<String> genresOff = const {},
  Set<String> strandsOff = const {},
  Set<String> exclude = const {},
  DayRecipe recipe = const DayRecipe(),
}) {
  bool fit(Pill p) =>
      p.topic == name &&
      !p.mature &&
      p.mood != 'dark' &&
      !p.isAboutAPlace &&
      !p.needsLaterKit &&
      p.book == null &&
      !PillBank.isRetired(p.id) &&
      dealableOn(p, date);
  final Set<String> unfit = {
    for (final Pill p in PillBank.cards)
      if (p.topic == name && !fit(p)) p.id,
  };
  // The dealer weighs a drawn card most in a reader's first week (day 0),
  // so a subject's drawings come first where it has them.
  return pillsForDate(
    date,
    topics: {key},
    weights: {key: 1},
    levels: levels,
    taste: taste,
    genresOff: genresOff,
    strandsOff: strandsOff,
    exclude: {...exclude, ...unfit},
    count: 2,
    asking: 1,
    day: 0,
    recipe: recipe,
  ).where((p) => fit(p) && !exclude.contains(p.id)).toList();
}

/// The day's shape, as [arrangeDay] gives every day, but in the opening's
/// order rather than by how hard each card is: a card to read first, then
/// one that asks, by turns, and a debate, if the day has one, to close.
/// Each kind keeps the order [cards] has it in.
List<Pill> arrangeOpening(List<Pill> cards) {
  final List<Pill> reads = [
    for (final Pill p in cards)
      if (!p.asksSomething) p,
  ];
  final List<Pill> asks = [
    for (final Pill p in cards)
      if (p.asksSomething && p.challenge is! TakeASide) p,
  ];
  final List<Pill> debates = [
    for (final Pill p in cards)
      if (p.challenge is TakeASide) p,
  ];
  final List<Pill> out = [];
  var wantRead = true;
  while (reads.isNotEmpty || asks.isNotEmpty) {
    final List<Pill> from = wantRead
        ? (reads.isNotEmpty ? reads : asks)
        : (asks.isNotEmpty ? asks : reads);
    out.add(from.removeAt(0));
    wantRead = !wantRead;
  }
  return [...out, ...debates];
}
