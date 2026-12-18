import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/pills_repository.dart' show dateKey;
import 'package:astuto/retention/weekly_goal.dart';

String _k(int d) => dateKey(DateTime(2026, 12, d));

void main() {
  // Thursday 17 December 2026; the week runs from Monday the 14th.
  final DateTime thu = DateTime(2026, 12, 17);

  test('counts days read and days a jolly covered', () {
    final w = WeekGoal(today: thu, completed: [_k(14), _k(16)], jollyDays: [_k(15)], goal: 5, jollies: 1);
    expect(w.days.take(4), [WeekDay.done, WeekDay.jolly, WeekDay.done, WeekDay.today]);
    expect(w.count, 3);
    expect(w.needed, 2);
    expect(w.reachable, isTrue);
    expect(w.full, isFalse);
  });

  test('the reminder falls the evening before every day left is needed', () {
    final w = WeekGoal(today: thu, completed: [_k(14), _k(15), _k(16)], jollyDays: const [], goal: 5, jollies: 0);
    // Needs 2: Saturday and Sunday at the latest, so Friday evening.
    expect(w.nudgeEvening(), DateTime(2026, 12, 18));
    final full = WeekGoal(today: thu, completed: [_k(14), _k(15), _k(16), _k(17), _k(13 + 0)], jollyDays: const [], goal: 4, jollies: 0);
    expect(full.nudgeEvening(), isNull);
  });

  test('a week out of reach says so', () {
    final w = WeekGoal(today: DateTime(2026, 12, 19), completed: [_k(14)], jollyDays: const [], goal: 5, jollies: 0);
    expect(w.reachable, isFalse);
    expect(w.nudgeEvening(), isNull);
  });
}
