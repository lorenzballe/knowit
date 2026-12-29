// The end of a first day with one card or another for tomorrow: the card
// under "Tomorrow" on its own, one after another, or the whole page.
//
//   flutter test tool/tomorrow_card_shots.dart --update-goldens \
//     --dart-define=OUT=/some/dir [--dart-define=PHONE=se]
//     [--dart-define=IDS=thinking-random-end-cooperation,maths-stack-the-books]
//     [--dart-define=PAPER=1]
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart' show kPillsPerDay;
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/first_day.dart';

import '../test/explore/core_harness.dart';

const String out = String.fromEnvironment('OUT', defaultValue: 'shots');
const String phone = String.fromEnvironment('PHONE', defaultValue: 'big');
const bool paper = String.fromEnvironment('PAPER') != '';
const String ids = String.fromEnvironment(
  'IDS',
  defaultValue:
      'thinking-random-end-cooperation,maths-stack-the-books,'
      'economics-home-or-office,medicine-headline-18-percent,'
      'technology-induction-magnetic-field,thinking-1',
);

const Map<String, (Size, double, double)> phones = {
  'big': (Size(390, 844), 59, 34),
  'max': (Size(440, 956), 62, 34),
  'se': (Size(375, 667), 20, 0),
};

void main() {
  setUpAll(loadFonts);

  testWidgets('tomorrow', (tester) async {
    final (Size size, double top, double bottom) = phones[phone]!;
    tester.view
      ..physicalSize = size * 3
      ..devicePixelRatio = 3
      ..padding = FakeViewPadding(top: top * 3, bottom: bottom * 3)
      ..viewPadding = FakeViewPadding(top: top * 3, bottom: bottom * 3);
    addTearDown(tester.view.reset);
    final app = await readyApp({'knowit.todayIndex': kPillsPerDay});
    for (final String id in ids.split(',')) {
      final Pill pill = PillBank.cards.firstWhere((p) => p.id == id);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(paper ? Brightness.light : Brightness.dark),
          debugShowCheckedModeBanner: false,
          home: FirstDayScreen(
            app: app,
            host: FirstDayHost(
              mayRemind: () => false,
              remind: () async => null,
              challenge: () {},
            ),
            tomorrow: pill,
          ),
        ),
      );
      for (int k = 0; k < 40; k++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$out/$id-$phone${paper ? '-paper' : ''}.png'),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    }
  });
}
