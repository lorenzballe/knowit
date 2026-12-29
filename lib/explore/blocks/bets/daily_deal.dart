/// The day's challenges, dealt from the date alone: Today's five at the top
/// of Explore for every subject, five cards each from another subject, and
/// Today's three at the top of each subject's page, three of that subject.
/// The same on every phone that holds the same cards, whatever its reader
/// has read: nothing here looks at the reader.
///
/// The cards chosen by hand (`pick` in the bank) come first: they are a
/// tenth of what could be asked, and the day's games open Explore. Today's
/// five take each subject's in turn, one each time they come round to it, so
/// none is back before all of them have been; a subject with few is made up
/// to a dozen with its shortest questions.
///
/// Each subject's cards stand round a circle, each at a place drawn from its
/// own id, and the day starts somewhere on it. The start moves by the golden
/// ratio from one day to the next, round the whole circle, so it comes back
/// near a card only after many days. A subject's three are of those next
/// after the start, the chosen ones before the others, and never the five's
/// card of the day. A mark set or taken away in the bank is all it takes to
/// change what is asked: the bank reaches every phone with no build.
library;

import 'dart:math' as math;

import '../../../data/explore_mix.dart' show subjectKeyOf;
import '../../../data/goals.dart';
import '../../../data/pill_bank.dart';
import '../../../data/pills_repository.dart' show dateKey, headlineCost;
import '../../../data/topics.dart';
import '../../../models/pill.dart';
import 'answers.dart';
import 'deal.dart' show answerOf;

/// How a card of the day's challenges is played.
enum DailyKind {
  /// One of two or three options, tapped and locked in.
  pick,

  /// A share from 0 to 100%, set on the track and locked in.
  share,
}

/// How [p] is played among the day's challenges, or null when it is not one
/// they can ask: a pick of two or three options, or a share the card has
/// typed or estimated. Not a card for grown-ups, whose page is its own, or
/// about a place, since the challenges are everybody's.
DailyKind? dailyKindOf(Pill p) {
  if (p.mature || p.web != null || p.isAboutAPlace || p.book != null) {
    return null;
  }
  switch (p.challenge) {
    case PickOne(:final options):
      return options.length >= 2 && options.length <= 3 ? DailyKind.pick : null;
    case TypeNumber() || Estimate():
      final BetAnswer? a = answerOf(p);
      return a != null && a.share && !a.isPick ? DailyKind.share : null;
    case NoChallenge() || TakeASide() || PageJudged():
      return null;
  }
}

/// The two games: the five on Explore for every subject, and each
/// subject's three.
enum DailyGameKind { five, three }

/// One of the day's games: which, on which day, for which subject.
class DailyGame {
  const DailyGame._(this.kind, this.day, this.subject, [this._size]);

  /// Today's five on [day]; [size] cards where the remote slot says
  /// another number (daily_slot.dart).
  factory DailyGame.five(String day, {int? size}) =>
      DailyGame._(DailyGameKind.five, day, null, size);

  /// Today's three of [subject] (a key: `science`) on [day]; [size] cards
  /// where the remote slot says another number.
  factory DailyGame.three(String day, String subject, {int? size}) =>
      DailyGame._(DailyGameKind.three, day, subject, size);

  final int? _size;

  final DailyGameKind kind;

  /// The day, `yyyy-mm-dd` on the phone's calendar.
  final String day;

  /// The subject's key, for a subject's three.
  final String? subject;

  /// How many cards it asks.
  int get size => _size ?? standardSize;

  /// How many cards the game asks when nothing says otherwise, and the
  /// only number the server counts (functions/src/daily.ts, SIZE).
  int get standardSize => kind == DailyGameKind.five ? 5 : 3;

  /// Whether the server can count a play of [cards]: as many as it counts
  /// for the game, one a subject for the five, all of the subject for a
  /// three. A slot of another number is played and scored on the phone
  /// alone.
  bool countable(List<Pill> cards) {
    if (cards.length != standardSize) return false;
    final Set<String> subjects = {for (final Pill p in cards) subjectKeyOf(p)};
    return kind == DailyGameKind.five
        ? subjects.length == cards.length
        : subjects.length == 1 && subjects.first == subject;
  }

  /// The most it can score: a hundred a card.
  int get max => size * 100;

  /// What the server calls the game: `five` or `three`.
  String get name => kind.name;

  /// What the phone keeps the game's score under, beside the day:
  /// `five`, or `three-science`.
  String get id => subject == null ? name : '$name-$subject';

  /// The name the counts of everybody who played [ids] today are kept
  /// under (functions/src/daily.ts, gameKey): the day, the game and the
  /// cards, so two phones that were dealt different cards — one a bank
  /// behind — are never counted as one game.
  String keyFor(Iterable<String> ids) =>
      '$day~$name~${(ids.toList()..sort()).join(',')}';
}

