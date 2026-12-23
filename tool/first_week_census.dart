// Which cards a new reader meets on their first days, counted.
//
// Walks many new readers (every pair of neighbouring loves, over a few
// start dates) through their first two weeks and writes how often each card
// is dealt, and on which day, so the cards that make the first impression
// are the ones looked at first.
//
//   for p in 0 1 2 3; do PART=$p OUT=/tmp/census flutter test --no-pub \
//     tool/first_week_census.dart & done; wait
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/state/app_state.dart';

void main() {
  test('census', () async {
    final int days = int.parse(Platform.environment['DAYS'] ?? '14');
    final keys = kTopics.keys.where((k) => k != 'thinking').toList()..sort();
    final rng = Random(7);
    final int part = int.parse(Platform.environment['PART'] ?? '0');
    final Map<String, List<int>> count = {};
    int readers = 0;
    final List<Object> decks = [];
    for (int n = 0; n < 60; n++) {
      final loves = ([...keys]..shuffle(rng)).take(n % 10 == 9 ? 0 : 3).toList();
      if (n % 8 != part) continue;
      SharedPreferences.setMockInitialValues({});
      DateTime now = DateTime(2027, 1, 4 + n % 21, 9);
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
      readers++;
      final List<List<String>> own = [];
      decks.add({'loves': loves, 'days': own});
      for (var day = 0; day < days; day++) {
        own.add([for (final p in app.todaysDeck) p.id]);
        for (final p in app.todaysDeck) {
          (count[p.id] ??= List.filled(days, 0))[day]++;
        }
        for (var i = 0; i < 12 && !app.todayCompleted; i++) {
          await app.advance();
        }
        now = DateTime(now.year, now.month, now.day + 1, 9);
        await app.turnDayIfDue();
      }
    }
    File('${Platform.environment['OUT'] ?? '/tmp/census'}-$part.json')
        .writeAsStringSync(jsonEncode({
            'readers': readers,
            'cards': count,
            'decks': decks,
          }));
  }, timeout: const Timeout(Duration(minutes: 10)));
}
