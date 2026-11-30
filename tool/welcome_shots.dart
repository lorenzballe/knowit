// Photographs the welcome (lib/screens/intro_screen.dart, its pictures in
// lib/screens/intro_scenes.dart) in each of its four looks, on the real
// app as a fresh install opens it: each scene as it rests, and a few frames
// of each as it comes in (welcome-<lang>-<look>-<scene>-<ms>.png, the scene
// at rest as -rest); each look's first scene as a phone asking for less
// motion draws it (-still); the look that ships at twice the text size
// (-large); and the 320-wide phone in German, every scene of the look that
// ships, and the three loved after it (welcome-de-small-…).
//
//   SHOTS=/some/folder LANG_SHOT=it flutter test tool/welcome_shots.dart --update-goldens
//
// A camera, not a check: it lives outside test/ so CI never runs it. The
// real app, its fonts loaded, on a 390 × 844 phone at 3×, with an iPhone's
// notch and home bar, its shadows soft as a phone draws them. The look is
// picked as the developer tools pick it, so the app is the app. SHOTS is
// where the pictures go (tool/shots by default); LANG_SHOT is the phone's
// language, English when not given; LOOKS, a comma-separated list, narrows
// the looks taken (orbits, deck, twenty, mix).
//
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/daily.dart' show dealDay;
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/debug_flags.dart';
import 'package:astuto/main.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/profile_screen.dart';
import 'package:astuto/screens/intro_screen.dart' show kIntroScenes;
import 'package:astuto/state/debug_looks.dart';

