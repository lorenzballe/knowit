/// How the reader's gestures become a taste, and how a day's five are put
/// in order, on the phone.
///
/// A gesture is worth points, for or against the card it was made on; a
/// card met in silence is worth none, which says a little too. The liking
/// of each trait of the cards — the subject, the genre, the mood — is what
/// best explains all of them together ([learnTaste]), the same sums the
/// server does (functions/src/taste.ts).
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../models/pill.dart';
import '../state/reading_log.dart';

/// What each gesture is worth.
const double kLikedPoints = 2;
const double kSavedPoints = 2;
const double kHeldPoints = 1;
const double kSkippedPoints = -1;
const double kThrownPoints = -2;

/// A card opened of the reader's own choice, from a page of many: what the
/// server's trace says of it too (TRACE_POINTS, functions/src/profile.ts).
const double kReachedPoints = 1;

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

/// How far each kind of trait can explain a liking, as a variance: what a
/// card is about first, how it is told after.
const Map<String, double> kTraitVariance = {
  'topic': 0.25,
  'genre': 0.35,
  'strand': 0.2,
  'hook': 0.1,
  'mood': 0.1,
  'era': 0.03,
  'region': 0.03,
  'numeracy': 0.03,
  'abstraction': 0.03,
};

/// The reader's own habit of liking, or of throwing: explained away, never
/// a taste.
const double _habitVariance = 1;

/// How little a card's points are trusted: a like or a throw, a card held
/// or passed over, a card met in silence.
const double _noiseStrong = 0.6;
const double _noiseWeak = 1.8;
const double _noiseSilent = 5;

/// The most cards learned from: the latest gestures, then the latest cards
/// met.
const int kMostLearned = 240;

/// The liking of every trait of the cards in [points] (card id to what its
/// gestures came to, 0 for one met in silence), times [power]: a ridge
/// regression over all the cards met, solved exactly in the cards' own
/// space. A subject's is under `topic:` and its key, read by the mix
/// (AppState.leanedWeights) and not by [leanOf]. [topicKey] is a card's
/// subject by key.
Map<String, double> learnTaste(
  Map<String, double> points,
  Pill? Function(String id) card, {
  required String? Function(Pill card) topicKey,
  required double power,
}) {
  final List<(Pill, double)> strong = [];
  final List<(Pill, double)> silent = [];
  points.forEach((id, pts) {
    final Pill? p = card(id);
    if (p != null) (pts == 0 ? silent : strong).add((p, pts));
  });
  if (strong.isEmpty || power <= 0) return const {};
  final List<(Pill, double)> told = strong.sublist(
    math.max(0, strong.length - kMostLearned),
  );
  final int room = kMostLearned - told.length;
  final List<(Pill, double)> seen = [
    ...silent.sublist(math.max(0, silent.length - room)),
    ...told,
  ];
  final int n = seen.length;
  double variance(String t) =>
      kTraitVariance[t.substring(0, t.indexOf(':'))] ?? 0.03;
  final List<Set<String>> traits = [
    for (final (Pill p, _) in seen) {'topic:${topicKey(p)}', ...p.traits},
  ];
  // The cards against each other: what two of them share, by how much it
  // can explain, and the Cholesky of it as it goes.
  final List<Float64List> l = [];
  for (int i = 0; i < n; i++) {
    final double pts = seen[i].$2;
    final Float64List row = Float64List(i + 1);
    for (int j = 0; j <= i; j++) {
      double k = _habitVariance;
      for (final String t in traits[i]) {
        if (traits[j].contains(t)) k += variance(t);
      }
      final Float64List other = i == j ? row : l[j];
      for (int m = 0; m < j; m++) {
        k -= row[m] * other[m];
      }
      if (i == j) {
        k += pts == 0
            ? _noiseSilent
            : pts.abs() >= kLikedPoints
            ? _noiseStrong
            : _noiseWeak;
        row[j] = math.sqrt(math.max(1e-9, k));
      } else {
        row[j] = k / other[j];
      }
    }
    l.add(row);
  }
  final Float64List a = Float64List(n);
  for (int i = 0; i < n; i++) {
    double v = (seen[i].$2 / 2).clamp(-1.0, 1.0);
    for (int m = 0; m < i; m++) {
      v -= l[i][m] * a[m];
    }
    a[i] = v / l[i][i];
  }
  for (int i = n - 1; i >= 0; i--) {
    double v = a[i];
    for (int m = i + 1; m < n; m++) {
      v -= l[m][i] * a[m];
    }
    a[i] = v / l[i][i];
  }
  final Map<String, double> out = {};
  for (int i = 0; i < n; i++) {
    for (final String t in traits[i]) {
      out[t] = (out[t] ?? 0) + power * a[i] * variance(t);
    }
  }
  return out;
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
