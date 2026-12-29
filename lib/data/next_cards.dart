/// The card that comes next, chosen as it comes.
///
/// Explore's feed and the deck that goes on past a card opened there are one
/// stream to a reader, and this is who deals it. It used to be the bank in
/// the day's order, the same on every phone, for as long as anyone scrolled:
/// what they opened, kept or threw down a moment before changed nothing
/// under it, and past the few cards somebody had chosen by hand it was the
/// thousands nobody had.
///
/// Now each card is chosen when it is wanted, from the reader as they are by
/// then ([FlowReader]). Good cards first, always, and among them of every
/// ten ([partAt]):
///
/// - six for the reader: their mix, what they have shown they like, a little
///   more of what they reached for a moment ago, a little less of a subject
///   that keeps going by unopened;
/// - two for everybody: the ones readers hold most, where readers have said;
/// - two they have not met: a subject and a corner of it they know least. A
///   stream that only gives more of the same runs out of reader before it
///   runs out of cards.
///
/// And never two alike close together: not the same subject twice running,
/// not the same corner of one within eight, whatever the reader loves.
library;

import 'dart:math' as math;

import '../models/pill.dart';
import '../remote/knobs.dart';
import 'day_rules.dart';
import 'pills_repository.dart' show headlineCost, leanOf, stableHash;
import 'topics.dart';

/// Whether Explore's feed, and the deck past a card opened there, are chosen
/// for the reader (`explore.forYou`). Off, the day's order, the same for
/// everybody.
const RemoteFlag kFlowForYou = RemoteFlag('explore.forYou', fallback: true);

/// Of a hundred cards of the stream, how many are chosen for the reader
/// (`explore.forYouShare`).
const RemoteNumber kFlowMine = RemoteNumber(
  'explore.forYouShare',
  fallback: 60,
  min: 0,
  max: 100,
);

/// And how many from what they have met least (`explore.newShare`); the
/// rest are the ones that please everybody.
const RemoteNumber kFlowNew = RemoteNumber(
  'explore.newShare',
  fallback: 20,
  min: 0,
  max: 100,
);

/// How far a card reached for brings others like it after it, in percent
/// (`explore.echo`); 0, not at all.
const RemoteNumber kFlowEcho = RemoteNumber(
  'explore.echo',
  fallback: 100,
  min: 0,
  max: 300,
);

/// How many of the cards the feed has shown wait behind the ones it has not
/// (`explore.memory`): tomorrow's feed does not open on today's. 0, none.
const RemoteNumber kFlowMemory = RemoteNumber(
  'explore.memory',
  fallback: 240,
  min: 0,
  max: 600,
);

/// How far a short question goes before a long one among tiles, in percent
/// (`explore.headlines`); 0, not at all.
const RemoteNumber kFlowHeadlines = RemoteNumber(
  'explore.headlines',
  fallback: 100,
  min: 0,
  max: 200,
);

/// What a card of the stream is chosen for.
enum FlowPart {
  /// For this reader.
  mine,

  /// For everybody.
  everybody,

  /// For being new to them.
  fresh,
}

/// What the [i]th card of a stream is chosen for, the first 0: the shares
/// ([kFlowMine], [kFlowNew]) spread evenly along it, never six of one kind
/// and then the others.
FlowPart partAt(int i) {
  final int mine = kFlowMine.value;
  final int fresh = math.min(kFlowNew.value, 100 - mine);
  // A step that shares nothing with a hundred meets every number under it
  // once, and never two near each other running.
  final int at = (i * 37 + 11) % 100;
  if (at < mine) return FlowPart.mine;
  return at >= 100 - fresh ? FlowPart.fresh : FlowPart.everybody;
}

/// The reader, as far as the stream asks, at the moment it wants a card.
class FlowReader {
  const FlowReader({
    this.weights = const {},
    this.taste = const {},
    this.genresOff = const {},
    this.strandsOff = const {},
    this.metTopics = const {},
    this.metStrands = const {},
    this.reached = const [],
    this.held = const {},
    this.shown = const {},
  });

