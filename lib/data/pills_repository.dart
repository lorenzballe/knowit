import 'dart:math';
import 'dart:math' as math;

import '../models/pill.dart';
import '../models/place.dart';
import '../remote/knobs.dart';
import 'day_rules.dart';
import 'pill_bank.dart';
import 'topics.dart';

String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// The calendar day [days] away from [d]'s, at noon. A day is not always
/// 24 hours — a change of the clocks makes one 23 or 25 — so days are
/// counted on the calendar, never as hours taken away or added: the hour
/// before midnight on a 25-hour day, less 24 hours, is still that day.
DateTime dayShift(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days, 12);

/// Whole calendar days from [from]'s date to [to]'s, whatever the clocks did
/// in between: counted between the two dates at midnight UTC.
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// How many pills a day holds, on every plan. What Astute+ changes is not
/// how many but whose: see `ownCardsFor` in daily.dart.
const int kPillsPerDay = 5;

/// How much of a day should ask something of the reader rather than tell.
///
/// Two cards in five. It was four, on the evidence that only answering
/// trains anything (Simons et al., 2016; Morewedge et al., 2015) — and the
/// evidence has not changed, but a day that is four decisions long is a
/// day that gets put off, and a day put off trains nothing at all. Two
/// questions is still two judgements with a confidence on each, which is
/// what the calibration record is made of; the other three are the reason
/// to open the app before coffee.
const double kAskShare = 0.4;

/// What one of the bank's best cards ([Pill.pick] 2) weighs against any
/// other of its subject, every day (`deal.best`). A subject of 250 cards
/// with 25 of the best deals one of them more than one time in two. The
/// server deals by the same weights (functions/src/deal.ts).
const RemoteNumber kBestWeight = RemoteNumber(
  'deal.best',
  fallback: 12,
  min: 1,
  max: 60,
);

/// What a good one ([Pill.pick] 1) weighs (`deal.good`).
const RemoteNumber kGoodWeight = RemoteNumber(
  'deal.good',
  fallback: 6,
  min: 1,
  max: 60,
);

/// How many times more a picked card with a drawing weighs, past the first
/// week, than a picked one of words alone (`deal.drawn`): the second week
/// used to lose the drawings all at once.
const RemoteNumber kDrawnWeight = RemoteNumber(
  'deal.drawn',
  fallback: 3,
  min: 1,
  max: 10,
);

/// How far a reader's liking moves the draw (`deal.taste`): 0 learns
/// nothing. The server has the same number as `deal.serverTaste`.
const RemoteNumber kTastePower = RemoteNumber(
  'deal.taste',
  fallback: 12,
  min: 0,
  max: 30,
);

/// The reader's first days, counted by the days finished before them: the
/// first impression.
const int kShowcaseDays = 7;

/// How many times more a picked card weighs in the reader's first
/// [kShowcaseDays]: one of words alone, and one with a drawing, the app at
/// its best.
const double kShowcaseWords = 2;
const double kShowcaseDrawn = 6;

/// The formats the app draws by itself, as the bank names them: a scene's
/// `type`, and `diagram` for a card with a chart on its back.
const List<String> kAppFormats = [
  'beauty', 'clues', 'count', 'diagram', 'draw', 'hold', 'match', 'music',
  'poll', 'rank', 'sample', 'slider', 'sort', 'story', 'timeline',
  'translate', 'trick', 'why', //
];

/// The formats of the app that count as drawn in a reader's first days, as
/// a page does (`firstDays.formats`): the ten of the seventeen the owner
/// loved when he was shown them (19 December 2026). Only a page did before,
/// and not one card in a format of the app could reach a first week.
const RemoteNames kFirstDaysFormats = RemoteNames(
  'firstDays.formats',
  fallback: [
    'beauty', 'draw', 'hold', 'match', 'music', 'poll', 'rank', 'sample',
    'slider', 'timeline', //
  ],
  of: kAppFormats,
);

/// Whether [p] is one of the drawn cards a reader's first days are made of:
/// a page, or one of the app's own formats among [kFirstDaysFormats].
bool drawnForFirstDays(Pill p) {
  if (p.hasPage) return true;
  final Object? format =
      p.scene?.raw['type'] ?? (p.diagram == null ? null : 'diagram');
  return format != null && kFirstDaysFormats.value.contains(format);
}

/// What each of [cards] weighs for how good it is ([Pill.pick]) on the
/// reader's [day] (0 for their first), in a race among those cards: the
/// best [kBestWeight] times any other of its subject, the good
/// [kGoodWeight] times, and more in the first week, the drawn ones most —
/// with the subject's cards together weighing what they did, so the good
/// ones come first inside a subject and the mix stays the reader's. A
/// subject with more good cards is not dealt more for having them. A
/// drawing nobody picked weighs nothing by itself: an ugly one is no better
/// than words.
/// Null [day] is a day past the first week.
double Function(Pill) cardWeights(List<Pill> cards, int? day) {
  final bool early = (day ?? kShowcaseDays) < kShowcaseDays;
  final int best = kBestWeight.value;
  final int good = kGoodWeight.value;
  final int drawn = kDrawnWeight.value;
  double raw(Pill c) {
    if (c.pick <= 0) return 1;
    final double w = (c.pick >= 2 ? best : good).toDouble();
    if (early) {
      return w * (drawnForFirstDays(c) ? kShowcaseDrawn : kShowcaseWords);
    }
    return c.hasPage ? w * drawn : w;
  }

  final Map<String, (int, double)> sums = {};
  for (final Pill c in cards) {
    final (int n, double w) = sums[c.topic] ?? (0, 0);
    sums[c.topic] = (n + 1, w + raw(c));
  }
  return (Pill c) {
    final (int n, double w) = sums[c.topic] ?? (0, 0);
    return w > 0 ? raw(c) * n / w : raw(c);
  };
}

/// Whether [p] may be dealt on [date]. A card about the news carries the
/// last day it is current (see [NewsScene.expires]); from the day after,
/// it is never dealt again, though it still answers by id.
bool dealableOn(Pill p, DateTime date) {
  final scene = p.scene;
  return scene is! NewsScene || !scene.expiredOn(date);
}

/// The reader's mix, as every draw of theirs reads it.
///
/// Thinking is on every deck for its cards that ask, which are the training,
/// and never on the wheel: it weighs what the subject held highest does. One
/// of its cards that only tells is dealt once the mix runs out, as a card of
/// a subject given no weight is.
class _Mix {
  _Mix({
    required Set<String>? topics,
    required this.weights,
    required this.genresOff,
    required this.strandsOff,
    required this.exclude,
  }) : _wanted = {
         for (final String key in topics ?? const <String>{})
           ?kTopics[key]?.name,
       };

