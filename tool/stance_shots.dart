// The page a claim opens (Explore, Where do you stand?), as it is met: the
// card in Explore, the far side's case, the near one's, the question to
// leave with, and the next claim before it is answered.
//
//   flutter test tool/stance_shots.dart --update-goldens \
//     --dart-define=OUT=/some/dir [--dart-define=PHONE=se]
//     [--dart-define=LANG_SHOT=de] [--dart-define=CLAIMS=3,0]
//     [--dart-define=TEXT=130] [--dart-define=LEAN=-60]
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/explore/core_harness.dart';

const String out = String.fromEnvironment('OUT', defaultValue: 'shots');
const String lang = String.fromEnvironment('LANG_SHOT', defaultValue: 'en');
const String phone = String.fromEnvironment('PHONE', defaultValue: 'big');
const String claims = String.fromEnvironment('CLAIMS', defaultValue: '3');
const int text = int.fromEnvironment('TEXT', defaultValue: 100);
const int lean = int.fromEnvironment('LEAN', defaultValue: 60);

const Map<String, (Size, double, double)> phones = {
  'big': (Size(390, 844), 59, 34),
  'max': (Size(440, 956), 62, 34),
  'se': (Size(375, 667), 20, 0),
  'small': (Size(320, 568), 20, 0),
  'pad': (Size(820, 1180), 24, 20),
};

void main() {
  setUpAll(loadFonts);

  final Map<String, Object?> document = jsonDecode(
    File('remote/explore.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final Map<String, Object?> side = (document['sections']! as List)
      .cast<Map<String, Object?>>()
      .firstWhere((s) => s['id'] == 'daily-side');
  final List<Object?> items = side['items']! as List;

  for (final int i in claims.split(',').map(int.parse)) {
    testWidgets('claim $i', (tester) async {
      final (Size size, double top, double bottom) = phones[phone]!;
      tester.view
        ..padding = FakeViewPadding(top: top * 3, bottom: bottom * 3)
        ..viewPadding = FakeViewPadding(top: top * 3, bottom: bottom * 3);
      addTearDown(tester.view.reset);
      final app = await readyApp();
      final CoreHost host = CoreHost(app, language: lang);
      await pumpSections(
        tester,
        host,
        sectionsOf([
          {
            ...side,
            'audience': null,
            'items': [items[i], items[(i + 1) % items.length]],
          },
        ]),
        size: size,
        text: text / 100,
        locale: Locale(lang),
      );
      host.pushScreen = tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .push;
      Future<void> shot(String name) async {
        for (int k = 0; k < 12; k++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('$out/$i-$name-$phone-$lang.png'),
        );
      }

      final Finder scale = find.byKey(const ValueKey('stance-scale'));
      final Rect at = tester.getRect(scale.first);
      await tester.dragFrom(at.center, Offset(at.width / 2 * lean / 100, 0));
      await shot('0-card');
      await tester.tap(
        find.descendant(
          of: find.byKey(const ValueKey('both')).first,
          matching: find.byType(GestureDetector),
        ),
      );
      await shot('1-far');
      await tester.tap(find.byKey(const ValueKey('stance-voice')));
      await shot('2-near');
      await tester.tap(find.byKey(const ValueKey('stance-voice')));
      await shot('3-ask');
      final Rect on = tester.getRect(scale.last);
      await tester.tapAt(on.center + Offset(-on.width * .18, 0));
      await shot('4-moved');
      await tester.tap(find.byKey(const ValueKey('stance-next')));
      await shot('5-next');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