  /// Counts the cards [met] by subject and by strand.
  factory FlowReader.of({
    Map<String, double> weights = const {},
    Map<String, double> taste = const {},
    Set<String> genresOff = const {},
    Set<String> strandsOff = const {},
    Iterable<Pill> met = const [],
    List<Pill> reached = const [],
    Map<String, int> held = const {},
    Set<String> shown = const {},
  }) {
    final Map<String, int> topics = {}, strands = {};
    for (final Pill p in met) {
      topics[p.topic] = (topics[p.topic] ?? 0) + 1;
      if (p.strand.isNotEmpty) {
        strands[p.strand] = (strands[p.strand] ?? 0) + 1;
      }
    }
    return FlowReader(
      weights: weights,
      taste: taste,
      genresOff: genresOff,
      strandsOff: strandsOff,
      metTopics: topics,
      metStrands: strands,
      reached: reached,
      held: held,
      shown: shown,
    );
  }

  /// How much of each subject, by topic key: their mix, leaned by what they
  /// did. Empty, every subject alike.
  final Map<String, double> weights;

  /// Their lean on the cards' tags ([leanOf]).
  final Map<String, double> taste;

  /// What they turned off under a subject.
  final Set<String> genresOff;
  final Set<String> strandsOff;

  /// How many cards they have read of each subject, by the name a card
  /// carries, and of each strand.
  final Map<String, int> metTopics;
  final Map<String, int> metStrands;

  /// The cards they reached for lately, the last one first: opened from a
  /// page of many, liked or kept.
  final List<Pill> reached;

  /// How many readers hold a card, where it is known.
  final Map<String, int> held;

  /// The cards the feed showed them before today's.
  final Set<String> shown;
}

/// Chooses the cards of one stream, one at a time.
class NextCards {
  NextCards({
    required this.seed,
    required this.reader,
    this.oneSubject = false,
    this.tiles = false,
    this.near,
    this.only,
    this.rank,
    this.passed = const {},
    this.last = const {},
  });

  /// What the lot is drawn by: the same stream, asked again with the same
  /// reader, is dealt the same cards.
  final String seed;

  /// The reader by now; asked once a card, so it answers from what it has
  /// unless something moved.
  final FlowReader Function() reader;

  /// A stream of one subject: its cards are kept apart by genre and strand
  /// alone.
  final bool oneSubject;

  /// Whether the cards go by as tiles, most of them unopened, rather than
  /// one at a time and each read: only then does going by say anything, and
  /// only then does a question have to stop a thumb ([kHeadline]).
  final bool tiles;

  /// How near a card is to what the stream grew from, as a weight; null
  /// where it grew from nothing.
  final double Function(Pill pill)? near;

  /// What every card is chosen for, in place of the shares ([partAt]): a
  /// shelf that says it is the reader's.
  final FlowPart? only;

  /// What goes before how good a card is, the least first; null, nothing: a
  /// deck keeps the cards read already for when there is no other.
  final int Function(Pill pill)? rank;

  /// Cards another page showed today: as the ones shown before
  /// ([FlowReader.shown]), after the others as good as they are.
  final Set<String> passed;

  /// Cards this very page shows in a row of its own: after all the rest.
  final Set<String> last;

  /// Each card's lot, the same for the whole stream, what its question is
  /// worth on a tile, and how much [_liker] likes it: worked out once a
  /// card, not once a card a choice.
  final Map<String, double> _lots = {};
  final Map<String, double> _heads = {};
  final Map<String, double> _likes = {};
  FlowReader? _liker;

  static final Map<String, String> _keyOf = {
    for (final e in kTopics.entries) e.value.name: e.key,
  };

  /// How many of the last cards may not share a strand with the next, how
  /// many a subject, and how many a genre.
  static const int kStrandApart = 8;
  static const int kTopicApart = 2;
  static const int kGenreApart = 4;

  /// How many cards reached for are echoed, and what is left of the echo at
  /// each one further back.
  static const int kEchoes = 6;
  static const double kEchoFade = 0.8;

  /// How much sooner a card comes for sharing the genre, the subject or the
  /// move of the last one reached for, and the most it can: strong enough to
  /// be felt within the next dozen, for as long as the genre has good cards.
  static const double kEchoGenre = 5;
  static const double kEchoTopic = 1;
  static const double kEchoMove = 1;
  static const double kEchoMost = 9;