  /// The mix as the reader set it, 0..1 by topic key; empty, every subject
  /// alike.
  final Map<String, double> weights;
  final Set<String> genresOff;
  final Set<String> strandsOff;

  /// The ids already read.
  final Set<String> exclude;
  final Set<String> _wanted;

  static final Map<String, String> _keyOf = {
    for (final e in kTopics.entries) e.value.name: e.key,
  };
  static final String _thinking = kTopics['thinking']!.name;

  bool _training(Pill p) =>
      p.topic == _thinking && !weights.containsKey('thinking');

  // A strand is on unless it, or the genre it sits under, was turned off.
  bool _strandOn(String strand) =>
      !strandsOff.contains(strand) &&
      !genresOff.contains(strand.substring(0, strand.lastIndexOf('.')));

  bool onTopic(Pill p) => _wanted.isEmpty || _wanted.contains(p.topic);

  /// On the mix through any strand it is about: a card on tides is the Moon
  /// and also Gravity, and a reader who kept either keeps it. A subject the
  /// reader picked but gave no weight waits until the weighted ones run out.
  bool onMix(Pill p) =>
      onTopic(p) &&
      (_training(p)
          ? p.asksSomething
          : weights.isEmpty || (weights[_keyOf[p.topic]] ?? 0) > 0) &&
      (p.strands.isEmpty || p.strands.any(_strandOn));

  /// A card that builds on others waits for them, where the day can spare
  /// it: it goes behind the cards that stand alone, not out of the deck.
  bool ready(Pill p) => p.buildsOn.every(exclude.contains);

  /// How much of its subject [said] asks for: the mix itself, or the mix as
  /// the reader's gestures leaned it.
  double weightOf(Map<String, double> said, Pill p) {
    if (said.isEmpty) return 1;
    if (_training(p) && !said.containsKey('thinking')) {
      return p.asksSomething ? said.values.reduce(math.max) : 0;
    }
    return said[_keyOf[p.topic]] ?? 0;
  }

  /// How many tiers the cards not read yet stand in; those already read
  /// come after them all, in the same order.
  static const int tiers = 6;

  /// Where [p] stands before any weight is counted. On the mix, ready and
  /// good; on the mix and ready but a loved one whose day this is not
  /// ([hold]); on the mix and ready but judged by nobody; on the mix but
  /// waiting for a card it builds on; on a subject of the reader's but under
  /// a genre turned off; and last off the subjects altogether, which is how
  /// a day stays full when the mix is narrow.
  int tierOf(Pill p, {required bool goodFirst, required bool hold}) {
    final int read = exclude.contains(p.id) ? tiers : 0;
    if (!onMix(p)) return read + (onTopic(p) ? 4 : 5);
    if (!ready(p)) return read + 3;
    if (!goodFirst) return read;
    final int mark = markOf(p);
    return read + (mark >= 2 && hold ? 1 : (mark > 0 ? 0 : 2));
  }
}

/// The good cards, and the loved among them, the reader has not read on
/// their mix and is ready for: how many ask, and how many tell.
({AskTell good, AskTell loved}) stockOf(
  DateTime date, {
  Set<String>? topics,
  Map<String, double> mix = const {},
  Set<String> genresOff = const {},
  Set<String> strandsOff = const {},
  Set<String> exclude = const {},
}) {
  final _Mix theirs = _Mix(
    topics: topics,
    weights: mix,
    genresOff: genresOff,
    strandsOff: strandsOff,
    exclude: exclude,
  );
  int goodAsks = 0, goodReads = 0, lovedAsks = 0, lovedReads = 0;
  for (final Pill p in PillBank.cards) {
    final int mark = markOf(p);
    if (mark <= 0 ||
        exclude.contains(p.id) ||
        !dealableOn(p, date) ||
        !theirs.onMix(p) ||
        !theirs.ready(p)) {
      continue;
    }
    p.asksSomething ? goodAsks++ : goodReads++;
    if (mark >= 2) p.asksSomething ? lovedAsks++ : lovedReads++;
  }
  return (
    good: (asks: goodAsks, reads: goodReads),
    loved: (asks: lovedAsks, reads: lovedReads),
  );
}

/// The draw both halves of a day are dealt from: every card of the bank that
/// may be dealt on [date] in its tier ([_Mix.tierOf]), its lot drawn by
/// [rng] before anything is weighed, so what is weighed never moves it.
/// [weigh] is what the reader makes of a card; [inOrder] deals a tier as it
/// was shuffled instead, one card of each subject first.
DayRace _raceOf(
  DateTime date,
  _Mix mix,
  double Function(Pill) weigh, {
  required math.Random rng,
  required DayRecipe recipe,
  required bool hold,
  required int? day,
  required List<Pill> held,
  bool inOrder = false,
}) {
  final List<Pill> pool = [
    for (final Pill p in PillBank.cards)
      if (dealableOn(p, date)) p,
  ]..shuffle(rng);
  final List<List<Pill>> tiers = List.generate(_Mix.tiers * 2, (_) => []);
  final List<List<double>> lots = List.generate(_Mix.tiers * 2, (_) => []);
  for (final Pill p in pool) {
    final int tier = mix.tierOf(p, goodFirst: recipe.goodFirst, hold: hold);
    tiers[tier].add(p);
    lots[tier].add(rng.nextDouble().clamp(1e-12, 1.0));
  }
  return DayRace(
    tiers,
    (tier, cards) {
      if (inOrder) {
        final Map<Pill, int> at = {
          for (final (int i, Pill p) in _oneTopicFirst(cards).indexed) p: i,
        };
        return [for (final Pill p in cards) at[p]! + 1];
      }
      final double Function(Pill) drawing = cardWeights(cards, day);
      // A subject weighs what the mix asks for it, however many cards it has
      // left here: with a hundred good cards of one and seven of another,
      // the one that has more of them is not the one asked for more.
      final Map<String, int> left = {};
      for (final Pill p in cards) {
        left[p.topic] = (left[p.topic] ?? 0) + 1;
      }
      double keyOf(Pill p, double lot) {
        final double share = recipe.goodFirst ? 100 / left[p.topic]! : 1;
        final double w = weigh(p) * drawing(p) * share;
        // A subject pushed all the way in still exists: it just goes last,
        // which is what keeps a day full when the mix is narrow.
        return -math.log(lot) / (w <= 0 ? 1e-6 : w);
      }

      return [
        for (final (int i, Pill p) in cards.indexed) keyOf(p, lots[tier][i]),
      ];
    },
    held: held,
    lately: recipe.lately,
  );
}

