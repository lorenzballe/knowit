// Design only, not wired into the app yet: a level per subject that never
// ends. Each level asks a little more than the last (relative, not a fixed
// ladder that runs out), and every few levels the reader moves to a new
// named tier.
import 'package:flutter/material.dart';

/// The named tiers. After the last one the names repeat with a numeral, so
/// the climb has no top: Maestro, Maestro II, Maestro III...
const List<String> kTiers = [
  'Curioso',
  'Appassionato',
  'Esperto',
  'Studioso',
  'Maestro',
];

/// Levels inside each tier: short at first, so the first names come fast.
const List<int> _tierSpan = [2, 3, 4, 5, 6];

/// The tier name for [level] (1-based).
String tierOf(int level) {
  int l = level;
  for (int i = 0; i < _tierSpan.length; i++) {
    if (l <= _tierSpan[i]) return kTiers[i];
    l -= _tierSpan[i];
  }
  final int round = 2 + (l - 1) ~/ 6;
  const List<String> roman = ['II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII'];
  return 'Maestro ${roman[(round - 2).clamp(0, roman.length - 1)]}';
}

/// Cards needed to go from [level] to the next: grows gently, never jumps.
int cardsFor(int level) => 10 + level * 4;

/// A subject as the reader stands in it.
class SubjectLevel {
  final String name;
  final Color color;
  final int level;

  /// Cards done inside the current level.
  final int done;

  const SubjectLevel(this.name, this.color, this.level, this.done);

  int get need => cardsFor(level);
  int get left => need - done;
  double get progress => done / need;
  String get tier => tierOf(level);
}