  /// How much of its weight a question keeps on a tile, by what it costs to
  /// take in at a glance ([headlineCost]): a headline all of it, four lines
  /// with three figures in them next to nothing. Not how good the card is; its
  /// turn comes, further down, and in the day's five and the decks, where
  /// it is read and not passed.
  static const List<double> kHeadline = [1, 0.5, 0.1, 0.02, 0.01];

  /// How many of the cards gone by are looked at for what the reader passes
  /// over: a mood of an hour ago is not this one.
  static const int kSeenLately = 80;

  /// Of [from], the card that comes after [before], the last one last; null
  /// when [from] is empty. It is the caller's to take it out.
  Pill? of(List<Pill> from, {List<Pill> before = const []}) {
    if (from.isEmpty) return null;
    final FlowReader who = reader();
    if (!identical(who, _liker)) {
      _liker = who;
      _likes.clear();
    }
    // The best tier there is, and how much of each subject it holds: a
    // subject weighs what is asked of it, however many good cards it has and
    // however short their questions are, but among everybody's best, where a
    // card stands for itself.
    int first = 0, best = _tiers;
    List<Pill> field = [];
    for (final Pill p in from) {
      final int rank = this.rank?.call(p) ?? 0;
      if (field.isNotEmpty && rank > first) continue;
      final int tier = _tierOf(p, who);
      if (field.isNotEmpty && rank == first && tier > best) continue;
      if (field.isEmpty || rank < first || tier < best) {
        first = rank;
        best = tier;
        field = [];
      }
      field.add(p);
    }
    final Map<String, double> left = {};
    for (final Pill p in field) {
      left[p.topic] = (left[p.topic] ?? 0) + _headOf(p);
    }
    final FlowPart part = only ?? partAt(before.length);
    final Map<String, double> gone = part == FlowPart.mine && tiles
        ? _passedOver(before, who)
        : const {};
    Pill? next;
    int least = 9;
    double soonest = double.infinity;
    for (final Pill p in field) {
      final int breach = _breachOf(p, before);
      if (breach > least) continue;
      final double w =
          _weigh(part, p, who, before, gone) *
          (oneSubject || part == FlowPart.everybody ? 1 : 100 / left[p.topic]!);
      final double lot = _lots[p.id] ??= -math.log(
        (stableHash('$seed:${p.id}') % 1000003 + 1) / 1000005,
      );
      final double at = lot / math.max(w, 1e-9);
      if (breach < least || at < soonest) {
        least = breach;
        soonest = at;
        next = p;
      }
    }
    return next;
  }

  static const int _tiers = 7;

  /// Good cards before the ones nobody has judged, each part with the ones
  /// not shown yet first; then what the page shows elsewhere, and what the
  /// reader turned off.
  int _tierOf(Pill p, FlowReader who) {
    if (who.genresOff.contains(p.genre) ||
        (p.strand.isNotEmpty && who.strandsOff.contains(p.strand))) {
      return 6;
    }
    final bool good = markOf(p) > 0;
    if (last.contains(p.id)) return good ? 4 : 5;
    final bool shown = who.shown.contains(p.id) || passed.contains(p.id);
    return (good ? 0 : 2) + (shown ? 1 : 0);
  }

  /// Whether [p] stands too near one like it: 2 on its strand, 1 on its
  /// subject or its genre, 0 on nothing.
  int _breachOf(Pill p, List<Pill> before) {
    final int n = before.length;
    int breach = 0;
    for (int back = 1; back <= kStrandApart && back <= n; back++) {
      final Pill d = before[n - back];
      if (p.strand.isNotEmpty && p.strand == d.strand) return 2;
      if (!oneSubject && back <= kTopicApart && p.topic == d.topic) breach = 1;
      if (back <= (oneSubject ? 2 : kGenreApart) &&
          p.genre.isNotEmpty &&
          p.genre == d.genre) {
        breach = 1;
      }
    }
    return breach;
  }