/// Deterministic pills for a day — the same date, topic mix and reading
/// history always yield the same set and order, so the deck doesn't reshuffle
/// mid-day or across devices.
///
/// [topics] restricts the mix to the topic keys the reader picked. [exclude]
/// holds the ids already read on earlier days, which are kept out until the
/// pool runs dry. When too few pills match, the rest of the pool tops the deck
/// back up so a day is never short.
///
/// The same dealer as the server's (dealOwn, functions/src/deal.ts): unread
/// before read, good before what nobody has judged, on the mix before off it,
/// ready before waiting for a card it builds on; and among equals a race over
/// how much of its subject the mix asks for, how well it suits the reader's
/// level and their taste, a card like the ones before it waiting
/// (lib/data/day_rules.dart).
List<Pill> pillsForDate(
  DateTime date, {
  Set<String>? topics,
  Set<String> exclude = const {},
  int count = kPillsPerDay,

  /// How much of each subject the reader asked for, 0..1 by topic key. When
  /// this is empty the deck spreads evenly, which is what it always did.
  Map<String, double> weights = const {},

  /// The mix as the reader set it, where [weights] is that mix leaned or
  /// sharpened: a subject they gave nothing stays off it, whatever the lean
  /// made of it. Without it, [weights] says.
  Map<String, double>? mix,

  /// How much of each subject the reader says they already know, by topic
  /// key: 0 curious, 1 some, 2 solid. Absent means 1. It does not change
  /// how much of a subject a day holds — that is the mix — but what kind of
  /// card: somebody solid on a subject is asked, somebody new to it is told.
  Map<String, int> levels = const {},

  /// The reader's lean on the cards' tags, `dimension:value` to a signed
  /// amount: what they held and what they threw down, by genre, strand,
  /// era, hook, mood and the rest. A card sharing several traits with what
  /// was liked is dealt sooner; with what was thrown down, later. See
  /// [leanOf].
  Map<String, double> taste = const {},

  /// The genres, and the strands under them, the reader turned off one
  /// layer under the mix. A card from one is dealt after every card that
  /// is on — never never, because a reader who turned everything off still
  /// gets a day.
  Set<String> genresOff = const {},
  Set<String> strandsOff = const {},

  /// Strands already on the table today, a review's, so the rest do not
  /// double up on them either.
  Set<String> strandsDealt = const {},

  /// How many of the [count] should ask, when the caller has already dealt
  /// some asking cards of its own. Null takes the day's usual share.
  int? asking,

  /// Debates already on the table today: one at most, and the card about
  /// the reader's place may be it.
  int debatesDealt = 0,

  /// Which of the reader's days this is, 0 for the first: a drawn card
  /// weighs most in their first week ([cardWeights]).
  int? day,

  /// What is said of the day before a card is drawn.
  DayRecipe recipe = const DayRecipe(),

  /// How many of the day's loved cards are among these, dealt first; null
  /// deals them as the draw brings them.
  int? loved,

  /// How many of these may be good cards ([goodToday]); null, as many as
  /// there are.
  AskTell? good,

  /// The cards the day already holds: the draw steers round what is like
  /// them.
  List<Pill> held = const [],
}) {
  final seed = date.year * 10000 + date.month * 100 + date.day;
  final _Mix theirs = _Mix(
    topics: topics,
    weights: mix ?? weights,
    genresOff: genresOff,
    strandsOff: strandsOff,
    exclude: exclude,
  );
  final Map<String, int> levelByName = {
    for (final entry in kTopics.entries)
      if (levels[entry.key] != null) entry.value.name: levels[entry.key]!,
  };
  final DayRace race = _raceOf(
    date,
    theirs,
    (p) =>
        theirs.weightOf(weights, p) *
        _fit(p, levelByName[p.topic], gentle: recipe.gentle) *
        leanOf(p, taste),
    rng: Random(seed),
    recipe: recipe,
    hold: loved != null,
    day: day,
    held: held,
    // With no mix, level or taste to honour, spread the topics out so a day
    // never opens with two of the same subject running together.
    inOrder: weights.isEmpty && levels.isEmpty && taste.isEmpty,
  );

  // Fill the asking slots first, then top the day up with reading. Both
  // fall back to whatever is left, so a reader who has turned every asking
  // topic off still gets a full day.
  final wantAsks = asking ?? (count * kAskShare).round();

  // At most one debate a day. A debate is ungraded on purpose, so it feeds
  // nothing back into calibration — and now that the pool holds twenty of
  // them, a day picked purely at random can come out as four opinions in a
  // row and measure nothing at all. The day's card about the reader's
  // place may already be it.
  const maxDebates = 1;
  var debates = debatesDealt;
  final strands = {...strandsDealt};
  final ration = GoodRation(good);
  final deck = <Pill>[];
  int asked() => deck.where((p) => p.asksSomething).length;
  bool room(Pill p) => p.asksSomething
      ? asked() < wantAsks
      : deck.length - asked() < count - wantAsks;
  void admit(Pill p) {
    if (p.challenge is TakeASide) debates++;
    ration.spend(p);
    race.take(p);
    deck.add(p);
    if (p.strand.isNotEmpty) strands.add(p.strand);
  }

  // Takes up to [n] cards a tier at a time, and inside a tier the ones on
  // a strand the day has not got yet before a second card of the same
  // strand: two cards on tides is one card on tides told twice. The rule
  // never crosses a tier — a reader who asked for one subject gets a
  // second card of a strand before a card of another subject.
  void take(int n, bool Function(Pill) wants, {int? to}) {
    var got = 0;
    for (var tier = 0; tier < (to ?? race.tiers) && got < n; tier++) {
      for (final again in const [false, true]) {
        while (got < n) {
          final Pill? p = race.best(
            tier,
            (x) =>
                wants(x) &&
                (x.challenge is! TakeASide || debates < maxDebates) &&
                ration.allows(x) &&
                (again || x.strand.isEmpty || !strands.contains(x.strand)),
          );
          if (p == null) break;
          admit(p);
          got++;
        }
      }
    }
  }

  // The day's loved card first, where the day has one: it takes a
  // question's place or a read's, whichever it is.
  take(min(loved ?? 0, count), (p) => markOf(p) >= 2 && room(p), to: 2);
  // Then one from the subjects the reader loves, when the day has none yet:
  // a good one while there is one, any after that. A reader who loves art
  // and has read every good card of it is still a reader who loves art.
  final Set<String> claimed = {
    for (final String key in recipe.claimed) ?kTopics[key]?.name,
  };
  bool isTheirs(Pill p) => claimed.contains(p.topic);
  if (recipe.goodFirst && ![...deck, ...held].any(isTheirs)) {
    take(min(1, count - deck.length), (p) => isTheirs(p) && room(p), to: 3);
  }
  // The first question the day asks is one its page marks, when there is
  // one: a page that asks and marks nothing is a question, but a day of
  // them only would grade nothing.
  bool marked(Pill p) => p.asksSomething && p.isGraded;
  if (!deck.any(marked)) take(min(1, wantAsks - asked()), marked);
  take(wantAsks - asked(), (p) => p.asksSomething);
  take(count - deck.length, (p) => !p.asksSomething);
  if (deck.length < count) {
    deck.addAll(race.rest.take(count - deck.length).toList());
  }
  return arrangeDay(deck);
}

