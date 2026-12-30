// The two things of the day answered with a finger on a line (Explore, Where
// do you stand? and Take a guess), step by step on their card: as they come,
// with the finger lifted, and once confirmed, with what the others said.
//
//   flutter test tool/play_shots.dart --update-goldens \
//     --dart-define=OUT=/some/dir [--dart-define=PHONE=se]
//     [--dart-define=LANG_SHOT=de] [--dart-define=SIDES=3,0]
//     [--dart-define=GUESSES=1,0] [--dart-define=TEXT=130]
//     [--dart-define=LEAN=60] [--dart-define=MANY=1240] [--dart-define=GO=1]
//
// MANY is how many others have answered, made up here and nowhere else: 0
// for nobody yet, -1 for a phone that cannot reach the server. GO=1 goes on
// to the next card as well.
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:astuto/explore/blocks/core/daily_card_play.dart';
import 'package:astuto/sync/daily_says.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/explore/core_harness.dart';

const String out = String.fromEnvironment('OUT', defaultValue: 'shots');
const String lang = String.fromEnvironment('LANG_SHOT', defaultValue: 'en');
const String phone = String.fromEnvironment('PHONE', defaultValue: 'big');
const String sides = String.fromEnvironment('SIDES', defaultValue: '3');
const String guesses = String.fromEnvironment('GUESSES', defaultValue: '1');
const int text = int.fromEnvironment('TEXT', defaultValue: 100);
const int lean = int.fromEnvironment('LEAN', defaultValue: 60);
const int many = int.fromEnvironment('MANY', defaultValue: 1240);
const bool go = bool.hasEnvironment('GO');

const Map<String, (Size, double, double)> phones = {
  'big': (Size(390, 844), 47, 34),
  'max': (Size(440, 956), 62, 34),
  'se': (Size(375, 667), 20, 0),
  'small': (Size(320, 568), 20, 0),
  'pad': (Size(820, 1180), 24, 20),
};

/// [many] others on a line, made up for the picture: two crowds of unlike
/// size, one each way, and some anywhere.
SayCounts crowd(String key) {
  final Random r = Random(key.hashCode);
  final double a = 62 + r.nextDouble() * 16, b = 22 + r.nextDouble() * 16;
  final Map<int, int> at = {};
  for (int i = 0; i < many; i++) {
    final double which = r.nextDouble();
    final double middle = which < .56 ? a : b;
    final double off =
        [for (int k = 0; k < 6; k++) r.nextDouble()].reduce((x, y) => x + y) -
        3;
    final int place = which > .88
        ? r.nextInt(101)
        : (middle + off * 19).round().clamp(0, 100);
    at[place] = (at[place] ?? 0) + 1;
  }
  return SayCounts(at);
}

void main() {
  setUpAll(loadFonts);

  final Map<String, Object?> document = jsonDecode(
    File('remote/explore.json').readAsStringSync(),
  ) as Map<String, Object?>;
  Map<String, Object?> section(String id) => (document['sections']! as List)
      .cast<Map<String, Object?>>()
      .firstWhere((s) => s['id'] == id);

  Future<void> play(
    WidgetTester tester,
    String id,
    int i,
    String line,
    String button,
  ) async {
    final (Size size, double top, double bottom) = phones[phone]!;
    tester.view
      ..padding = FakeViewPadding(top: top * 3, bottom: bottom * 3)
      ..viewPadding = FakeViewPadding(top: top * 3, bottom: bottom * 3);
    addTearDown(tester.view.reset);
    final app = await readyApp();
    DailyPlayed.reset();
    await DailyPlayed.load();
    final CoreHost host = CoreHost(app, language: lang);
    final Map<String, Object?> one = section(id);
    final List<Object?> items = one['items']! as List;
    final String kind = one['kind'] == 'side' ? 'side' : 'guess';
    DailySays.useForTest(
      many < 0
          ? null
          : MemorySaysStore({
              for (final Object? it in items)
                if (DailySays.keyOf(kind, '${(it! as Map)['card']}')
                    case final String key)
                  key: crowd(key),
            }),
    );
    await pumpSections(
      tester,
      host,
      sectionsOf([
        {
          ...one,
          'audience': null,
          'givesWay': null,
          'items': [for (int k = 0; k < 3; k++) items[(i + k) % items.length]],
        },
      ]),
      size: size,
      text: text / 100,
      locale: Locale(lang),
    );
    Future<void> shot(String name, [int tenths = 16]) async {
      for (int k = 0; k < tenths; k++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$out/$id-$i-$name-$phone-$lang.png'),
      );
    }

    await shot('0-asks');
    final Finder scale = find.byKey(ValueKey(line));
    final Rect at = tester.getRect(scale.first);
    await tester.dragFrom(at.center, Offset(at.width / 2 * lean / 100, 0));
    await shot('1-lifted');
    final Finder lock = find.byKey(ValueKey(button));
    if (lock.evaluate().isNotEmpty) {
      await tester.tap(lock.first);
      await shot('2-early', 7);
      await shot('3-told', 20);
      final Finder next = find.byKey(
        ValueKey(button.replaceFirst('lock', 'next')),
      );
      if (go && next.evaluate().isNotEmpty) {
        await tester.tap(next.first);
        await shot('4-next', 12);
      }
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  for (final int i
      in sides.split(',').where((s) => s.isNotEmpty).map(int.parse)) {
    testWidgets('side $i', (tester) async {
      await play(tester, 'daily-side', i, 'stance-scale', 'stance-lock');
    });
  }
  for (final int i
      in guesses.split(',').where((s) => s.isNotEmpty).map(int.parse)) {
    testWidgets('guess $i', (tester) async {
      await play(tester, 'daily-estimate', i, 'guess-bar', 'guess-lock');
    });
  }
}
