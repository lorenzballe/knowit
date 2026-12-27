/// What every player in the app offers the reader in the same way, whether
/// it reads a course's lessons (lib/courses/voice.dart) or a book's summary
/// (lib/books/book_player.dart): the speed, and the sleep timer, set from
/// the same sheet (SleepTimerSheet, lib/courses/voice_player_view.dart), so
/// a course and a book are heard through one player.
library;

import 'package:flutter/foundation.dart';

import '../l10n/app_localizations.dart';

abstract interface class ListenControls implements Listenable {
  /// The speeds offered, slowest first: the same for lessons and books.
  static const List<double> speeds = [0.8, 1, 1.25, 1.5, 1.75, 2];

  /// The speed after [speed], round to the slowest after the fastest.
  static double after(double speed) {
    final int i = speeds.indexOf(speed);
    return speeds[(i + 1) % speeds.length];
  }

  double get speed;
  Future<void> setSpeed(double value);

  /// What the sleep timer has left, or null when it is off or set to the end.
  Duration? get sleepLeft;

  /// How long the sleep timer was set for, when it is set to a time.
  Duration? get sleepFor;

  /// Whether the sleep timer stops the voice at the end of what is heard.
  bool get sleepAtEnd;

  /// What "the end" is called on the sleep timer: "this lesson", "this part",
  /// in the language of [l].
  String endLabel(AppLocalizations l);

  void setSleep({Duration? after, bool atEnd = false});
  void cancelSleep();
}