/// Cards dealt at random: what is left of a free day once the reader's own
/// are dealt.
///
/// Nothing about the reader goes into them but what the reader set: the
/// subjects they kept on, as much of each as the mix asks for, and never a
/// genre or a strand they turned off. The mix is theirs on either plan.
/// No level, no taste and no review, which is the difference with the
/// cards chosen for them, and the reason it can be seen every morning. At
/// random among the good ones, while one is unread.
///
/// Never a card already read while one is unread, never a card before the
/// one it builds on, and a subject or a strand the day already holds only
/// when nothing else on the mix will do. Reading cards, unless [asking]
/// says the day still wants a question; never a debate, because a day has
/// one at most and the reader's own may hold it.
///
/// Seeded by the date and the reading history, like the rest of the day:
/// the same morning dealt twice is the same morning, and two readers who
/// have read different things are dealt different cards.
List<Pill> pillsAtRandom(
  DateTime date, {
  required int count,
  int asking = 0,
  Set<String>? topics,

  /// The mix as the reader set it, 0..1 by topic key. Empty spreads the
  /// subjects evenly.
  Map<String, double> weights = const {},
  Set<String> genresOff = const {},
  Set<String> strandsOff = const {},
  Set<String> exclude = const {},

  /// What the reader has shown they like and do not: at random, but not at
  /// what they keep throwing down. A dislike counts here, a liking does not.
  Map<String, double> taste = const {},

  /// How much of a subject is left of what the mix asks, 0 to 1 by topic
  /// key, where the reader's gestures turned them away from it.
  Map<String, double> cooled = const {},

  /// Subjects and strands the day already holds, by the name a card
  /// carries and by strand id.
  Set<String> topicsDealt = const {},
  Set<String> strandsDealt = const {},

  /// Which of the reader's days this is, 0 for the first: inside a
  /// subject, a drawn card weighs most in their first week.
  int? day,

  /// What is said of the day before a card is drawn, how many of its loved
  /// cards are among these, how many of these may be good ones, and what
  /// the day already holds: as in [pillsForDate].
  DayRecipe recipe = const DayRecipe(),
  int? loved,
  AskTell? good,
  List<Pill> held = const [],
}) {
  if (count <= 0) return const [];
  final _Mix theirs = _Mix(
    topics: topics,
    weights: weights,
    genresOff: genresOff,
    strandsOff: strandsOff,
    exclude: exclude,
  );
  final DayRace race = _raceOf(
    date,
    theirs,
    (p) =>
        theirs.weightOf(weights, p) *
        math.min(
          1,
          math.min(leanOf(p, taste), cooled[_Mix._keyOf[p.topic]] ?? 1),
        ),
    rng: Random(historySeed(dateKey(date), exclude)),
    recipe: recipe,
    hold: loved != null,
    day: day,
    held: held,
  );

  final ration = GoodRation(good);
  final picked = <Pill>[];
  final heldTopics = {...topicsDealt};
  final heldStrands = {...strandsDealt};
  // 0: a subject and a strand the day has not got yet; 1: a strand it has
  // not got; 2: anything.
  int repeatOf(Pill p) {
    if (p.strand.isNotEmpty && heldStrands.contains(p.strand)) return 2;
    return heldTopics.contains(p.topic) ? 1 : 0;
  }

  int asked() => picked.where((p) => p.asksSomething).length;
  bool room(Pill p) => p.asksSomething
      ? asked() < asking
      : picked.length - asked() < count - asking;

  // A tier at a time, and inside it the freshest cards first: a reader who
  // kept one subject gets a second card of it before a card of a subject
  // they turned off.
  void take(int n, bool Function(Pill) wants, {int? to}) {
    var got = 0;
    for (var tier = 0; tier < (to ?? race.tiers) && got < n; tier++) {
      for (var allowed = 0; allowed <= 2 && got < n; allowed++) {
        while (got < n) {
          final Pill? p = race.best(
            tier,
            (x) =>
                wants(x) &&
                x.challenge is! TakeASide &&
                ration.allows(x) &&
                repeatOf(x) <= allowed,
          );
          if (p == null) break;
          ration.spend(p);
          race.take(p);
          picked.add(p);
          heldTopics.add(p.topic);
          if (p.strand.isNotEmpty) heldStrands.add(p.strand);
          got++;
        }
      }
    }
  }

  take(min(loved ?? 0, count), (p) => markOf(p) >= 2 && room(p), to: 2);
  take(min(asking, count) - asked(), (p) => p.asksSomething);
  take(count - picked.length, (p) => !p.asksSomething);
  if (picked.length < count) {
    picked.addAll(
      race.rest
          .where((p) => p.challenge is! TakeASide)
          .take(count - picked.length)
          .toList(),
    );
  }
  return picked;
}

/// A seed of [text] and of the reader's history. Summed rather than chained,
/// so the order the history is held in cannot change it.
int historySeed(String text, Iterable<String> history) {
  int seed = stableHash(text);
  for (final String id in history) {
    seed = (seed + stableHash(id)) & 0x1FFFFFFF;
  }
  return seed;
}

