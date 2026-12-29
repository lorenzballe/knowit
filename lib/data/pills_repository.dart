import 'dart:math';
import 'dart:math' as math;

import '../models/pill.dart';
import '../models/place.dart';
import '../remote/knobs.dart';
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

/// Deterministic pills for a day — the same date, topic mix and reading
/// history always yield the same set and order, so the deck doesn't reshuffle
/// mid-day or across devices.
///
/// [topics] restricts the mix to the topic keys the reader picked. [exclude]
/// holds the ids already read on earlier days, which are kept out until the
/// pool runs dry. When too few pills match, the rest of the pool tops the deck
/// back up so a day is never short.
List<Pill> pillsForDate(
  DateTime date, {
  Set<String>? topics,
  Set<String> exclude = const {},
  int count = kPillsPerDay,

  /// How much of each subject the reader asked for, 0..1 by topic key. When
  /// this is empty the deck spreads evenly, which is what it always did.
  Map<String, double> weights = const {},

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
}) {
  final seed = date.year * 10000 + date.month * 100 + date.day;
  final pool = PillBank.cards.where((p) => dealableOn(p, date)).toList();
  pool.shuffle(Random(seed));

  final wanted = <String>{};
  for (final key in topics ?? const <String>{}) {
    final style = kTopics[key];
    if (style != null) wanted.add(style.name);
  }

  bool onTopic(Pill p) => wanted.isEmpty || wanted.contains(p.topic);
  // A strand is on unless it, or the genre it sits under, was turned off.
  bool strandOn(String strand) =>
      !strandsOff.contains(strand) &&
      !genresOff.contains(strand.substring(0, strand.lastIndexOf('.')));
  // On the mix through any strand it is about: a card on tides is the
  // Moon and also Gravity, and a reader who kept either keeps it.
  bool onMix(Pill p) =>
      onTopic(p) && (p.strands.isEmpty || p.strands.any(strandOn));
  // A card that builds on others waits for them, where the day can spare
  // it: it goes behind the cards that stand alone, not out of the deck.
  bool ready(Pill p) => p.buildsOn.every(exclude.contains);

  // Best to worst. Unread before read, and inside each: on the mix and
  // ready, on the mix but waiting for a card it builds on, on the subject
  // but under a genre turned off, off the subject altogether — the last
  // three being how a day stays full when the mix is narrow.
  int tierOf(Pill p) {
    final int read = exclude.contains(p.id) ? 4 : 0;
    if (onMix(p)) return read + (ready(p) ? 0 : 1);
    if (onTopic(p)) return read + 2;
    return read + 3;
  }

  final tiers = List.generate(8, (_) => <Pill>[]);
  for (final p in pool) {
    tiers[tierOf(p)].add(p);
  }

  // With a mix, a level or a taste to honour, order by it. Without any,
  // spread the topics out so a day never opens with two of the same
  // subject running together.
  final byName = {
    for (final entry in kTopics.entries)
      entry.value.name: weights[entry.key] ?? 0.0,
  };
  final levelByName = {
    for (final entry in kTopics.entries)
      if (levels[entry.key] != null) entry.value.name: levels[entry.key]!,
  };
  final bool plain = weights.isEmpty && levels.isEmpty && taste.isEmpty;
  final ordered = [
    for (final tier in tiers)
      plain
          ? _oneTopicFirst(tier)
          : _weightedOrder(
              tier,
              weights.isEmpty
                  ? {for (final name in byName.keys) name: 1.0}
                  : byName,
              Random(seed),
              levels: levelByName,
              taste: taste,
              day: day,
            ),
  ];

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

  // Takes up to [n] cards a tier at a time, and inside a tier the ones on
  // a strand the day has not got yet before a second card of the same
  // strand: two cards on tides is one card on tides told twice. The rule
  // never crosses a tier — a reader who asked for one subject gets a
  // second card of a strand before a card of another subject.
  List<Pill> take(int n, bool Function(Pill) wants) {
    final picked = <Pill>[];
    bool admit(Pill p) {
      if (p.challenge is TakeASide) {
        if (debates >= maxDebates) return false;
        debates++;
      }
      picked.add(p);
      if (p.strand.isNotEmpty) strands.add(p.strand);
      return true;
    }

    for (final tier in ordered) {
      final held = <Pill>[];
      for (final p in tier.where(wants)) {
        if (picked.length >= n) break;
        if (p.strand.isNotEmpty && strands.contains(p.strand)) {
          held.add(p);
          continue;
        }
        admit(p);
      }
      for (final p in held) {
        if (picked.length >= n) break;
        admit(p);
      }
      if (picked.length >= n) break;
    }
    return picked;
  }

  // The first question the day asks is one its page marks, when there is
  // one: a page that asks and marks nothing is a question, but a day of
  // them only would grade nothing. As the server deals it (functions/src/deal.ts).
  final marked = take(min(1, wantAsks), (p) => p.asksSomething && p.isGraded);
  final asks = [
    ...marked,
    ...take(
      wantAsks - marked.length,
      (p) => p.asksSomething && !marked.contains(p),
    ),
  ];
  final reads = take(count - asks.length, (p) => !p.asksSomething);

  final deck = [...asks, ...reads];
  if (deck.length < count) {
    deck.addAll(
      ordered
          .expand((tier) => tier)
          .where((p) => !deck.contains(p))
          .take(count - deck.length),
    );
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
/// cards chosen for them, and the reason it can be seen every morning.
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

  /// Subjects and strands the day already holds, by the name a card
  /// carries and by strand id.
  Set<String> topicsDealt = const {},
  Set<String> strandsDealt = const {},

  /// Which of the reader's days this is, 0 for the first: inside a
  /// subject, a drawn card weighs most in their first week.
  int? day,
}) {
  if (count <= 0) return const [];
  // Summed rather than chained, so the order the history is held in
  // cannot change the seed.
  var seed = stableHash(dateKey(date));
  for (final id in exclude) {
    seed = (seed + stableHash(id)) & 0x1FFFFFFF;
  }
  final rng = Random(seed);
  final pool = PillBank.cards.where((p) => dealableOn(p, date)).toList()
    ..shuffle(rng);

  final wanted = <String>{
    for (final key in topics ?? const <String>{}) ?kTopics[key]?.name,
  };
  bool onTopic(Pill p) => wanted.isEmpty || wanted.contains(p.topic);
  bool strandOn(String strand) =>
      !strandsOff.contains(strand) &&
      !genresOff.contains(strand.substring(0, strand.lastIndexOf('.')));
  // A subject the reader picked but gave no weight is drawn only once the
  // weighted ones run out: the cards at random follow the mix as it was set.
  bool weighted(Pill p) {
    if (weights.isEmpty) return true;
    final String? key = kTopics.entries
        .where((e) => e.value.name == p.topic)
        .firstOrNull
        ?.key;
    return (weights[key] ?? 0) > 0;
  }

  // Thinking is on every deck for its cards that ask: they are the
  // training. One of its cards that only tells is drawn at random only
  // once the mix runs out, as a subject given no weight is.
  final String thinking = kTopics['thinking']!.name;
  bool training(Pill p) => p.topic != thinking || p.asksSomething;
  bool onMix(Pill p) =>
      onTopic(p) &&
      weighted(p) &&
      training(p) &&
      (p.strands.isEmpty || p.strands.any(strandOn));
  bool ready(Pill p) => p.buildsOn.every(exclude.contains);

  // The same tiers as the reader's own: unread before read, and inside
  // each on the mix and ready, on the mix but waiting, on the subject
  // under a genre turned off, off the subject altogether.
  int tierOf(Pill p) {
    final int read = exclude.contains(p.id) ? 4 : 0;
    if (onMix(p)) return read + (ready(p) ? 0 : 1);
    if (onTopic(p)) return read + 2;
    return read + 3;
  }

  // Inside a tier, the exponential race on the mix alone: every card keeps
  // a chance in proportion to how much of its subject the reader asked for.
  final Map<String, double> mixByName = {
    for (final entry in kTopics.entries)
      entry.value.name: weights.isEmpty ? 1.0 : weights[entry.key] ?? 0.0,
  };
  // And inside a subject a drawn card ahead of words alone, which is the
  // card, not the reader.
  final tierCards = List.generate(8, (_) => <Pill>[]);
  for (final p in pool) {
    tierCards[tierOf(p)].add(p);
  }
  final drawing = [for (final cards in tierCards) cardWeights(cards, day)];
  final tiers = List.generate(8, (_) => <(double, Pill)>[]);
  for (final p in pool) {
    final double w =
        (mixByName[p.topic] ?? (weights.isEmpty ? 1.0 : 0.0)) *
        math.min(1, leanOf(p, taste)) *
        drawing[tierOf(p)](p);
    final double u = rng.nextDouble().clamp(1e-12, 1.0);
    tiers[tierOf(p)].add((-math.log(u) / (w <= 0 ? 1e-6 : w), p));
  }
  final ordered = [
    for (final tier in tiers)
      [
        for (final entry in tier..sort((a, b) => a.$1.compareTo(b.$1)))
          entry.$2,
      ],
  ];

  final picked = <Pill>[];
  final heldTopics = {...topicsDealt};
  final heldStrands = {...strandsDealt};
  // 0: a subject and a strand the day has not got yet; 1: a strand it has
  // not got; 2: anything.
  int repeatOf(Pill p) {
    if (p.strand.isNotEmpty && heldStrands.contains(p.strand)) return 2;
    return heldTopics.contains(p.topic) ? 1 : 0;
  }

  void admit(Pill p) {
    picked.add(p);
    heldTopics.add(p.topic);
    if (p.strand.isNotEmpty) heldStrands.add(p.strand);
  }

  // A tier at a time, and inside it the freshest cards first: a reader who
  // kept one subject gets a second card of it before a card of a subject
  // they turned off.
  void take(int n, bool Function(Pill) wants) {
    var got = 0;
    for (final tier in ordered) {
      for (var allowed = 0; allowed <= 2 && got < n; allowed++) {
        for (final p in tier) {
          if (got >= n) break;
          if (!wants(p) || picked.contains(p) || repeatOf(p) > allowed) {
            continue;
          }
          admit(p);
          got++;
        }
      }
      if (got >= n) break;
    }
  }

  bool debate(Pill p) => p.challenge is TakeASide;
  take(min(asking, count), (p) => p.asksSomething && !debate(p));
  take(count - picked.length, (p) => !p.asksSomething);
  if (picked.length < count) {
    for (final p in ordered.expand((tier) => tier)) {
      if (picked.length >= count) break;
      if (!picked.contains(p) && !debate(p)) admit(p);
    }
  }
  return picked;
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

/// Orders pills so each subject turns up about as often as it was asked for.
///
/// This is the exponential race: draw a key of -ln(u) / w for each item and
/// sort ascending, which samples without replacement in proportion to the
/// weights. Seeded, so a day does not reshuffle under the reader.
List<Pill> _weightedOrder(
  List<Pill> pills,
  Map<String, double> byName,
  Random rng, {
  Map<String, int> levels = const {},
  Map<String, double> taste = const {},
  int? day,
}) {
  if (pills.isEmpty) return pills;
  final double Function(Pill) drawing = cardWeights(pills, day);
  final keyed = <(double, Pill)>[];
  for (final pill in pills) {
    final w =
        (byName[pill.topic] ?? 0.0) *
        _fit(pill, levels[pill.topic]) *
        leanOf(pill, taste) *
        drawing(pill);
    // A subject pushed all the way in still exists — it just goes last,
    // which is what keeps a day full when the mix is narrow.
    final weight = w <= 0 ? 1e-6 : w;
    final u = rng.nextDouble().clamp(1e-12, 1.0);
    keyed.add((-math.log(u) / weight, pill));
  }
  keyed.sort((a, b) => a.$1.compareTo(b.$1));
  return [for (final entry in keyed) entry.$2];
}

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
/// it. Nothing said counts as some.
double _fit(Pill pill, int? level) {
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
  return switch (l) {
    0 => hard ? 0.5 : 1.0,
    1 => hard ? 1.5 : 1.3,
    _ => hard ? 3.0 : 1.2,
  };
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
/// own at even steps along the list, so that any ten in a row are of many.
List<Pill> _topTenOrder(String? topic, int pick) {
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
        final int by = _keyed('ten${a.id}').compareTo(_keyed('ten${b.id}'));
        return by != 0 ? by : a.id.compareTo(b.id);
      });
    // Where the subject starts, between nothing and one step of its own.
    final double from = _keyed('ten${e.key}') / 0x20000000;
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