  double _weigh(
    FlowPart part,
    Pill p,
    FlowReader who,
    List<Pill> before,
    Map<String, double> gone,
  ) {
    double w = switch (part) {
      // The taste counts for less than on a day's own five, where there is
      // one card to choose and not a hundred: at its full strength it would
      // deal its favourite corner out before anything else.
      FlowPart.mine =>
        math.pow(_asked(p, who), kMineSharp) *
            (_likes[p.id] ??= math.pow(leanOf(p, who.taste), 0.7).toDouble()) *
            _echo(p, who) *
            (gone[p.topic] ?? 1) *
            (gone[p.genre] ?? 1),
      FlowPart.everybody =>
        (markOf(p) >= 2 ? 3.0 : 1.0) *
            (1 + (who.held[p.id] ?? 0)) *
            (_isOff(p, who) ? kOffKept : 1),
      FlowPart.fresh =>
        (_isOff(p, who) ? kOffKept : 1) /
            ((1 + (oneSubject ? 0 : who.metTopics[p.topic] ?? 0)) *
                (1 + 2 * (who.metStrands[p.strand] ?? 0))),
    };
    w *= (near?.call(p) ?? 1) * _headOf(p);
    for (int back = 1; back <= 3 && back <= before.length; back++) {
      w *= besides(p, before[before.length - back]);
    }
    return w;
  }

  /// What [p]'s question is worth where it goes by as a tile
  /// ([kHeadline]); 1 where it does not.
  double _headOf(Pill p) => !tiles
      ? 1
      : _heads[p.id] ??= math
            .pow(
              kHeadline[headlineCost(p.question)],
              kFlowHeadlines.value / 100,
            )
            .toDouble();

  /// How far the reader's mix is sharpened where a card is theirs: of twenty
  /// subjects on and three of them loved, half of these cards are of the
  /// three. As the mix stands it would be one in four, which nobody would
  /// call theirs.
  static const double kMineSharp = 2.5;

  /// The least a subject is asked for, and what is left of one turned down
  /// to it where a card is not chosen for the reader: everybody's best and a
  /// corner not met yet may still be of it, now and then.
  static const double kLeastAsked = 0.02;
  static const double kOffKept = 0.2;

  /// How much of its subject the reader asks for. Thinking, which the wheel
  /// does not hold, half of what the subject held highest is; a subject
  /// turned down to nothing, hardly.
  double _asked(Pill p, FlowReader who) {
    if (oneSubject || who.weights.isEmpty) return 1;
    final String? key = _keyOf[p.topic];
    final double? said = who.weights[key];
    if (said == null && key == 'thinking') {
      return who.weights.values.reduce(math.max) / 2;
    }
    return math.max(said ?? 0, kLeastAsked);
  }

  bool _isOff(Pill p, FlowReader who) => _asked(p, who) <= kLeastAsked;

  /// How much more a card comes for being like the ones reached for a
  /// moment ago, the last one most.
  double _echo(Pill p, FlowReader who) {
    final double power = kFlowEcho.value / 100;
    if (power <= 0) return 1;
    double more = 0, fade = 1;
    for (final Pill d in who.reached.take(kEchoes)) {
      double alike = 0;
      if (!oneSubject && d.topic == p.topic) alike += kEchoTopic;
      if (d.genre.isNotEmpty && d.genre == p.genre) alike += kEchoGenre;
      if (d.principle != Principle.none && d.principle == p.principle) {
        alike += kEchoMove;
      }
      more += alike * fade;
      fade *= kEchoFade;
    }
    return 1 + math.min(more, kEchoMost) * power;
  }

  /// What going by unopened leaves of a subject, and of a genre, of the
  /// cards laid [before] ([kSeenLately]): opened about as often as a tile
  /// is, all of it; more often, more; never, less and less. The last few
  /// have hardly been seen yet.
  Map<String, double> _passedOver(List<Pill> before, FlowReader who) {
    final Set<String> reached = {for (final Pill p in who.reached) p.id};
    final Map<String, int> seen = {}, opened = {};
    final int seenBy = math.max(0, before.length - 4);
    for (final Pill p
        in before.take(seenBy).skip(math.max(0, seenBy - kSeenLately))) {
      final bool open = reached.contains(p.id);
      for (final String of in [
        if (!oneSubject) p.topic,
        if (p.genre.isNotEmpty) p.genre,
      ]) {
        seen[of] = (seen[of] ?? 0) + 1;
        if (open) opened[of] = (opened[of] ?? 0) + 1;
      }
    }
    return {
      for (final MapEntry<String, int> e in seen.entries)
        e.key: (((opened[e.key] ?? 0) + 1.5) / (0.12 * e.value + 1.5)).clamp(
          0.3,
          2.0,
        ),
    };
  }
}