/// A hash that is the same on every run and every platform, which
/// `String.hashCode` does not promise: the shelves' order key too, and the
/// server's `keyed` (functions/src/rng.ts), so the dealers in other files
/// seed and order the way this one does.
int stableHash(String text) {
  var hash = 0;
  for (final unit in text.codeUnits) {
    hash = (hash * 31 + unit) & 0x1FFFFFFF;
  }
  return hash;
}

/// Gives a day a shape rather than a sort order.
///
/// Sorting by difficulty looked sensible and was not: facts are easy and
/// anything that asks is not, so every day came out as all the reading first
/// and then a pile of work at the end, when attention is lowest.
///
/// Instead: reading and answering alternate, the hardest card lands early
/// while there is attention to spend on it, and a debate closes — it is the
/// one card meant to be carried away rather than finished.
List<Pill> arrangeDay(List<Pill> cards) {
  if (cards.length < 3) return cards;

  int byEase(Pill a, Pill b) =>
      a.difficulty.index.compareTo(b.difficulty.index);

  // A drawn read before one of words alone, so the day opens on a drawing
  // when it has one; then the easy before the hard.
  final reads = [...cards.where((c) => !c.asksSomething)]
    ..sort((a, b) {
      final int byDrawing = (b.hasPage ? 1 : 0).compareTo(a.hasPage ? 1 : 0);
      return byDrawing != 0 ? byDrawing : byEase(a, b);
    });
  final asks = [...cards.where((c) => c.asksSomething)]..sort(byEase);

  Pill? closer;
  final debate = asks.indexWhere((c) => c.challenge is TakeASide);
  if (debate >= 0) closer = asks.removeAt(debate);

  // The hardest of what is left goes near the front, not at the back.
  if (asks.length > 1) asks.insert(0, asks.removeLast());

  final out = <Pill>[];
  var wantRead = true;
  while (reads.isNotEmpty || asks.isNotEmpty) {
    final pool = wantRead
        ? (reads.isNotEmpty ? reads : asks)
        : (asks.isNotEmpty ? asks : reads);
    out.add(pool.removeAt(0));
    wantRead = !wantRead;
  }
  if (closer != null) out.add(closer);
  return out;
}

/// One pill by id, or null where the id is from a build that carried it and
/// this one does not. The bank keeps the index — a shelf being measured
/// asks this per tap, and walking the cards to find one is a walk that can
/// be spared — and a retired card still answers.
Pill? pillById(String id) => PillBank.byId(id);

/// Looks pills back up by id — used to restore a day's deck across restarts.
/// A card retired since the deck was dealt still comes back: the deck was
/// dealt, and a hole in it would read as the app losing a card.
List<Pill> pillsByIds(List<String> ids) => [
  for (final id in ids) ?PillBank.byId(id),
];

/// Front-loads one pill per topic so a day never opens with two in a row from
/// the same subject.
List<Pill> _oneTopicFirst(List<Pill> pills) {
  final byTopic = <String, Pill>{};
  final rest = <Pill>[];
  for (final p in pills) {
    if (!byTopic.containsKey(p.topic)) {
      byTopic[p.topic] = p;
    } else {
      rest.add(p);
    }
  }
  return [...byTopic.values, ...rest];
}

/// Free-text search across the whole pool — question, answer and topic — or
/// across [from], what the server found.
///
/// A card about a place is in the pool only for a reader who lives there
/// ([home]): searching for Modena from Palermo finds nothing that was
/// written for Modena.
///
/// Every word typed, wherever it stands ("money saving" finds "saving
/// money"): the cards that ask about it before those that mention it, and
/// in each the word itself before a longer one it begins, so "art" is not
/// led by an artery. A word inside another ("art" in "heart") only where
/// nothing else is found. [whole] asks for the word itself: in a language
/// that is not the cards', a word that begins an English one is not it
/// ("soldi" is no "soldiers").
List<Pill> searchPills(
  String query, {
  Place? home,
  Iterable<Pill>? from,
  bool whole = false,
}) {
  final q = query.trim().toLowerCase();
  // A book's ideas are read in the book, from its row, not found one by one.
  final Iterable<Pill> pool = (from ?? PillBank.live).where(
    (p) =>
        p.book == null &&
        (p.place == null || placeFit(p.place!, home) != PlaceFit.none),
  );
  if (q.isEmpty) return pool.toList();
  final List<String> words = [
    for (final String w in q.split(RegExp(r'\s+')))
      // "habits" is asked of a card on a habit too.
      w.length > 4 && w.endsWith('s') && !w.endsWith('ss')
          ? w.substring(0, w.length - 1)
          : w,
  ];
  // Three letters begin half the dictionary.
  final bool little = words.any((w) => w.length < 4);
  final List<List<Pill>> found = List.generate(4, (_) => []);
  final List<Pill> inside = [];
  for (final Pill p in pool) {
    final String question = p.question.toLowerCase();
    final int asks = _holds(question, words);
    if (asks == _itself || asks == _begun) {
      found[asks == _itself
              ? 0
              : little
              ? 3
              : 1]
          .add(p);
      continue;
    }
    final int says = _holds(
      '$question ${p.answer} ${p.topic} ${p.barMove} ${p.keywords.join(' ')}'
          .toLowerCase(),
      words,
    );
    switch (says) {
      case _itself:
        found[2].add(p);
      case _begun:
        found[3].add(p);
      case _within:
        inside.add(p);
    }
  }
  if (whole) return [...found[0], ...found[2]];
  final List<Pill> all = [for (final List<Pill> f in found) ...f];
  return all.isEmpty ? inside : all;
}

/// How a word stands in a text: not at all, inside a longer word, at the
/// beginning of one, or by itself (its plural included).
const int _absent = 0, _within = 1, _begun = 2, _itself = 3;

/// How [text], in small letters, holds [words]: as the worst of them.
int _holds(String text, List<String> words) {
  int worst = _itself;
  for (final String word in words) {
    int best = _absent;
    for (
      int at = text.indexOf(word);
      at >= 0 && best < _itself;
      at = text.indexOf(word, at + 1)
    ) {
      if (at > 0 && _isLetter(text.codeUnitAt(at - 1))) {
        best = math.max(best, _within);
        continue;
      }
      int end = at + word.length;
      if (end < text.length && text[end] == 's') end++;
      best = end >= text.length || !_isLetter(text.codeUnitAt(end))
          ? _itself
          : math.max(best, _begun);
    }
    if (best == _absent) return _absent;
    worst = math.min(worst, best);
  }
  return worst;
}

