/// The week's goal: five days of seven (`weekGoal.days`), Monday to Sunday.
/// A full week earns a jolly, up to two held (`weekGoal.jollyMax`); a jolly
/// covers a day missed, by itself, and keeps the streak. Counted from what
/// the app already writes down: the days finished and the days a jolly
/// covered. All of it is the server's to switch and tune.
library;

import '../data/pills_repository.dart' show dateKey, dayShift;
import '../remote/knobs.dart';

abstract final class WeekGoalKnobs {
  /// The goal, the jollies and the week drawn in Journey and on the
  /// finished day. Off, none of it is shown, earned or spent.
  static const RemoteFlag on = RemoteFlag('weekGoal', fallback: true);

  /// The evening-before reminder, when the week still needs the next day.
  static const RemoteFlag nudge = RemoteFlag('weekGoal.nudge', fallback: true);

  /// Days of seven that make a full week.
  static const RemoteNumber days = RemoteNumber(
    'weekGoal.days',
    fallback: 5,
    min: 1,
    max: 7,
  );

  /// Jollies held at most.
  static const RemoteNumber jollyMax = RemoteNumber(
    'weekGoal.jollyMax',
    fallback: 2,
    min: 0,
    max: 5,
  );

  /// The reminder's hour, the evening before (20 is 20:30).
  static const RemoteNumber nudgeHour = RemoteNumber(
    'weekGoal.nudgeHour',
    fallback: 20,
    min: 17,
    max: 22,
  );
}

/// How a day of the week stands.
enum WeekDay { done, jolly, today, missed, ahead }

/// The Monday of [d]'s week.
DateTime weekStartOf(DateTime d) =>
    DateTime(d.year, d.month, d.day - (d.weekday - DateTime.monday));

/// A week's key: its Monday's date key.
String weekKeyOf(DateTime d) => dateKey(weekStartOf(d));

/// The week round [today], as the reader stands in it.
class WeekGoal {
  WeekGoal({
    required this.today,
    required Iterable<String> completed,
    required Iterable<String> jollyDays,
    required this.goal,
    required this.jollies,
  }) : _done = completed.toSet(),
       _jolly = jollyDays.toSet();

  final DateTime today;
  final Set<String> _done;
  final Set<String> _jolly;
  final int goal;

  /// Jollies held now.
  final int jollies;

  DateTime get start => weekStartOf(today);

  WeekDay dayAt(int i) {
    final DateTime d = dayShift(start, i);
    final String k = dateKey(d);
    if (_done.contains(k)) return WeekDay.done;
    if (_jolly.contains(k)) return WeekDay.jolly;
    final String t = dateKey(today);
    if (k == t) return WeekDay.today;
    return k.compareTo(t) < 0 ? WeekDay.missed : WeekDay.ahead;
  }

  List<WeekDay> get days => [for (int i = 0; i < 7; i++) dayAt(i)];

  /// Days that count: finished, or covered by a jolly.
  int get count =>
      days.where((d) => d == WeekDay.done || d == WeekDay.jolly).length;

  bool get full => count >= goal;

  /// Days still needed.
  int get needed => (goal - count).clamp(0, 7);

  /// Days left that could still count, today among them while it is open.
  int get open =>
      days.where((d) => d == WeekDay.today || d == WeekDay.ahead).length;

  /// Whether the week can still be filled.
  bool get reachable => needed <= open;

  /// Full weeks in a row before this one, counted back from last week, as
  /// far as the record reaches ([weeksBack] at most).
  int fullWeeksBefore({int weeksBack = 4}) {
    int n = 0;
    for (int w = 1; w <= weeksBack; w++) {
      if (!pastWeekFull(w)) break;
      n++;
    }
    return n;
  }

  /// Whether the week [back] weeks ago was full.
  bool pastWeekFull(int back) {
    final DateTime s = dayShift(start, -7 * back);
    int c = 0;
    for (int i = 0; i < 7; i++) {
      final String k = dateKey(dayShift(s, i));
      if (_done.contains(k) || _jolly.contains(k)) c++;
    }
    return c >= goal;
  }

  /// The evening the reminder belongs to: the one before the last day the
  /// week can still be filled on, if reading every day from then on is
  /// what it takes, and that evening is today or later. Null otherwise.
  DateTime? nudgeEvening() {
    if (full || !reachable || needed == 0) return null;
    // The last day that still leaves [needed] days to Sunday.
    final DateTime last = dayShift(start, 7 - needed);
    final DateTime e = dayShift(last, -1);
    final DateTime eve = DateTime(e.year, e.month, e.day);
    final DateTime t = DateTime(today.year, today.month, today.day);
    if (eve.isBefore(t)) return null;
    // Tonight only while today is done or ahead of the need: an evening
    // with today still open is the daily nudge's.
    if (eve == t && dayAt(today.weekday - 1) == WeekDay.today) return null;
    return eve;
  }
}
