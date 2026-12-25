import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/books/player_room.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/courses/courses_screen.dart';
import 'package:astuto/courses/voice.dart';
import 'package:astuto/courses/voice_player_view.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/chunky.dart';

import 'explore/core_harness.dart' show loadFonts;

/// The small player and the foot of the pages under it: no page's button may
/// stand under the player (the owner, 25 December 2026: a course's "Start"
/// did, while a lesson of another played).
void main() {
  CourseCatalog.adopt(
    CoursesDoc.parse(File('test/data/courses_fixture.json').readAsStringSync()),
  );
  setUpAll(loadFonts);

  setUp(() {
    VoicePlayer.audio = false;
    SharedPreferences.setMockInitialValues({});
    VoicePlayer.instance.debugReset();
    BookPlayerRoom.reset();
  });

  Future<void> open(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 47 * 3, bottom: 34 * 3);
    tester.view.viewPadding = tester.view.padding;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(
          Platform.environment['SHOT_DARK'] == null
              ? Brightness.light
              : Brightness.dark,
        ),
        debugShowCheckedModeBanner: false,
        navigatorKey: BookPlayerRoom.navigator,
        navigatorObservers: [BookPlayerRoom.routes],
        builder: (context, child) => VoicePlayerHost(child: child!),
        home: const Scaffold(),
      ),
    );
    VoicePlayer.instance.debugShow(
      kCourses[3],
      kCourses[3].lessons[2],
      at: const Duration(seconds: 30),
      playing: false,
    );
    BookPlayerRoom.navigator.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => page),
    );
    for (int i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  final Finder mini = find.byKey(const ValueKey('mini-voice-player'));

  testWidgets('a course\'s button stands clear of the player, and comes back '
      'down once it has gone', (tester) async {
    await open(tester, CourseScreen(course: kCourses[0]));
    final Finder go = find.byType(ChunkyButton);
    expect(mini, findsOneWidget);
    expect(
      tester.getRect(go).bottom,
      lessThanOrEqualTo(tester.getRect(mini).top),
    );
    if (Platform.environment['SHOT_DOCK'] case final String to) {
      await expectLater(find.byType(MaterialApp), matchesGoldenFile(to));
    }
    final double up = tester.getRect(go).bottom;
    VoicePlayer.instance.debugReset();
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.getRect(go).bottom, greaterThan(up + 50));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a screen the player steps aside from is given no room for it', (
    tester,
  ) async {
    late double foot;
    await open(
      tester,
      PlayerAway(
        child: Builder(
          builder: (context) {
            foot = MediaQuery.paddingOf(context).bottom;
            return const Scaffold();
          },
        ),
      ),
    );
    expect(foot, 34);
    await tester.pumpWidget(const SizedBox());
  });
}
