/// What every day is dealt by, whatever the reader's mix and taste.
///
/// The good cards come before the ones nobody has judged; the loved ones a
/// few a day, so they last; the last good ones thinned out rather than gone
/// from one day to the next; one card at least of a subject the reader
/// loves; an easier day after days away, and after one that went badly; and
/// never five cards that are one card told five times.
///
/// The server deals by the same rules (functions/src/deal.ts), and by two
/// more that only it can: what every reader together made of each card, and
/// a card on trial now and then. The phone deals the reader's first week,
/// and any day the server cannot be asked for.
library;

import 'dart:math' as math;

import '../models/pill.dart';
import '../remote/knobs.dart';

/// Whether a good card always comes before one nobody has judged
/// (`deal.goodFirst`). Off, how good a card is only weighs on the draw, as
/// it used to.
const RemoteFlag kGoodFirst = RemoteFlag('deal.goodFirst', fallback: true);

/// How many loved cards a day holds past the first week (`deal.loved`); 0
/// deals them as the draw brings them.
const RemoteNumber kLovedDaily = RemoteNumber(
  'deal.loved',
  fallback: 1,
  min: 0,
  max: 5,
);

/// Over how many days the last good cards of a mix are spread
/// (`deal.pace`); 0 deals them while there are any.
const RemoteNumber kGoodPace = RemoteNumber(
  'deal.pace',
  fallback: 10,
  min: 0,
  max: 60,
);

/// After how many days away the next one is a day of coming back
/// (`deal.away`); 0, never.
const RemoteNumber kAwayDays = RemoteNumber(
  'deal.away',
  fallback: 3,
  min: 0,
  max: 60,
);

/// How far a card like the day's others, and like the last days', waits, in
/// percent (`deal.variety`).
const RemoteNumber kVariety = RemoteNumber(
  'deal.variety',
  fallback: 100,
  min: 0,
  max: 300,
);

/// How many of the cards read last a day steers round.
const int kLately = 10;

/// On a gentle day a hard question is dealt at this much of its weight.
const double kGentleHard = 0.1;

/// A day with this many cards thrown down, or this many answers and none of
/// them right, went badly.
const int kRoughThrows = 2;
const int kRoughAnswers = 2;

/// How good a card is, to the dealer: 2 loved, 1 good, 0 not judged.
int markOf(Pill p) => p.pick;

/// A number for the cards that ask, and one for those that tell.
typedef AskTell = ({int asks, int reads});

/// What is said of a day before a card is drawn: every day is five cards of
/// the same shape, and not every day wants the same five.
class DayRecipe {
  const DayRecipe({
    this.goodFirst = true,
    this.loved,
    this.gentle = false,
    this.back = false,
    this.claimed = const {},
    this.lately = const [],
  });

  /// Whether a good card always comes before one nobody has judged
  /// ([kGoodFirst]).
  final bool goodFirst;

  /// How many of the five are loved ones, while the mix holds one unread;
  /// the others wait their day. There are few of them, and dealt by weight
  /// alone they were gone in a fortnight. Null in the first week, which
  /// spends them: a reader who does not stay will never see the rest.
  final int? loved;

  /// An easier day: no hard question if there is another. For a morning
  /// after days away, and after a day that went badly.
  final bool gentle;

  /// Whether the reader is coming back after days away ([kAwayDays]).
  final bool back;

  /// The subjects the reader loves, by key: one card of the day at least
  /// is of theirs.
  final Set<String> claimed;

  /// The cards read last ([kLately]): the day steers round what is like
  /// them.
  final List<Pill> lately;
}

/// The recipe of the reader's [day]th day (0 the first), [away] days after
/// the last one they finished (null for none), the last one [rough] or not.
DayRecipe recipeFor({
  required int day,
  required int firstWeek,
  required int? away,
  required bool rough,
  bool goodFirst = true,
  Set<String> claimed = const {},
  List<Pill> lately = const [],
}) {
  final int most = kAwayDays.value;
  final bool back = most > 0 && away != null && away > most;
  final int loved = kLovedDaily.value;
  return DayRecipe(
    goodFirst: goodFirst,
    loved: !goodFirst || loved <= 0 || day < firstWeek
        ? null
        : loved + (back ? 1 : 0),
    gentle: back || rough,
    back: back,
    claimed: claimed,
    lately: lately,
  );
}

/// How many of a day's five may be good cards, of those that ask and of
/// those that tell, [left] of them unread: all of them while there are
/// plenty, and fewer a day as the last ones come near ([kGoodPace]), one of
/// each at least while there is one. A mix that ran out of good cards from
/// one day to the next would feel, that day, like an app that has got worse.
AskTell goodToday(AskTell left, {required int asking, required int telling}) {
  final int pace = kGoodPace.value;
  int part(int left, int slots) =>
      pace <= 0 ? slots : math.min(slots, math.max(1, (left / pace).ceil()));
  return (asks: part(left.asks, asking), reads: part(left.reads, telling));
}

