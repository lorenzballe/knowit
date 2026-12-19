/// How the reader's gestures become a lean, and how a day's five are put
/// in order: the first part of the one dealer the design describes
/// (docs/cards/design), on the phone.
///
/// A gesture is worth points, for or against the card it was made on. A
/// trait of that card — its genre, its mood, its subject — keeps two
/// sums, the points for and the points against, and how many gestures
/// fed them. Its liking is `(for + 2) / (for + against + 4)`: a half
/// while nothing is known, and never all the way to one or to nothing on
/// a single tap. How far that is believed is `n / (n + 8)`: one gesture
/// barely counts, eight count for half, and no number of them makes it
/// certain. The two together are the lean, from -1 to 1.
library;

import 'dart:math' as math;

import '../models/pill.dart';
import '../state/reading_log.dart';

/// What each gesture is worth.
const double kLikedPoints = 2;
const double kSavedPoints = 2;
const double kHeldPoints = 1;
const double kSkippedPoints = -1;
const double kThrownPoints = -2;

/// And what a read says without a word: gone back to, an answer changed
/// before it was given, held to its end, passed over unread.
const double kRereadPoints = 3;
const double kChangedPoints = 2;

/// A read counts half after this many days, a quarter after twice as many.
const int kHalfLifeDays = 30;

/// What the reads in [log] came to, card by card, each read fading with
/// its age at [now] (seconds since the epoch): a card read again, an
/// answer changed, a card held, a card passed over.
Map<String, double> readPoints(List<CardReadEntry> log, int now) {
  final Map<String, double> out = {};
  for (final CardReadEntry e in log) {
    double points = 0;
    if (e.reread) {
      points += kRereadPoints;
    } else if (e.held) {
      points += kHeldPoints;
    } else if (e.skipped) {
      points += kSkippedPoints;
    }
    if (e.changed > 0) points += kChangedPoints;
    if (points == 0) continue;
    final double days = math.max(0, now - e.at) / 86400;
    out[e.id] = (out[e.id] ?? 0) + points * math.pow(0.5, days / kHalfLifeDays);
  }
  return out;
}

/// How much each kind of trait moves the draw, the subject being 1.
const Map<String, double> kTraitWeight = {
  'genre': 0.6,
  'strand': 0.6,
  'hook': 0.5,
  'mood': 0.5,
  'era': 0.3,
  'region': 0.3,
  'numeracy': 0.3,
  'abstraction': 0.3,
};

/// The points for and against one trait, and the gestures behind them.
class Tally {
  double good = 0;
  double bad = 0;
  int n = 0;

  void add(double points) {
    if (points >= 0) {
      good += points;
    } else {
      bad -= points;
    }
    n++;
  }

  /// From 0 to 1, a half while nothing is known.
  double get liking => (good + 2) / (good + bad + 4);

  /// From 0 towards 1 as the gestures add up.
  double get certainty => n / (n + 8);

  /// From -1 to 1: the liking around its middle, as far as it is believed.
  double get lean => (liking * 2 - 1) * certainty;
}

/// The lean on every trait of the cards in [points] (card id to the points
/// its gestures came to), each scaled by its kind's weight ([kTraitWeight]).
/// [also] is added as it is: what the reader said outright.
Map<String, double> tasteFrom(
  Map<String, double> points,
  Pill? Function(String id) card, {
  Map<String, double> also = const {},
}) {
  final Map<String, Tally> tallies = {};
  points.forEach((id, pts) {
    for (final String trait in card(id)?.traits ?? const <String>[]) {
      (tallies[trait] ??= Tally()).add(pts);
    }
  });
  final Map<String, double> out = {...also};
  tallies.forEach((trait, t) {
    final double weight = kTraitWeight[trait.split(':').first] ?? 0.3;
    final double lean = t.lean * weight;
    if (lean != 0) out[trait] = (out[trait] ?? 0) + lean;
  });
  return out;
}

/// The lean on each subject, by whatever [subject] names it, from -1 to 1.
Map<String, double> subjectLeans(
  Map<String, double> points,
  String? Function(String id) subject,
) {
  final Map<String, Tally> tallies = {};
  points.forEach((id, pts) {
    final String? key = subject(id);
    if (key != null) (tallies[key] ??= Tally()).add(pts);
  });
  return {for (final e in tallies.entries) e.key: e.value.lean};
}

/// The day's five in the order of a day: an opening that asks nothing and
/// is the reader's own, the day's challenge second, something from outside
/// their habits in the middle, the card most theirs fourth, and a close —
/// the debate when the day has one, a read otherwise.
///
/// [liking] is how much a card is the reader's, higher is more. The same
/// five in, the same five out: only the order changes, and a day of fewer
/// than five is left as it came.
List<Pill> arrangeByRoles(List<Pill> cards, double Function(Pill) liking) {
  if (cards.length != 5) return cards;
  final List<Pill> left = [...cards];
  Pill take(int Function(Pill a, Pill b) better, [bool Function(Pill)? of]) {
    final List<Pill> pool = [...left.where(of ?? (_) => true)];
    final List<Pill> from = pool.isEmpty ? left : pool;
    Pill best = from.first;
    for (final Pill p in from.skip(1)) {
      if (better(p, best) > 0) best = p;
    }
    left.remove(best);
    return best;
  }

  int byLiking(Pill a, Pill b) => liking(a).compareTo(liking(b));
  int byEase(Pill a, Pill b) =>
      b.difficulty.index.compareTo(a.difficulty.index);

  final Pill close = take(byEase, (p) => p.challenge is TakeASide);
  final bool debate = close.challenge is TakeASide;
  if (!debate) left.add(close);
  // The opening: a read, drawn when there is one, and the reader's own.
  final Pill opening = take((a, b) {
    final int drawn = (a.hasPage ? 1 : 0).compareTo(b.hasPage ? 1 : 0);
    return drawn != 0 ? drawn : byLiking(a, b);
  }, (p) => !p.asksSomething);
  // The challenge: the hardest question the day marks.
  final Pill challenge = take(
    (a, b) => a.difficulty.index.compareTo(b.difficulty.index),
    (p) => p.asksSomething && p.isGraded,
  );
  final Pill last = debate ? close : take(byEase, (p) => !p.asksSomething);
  // Of the two left, the one least theirs is the discovery.
  final Pill discovery = take((a, b) => -byLiking(a, b));
  final Pill mine = left.single;
  return [opening, challenge, discovery, mine, last];
}