Future<void> _loadFonts() async {
  final fonts = {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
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

void main() {
  setUpAll(() async {
    await _loadFonts();
    PillBank.fetch = (url) async => null;
    Remote.fetch = (url) async => null;
  });

  final String out = Platform.environment['SHOTS'] ?? 'shots';
  final Locale locale = Locale(Platform.environment['LANG_SHOT'] ?? 'en');
  final String lang = locale.languageCode;
  final Set<IntroLook> looks = {
    for (final String name
        in (Platform.environment['LOOKS'] ?? 'orbits,deck,twenty,mix').split(
          ',',
        ))
      ?IntroLook.values.asNameMap()[name.trim()],
  };

  setUp(() {
    final dispatcher = TestWidgetsFlutterBinding.instance.platformDispatcher;
    dispatcher.alwaysUse24HourFormatTestValue = true;
    final view = dispatcher.views.first;
    view.physicalSize = const Size(390, 844) * 3;
    view.devicePixelRatio = 3;
    // An iPhone's notch and home bar.
    view.padding = const FakeViewPadding(top: 47 * 3, bottom: 34 * 3);
    view.viewPadding = const FakeViewPadding(top: 47 * 3, bottom: 34 * 3);
    dispatcher.localeTestValue = locale;
    dispatcher.localesTestValue = [locale];
    debugToolsOn = true;
  });

  tearDown(() {
    final dispatcher = TestWidgetsFlutterBinding.instance.platformDispatcher;
    dispatcher.views.first.reset();
    dispatcher.clearLocaleTestValue();
    dispatcher.clearLocalesTestValue();
    dispatcher.clearAlwaysUse24HourTestValue();
    dispatcher.clearTextScaleFactorTestValue();
    dispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    DebugLooks.reset();
  });

  Future<void> shoot(String name) => expectLater(
    find.byType(MaterialApp).first,
    matchesGoldenFile('$out/welcome-$name.png'),
  );

  /// Every picture on screen, decoded for real, which the test's clock
  /// alone never finishes. The test's clock stands still meanwhile.
  Future<void> decode(WidgetTester tester) async {
    final Set<ImageProvider> shown = {
      for (final Image image in tester.widgetList<Image>(find.byType(Image)))
        image.image,
    };
    if (shown.isEmpty) return;
    final BuildContext context = tester.element(find.byType(MaterialApp).first);
    await tester.runAsync(() async {
      for (final ImageProvider p in shown) {
        await precacheImage(
          p,
          context,
          onError: (_, _) {},
        ).timeout(const Duration(seconds: 10), onTimeout: () {});
      }
    });
  }

  /// The app opened fresh, in [look], to the moment its welcome's first
  /// scene is first drawn, its pictures decoded.
  Future<void> open(WidgetTester tester, IntroLook look) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    debugDisableShadows = false;
    SharedPreferences.setMockInitialValues({'knowit.debug.intro': look.name});
    await tester.pumpWidget(const AstutoApp());
    for (int i = 0; i < 60; i++) {
      if (find.byKey(const ValueKey('intro-stage')).evaluate().isNotEmpty) {
        break;
      }
      await tester.pump(const Duration(milliseconds: 20));
    }
    await decode(tester);
  }

  Future<void> leave(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    debugDefaultTargetPlatformOverride = null;
    debugDisableShadows = true;
  }

  /// Runs the clock on [ms] milliseconds, in frames.
  Future<void> run(WidgetTester tester, int ms) async {
    const int frame = 40;
    for (int t = 0; t < ms; t += frame) {
      await tester.pump(
        Duration(milliseconds: ms - t < frame ? ms - t : frame),
      );
    }
  }

  /// The frames each scene is taken at, from when it comes up, and at rest.
  const Map<int, List<int>> frames = {
    0: [250, 650, 1100],
    2: [700, 1500, 2600],
  };
  const int rest = 4200;

  /// The mix's first scene, the orbits gathering into the fan, frame by
  /// frame from start to end.
  const List<int> mixFrames = [300, 900, 1600, 2000, 2400, 2800, 3200];

  for (final IntroLook look in IntroLook.values) {
    if (!looks.contains(look)) continue;
    testWidgets('the welcome, ${look.name}', (tester) async {
      await open(tester, look);
      for (int scene = 0; scene < kIntroScenes; scene++) {
        if (scene > 0) {
          await tester.tapAt(const Offset(195, 300));
          await tester.pump();
          await decode(tester);
        }
        int at = 0;
        for (final int ms
            in (scene == 0 && look == IntroLook.mix
                ? mixFrames
                : frames[scene] ?? const [1500])) {
          await run(tester, ms - at);
          at = ms;
          // The mix's real cards come up as it gathers: decoded as they do.
          if (look == IntroLook.mix && scene == 0) await decode(tester);
          await shoot('$lang-${look.name}-$scene-$ms');
        }
        await run(tester, rest - at);
        await shoot('$lang-${look.name}-$scene-rest');
      }
      await leave(tester);
    });

    // As a phone asking for less motion draws it: still, as it rests.
    testWidgets('the welcome, ${look.name}, still', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      await open(tester, look);
      await run(tester, 400);
      await decode(tester);
      await tester.pump();
      await shoot('$lang-${look.name}-0-still');
      await leave(tester);
    });
  }

  // The look that ships, at twice the text size: the words keep their
  // room, and the picture gives way where it must.
  testWidgets('the welcome at twice the text size', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await open(tester, DebugLooks.introShips);
    await run(tester, rest);
    await shoot('$lang-${DebugLooks.introShips.name}-large');
    await leave(tester);
  });

  // The 320-wide phone, no notch, in German: the look that ships, scene by
  // scene, and the three loved after it.
  testWidgets('the welcome on the small phone, in German', (tester) async {
    final dispatcher = tester.platformDispatcher;
    tester.view.physicalSize = const Size(320, 568) * 3;
    tester.view.padding = const FakeViewPadding(top: 20 * 3);
    tester.view.viewPadding = const FakeViewPadding(top: 20 * 3);
    dispatcher.localeTestValue = const Locale('de');
    dispatcher.localesTestValue = [const Locale('de')];
    for (final IntroLook look in IntroLook.values) {
      if (!looks.contains(look)) continue;
      await open(tester, look);
      for (int scene = 0; scene < kIntroScenes; scene++) {
        if (scene > 0) {
          await tester.tapAt(const Offset(160, 200));
          await tester.pump();
          await decode(tester);
        }
        await run(tester, rest);
        await decode(tester);
        await tester.pump();
        await shoot('de-small-${look.name}-$scene');
      }
      if (look == DebugLooks.introShips) {
        await tester.tap(find.byKey(const ValueKey('intro-start')));
        await run(tester, 1200);
        await shoot('de-small-loves');
        // On this phone the grid scrolls: each is brought up, as a reader
        // would, before it is tapped.
        for (final String key in const ['space', 'history', 'music']) {
          await tester.ensureVisible(find.byKey(ValueKey('love-$key')));
          await run(tester, 300);
          await tester.tap(find.byKey(ValueKey('love-$key')));
          await run(tester, 300);
        }
        await shoot('de-small-loves-three');
      }
      await leave(tester);
    }
  });

  /// A reader on their third day, today's five read, who loves [loved]:
  /// the app opens on the finished day, nothing asked over it.
  Map<String, Object> reader(String theme, List<String> loved) {
    final DateTime now = DateTime.now();
    String day(int back) => dateKey(now.subtract(Duration(days: back)));
    final List<String> deck = dealDay(date: now).cards
        .take(kPillsPerDay)
        .map((p) => p.id)
        .toList();
    return {
      'knowit.onboarded': true,
      'knowit.pushAsked': true,
      'knowit.widgetAsked': true,
      'knowit.accountOffered': true,
      'knowit.reviewAsked': true,
      'knowit.goalAsked': true,
      'knowit.placeAsks': 9,
      'knowit.todayDate': day(0),
      'knowit.todayDeckIds': deck,
      'knowit.todayIndex': deck.length,
      'knowit.streak': 3,
      'knowit.bestStreak': 3,
      'knowit.lastCompletionDate': day(0),
      'knowit.completedDates': [day(2), day(1), day(0)],
      'knowit.seenIds': deck,
      'knowit.loved': loved,
      'knowit.theme': theme,
    };
  }

  /// The profile's own list, under the tabs' page view.
  Finder profileList() => find
      .descendant(
        of: find.byType(ProfileScreen),
        matching: find.byType(Scrollable),
      )
      .first;

  /// Down the profile until [target] stands [from] points under the top.
  Future<void> scrollTo(WidgetTester tester, Finder target, double from) async {
    await tester.scrollUntilVisible(target, 200, scrollable: profileList());
    await run(tester, 400);
    final double top = tester.getTopLeft(target).dy;
    await tester.drag(profileList(), Offset(0, from - top));
    await run(tester, 900);
  }

  // Profile, where the three loved are changed: none yet and three, at night
  // and on paper; the page that changes them; and the developer tools'
  // picker of the welcome.
  for (final String theme in ['dark', 'light']) {
    testWidgets('the subjects loved, in Profile, $theme', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      debugDisableShadows = false;
      for (final List<String> loved in const [
        <String>[],
        ['space', 'history', 'music'],
      ]) {
        SharedPreferences.setMockInitialValues(reader(theme, loved));
        await tester.pumpWidget(const AstutoApp());
        await run(tester, 1500);
        await tester.tap(find.byKey(const ValueKey('tab-Profile')));
        await run(tester, 1200);
        await scrollTo(
          tester,
          find.byKey(const ValueKey('profile-topics')),
          150,
        );
        await shoot('$lang-profile-loves-$theme-${loved.length}');
        if (loved.isNotEmpty && theme == 'dark') {
          await tester.tap(find.byKey(const ValueKey('profile-loves')));
          await run(tester, 1500);
          await shoot('$lang-profile-loves-page');
          await tester.tap(find.byKey(const ValueKey('loves-back')));
          await run(tester, 900);
          await scrollTo(
            tester,
            find.byKey(const ValueKey('debug-intro')),
            120,
          );
          await shoot('$lang-profile-debug-intro');
        }
        await tester.pumpWidget(const SizedBox());
      }
      debugDefaultTargetPlatformOverride = null;
      debugDisableShadows = true;
    });
  }
}