/// A question of two answers, True and False.
bool trueOrFalse(Pill p) {
  final Challenge c = p.challenge;
  return c is PickOne &&
      c.options.length == 2 &&
      c.options.first.toLowerCase() == 'true';
}

/// How much of its weight a card keeps beside another of the day that shares
/// this with it: the genre, the move it trains, being a true or false, how
/// it opens, its mood. Five cards of five subjects can still be one card
/// told five times.
const double kAlikeGenre = 0.35;
const double kAlikeMove = 0.6;
const double kAlikeTrueOrFalse = 0.4;
const double kAlikeHook = 0.8;
const double kAlikeMood = 0.85;

/// How alike [c] is to [d], as the share of its weight it keeps beside it.
double besides(Pill c, Pill d) {
  double keep = 1;
  if (c.genre.isNotEmpty && c.genre == d.genre) keep *= kAlikeGenre;
  if (c.principle != Principle.none && c.principle == d.principle) {
    keep *= kAlikeMove;
  }
  if (c.hook.isNotEmpty && c.hook == d.hook) keep *= kAlikeHook;
  if (c.mood.isNotEmpty && c.mood == d.mood) keep *= kAlikeMood;
  if (trueOrFalse(d) && trueOrFalse(c)) keep *= kAlikeTrueOrFalse;
  return keep;
}

/// A card waiting its turn: the least [key] over [keep] goes first.
class _Runner {
  _Runner(this.card, this.key, this.keep);

  final Pill card;
  final double key;
  double keep;
}

/// The draw of a day, a card at a time: of the cards still waiting, the one
/// whose lot over its weight is least, its weight less the more it is like
/// the cards the day already holds, and a little less for the last days'.
///
/// The cards stand in tiers, best first, and [keysOf] gives each card of a
/// tier its place in it (the less, the sooner) when the draw first comes to
/// that tier: a day is most often dealt from the first one or two, and the
/// rest is most of the bank.
class DayRace {
  DayRace(
    this._tiers,
    this.keysOf, {
    Iterable<Pill> held = const [],
    this.lately = const [],
  }) : _held = [...held],
       _power = math.max(0, kVariety.value) / 100,
       _fields = List.filled(_tiers.length, null);

  final List<List<Pill>> _tiers;
  final List<double> Function(int tier, List<Pill> cards) keysOf;

  /// The cards of the last days.
  final List<Pill> lately;
  final List<Pill> _held;
  final double _power;
  final List<List<_Runner>?> _fields;

  int get tiers => _tiers.length;

  double _bent(double keep) =>
      _power == 1 ? keep : math.pow(math.max(1e-6, keep), _power).toDouble();

  List<_Runner> _at(int tier) => _fields[tier] ??= () {
    final List<Pill> cards = _tiers[tier];
    final List<double> keys = keysOf(tier, cards);
    final Set<Pill> gone = _held.toSet();
    final List<_Runner> out = [];
    for (int i = 0; i < cards.length; i++) {
      final Pill c = cards[i];
      if (gone.contains(c)) continue;
      double keep = 1;
      if (_power > 0) {
        for (final Pill d in lately) {
          keep *= math.sqrt(besides(c, d));
        }
        for (final Pill d in _held) {
          keep *= besides(c, d);
        }
        keep = _bent(math.max(1e-6, keep));
      }
      out.add(_Runner(c, keys[i], keep));
    }
    return out;
  }();

  /// The next of [tier] that [may] be taken, or null; it stays in the draw
  /// until it is [take]n.
  Pill? best(int tier, bool Function(Pill) may) {
    Pill? best;
    double least = double.infinity;
    for (final _Runner r in _at(tier)) {
      final double k = r.key / r.keep;
      if (k < least && may(r.card)) {
        least = k;
        best = r.card;
      }
    }
    return best;
  }

  /// Takes [c] out of the draw, and makes the ones like it wait.
  void take(Pill c) {
    _held.add(c);
    for (final List<_Runner>? field in _fields) {
      if (field == null) continue;
      field.removeWhere((r) => identical(r.card, c));
      if (_power == 0) continue;
      for (final _Runner r in field) {
        final double keep = besides(r.card, c);
        if (keep != 1) r.keep *= _bent(keep);
      }
    }
  }

  /// Every card still in the draw, tier by tier, in the order it would come.
  Iterable<Pill> get rest sync* {
    for (int tier = 0; tier < tiers; tier++) {
      final List<_Runner> field = [..._at(tier)]
        ..sort((a, b) => (a.key / a.keep).compareTo(b.key / b.keep));
      yield* field.map((r) => r.card);
    }
  }
}

/// Counts a day's good cards against what it may have of them ([goodToday]).
class GoodRation {
  GoodRation(AskTell? good)
    : _asks = good?.asks ?? 1 << 30,
      _reads = good?.reads ?? 1 << 30;

  int _asks;
  int _reads;

  bool allows(Pill p) =>
      markOf(p) <= 0 || (p.asksSomething ? _asks : _reads) > 0;

  void spend(Pill p) {
    if (markOf(p) <= 0) return;
    p.asksSomething ? _asks-- : _reads--;
  }
}
