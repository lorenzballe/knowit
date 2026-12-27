// The end of a reader's first day (lib/widgets/first_day.dart) as it is met:
// with a drawn card for tomorrow and with one in words, before the reminder
// is asked, after a yes and after a no, on three phones, dark and light, in
// English, Italian and German.
//
//   flutter test tool/first_evening_shots.dart --update-goldens \
//     --dart-define=OUT=/some/dir [--dart-define=LANG_SHOT=it]
//     [--dart-define=ONLY=ask,line,yes,no] [--dart-define=PHONE=small]
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/state/personal_answers.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/first_day.dart';
import 'package:astuto/widgets/web/card_thumb.dart';

const String out = String.fromEnvironment('OUT', defaultValue: 'shots');
const String lang = String.fromEnvironment('LANG_SHOT', defaultValue: 'en');
const String only = String.fromEnvironment('ONLY');
const double textSize = int.fromEnvironment('TEXT', defaultValue: 100) / 100;

const Map<String, (Size, double, double)> phones = {
  'big': (Size(390, 844), 59, 34),
  'max': (Size(440, 956), 62, 34),
  'se': (Size(375, 667), 20, 0),
  'small': (Size(320, 568), 20, 0),
};
const String phone = String.fromEnvironment('PHONE', defaultValue: 'big');

/// The cards' pictures, from this checkout.
final Map<String, ImageProvider> _pictures = {};
ImageProvider _picture(Uri url) {
  final List<String> path = url.pathSegments;
  final String rel = path.sublist(path.indexOf('cards') + 1).join('/');
  return _pictures.putIfAbsent(rel, () {
    final File file = File('web/cards/$rel');
    return MemoryImage(
      file.existsSync() ? file.readAsBytesSync() : Uint8List(0),
    );
  });
}

void main() {
  setUpAll(() async {
    for (final e in {
      'Fraunces': 'assets/fonts/Fraunces.ttf',
      'Figtree': 'assets/fonts/Figtree.ttf',
      'MaterialIcons':
          '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    }.entries) {
      final loader = FontLoader(e.key);
      final bytes = await File(e.value).readAsBytes();
      loader.addFont(
        Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
      );
      await loader.load();
    }
    PillBank.fetch = (url) async => null;
    CardThumb.image = _picture;
  });

  /// [loves] decides whose evening it is: technology's second day opens on a
  /// drawn card, food's on one in words.
  Future<void> shot(
    WidgetTester tester,
    Brightness b,
    String name, {
    required String love,
    required bool offered,
    String? reminded,
    int? goal = 7,
    bool answered = false,
  }) async {
    final (Size size, double top, double bottom) = phones[phone]!;
    tester.view
      ..physicalSize = size * 3
      ..devicePixelRatio = 3
      ..padding = FakeViewPadding(top: top * 3, bottom: bottom * 3)
      ..viewPadding = FakeViewPadding(top: top * 3, bottom: bottom * 3);
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = textSize;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferences.setMockInitialValues({
      // Three answered, two of them right, 73% sure: the line under the
      // title, and the points in the ring.
      if (answered)
        'knowit.judgements': jsonEncode([
          for (final (int i, Pill p)
              in PillBank.cards.where((p) => p.isGraded).take(3).indexed)
            {
              'c': [80, 60, 80][i],
              'k': i != 1,
              'p': p.id,
              'd': dateKey(
                DateTime(2027, 1, 11 + kTopics.keys.toList().indexOf(love) % 7),
              ),
            },
        ]),
    });
    final List<String> keys = kTopics.keys.toList();
    final int i = keys.indexOf(love);
    final AppState app = AppState(
      clock: () => DateTime(2027, 1, 11 + i % 7, 20),
    );
    PersonalAnswers.current = PersonalAnswers(goal: goal);
    await tester.runAsync(() async {
      await app.init();
      await app.passedIntro();
      await app.setLoved([
        love,
        keys[(i + 5) % keys.length],
        keys[(i + 11) % keys.length],
      ]);
      await app.completeOnboarding();
      for (int k = 0; k < kPillsPerDay; k++) {
        await app.advance();
      }
    });
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(b),
        debugShowCheckedModeBanner: false,
        home: FirstDayScreen(
          app: app,
          host: FirstDayHost(
            mayRemind: () => offered,
            remind: () async => reminded,
            challenge: () {},
          ),
        ),
      ),
    );
    Future<void> settle([int n = 50]) async {
      for (int k = 0; k < n; k++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (k % 10 == 9) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 40)),
          );
        }
      }
    }

    await settle();
    if (offered && (reminded != null || name.startsWith('no'))) {
      await tester.tap(find.byKey(const ValueKey('first-day-remind')));
      await settle(12);
    }
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$out/$name-$phone-$lang-${b.name}.png'),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  void group(
    String kind,
    String title,
    Future<void> Function(WidgetTester) go,
  ) {
    if (only.isEmpty || only.split(',').contains(kind)) testWidgets(title, go);
  }

  for (final Brightness b in [Brightness.dark, Brightness.light]) {
    group('ask', 'asked ${b.name}', (t) async {
      await shot(t, b, 'ask-drawn', love: 'technology', offered: true);
      await shot(t, b, 'ask-words', love: 'food', offered: true);
    });
    group('line', 'line ${b.name}', (t) async {
      await shot(
        t,
        b,
        'line-drawn',
        love: 'history',
        offered: true,
        answered: true,
      );
      await shot(
        t,
        b,
        'line-words',
        love: 'economics',
        offered: true,
        answered: true,
      );
    });
    group('yes', 'yes ${b.name}', (t) async {
      await shot(
        t,
        b,
        'yes-drawn',
        love: 'technology',
        offered: true,
        reminded: '20:30',
      );
      await shot(
        t,
        b,
        'yes-words',
        love: 'medicine',
        offered: true,
        reminded: '20:30',
      );
    });
    group('no', 'no ${b.name}', (t) async {
      await shot(t, b, 'no-drawn', love: 'space', offered: false);
      await shot(t, b, 'no-words', love: 'life', offered: false, goal: null);
    });
  }
}