/// Whether a character is part of a word: a letter, of any alphabet, or a
/// figure.
bool _isLetter(int c) =>
    (c >= 0x30 && c <= 0x39) ||
    (c >= 0x61 && c <= 0x7a) ||
    (c >= 0x41 && c <= 0x5a) ||
    (c >= 0xc0 && c != 0xd7 && c != 0xf7 && (c < 0x2000 || c > 0x206f));

/// The most a taste moves one card against another, and one over the least.
const double kMostLean = 500;

/// How much the reader's taste favours a card: e to the sum of their liking
/// for each of its traits ([learnTaste]), within [kMostLean] either way.
///
/// One like and a card that shares its genre is several times likelier than
/// it was; a card like the ones thrown down drops far back — without ever
/// being taken out of the pool, which is what the mix is for.
double leanOf(Pill pill, Map<String, double> taste) {
  if (taste.isEmpty) return 1;
  var lean = 0.0;
  for (final trait in pill.traits) {
    lean += taste[trait] ?? 0;
  }
  return math.exp(lean).clamp(1 / kMostLean, kMostLean);
}

/// How well a card suits what the reader knows of its subject.
///
/// Pitched a notch above, always. A read is the way in and costs nothing;
/// a question that is easy for somebody teaches them nothing and tells
/// them the app is not serious, and a question a little past them is the
/// one they remember. So:
///
/// - **curious** (0): mostly told, and asked at medium — a hard question
///   on a subject somebody is new to is a door shut, not a stretch;
/// - **some** (1), where everybody starts: asked a little more than told,
///   and a hard question as welcome as a medium one;
/// - **solid** (2): asked rather than told, and hard well before medium.
///
/// It is a lean on the draw, not a rule — a reader solid on history still
/// meets a history fact, only later in the queue than the question about
/// it. Nothing said counts as some. On a [gentle] day a hard question waits
/// ([kGentleHard]).
double _fit(Pill pill, int? level, {bool gentle = false}) {
  final int l = level ?? 1;
  if (!pill.asksSomething) {
    return switch (l) {
      0 => 1.5,
      1 => 1.0,
      _ => 0.7,
    };
  }
  final bool hard = pill.difficulty == Difficulty.hard;
  // Hard cards are about one ask in fourteen, so a lean on them has to be
  // strong to be felt at all.
  final double fit = switch (l) {
    0 => hard ? 0.5 : 1.0,
    1 => hard ? 1.5 : 1.3,
    _ => hard ? 3.0 : 1.2,
  };
  return gentle && hard ? fit * kGentleHard : fit;
}

/// A rotating pick of cards, the same for everybody.
///
/// The search tab is not a second archive and it is not a feed: it hands over
/// a handful of cards, chosen for the day or the month, so there is something
/// to look at that was not dealt to you. Nothing here is personalised — that
/// is the point of it, and it is why the reader's own history never enters.
///
/// "Best" is earned rather than claimed. With no server collecting what
/// anybody saved, popularity would be a number invented on the spot; the
/// cards that come out on top here are the ones that ask the most — hardest
/// first, then the ones that ask anything at all — and inside a band the
/// order is drawn from [seed], so the shelf turns over without ever
/// reshuffling under somebody looking at it.
List<Pill> pickedPills({
  required String seed,
  required int count,
  String? topic,
}) {
  final pool = topic == null
      ? List<Pill>.from(PillBank.cards)
      : PillBank.cards.where((p) => p.topic == topic).toList();

  // The cards judged best come before the good, and those before the rest;
  // inside each, the hardest first.
  int rank(Pill p) => switch (p.difficulty) {
    Difficulty.hard => 0,
    Difficulty.medium => 1,
    Difficulty.easy => 2,
  };

  // Each card's place worked out once, not at every comparison: a sort of
  // the whole bank compares each card a dozen times, and the home-screen
  // widget is handed a fortnight of these shelves after every card read.
  final placed = [
    for (final p in pool)
      (
        pill: p,
        rank: rank(p) - 3 * p.pick,
        asking: p.asksSomething ? 0 : 1,
        key: _keyed('$seed${p.id}'),
      ),
  ];
  placed.sort((a, b) {
    final byRank = a.rank.compareTo(b.rank);
    if (byRank != 0) return byRank;
    final byAsking = a.asking.compareTo(b.asking);
    if (byAsking != 0) return byAsking;
    return a.key.compareTo(b.key);
  });
  pool
    ..clear()
    ..addAll(placed.map((e) => e.pill));

  if (topic != null) return pool.take(count).toList();
  return _roundTheSubjects(pool, seed: seed, count: count);
}

/// The days in a row of which no two share a card of [wheelOn]: today and the
/// fortnight the home-screen widgets are handed.
const int kWheelDays = 15;

