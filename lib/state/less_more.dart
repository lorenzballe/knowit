/// "Less like this" and "more like this", counted: what the swipes down add
/// up to, what a week of reading points at, and the three loves of the first
/// run read as weights on the mix. Pure: AppState keeps the facts and calls
/// in here; nothing here reads the disk or the server.
library;

import '../data/genres.dart';
import '../data/topics.dart';
import 'reading_log.dart';

/// The subject most of [subjects] (newest last) say "less" of; a tie goes to
/// the newest. Null for none.
String? mostSaid(List<String> subjects) {
  if (subjects.isEmpty) return null;
  final Map<String, int> n = {};
  for (final String s in subjects) {
    n[s] = (n[s] ?? 0) + 1;
  }
  String best = subjects.last;
  for (final String s in subjects.reversed) {
    if (n[s]! > n[best]!) best = s;
  }
  return best;
}

/// [weights] with [subject] cut to [pct] percent of itself, never under the
/// dealer's floor: it is dealt less, never never.
Map<String, double> cutTo(
  Map<String, double> weights,
  String subject,
  int pct,
) => {
  for (final e in weights.entries)
    e.key: e.key == subject
        ? (e.value * pct / 100).clamp(0.08, 3.0).toDouble()
        : e.value,
};

/// A week of [cards] cards shared out by [weights], largest remainder, over
/// the subjects on the wheel (Thinking is in every week and on no wheel).
Map<String, int> weekOf(Map<String, double> weights, {int cards = 35}) {
  final Map<String, double> w = {
    for (final e in weights.entries)
      if (e.key != 'thinking' && e.value > 0 && kTopics.containsKey(e.key))
        e.key: e.value,
  };
  final double sum = w.values.fold(0.0, (a, b) => a + b);
  if (sum <= 0) return const {};
  final Map<String, int> out = {};
  final List<MapEntry<String, double>> rest = [];
  int given = 0;
  for (final e in w.entries) {
    final double exact = e.value / sum * cards;
    out[e.key] = exact.floor();
    given += exact.floor();
    rest.add(MapEntry(e.key, exact - exact.floor()));
  }
  rest.sort((a, b) => b.value.compareTo(a.value));
  for (int i = 0; given < cards && i < rest.length; i++, given++) {
    out[rest[i].key] = out[rest[i].key]! + 1;
  }
  return out;
}

/// The subject that gains most from [before] to [after], other than [not]:
/// the "more" of "less X, more Y". Ties go to the larger week.
String? mostGained(
  Map<String, int> before,
  Map<String, int> after, {
  required String not,
}) {
  String? best;
  int gain = -1 << 30;
  for (final e in after.entries) {
    if (e.key == not) continue;
    final int g = e.value - (before[e.key] ?? 0);
    if (best == null || g > gain || (g == gain && e.value > after[best]!)) {
      best = e.key;
      gain = g;
    }
  }
  return best;
}

/// The genre (by [Genre.id]) of each card id, as [genreOf] knows it.
typedef GenreOf = String? Function(String cardId);

/// This week's most read-to-the-end genre: the one with the most cards
/// whose back was read to its end ([CardReadEntry.held]) since [sinceSec],
/// at least [min] of them, leaving out [skip]. Null when nothing qualifies.
({String genre, int n})? mostFinished(
  List<CardReadEntry> log, {
  required int sinceSec,
  required int min,
  required GenreOf genreOf,
  Set<String> skip = const {},
}) {
  final Map<String, Set<String>> by = {};
  for (final CardReadEntry e in log) {
    if (e.at < sinceSec || !e.held) continue;
    final String? g = genreOf(e.id);
    if (g == null || g.isEmpty || skip.contains(g)) continue;
    by.putIfAbsent(g, () => {}).add(e.id);
  }
  String? best;
  for (final e in by.entries) {
    if (best == null || e.value.length > by[best]!.length) best = e.key;
  }
  if (best == null || by[best]!.length < min) return null;
  return (genre: best, n: by[best]!.length);
}

/// The first run's loves as weights: every other subject on the wheel at
/// [pct] percent of where it was, the loved at full. An empty wheel is
/// every subject in [keys] at full. The ratio is what the old runtime
/// "love lean" gave, now visible on the wheel and the reader's to move.
/// Scaled, not capped, so what the wheel already said of the others (the
/// first run's "why", lib/state/personal_answers.dart) is still told apart.
///
/// [before] is the loves the wheel was last seeded for. Answering again
/// moves only what changed: a subject newly loved goes to full, one no
/// longer loved to [pct] percent of where it was, and the rest stay where
/// the reader left them, so the same answer twice gives the same wheel.
Map<String, double> seededBy(
  Map<String, double> weights,
  List<String> loved, {
  required Iterable<String> keys,
  required int pct,
  List<String> before = const [],
}) {
  if (loved.isEmpty) return weights;
  final bool first = before.isEmpty || weights.isEmpty;
  final Map<String, double> base = weights.isEmpty
      ? {for (final k in keys) k: 1.0}
      : weights;
  double less(double v) => (v * pct / 100).clamp(0.08, 1.0).toDouble();
  return {
    for (final e in base.entries)
      e.key: loved.contains(e.key)
          ? (first || !before.contains(e.key) ? 1.0 : e.value)
          : (first || before.contains(e.key) ? less(e.value) : e.value),
  };
}
