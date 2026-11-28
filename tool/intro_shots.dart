// Renders the onboarding to PNGs, on a phone rather than in a browser.
//
//   flutter test tool/intro_shots.dart --update-goldens
//
// It lives outside test/ so it never runs in CI: this is a camera, not a
// check. The point is the MediaQuery below — a notch and a home indicator,
// which a browser window does not have and which is exactly where the layout
// went wrong while every screenshot said it was fine.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/screens/intro_screen.dart';
import 'package:astuto/screens/loves_screen.dart';
import 'package:astuto/screens/journey_screen.dart';
import 'package:astuto/screens/archive_screen.dart';

import 'dart:convert';

import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/screens/paywall_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';

Future<void> _loadFonts() async {
  final fonts = {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
    // Without this the Apple mark on the button comes out as an empty box,
    // which would be a picture of a fault the app does not have.
    'MaterialIcons':
        '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  };
  for (final entry in fonts.entries) {
    final loader = FontLoader(entry.key);
    final bytes = await File(entry.value).readAsBytes();
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
    await loader.load();
  }
}

void _noop() {}
Future<bool> _no(BuildContext _) async => false;

void main() {
  const Size phone = Size(402, 874);
  const EdgeInsets insets = EdgeInsets.only(top: 59, bottom: 34);

  setUpAll(_loadFonts);

  testWidgets('the welcome\'s scenes, on a phone', (tester) async {
    await tester.binding.setSurfaceSize(phone);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        debugShowCheckedModeBanner: false,
        home: MediaQuery(
          data: const MediaQueryData(size: phone, padding: insets),
          child: IntroScreen(onContinue: () {}, onSignIn: (_) async => false),
        ),
      ),
    );

    // Real image decoding needs real async, which a test clock does not give.
    // Without it the app mark renders as an empty box.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 400)),
    );

    for (int i = 0; i < kIntroScenes; i++) {
      // Never pumpAndSettle: the ambient loops never end. Two seconds of
      // frames lets every entrance land, so the picture is the scene at
      // rest rather than a chip still popping in.
      for (int f = 0; f < 16; f++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
      await expectLater(
        find.byType(IntroScreen),
        matchesGoldenFile('shots/intro-$i.png'),
      );
      if (i < kIntroScenes - 1) {
        await tester.tapAt(const Offset(200, 300));
        await tester.pump(const Duration(milliseconds: 400));
      }
    }
  });

  testWidgets('the welcome\'s scenes, on a 390 by 844 handset', (tester) async {
    const Size small = Size(390, 844);
    await tester.binding.setSurfaceSize(small);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        debugShowCheckedModeBanner: false,
        home: const MediaQuery(
          data: MediaQueryData(
            size: small,
            padding: EdgeInsets.only(top: 47, bottom: 34),
          ),
          child: IntroScreen(onContinue: _noop, onSignIn: _no),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    for (int f = 0; f < 10; f++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    for (int scene = 0; scene < kIntroScenes; scene++) {
      if (scene > 0) {
        await tester.fling(
          find.byType(IntroScreen),
          const Offset(-300, 0),
          900,
        );
        for (int f = 0; f < 16; f++) {
          await tester.pump(const Duration(milliseconds: 120));
        }
      }
      await expectLater(
        find.byType(IntroScreen),
        matchesGoldenFile('shots/p390-$scene.png'),
      );
    }
  });

  testWidgets('the three loved, on a phone and on a short one', (tester) async {
    // The first run's one question since Your mix left it: twenty subjects,
    // three of them lit. On an SE the rows get shorter, and the page never
    // starts scrolling.
    for (final (String name, Size size, EdgeInsets pad) in [
      ('loves', phone, insets),
      ('loves-short', const Size(375, 667), const EdgeInsets.only(top: 20)),
    ]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(name),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(Brightness.dark),
          debugShowCheckedModeBanner: false,
          home: MediaQuery(
            data: MediaQueryData(size: size, padding: pad),
            child: LovesScreen(onDone: (_) {}, onSkip: _noop),
          ),
        ),
      );
      for (int f = 0; f < 10; f++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
      for (final String key in const ['space', 'history', 'music']) {
        await tester.tap(find.byKey(ValueKey('love-$key')));
        await tester.pump(const Duration(milliseconds: 240));
      }
      await expectLater(
        find.byType(LovesScreen),
        matchesGoldenFile('shots/$name.png'),
      );
    }
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('the paywall, on a phone', (tester) async {
    // The phone in the reader's own screenshots, with its notch and its
    // home indicator: the paywall has to fit it without scrolling.
    const Size mine = Size(393, 852);
    const EdgeInsets notch = EdgeInsets.only(top: 59, bottom: 34);
    await tester.binding.setSurfaceSize(mine);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
    final app = AppState();
    await app.init();

    for (final (String tag, Locale locale) in [
      ('en', const Locale('en')),
      ('it', const Locale('it')),
      ('de', const Locale('de')),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(Brightness.dark),
          debugShowCheckedModeBanner: false,
          home: MediaQuery(
            data: const MediaQueryData(size: mine, padding: notch),
            child: PaywallScreen(app: app, source: 'camera'),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      for (int f = 0; f < 16; f++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
      await expectLater(
        find.byType(PaywallScreen),
        matchesGoldenFile('shots/paywall-$tag.png'),
      );
    }
  });

  /// The journey and the archive, on both plans, as the reader's phone
  /// shows them — with a fortnight of reading behind them, so there is
  /// something on the journey and something behind the archive's lock.
  testWidgets('the journey and the archive, on a phone', (tester) async {
    const Size mine = Size(393, 852);
    const EdgeInsets notch = EdgeInsets.only(top: 59, bottom: 34);
    await tester.binding.setSurfaceSize(mine);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final now = DateTime.now();
    String ago(int days) => dateKey(now.subtract(Duration(days: days)));
    final judgements = [
      {'c': 80, 'k': true, 'p': 'science-4', 'd': ago(9)},
      {'c': 60, 'k': true, 'p': 'science-4', 'd': ago(2)},
      {'c': 90, 'k': true, 'p': 'space-1', 'd': ago(10)},
      {'c': 70, 'k': false, 'p': 'space-1', 'd': ago(1)},
      {'c': 50, 'k': true, 'p': 'thinking-1', 'd': ago(1)},
    ];
    for (final (String tag, bool plus) in [('free', false), ('plus', true)]) {
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.setMockInitialValues({
        'knowit.onboarded': true,
        'knowit.plus': plus,
        'knowit.streak': 2,
        'knowit.lastCompletionDate': ago(1),
        'knowit.completedDates': [ago(12), ago(10), ago(9), ago(2), ago(1)],
        'knowit.seenIds': [
          'science-4',
          'thinking-1',
          'space-1',
          'space-2',
          'space-3',
          'history-1',
          'psychology-2',
        ],
        'knowit.judgements': jsonEncode(judgements),
      });
      final app = AppState();
      await app.init();

      Widget host(Widget screen) => MaterialApp(
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        debugShowCheckedModeBanner: false,
        home: MediaQuery(
          data: const MediaQueryData(size: mine, padding: notch),
          child: screen,
        ),
      );
      Future<void> settle() async {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        for (int f = 0; f < 16; f++) {
          await tester.pump(const Duration(milliseconds: 120));
        }
      }

      // The journey is Astute+, so it is rendered on that plan only.
      if (plus) {
        await tester.pumpWidget(host(JourneyScreen(app: app, onBack: () {})));
        await settle();
        // Down to the subjects' wheel.
        final Finder list = find.byType(Scrollable).first;
        await tester.dragUntilVisible(
          find.byKey(const ValueKey('journey-radar')),
          list,
          const Offset(0, -200),
        );
        await settle();
        await expectLater(
          find.byType(JourneyScreen),
          matchesGoldenFile('shots/journey-subjects.png'),
        );
        // The foot of the journey: the days, and how far it reaches.
        await tester.dragUntilVisible(
          find.byKey(const ValueKey('journey-days')),
          list,
          const Offset(0, -200),
        );
        await tester.drag(list, const Offset(0, -260), warnIfMissed: false);
        await settle();
        await expectLater(
          find.byType(JourneyScreen),
          matchesGoldenFile('shots/journey-foot.png'),
        );
      }

      await tester.pumpWidget(host(ArchiveScreen(app: app, onBack: () {})));
      await settle();
      await expectLater(
        find.byType(ArchiveScreen),
        matchesGoldenFile('shots/archive-$tag.png'),
      );
    }
  });
}