/// The cards a small window on the app turns through on [day], [many] of
/// them: the widget's, from Explore. The same for everybody.
///
/// Not [pickedPills], which ranks the whole bank and so opens on the same
/// handful every day until they are read. Here each good card has its day:
/// no two days of [kWheelDays] share one, and all have had their turn before
/// one is back. [loved] of them are of the best judged. One [left] out, read
/// already, gives its place to the next of the same day's, and the others
/// stay where they are.
///
/// [named], by id, are turned through instead, in the order they are given.
List<Pill> wheelOn(
  DateTime day, {
  required int many,
  int loved = 3,
  List<String> named = const [],
  bool Function(Pill card)? left,
}) {
  final int n = DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(2026)).inDays;

  /// What of [wheel], turned [each] a day, is this day's: its places are
  /// every [kWheelDays] turns along it, so another day's are others, and it
  /// starts from a different one the next time round.
  List<Pill> dayOf(List<Pill> wheel, int each) {
    if (each < 1 || wheel.isEmpty) return const [];
    final int turns = (wheel.length / each).ceil();
    final List<int> own = [
      for (int t = n % kWheelDays; t < turns; t += kWheelDays) t,
    ];
    if (own.isEmpty) own.add(n % turns);
    final int first = (n ~/ kWheelDays) % own.length;
    return [
      for (int i = 0; i < own.length; i++)
        ...wheel.skip(own[(first + i) % own.length] * each).take(each),
    ];
  }

  /// [each] of [cards] beside [chosen]: one of a subject first, a second only
  /// where nothing else is there.
  List<Pill> some(List<Pill> cards, int each, List<Pill> chosen) {
    final List<Pill> out = [];
    for (final bool twice in const [false, true]) {
      for (final Pill p in cards) {
        if (out.length >= each) return out;
        if (out.contains(p) || chosen.contains(p)) continue;
        bool same(Pill o) => o.topic == p.topic;
        if (!twice && (out.any(same) || chosen.any(same))) continue;
        out.add(p);
      }
    }
    return out;
  }

  final List<Pill> asked = named.map(PillBank.byId).nonNulls.toList();
  if (named.isNotEmpty && asked.isEmpty) return const [];
  final (List<Pill> best, List<Pill> good) = asked.isEmpty
      ? _wheels()
      : (const <Pill>[], asked);
  final List<Pill> bests = dayOf(best, math.min(loved, many));
  final List<Pill> lead = some(bests, math.min(loved, many), const []);
  final List<Pill> goods = dayOf(good, many - lead.length);
  final List<Pill> rest = asked.isEmpty
      ? some(goods, many - lead.length, lead)
      : goods.take(many).toList();

  // The best stand where a phone is looked at most: a day's cards are up a
  // few hours each, the last but one in the evening, then at noon, then in
  // the morning.
  final int whole = lead.length + rest.length;
  final List<Pill> set = [];
  for (int i = 0, b = 0, r = 0; i < whole; i++) {
    final int fromEnd = whole - i;
    final bool leads =
        r >= rest.length ||
        (b < lead.length && fromEnd.isEven && fromEnd ~/ 2 <= lead.length - b);
    set.add(leads ? lead[b++] : rest[r++]);
  }
  if (left == null) return set;

  final List<Pill> kept = [
    for (final Pill p in set)
      if (!left(p)) p,
  ];
  List<Pill> free(List<Pill> cards) => [
    for (final Pill p in cards)
      if (!left(p)) p,
  ];
  return [
    for (final Pill p in set)
      if (!left(p))
        p
      else if ((some(free(lead.contains(p) ? bests : goods), 1, kept) +
                  some(free(goods), 1, kept) +
                  // All of this day's are read: whatever is left of the others'.
                  some(free(good), 1, kept))
              .firstOrNull
          case final Pill next)
        () {
          kept.add(next);
          return next;
        }(),
  ];
}

List<Pill>? _wheelOf;
(List<Pill>, List<Pill>) _turned = (const [], const []);

