// The welcome's name alone, the launch logo, the first run's questions and
// goal, and More / Less on a card's back, for the owner's review.
//
//   flutter test tool/personalize_shots.dart --update-goldens
//
// Then copied into assets/brand/review/.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/card_json.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/screens/intro_screen.dart';
import 'package:astuto/screens/personalize_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/state/personal_answers.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/launch_intro.dart';
import 'package:astuto/widgets/pill_card.dart';

const Size phone = Size(402, 874);
const EdgeInsets insets = EdgeInsets.only(top: 62, bottom: 34);

Future<void> _loadFonts() async {
  for (final e in {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
    'MaterialIcons':
        '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  }.entries) {
    final loader = FontLoader(e.key);
    final bytes = await File(e.value).readAsBytes();
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
    await loader.load();
  }
}

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: buildAstutoTheme(Brightness.dark),
  debugShowCheckedModeBanner: false,
  home: MediaQuery(
    data: const MediaQueryData(size: phone, padding: insets),
    child: child,
  ),
);

Future<AppState> _state(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({'knowit.onboarded': false});
  final AppState app = AppState(
    hasPermission: () async => false,
    askPermission: () async => false,
    arm: (_) async {},
    disarm: () async {},
    pushWidget: (_) async {},
  );
  await tester.runAsync(app.init);
  return app;
}

Future<void> _images(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final e in tester.elementList(find.byType(Image))) {
      await precacheImage((e.widget as Image).image, e);
    }
  });
  await tester.pump();
}

Future<void> _settle(WidgetTester tester) async {
  for (int f = 0; f < 20; f++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// [child] on a phone of [size]: a black bezel, rounded glass, an island.
Widget _framed({
  required Size size,
  required EdgeInsets padding,
  required Locale locale,
  required Widget child,
  Brightness brightness = Brightness.dark,
}) {
  final bool modern = padding.top > 40;
  return MaterialApp(
    locale: locale,
    theme: buildAstutoTheme(brightness),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    debugShowCheckedModeBanner: false,
    home: Container(
      key: const ValueKey('phone-frame'),
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2A2A2E), Color(0xFF141416)],
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(modern ? 66 : 44),
          border: Border.all(color: const Color(0xFF4A4A4F), width: 2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(modern ? 54 : 32),
          child: SizedBox.fromSize(
            size: size,
            child: Stack(
              children: [
                MediaQuery(
                  data: MediaQueryData(size: size, padding: padding),
                  child: child,
                ),
                if (modern)
                  Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      margin: const EdgeInsets.only(top: 11),
                      width: 124,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// A card from the bank whose back asks More / Less.
Pill _asking() {
  final List<File> files =
      Directory('tool/cards/bank/space')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  for (final File f in files) {
    final Pill p = cardFromJson(
      (jsonDecode(f.readAsStringSync()) as Map).cast<String, Object?>(),
    );
    if (PersonalAnswers.asksOn(p.id) && !p.asksSomething) return p;
  }
  throw StateError('no card asks');
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('welcome: the name alone', (tester) async {
    await tester.binding.setSurfaceSize(phone);
    await tester.pumpWidget(
      _app(IntroScreen(onContinue: () {}, onSignIn: (_) async => false)),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    for (int f = 0; f < 40; f++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const ValueKey('intro-held-a')), findsNothing);
    await expectLater(
      find.byType(IntroScreen),
      matchesGoldenFile('shots/personalize/welcome-astute.png'),
    );
  });

  testWidgets('launch logo', (tester) async {
    await tester.binding.setSurfaceSize(phone);
    await tester.pumpWidget(_app(const LaunchMark()));
    await _images(tester);
    await expectLater(
      find.byType(LaunchMark),
      matchesGoldenFile('shots/personalize/launch-logo.png'),
    );
  });

  // The four, each inside a phone: a big one in English, an SE-sized one
  // in Italian (the longer words, the shorter screen).
  // The four, each inside a phone: a 390 in English, an SE-sized one in
  // Italian (the longer words, the shorter screen), and the goal on paper
  // and on the biggest phone too.
  const Size p390 = Size(390, 844);
  const EdgeInsets i390 = EdgeInsets.only(top: 47, bottom: 34);
  for (final (
        String device,
        Size size,
        EdgeInsets pad,
        Locale locale,
        Brightness b,
        Set<int> pages,
      )
      in [
        ('', p390, i390, const Locale('en'), Brightness.dark, {0, 1, 2, 3}),
        (
          '-it',
          const Size(375, 667),
          const EdgeInsets.only(top: 20),
          const Locale('it'),
          Brightness.dark,
          {0, 1, 2, 3},
        ),
        ('-light', p390, i390, const Locale('en'), Brightness.light, {0, 1, 2, 3}),
        (
          '-375',
          const Size(375, 667),
          const EdgeInsets.only(top: 20),
          const Locale('en'),
          Brightness.dark,
          {0, 1, 2, 3},
        ),
        (
          '-max',
          const Size(430, 932),
          const EdgeInsets.only(top: 59, bottom: 34),
          const Locale('en'),
          Brightness.dark,
          {3},
        ),
      ]) {
    for (final (int page, String name, String? tap) in [
      (0, 'why', 'personal-why-curiosity'),
      (1, 'time', 'personal-minutes-5'),
      (2, 'when', 'personal-when-evening'),
      (3, 'goal', 'personal-goal-14'),
    ]) {
      if (!pages.contains(page)) continue;
      testWidgets('onboarding-v4-$name$device', (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        final Size frame = Size(size.width + 72, size.height + 72);
        await tester.binding.setSurfaceSize(frame);
        final AppState app = await _state(tester);
        await tester.pumpWidget(
          _framed(
            size: size,
            padding: pad,
            locale: locale,
            brightness: b,
            child: PersonalizeScreen(app: app, onDone: () {}, startAt: page),
          ),
        );
        await _settle(tester);
        await _images(tester);
        if (tap != null) {
          await tester.tap(find.byKey(ValueKey(tap)));
          await tester.pump();
          // Caught on the pick, just before it moves on by itself.
          await tester.pump(const Duration(milliseconds: 380));
          if (page == 3) await _settle(tester);
        }
        await expectLater(
          find.byKey(const ValueKey('phone-frame')),
          matchesGoldenFile('shots/personalize/onboarding-v4-$name$device.png'),
        );
        final File out = File(
          'tool/shots/personalize/onboarding-v4-$name$device.png',
        );
        if (out.existsSync()) {
          out.copySync('/tmp/claude-0/s/601910392173/onb-$name$device.png');
        }
        await tester.pumpWidget(const SizedBox());
        await _settle(tester);
        debugDefaultTargetPlatformOverride = null;
      });
    }
  }

  testWidgets('more-less', (tester) async {
    await tester.binding.setSurfaceSize(phone);
    final Pill pill = _asking();
    await tester.pumpWidget(
      _app(
        Scaffold(
          backgroundColor: Colors.black,
          body: Padding(
            padding: const EdgeInsets.fromLTRB(18, 130, 18, 120),
            child: PillCard(
              pill: pill,
              flipped: true,
              onSave: () {},
              onShare: () {},
              onMoreLess: (_) {},
            ),
          ),
        ),
      ),
    );
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('more-like-this')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
      find.byType(Scaffold).first,
      matchesGoldenFile('shots/personalize/more-less.png'),
    );
    await tester.pump(const Duration(seconds: 2));
  });
}