/// The first day the days are counted from.
final DateTime _epoch = DateTime.utc(2026, 1, 1);

/// How far the start moves round each subject's circle from one day to the
/// next: the golden ratio's fraction, the step that leaves the fewest days
/// between two starts that fall close together.
const double _step = 0.6180339887498949;

/// [date] as a day number: days since the first of January 2026 on the
/// calendar, whatever the clocks did in between.
int dailyDayOf(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day).difference(_epoch).inDays;

/// How many cards of a subject Today's five go through before one is back:
/// the ones chosen by hand, or this many where those are fewer. The same on
/// every phone and on the site, which deals the day from the build, so not a
/// number of the remote document's.
const int kFiveTurns = 12;

/// How many days a subject's chosen cards are to last in its three: a
/// subject with eighteen gives three a day, one with six gives one.
const int kThreeSpan = 6;

/// The deal of the day's challenges.
abstract final class DailyDeal {
  static List<Pill>? _bank;
  static final Map<String, List<(double, Pill)>> _circles = {};
  static final Map<String, List<Pill>> _turns = {};
  static List<String>? _order;

  static void _of(List<Pill> bank) {
    if (identical(bank, _bank)) return;
    _bank = bank;
    _circles.clear();
    _turns.clear();
  }

  /// [subject]'s cards that can be played, round its circle: each at a
  /// place drawn from its id, in the order of their places; only the ones
  /// chosen by hand where [chosen]. Worked out once for a bank.
  static List<(double, Pill)> _circle(
    String subject,
    List<Pill> bank, {
    bool chosen = false,
  }) {
    _of(bank);
    return _circles[chosen ? '$subject, chosen' : subject] ??= [
      for (final Pill p in bank)
        if ((!chosen || p.pick > 0) &&
            subjectKeyOf(p) == subject &&
            dailyKindOf(p) != null)
          (betUnit('daily:${p.id}'), p),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
  }

  /// [subject]'s cards in the order the five take them, one at a time each
  /// time they come round to it: its chosen ones round the circle, then, up
  /// to [kFiveTurns], those that make the best headline.
  static List<Pill> _inTurn(String subject, List<Pill> bank) {
    _of(bank);
    return _turns[subject] ??= () {
      final List<Pill> out = [
        for (final (_, Pill p) in _circle(subject, bank, chosen: true)) p,
      ];
      if (out.length < kFiveTurns) {
        final List<Pill> rest = [
          for (final (_, Pill p) in _circle(subject, bank))
            if (p.pick <= 0) p,
        ];
        out.addAll(_asAsked(rest).take(kFiveTurns - out.length));
      }
      return out;
    }();
  }

  /// [cards] in the order they are best asked: the easy before the hard, and
  /// of two alike the one whose question is a headline first; else as they
  /// were.
  static List<Pill> _asAsked(List<Pill> cards) {
    int cost(Pill p) => p.difficulty.index * 2 + headlineCost(p.question);
    final List<(int, int, Pill)> ranked = [
      for (final (int i, Pill p) in cards.indexed) (cost(p), i, p),
    ]..sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);
    return [for (final (_, _, Pill p) in ranked) p];
  }

  /// The subjects in the order Today's five comes to them: fixed, so every
  /// subject comes round as often as every other.
  static List<String> get _subjects => _order ??= kTopics.keys.toList()
    ..sort(
      (a, b) =>
          betUnit('daily-subject:$a').compareTo(betUnit('daily-subject:$b')),
    );

  /// The first [count] of [subject]'s cards after [date]'s start on its
  /// circle; fewer when it has fewer.
  static List<Pill> run(
    String subject,
    DateTime date,
    int count, {
    List<Pill>? bank,
  }) {
    final List<(double, Pill)> circle = _circle(
      subject,
      bank ?? PillBank.cards,
    );
    if (circle.isEmpty) return const [];
    final double turn =
        dailyDayOf(date) * _step + betUnit('daily-start:$subject');
    final double start = turn - turn.floorToDouble();
    int at = circle.indexWhere((c) => c.$1 >= start);
    if (at < 0) at = 0;
    return [
      for (int k = 0; k < count && k < circle.length; k++)
        circle[(at + k) % circle.length].$2,
    ];
  }

  /// Today's three of [subject] on [date], the same for everybody: as
  /// [personal] deals them to a reader it knows nothing of. Fewer than three
  /// only for a subject without them.
  static List<Pill> three(DateTime date, String subject, {List<Pill>? bank}) =>
      personal(date, subject, const DailyReader(), bank: bank);