/// The best judged of the cards and the good ones, each in the order
/// [wheelOn] goes through them in — round the subjects, so a day's are of
/// as many — worked out once for the bank in force. A bank nobody has judged
/// turns whole.
(List<Pill>, List<Pill>) _wheels() {
  final List<Pill> live = PillBank.live;
  if (identical(live, _wheelOf)) return _turned;
  List<Pill> turned(bool Function(Pill) which) {
    final List<(int, Pill)> placed = [
      for (final Pill p in live)
        if (which(p)) (_keyed('wheel ${p.id}'), p),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    return _roundTheSubjects(
      [for (final (_, Pill p) in placed) p],
      seed: 'wheel',
      count: placed.length,
    );
  }

  final List<Pill> good = turned((p) => p.pick == 1);
  _wheelOf = live;
  return _turned = (
    turned((p) => p.pick > 1),
    good.isEmpty ? turned((_) => true) : good,
  );
}

/// The most [headlineCost] can be.
const int kHeadlineWorst = 4;

final RegExp _figures = RegExp(r'\d[\d.,]*');
final RegExp _measures = RegExp(r'[°×²³]|\bkm\b|\bm/s\b');

/// What a question costs to take in at a glance on a tile, from 0, a
/// headline, to [kHeadlineWorst]: how long it runs, whether it is a claim to
/// judge, how many figures and measures there are in it. Not how good the
/// card is: what to put where the eye lands first.
int headlineCost(String question) {
  int cost = question.length <= 70
      ? 0
      : question.length <= 100
      ? 1
      : question.length <= 130
      ? 2
      : 3;
  if (question.toLowerCase().startsWith('true or false')) cost += 2;
  if (_figures.allMatches(question).length >= 2) cost++;
  if (_measures.hasMatch(question)) cost++;
  return math.min(cost, kHeadlineWorst);
}

/// How many cards the week's list holds: its name says ten.
const int kTopTenCards = 10;

/// How many of a subject's best its list has every week at the least, where
/// there are so many: they are what it is opened for.
const RemoteNumber kTopTenBest = RemoteNumber(
  'explore.topTenBest',
  fallback: 3,
  min: 0,
  max: 10,
);

/// The ten cards Astute puts its own name to this week, first first, the
/// same for everybody: what Explore's top list holds until enough readers'
/// counts make one of their own. The bank's best (`pick` 2) are dealt out
/// ten a week, the subjects spread along them, and start again once each
/// has had its turn. On a subject's own list ([topic]) every week has its
/// share of that subject's best, at the head, and its good ones (`pick` 1)
/// after them.
///
/// The week begins on a Monday; [topTenTurns] says whether another comes.
List<Pill> topTenPills(DateTime on, {String? topic}) {
  const int count = kTopTenCards;
  final int week = _weekOf(on);
  List<Pill> turn(List<Pill> from, int take) => [
    for (int i = 0; i < math.min(take, from.length); i++)
      from[(week * take + i) % from.length],
  ];
  final List<Pill> best = _topTenOrder(topic, 2);
  final List<Pill> ten;
  if (topic == null && best.length >= count) {
    ten = turn(best, count);
  } else {
    final List<Pill> good = _topTenOrder(topic, 1);
    final int all = best.length + good.length;
    final int first = all <= count
        ? best.length
        : math.min(
            best.length,
            math.max(kTopTenBest.value, (best.length * count / all).round()),
          );
    // The good ones with a headline first: the number one of a subject with
    // no best card was a question of four lines with three figures in it.
    final List<Pill> after = turn(good, count - first);
    ten = [
      ...turn(best, first),
      for (int cost = 0; cost <= kHeadlineWorst; cost++)
        ...after.where((p) => headlineCost(p.question) == cost),
    ];
  }
  if (ten.length >= count) return ten;
  // Too few marked cards to make ten: the rest as the other shelves pick.
  final Set<String> have = {for (final Pill p in ten) p.id};
  return [
    ...ten,
    ...pickedPills(
      seed: 'ten',
      count: count * 3,
      topic: topic,
    ).where((p) => have.add(p.id)).take(count - ten.length),
  ];
}

/// Astute's ten of the month, beside the week's ([topTenPills]): the same
/// marked cards in another order, ten a month, and none of the ten the week
/// has at the time, so that the two windows of the list never show the same
/// card. Empty where the cards marked are too few for two lists
/// ([topTenTurns]): the week's own ten would be all there is to say.
List<Pill> topTenOfMonth(DateTime on, {String? topic}) {
  if (!topTenTurns(topic: topic)) return const [];
  const int count = kTopTenCards;
  final int month = on.year * 12 + on.month - 1;
  final Set<String> week = {
    for (final Pill p in topTenPills(on, topic: topic)) p.id,
  };
  // Ten a month along the order, the week's passed over.
  List<Pill> turn(List<Pill> from, int take) {
    if (from.isEmpty || take <= 0) return const [];
    final int start = month * take % from.length;
    return [
      for (int i = 0; i < from.length; i++) from[(start + i) % from.length],
    ].where((p) => !week.contains(p.id)).take(take).toList();
  }

  final List<Pill> best = _topTenOrder(topic, 2, key: 'month');
  final List<Pill> good = _topTenOrder(topic, 1, key: 'month');
  final int all = best.length + good.length;
  final int first = topic == null
      ? count
      : math.max(kTopTenBest.value, (best.length * count / all).round());
  final List<Pill> top = turn(best, first);
  final List<Pill> after = turn(good, count - top.length);
  return [
    ...top,
    for (int cost = 0; cost <= kHeadlineWorst; cost++)
      ...after.where((p) => headlineCost(p.question) == cost),
  ];
}

/// Whether next Monday brings other cards than this week's: a subject with
/// few cards marked keeps the same ten.
bool topTenTurns({String? topic}) {
  final int best = _topTenOrder(topic, 2).length;
  if (topic == null && best >= kTopTenCards) return best >= 2 * kTopTenCards;
  return best + _topTenOrder(topic, 1).length >= 2 * kTopTenCards;
}

/// The Mondays gone by since one of them, long ago.
int _weekOf(DateTime on) =>
    (DateTime.utc(
              on.year,
              on.month,
              on.day,
            ).difference(DateTime.utc(2024)).inDays /
            7)
        .floor();

/// The cards marked [pick], of [topic] or of every subject, each subject's
/// own at even steps along the list, so that any ten in a row are of many. [key]
/// is which order: the week's list has one, the month's another.
List<Pill> _topTenOrder(String? topic, int pick, {String key = 'ten'}) {
  final Map<String, List<Pill>> bySubject = {};
  for (final Pill p in PillBank.cards) {
    if (p.pick == pick && (topic == null || p.topic == topic)) {
      bySubject.putIfAbsent(p.topic, () => []).add(p);
    }
  }
  final List<({Pill pill, double at})> placed = [];
  for (final MapEntry<String, List<Pill>> e in bySubject.entries) {
    final List<Pill> own = e.value
      ..sort((a, b) {
        final int by = _keyed('$key${a.id}').compareTo(_keyed('$key${b.id}'));
        return by != 0 ? by : a.id.compareTo(b.id);
      });
    // Where the subject starts, between nothing and one step of its own.
    final double from = _keyed('$key${e.key}') / 0x20000000;
    for (int i = 0; i < own.length; i++) {
      placed.add((pill: own[i], at: (i + from) / own.length));
    }
  }
  placed.sort((a, b) {
    final int by = a.at.compareTo(b.at);
    return by != 0 ? by : a.pill.id.compareTo(b.pill.id);
  });
  return [for (final e in placed) e.pill];
}

/// Explore's questions from every subject, the same for everybody: the
/// cards with a right answer to give, in [seed]'s order, one subject after
/// another. Not ranked by how hard they are — For the sharpest is the shelf
/// for that — so the rows are what their name says, a question from each
/// subject in turn. functions/src/explore.ts deals the same list, card for
/// card, for the phones the server answers.
List<Pill> askingPills({required String seed, required int count}) {
  final pool = PillBank.cards.where((p) => p.isGraded).toList()
    ..sort((a, b) {
      final int byPick = b.pick.compareTo(a.pick);
      if (byPick != 0) return byPick;
      final int byKey = _keyed('$seed${a.id}')
          .compareTo(_keyed('$seed${b.id}'));
      // Two ids can share a key; their own order settles it, on the phone
      // and on the server alike.
      return byKey != 0 ? byKey : a.id.compareTo(b.id);
    });
  return _roundTheSubjects(pool, seed: seed, count: count);
}

/// The shelves' order key: `hash = (hash * 31 + unit) & 0x1FFFFFFF` over
/// the text, the same on the server (functions/src/rng.ts, `keyed`).
int _keyed(String text) {
  var hash = 0;
  for (final unit in text.codeUnits) {
    hash = (hash * 31 + unit) & 0x1FFFFFFF;
  }
  return hash;
}

/// [pool] dealt one subject at a time, round the subjects in [seed]'s order
/// of them, until there are [count].
///
/// Ranked straight down, a shelf came out entirely Thinking — it is more
/// than half the deck and it holds most of the hard cards — and six cards
/// from one subject is not a shelf, it is the same card six times.
List<Pill> _roundTheSubjects(
  List<Pill> pool, {
  required String seed,
  required int count,
}) {
  final byTopic = <String, List<Pill>>{};
  for (final pill in pool) {
    byTopic.putIfAbsent(pill.topic, () => <Pill>[]).add(pill);
  }
  final order = byTopic.keys.toList()
    ..sort((a, b) => _keyed('$seed$a').compareTo(_keyed('$seed$b')));

  final picked = <Pill>[];
  for (var round = 0; picked.length < count; round++) {
    var tookAny = false;
    for (final name in order) {
      final subject = byTopic[name]!;
      if (round >= subject.length) continue;
      picked.add(subject[round]);
      tookAny = true;
      if (picked.length == count) break;
    }
    if (!tookAny) break;
  }
  return picked;
}

/// The seed for a day, and for a month. Named so the two shelves cannot
/// silently become the same list.
String daySeed(DateTime on) =>
    '${on.year}-${on.month.toString().padLeft(2, '0')}-'
    '${on.day.toString().padLeft(2, '0')}';

String weekSeed(DateTime on) {
  final firstOfYear = DateTime(on.year);
  final week = ((daysBetween(firstOfYear, on) + firstOfYear.weekday) / 7)
      .floor();
  return '${on.year}-w$week';
}

String monthSeed(DateTime on) =>
    '${on.year}-${on.month.toString().padLeft(2, '0')}';

/// The shelf that does not move. Everything else turns over.
const String allTimeSeed = 'astuto-all-time';
