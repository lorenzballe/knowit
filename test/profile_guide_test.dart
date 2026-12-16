// The Profile guide (lib/widgets/profile_guide.dart): each lit section is
// wrapped evenly, never reaching into its neighbour or under the line over
// the page. SHOTS=<dir> writes the sequence there.
//
//   flutter test test/profile_guide_test.dart

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/screens/profile_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/account.dart';
import 'package:astuto/sync/board.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/profile_guide.dart';
import 'package:astuto/widgets/profile_tip.dart';

Future<void> _fonts() async {
  const faces = {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
  };
  for (final face in faces.entries) {
    final loader = FontLoader(face.key);
    final bytes = await File(face.value).readAsBytes();
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
    await loader.load();
  }
}

Rect _rect(WidgetTester t, Finder f) => t.getRect(f);

void main() {
  for (final String theme in ['dark', 'light']) {
    testWidgets('each lit section wrapped evenly, $theme', (tester) async {
      await tester.runAsync(_fonts);
      tester.view.physicalSize = const Size(402 * 3, 874 * 3);
      tester.view.devicePixelRatio = 3;
      tester.view.padding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({
        'knowit.onboarded': true,
        'knowit.topics': ['science', 'history', 'art'],
        'knowit.lovedTopics': ['science', 'history'],
      });
      final AppState app = AppState();
      await app.init();
      final GuideCue cue = GuideCue();
      addTearDown(cue.dispose);
      final GlobalKey frame = GlobalKey();
      final Brightness b = theme == 'dark' ? Brightness.dark : Brightness.light;
      await tester.pumpWidget(
        RepaintBoundary(
          key: frame,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: buildAstutoTheme(b),
            home: Scaffold(
              body: Builder(
                // As the shell gives it: under the status bar, top at
                // least 12.
                builder: (context) => ProfileScreen(
                  app: app,
                  account: Account(
                    uidOverride: 'me',
                    boardsOverride: MemoryBoardStore(),
                  ),
                  onSignedOut: () {},
                  guide: cue,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      final String? dir = Platform.environment['SHOTS'];
      Future<void> shot(String name) async {
        if (dir == null) return;
        await tester.runAsync(() async {
          final RenderRepaintBoundary r =
              frame.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await r.toImage(pixelRatio: 2);
          final png = await image.toByteData(format: ImageByteFormat.png);
          File('$dir/$theme-$name.png')
              .writeAsBytesSync(png!.buffer.asUint8List());
        });
      }

      cue.start();
      final Finder spots = find.byType(GuideSpot, skipOffstage: false);
      final Finder banner = find.byKey(const ValueKey('profile-guide'));
      Duration elapsed = Duration.zero;
      for (int i = 0; i < 3; i++) {
        // To the turn, through the glide, to the glow's height.
        final Duration until =
            kGuideArrive + kGuideStep * i + const Duration(milliseconds: 860);
        while (elapsed < until) {
          await tester.pump(const Duration(milliseconds: 20));
          elapsed += const Duration(milliseconds: 20);
        }
        final Finder spot = spots.at(i);
        final Rect r = _rect(tester, spot);
        final Rect lit = r.inflate(kGuideHalo);
        // Inside the screen, clear of the line over the page.
        expect(lit.top, greaterThanOrEqualTo(0), reason: 'spot $i on screen');
        expect(lit.bottom, lessThanOrEqualTo(874), reason: 'spot $i whole');
        if (i == 0) {
          expect(banner, findsOneWidget);
          expect(
            lit.top,
            greaterThan(_rect(tester, banner).bottom + 6),
            reason: 'the first glow sits under the line',
          );
        }
        // Never into a neighbour: the glow is less than half the gap.
        if (i == 1) {
          final Rect loves = _rect(
            tester,
            find.byKey(const ValueKey('profile-loves')),
          );
          expect(lit.top, greaterThan(loves.bottom), reason: 'clear of loves');
        }
        if (i == 0) {
          final Rect loves = _rect(
            tester,
            find.byKey(const ValueKey('profile-loves')),
          );
          expect(lit.bottom, lessThan(loves.top), reason: 'clear of loves');
        }
        await shot('${i + 1}');
      }
      // Done: nothing lit, nothing over the page.
      await tester.pump(const Duration(seconds: 3));
      expect(banner, findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('the reader\'s own finger on the page puts the guide away: '
      'the line goes, nothing more is lit, the page is not moved again', (
    tester,
  ) async {
    await tester.runAsync(_fonts);
    tester.view.physicalSize = const Size(390 * 3, 852 * 3);
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 59 * 3, bottom: 34 * 3);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'knowit.onboarded': true,
      'knowit.topics': ['science', 'history', 'art'],
    });
    final AppState app = AppState();
    await app.init();
    final GuideCue cue = GuideCue();
    addTearDown(cue.dispose);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        home: Scaffold(
          body: ProfileScreen(
            app: app,
            account: Account(
              uidOverride: 'me',
              boardsOverride: MemoryBoardStore(),
            ),
            onSignedOut: () {},
            guide: cue,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    final Finder banner = find.byKey(const ValueKey('profile-guide'));
    cue.start();
    // Into the first glide, the line up.
    for (int i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(banner, findsOneWidget);
    expect(cue.running, isTrue);
    final ScrollPosition page = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    await tester.drag(find.byType(ListView), const Offset(0, -120));
    for (int i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(cue.running, isFalse);
    expect(cue.value, isNull);
    expect(banner, findsNothing);
    final double at = page.pixels;
    await tester.pump(const Duration(seconds: 5));
    expect(page.pixels, at, reason: 'the page is the reader\'s now');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('"Open Profile" answers once the tip has gone, so Profile is '
      'never cut to under a tip still sinking through a blurred dim', (
    tester,
  ) async {
    await tester.runAsync(_fonts);
    late BuildContext here;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        home: Builder(
          builder: (context) {
            here = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    bool? answer;
    showProfileTip(here).then((open) => answer = open);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    final Finder tip = find.byKey(const ValueKey('profile-tip'));
    expect(tip, findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('profile-tip-open')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(answer, isNull, reason: 'still going');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(tip, findsNothing);
    expect(answer, isTrue);
  });
}