  /// Today's three of [subject] on [date] picked for one reader, from its
  /// cards in the order they stand after the day's start: of the next few
  /// they have not read or answered, those nearest the level their answers
  /// in the subject show, of the areas they aim at and with a short
  /// question; when they have been through them all, the day's first again.
  /// Never the five's card of the subject.
  ///
  /// The ones chosen by hand come first, all three of a subject that has
  /// many, one a day of a subject with few ([kThreeSpan]), so that the page
  /// opens on one of them and on another tomorrow.
  ///
  /// The same all day for the same reader, since the circle and the reader's
  /// past are; [count] of them, or as many as the subject has.
  static List<Pill> personal(
    DateTime date,
    String subject,
    DailyReader reader, {
    int count = 3,
    List<Pill>? bank,
  }) {
    final List<Pill> cards = bank ?? PillBank.cards;
    final Pill? fives = five(
      date,
      bank: cards,
    ).where((p) => subjectKeyOf(p) == subject).firstOrNull;
    final List<Pill> all = [
      for (final Pill p in run(subject, date, cards.length, bank: cards))
        if (!identical(p, fives)) p,
    ];
    if (all.length <= count) return run(subject, date, count, bank: cards);
    // The chosen ones in turn, not from the day's start on the circle: of a
    // few cards, that one came back to the same two for a week.
    final List<(double, Pill)> kept = _circle(subject, cards, chosen: true);
    final int some = math.min(count, (kept.length / kThreeSpan).ceil());
    final List<Pill> chosen = [
      for (int i = 0; i < kept.length; i++)
        kept[(dailyDayOf(date) * some + i) % kept.length].$2,
    ]..removeWhere((p) => identical(p, fives));

    final Difficulty level = reader.levelIn(subject, cards);
    bool fresh(Pill p) =>
        !reader.seen.contains(p.id) && !reader.answered.containsKey(p.id);
    int score(Pill p) {
      final int off = (p.difficulty.index - level.index).abs();
      return 4 -
          2 * off +
          (reader.aims.any((g) => (g.fitOf(p) ?? 3) < 2) ? 2 : 0) -
          headlineCost(p.question);
    }

    final List<Pill> out = [];
    for (final (List<Pill> from, int upTo) in [(chosen, some), (all, count)]) {
      final int most = upTo - out.length;
      // Two more than it needs to choose among, and only where there are
      // many: the best of a few would be the same ones every day.
      final int spare = from.length > kFiveTurns ? 2 : 0;
      final List<(int, int, Pill)> near = [
        for (final (int i, Pill p)
            in from
                .where((p) => fresh(p) && !out.contains(p))
                .take(most + spare)
                .indexed)
          (score(p), i, p),
      ]..sort((a, b) => a.$1 != b.$1 ? b.$1 - a.$1 : a.$2 - b.$2);
      out.addAll(_asAsked([for (final (_, _, Pill p) in near.take(most)) p]));
    }
    return [
      ...out,
      ...all.where((p) => !out.contains(p)).take(count - out.length),
    ];
  }

  /// Today's five on [date]: five subjects in their turn, five a day round
  /// the subjects, and from each the next of its own ([_inTurn]), never one
  /// of its three; from the easiest question to the hardest. A subject with
  /// too few cards gives its turn to the next.
  static List<Pill> five(DateTime date, {List<Pill>? bank}) {
    final List<Pill> from = bank ?? PillBank.cards;
    final List<String> order = _subjects;
    final int n = order.length;
    final int first = 5 * dailyDayOf(date);
    final List<Pill> out = [];
    for (int k = 0; out.length < 5 && k < n; k++) {
      // Dart's own remainder is never below nothing, and its division is
      // rounded towards it: a day before the first is a turn before it too.
      final int turn = ((first + k) / n).floor();
      final String subject = order[(first + k) % n];
      if (_circle(subject, from).length < 4) continue;
      final List<Pill> own = _inTurn(subject, from);
      out.add(own[turn % own.length]);
    }
    return _asAsked(out);
  }

  /// The day's key for [date] on the phone's calendar: `yyyy-mm-dd`.
  static String dayOf(DateTime date) => dateKey(date);
}

/// What a personal deal knows of the reader: what they read, what they
/// answered, and the areas they aim at.
class DailyReader {
  const DailyReader({
    this.seen = const {},
    this.answered = const {},
    this.aims = const [],
  });

  final Set<String> seen;

  /// Each card answered, by id: what was said.
  final Map<String, String> answered;
  final List<Goal> aims;

  /// The level [subject] is pitched at for the reader: easy until five of
  /// its cards are answered, then by how many of them were right: hard from
  /// three in four, medium from one in two.
  Difficulty levelIn(String subject, List<Pill> bank) {
    int n = 0;
    int right = 0;
    for (final MapEntry<String, String> a in answered.entries) {
      final Pill? p = PillBank.byId(a.key);
      if (p == null || subjectKeyOf(p) != subject) continue;
      n++;
      if (p.challenge.accepts(a.value)) right++;
    }
    if (n < 5) return Difficulty.easy;
    final double share = right / n;
    return share >= 0.75
        ? Difficulty.hard
        : share >= 0.5
        ? Difficulty.medium
        : Difficulty.easy;
  }
}
