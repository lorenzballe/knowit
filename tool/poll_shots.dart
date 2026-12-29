// The question of the week (Explore, `daily-card` of kind `poll`), step by
// step on its card: as it comes, with an answer tapped, locked in and
// waiting for its day, and on the day the answer comes out.
//
//   flutter test tool/poll_shots.dart --update-goldens \
//     --dart-define=OUT=/some/dir [--dart-define=PHONE=se]
//     [--dart-define=LANG_SHOT=de] [--dart-define=ITEM=0]
//     [--dart-define=PICK=1] [--dart-define=TEXT=130]
//     [--dart-define=MANY=1240] [--dart-define=FILE=section.json]
//     [--dart-define=ALL=1]
//
// MANY is how many others have answered, made up here and nowhere else: 0
// for nobody yet, -1 for a phone that cannot reach the server. FILE is a
// section written out on its own, in place of the document's `daily-week`.
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:convert';
import 'dart:io';

import 'package:astuto/remote/embedded_config.dart';
import 'package:astuto/state/daily_played.dart';
import 'package:astuto/sync/daily_says.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/explore/core_harness.dart';

const String out = String.fromEnvironment('OUT', defaultValue: 'shots');
const String lang = String.fromEnvironment('LANG_SHOT', defaultValue: 'en');
const String phone = String.fromEnvironment('PHONE', defaultValue: 'big');
const String file = String.fromEnvironment('FILE');
const int item = int.fromEnvironment('ITEM');
const int pick = int.fromEnvironment('PICK', defaultValue: 1);
const int text = int.fromEnvironment('TEXT', defaultValue: 100);
const int many = int.fromEnvironment('MANY', defaultValue: 1240);
const bool light = String.fromEnvironment('LIGHT') == '1';

const Map<String, (Size, double, double)> phones = {
  'big': (Size(390, 844), 47, 34),
  'max': (Size(440, 956), 62, 34),
  'se': (Size(375, 667), 20, 0),
  'pad': (Size(820, 1180), 24, 20),
};

Map<String, Object?> _section() {
  if (file.isNotEmpty) {
    return jsonDecode(File(file).readAsStringSync()) as Map<String, Object?>;
  }
  final Map<String, Object?> doc =
      jsonDecode(kEmbeddedRemote) as Map<String, Object?>;
  final List<Object?> all =
      (doc['explore']! as Map<String, Object?>)['sections']! as List<Object?>;
  return all.whereType<Map<String, Object?>>().firstWhere(
    (s) => s['id'] == 'daily-week',
  );
}

void main() {
  setUpAll(loadFonts);

  // ALL=1: every question of the section as it comes, one picture each.
  testWidgets('every question', (tester) async {
    final (Size size, double top, double bottom) = phones[phone]!;
    tester.view.padding = FakeViewPadding(top: top * 3, bottom: bottom * 3);
    addTearDown(tester.view.reset);
    final Map<String, Object?> section = _section();
    DailySays.useForTest(null);
    final int count = (section['items']! as List<Object?>).length;
    for (int i = 0; i < count; i++) {
      final app = await readyApp(
        const {},
        () => DateTime(2026, 12, 30 + 7 * i, 10),
      );
      DailyPlayed.reset();
      await tester.runAsync(DailyPlayed.load);
      await pumpSections(
        tester,
        CoreHost(app, language: lang),
        sectionsOf([section]),
        size: size,
        paper: light,
        locale: const Locale(lang),
        text: text / 100,
      );
      for (int f = 0; f < 10; f++) {
        await tester.pump(const Duration(milliseconds: 90));
      }
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$out/all-$i-$phone-$lang.png'),
      );
      await tester.pumpWidget(const SizedBox());
    }
  }, skip: !const bool.hasEnvironment('ALL'));

  testWidgets('the question of the week', (tester) async {
    final (Size size, double top, double bottom) = phones[phone]!;
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    tester.view.padding = FakeViewPadding(top: top * 3, bottom: bottom * 3);
    addTearDown(tester.view.reset);
    final Map<String, Object?> section = _section();
    final List<Object?> items = section['items']! as List<Object?>;
    final Map<String, Object?> one = items[item]! as Map<String, Object?>;
    final int options = (one['options']! as List<Object?>).length;
    // A Wednesday of the week that asks it.
    DateTime day = DateTime(2026, 12, 30 + 7 * item, 10);
    final app = await readyApp(const {}, () => day);
    final CoreHost host = CoreHost(app, language: lang);
    const List<double> parts = [.34, .47, .19, .09, .05];
    DailySays.useForTest(
      many < 0
          ? null
          : MemorySaysStore({
              if (many > 0)
                'poll~${one['id']}': SayCounts({
                  for (int i = 0; i < options; i++)
                    i: (many * parts[i]).round(),
                }),
            }),
    );
    DailyPlayed.reset();
    await tester.runAsync(DailyPlayed.load);
    int n = 0;
    Future<void> shoot(String name) async {
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          '$out/$item-${n++}-$name-$phone-$lang${light ? '-light' : ''}.png',
        ),
      );
    }

    Future<void> settle([int frames = 16]) async {
      for (int i = 0; i < frames; i++) {
        await tester.pump(const Duration(milliseconds: 90));
      }
    }

    Future<void> show() async {
      await pumpSections(
        tester,
        host,
        sectionsOf([section]),
        size: size,
        paper: light,
        locale: const Locale(lang),
        text: text / 100,
      );
      await settle();
    }

    await show();
    await shoot('asks');
    await tester.tap(find.byKey(ValueKey('poll-answer-$pick')));
    await settle(6);
    await shoot('picked');
    await tester.tap(find.byKey(const ValueKey('poll-lock')));
    await settle(26);
    await shoot('waits');
    // The day after: folded away.
    await tester.pumpWidget(const SizedBox());
    day = DateTime(2026, 12, 31 + 7 * item, 10);
    await tester.runAsync(app.turnDayIfDue);
    await show();
    await shoot('folded');
    // Sunday: the answer is out.
    await tester.pumpWidget(const SizedBox());
    day = DateTime(2027, 1, 3 + 7 * item, 10);
    await tester.runAsync(app.turnDayIfDue);
    await show();
    await settle(20);
    await shoot('told');
    await tester.pumpWidget(const SizedBox());
  });
}
