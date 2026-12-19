// A reader's first eight days, walked for nine sets of loved subjects:
// every day opens on a subject they love, holds two of them (one when they
// love only one), five cards, none seen before.
//
//   flutter test test/first_week_walk_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/state/app_state.dart';

void main() {
  final combos = <List<String>>[
    ['economics', 'psychology', 'technology'],
    ['history', 'art', 'music'],
    ['space', 'science', 'maths'],
    ['philosophy', 'cinema', 'language'],
    ['sport', 'food', 'pop_culture'],
    ['medicine', 'human_body', 'life'],
    ['weird_facts', 'nature'],
    ['history'],
    [],
  ];
  for (final loves in combos) {
    test('walk $loves', () async {
      SharedPreferences.setMockInitialValues({});
      DateTime now = DateTime(2026, 12, 20, 9);
      final app = AppState(
        clock: () => now,
        hasPermission: () async => false,
        askPermission: () async => false,
        arm: (_) async {},
        disarm: () async {},
        pushWidget: (_) async {},
      );
      await app.init();
      await app.passedIntro();
      await app.setLoved(loves);
      await app.completeOnboarding();
      final names = {for (final k in loves) kTopics[k]?.name};
      final seen = <String>{};
      for (var day = 0; day < 8; day++) {
        final deck = app.todaysDeck;
        final dup = deck.where((p) => seen.contains(p.id)).length;
        seen.addAll(deck.map((p) => p.id));
        final lovedN = deck.where((p) => names.contains(p.topic)).length;
        final firstOk = loves.isEmpty || names.contains(deck.first.topic);
        final String why =
            'day ${day + 1}: '
            '${deck.map((p) => p.topic).join(', ')}';
        expect(deck.length, 5, reason: why);
        expect(dup, 0, reason: why);
        expect(firstOk, isTrue, reason: why);
        expect(
          lovedN,
          greaterThanOrEqualTo(loves.length < 2 ? loves.length : 2),
          reason: why,
        );
        for (var i = 0; i < 12 && !app.todayCompleted; i++) {
          await app.advance();
        }
        now = DateTime(now.year, now.month, now.day + 1, 9);
        await app.turnDayIfDue();
      }
    });
  }
}
