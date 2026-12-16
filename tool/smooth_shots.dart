// ignore_for_file: invalid_use_of_visible_for_testing_member
// Photographs two changes frame by frame, to see that they move rather than
// snap, on a 402 by 874 iPhone with its real insets (62 over, 34 under):
//
// * the day finished: the fifth card thrown, the card after it, and that
//   one thrown, the shelf landing (today-<n>, a frame every 70 ms or so);
// * the small player swiped down: held a little way down, let go with a
//   flick, and followed until it has gone off the foot of the screen
//   (dock-<n>).
//
//   SHOTS=/some/folder flutter test tool/smooth_shots.dart --update-goldens
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/books/player_room.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/courses/voice.dart';
import 'package:astuto/courses/voice_player_view.dart';
import 'package:astuto/data/daily.dart' show dealDay;
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/main.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/pill_card_stack.dart';
import 'package:astuto/widgets/web/card_thumb.dart';

import '../test/explore/core_harness.dart' show loadFonts;
import '../test/flutter_test_config.dart' show NoPicture;

String _day(int back) {
  final DateTime now = DateTime.now();
  return dateKey(DateTime(now.year, now.month, now.day - back));
}

List<String> _five() =>
    dealDay(date: DateTime.now()).cards
        .take(kPillsPerDay)
        .map((p) => p.id)
        .toList();

/// A fourth day, four of its five read, everything the shell asks already
/// asked: the evening has nothing but its points.
Map<String, Object> _laterDay() {
  final List<String> five = _five();
  return {
    'knowit.onboarded': true,
    'knowit.plus': false,
    'knowit.streak': 3,
    'knowit.bestStreak': 3,
    'knowit.lastCompletionDate': _day(1),
    'knowit.completedDates': [_day(3), _day(2), _day(1)],
    'knowit.todayDate': _day(0),
    'knowit.todayDeckIds': five,
    'knowit.todayIndex': kPillsPerDay - 1,
    'knowit.seenIds': five.take(kPillsPerDay - 1).toList(),
    'knowit.pushAsked': true,
    'knowit.accountOffered': true,
    'knowit.widgetAsked': true,
    'knowit.locationPermission': 'denied',
    'knowit.placeAsks': 2,
    'knowit.levelTold': 99,
    'knowit.theme': 'dark',
  };
}

void main() {
  CourseCatalog.adopt(
    CoursesDoc.parse(File('test/data/courses_fixture.json').readAsStringSync()),
  );

  setUpAll(() async {
    await loadFonts();
    final String home = Platform.environment['HOME'] ?? '/root';
    final File cup = File(
      '$home/.pub-cache/hosted/pub.dev/cupertino_icons-1.0.9/assets/CupertinoIcons.ttf',
    );
    if (cup.existsSync()) {
      final FontLoader l = FontLoader('packages/cupertino_icons/CupertinoIcons')
        ..addFont(Future.value(ByteData.sublistView(cup.readAsBytesSync())));
      await l.load();
    }
    PillBank.fetch = (url) async => null;
    Remote.fetch = (url) async => null;
    CardThumb.image = NoPicture.new;
    VoicePlayer.audio = false;
  });

  final String out =
      Platform.environment['SHOTS'] ??
      '/tmp/claude-0/s/601910392173/scratchpad/smooth';

  setUp(() {
    final dispatcher = TestWidgetsFlutterBinding.instance.platformDispatcher;
    dispatcher.alwaysUse24HourFormatTestValue = true;
    dispatcher.localeTestValue = const Locale('it');
    dispatcher.localesTestValue = const [Locale('it')];
    final view = dispatcher.views.first;
    view.physicalSize = const Size(402, 874) * 3;
    view.devicePixelRatio = 3;
    view.padding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
    view.viewPadding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
  });

  tearDown(() {
    final dispatcher = TestWidgetsFlutterBinding.instance.platformDispatcher;
    dispatcher.views.first.reset();
    dispatcher.clearLocaleTestValue();
    dispatcher.clearLocalesTestValue();
    dispatcher.clearAlwaysUse24HourTestValue();
  });

  Future<void> shoot(String name) => expectLater(
    find.byType(MaterialApp).first,
    matchesGoldenFile('$out/$name.png'),
  );

  Future<void> settle(WidgetTester tester, {int frames = 14}) async {
    for (int f = 0; f < frames; f++) {
      await tester.pump(const Duration(milliseconds: 90));
    }
  }

  Future<void> fling(WidgetTester tester) async {
    final Rect deck = tester.getRect(find.byType(PillCardStack));
    await tester.flingFrom(
      Offset(deck.center.dx, deck.top + 90),
      const Offset(-320, 0),
      900,
    );
  }

  testWidgets('today', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    debugDisableShadows = false;
    SharedPreferences.setMockInitialValues(_laterDay());
    await tester.pumpWidget(const AstutoApp());
    await settle(tester, frames: 20);
    // The fifth thrown: the card after it comes up.
    await fling(tester);
    int n = 0;
    for (int f = 0; f < 6; f++) {
      await shoot('today-a${n++}');
      await tester.pump(const Duration(milliseconds: 70));
    }
    await settle(tester, frames: 12);
    // That one thrown: the shelf lands.
    await fling(tester);
    n = 0;
    for (int f = 0; f < 8; f++) {
      await shoot('today-b${n++}');
      await tester.pump(const Duration(milliseconds: 70));
    }
    await settle(tester, frames: 40);
    await shoot('today-b-end');
    await tester.pumpWidget(const SizedBox());
    debugDefaultTargetPlatformOverride = null;
    debugDisableShadows = true;
  });

  testWidgets('dock', (tester) async {
    debugDisableShadows = false;
    VoiceMotion.enabled = true;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        debugShowCheckedModeBanner: false,
        navigatorKey: BookPlayerRoom.navigator,
        navigatorObservers: [BookPlayerRoom.routes],
        builder: (context, child) =>
            VoicePlayerHost(child: child ?? const SizedBox.shrink()),
        home: Scaffold(
          extendBody: true,
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 80, 20, 0),
            children: [
              for (int i = 0; i < 6; i++)
                Container(
                  height: 120,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06 + i * 0.02),
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
            ],
          ),
          bottomNavigationBar: debugTabBar(
            ValueNotifier(const [0.0, 1.0, 0.0]),
          ),
        ),
      ),
    );
    final VoicePlayer v = VoicePlayer.instance;
    v.debugShow(
      kCourses[3],
      kCourses[3].lessons[2],
      at: const Duration(minutes: 2, seconds: 10),
    );
    await settle(tester);
    final Offset at = tester.getCenter(
      find.byKey(const ValueKey('mini-voice-player')),
    );
    Duration t = Duration.zero;
    final TestGesture g = await tester.startGesture(at);
    // Pulled down slowly, a few points a frame, then flicked.
    for (int i = 0; i < 6; i++) {
      t += const Duration(milliseconds: 16);
      await g.moveBy(const Offset(0, 6), timeStamp: t);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await shoot('dock-0-held');
    for (int i = 0; i < 3; i++) {
      t += const Duration(milliseconds: 16);
      await g.moveBy(const Offset(0, 14), timeStamp: t);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await g.up(timeStamp: t + const Duration(milliseconds: 8));
    for (int f = 1; f <= 8; f++) {
      await tester.pump(const Duration(milliseconds: 30));
      await shoot('dock-$f');
    }
    await settle(tester);
    await shoot('dock-end');
    v.debugReset();
    await tester.pump(const Duration(seconds: 1));
    debugDisableShadows = true;
  });
}
