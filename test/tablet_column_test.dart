// The app on a tablet: a column in the middle of the screen, as wide as a
// phone, and everything in it measured by the column and not by the tablet.
// On 28 December 2026 the rows of All the books, laid out by an iPad's own
// width, ran 572 points out of the column: the books past the first two of
// each row could not be seen, nor opened.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/books/player_room.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/courses/voice.dart';
import 'package:astuto/courses/voice_player_view.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/main.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/explore_screen.dart';
import 'package:astuto/theme.dart';

import 'explore/core_harness.dart' show loadFonts;

Future<void> _settle(WidgetTester tester, [int frames = 12]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Finder _down() => find
    .descendant(
      of: find.byType(ExploreScreen),
      matching: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    )
    .first;

/// Down the page a screen at a time, [screens] of them or to its end: any
/// row that does not fit the column is an error the framework throws.
Future<void> _downThePage(WidgetTester tester, {int screens = 14}) async {
  final double step = tester.view.physicalSize.height * 0.8;
  for (var i = 0; i < screens; i++) {
    final ScrollPosition list = tester.state<ScrollableState>(_down()).position;
    if (list.pixels >= list.maxScrollExtent) break;
    list.jumpTo(math.min(list.pixels + step, list.maxScrollExtent));
    await _settle(tester, 3);
  }
  // And back up, where the chips are.
  tester.state<ScrollableState>(_down()).position.jumpTo(0);
  await _settle(tester);
}

void main() {
  setUpAll(() async {
    await loadFonts();
    PillBank.fetch = (url) async => null;
  });

  setUp(() {
    Remote.fetch = (url) async => null;
    Remote.build = 99;
  });
  tearDown(Remote.reset);

  for (final (String name, Size size, int? told) in const [
    ('an iPad of 13 inches', Size(1032, 1376), null),
    ('a tablet of 10 inches', Size(800, 1280), null),
    ('a tablet of 7 inches', Size(600, 960), null),
    // The width the server can give the column, at its widest.
    ('an iPad whose column the server widened', Size(1032, 1376), 700),
  ]) {
    testWidgets('Explore keeps to its column on $name', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final double wide = (told ?? kColumnWidth.fallback).toDouble();
      if (told != null) {
        final Map<String, dynamic> doc = jsonDecode(
          File('web/remote/config.json').readAsStringSync(),
        ) as Map<String, dynamic>;
        ((doc['app'] as Map<String, dynamic>).putIfAbsent(
          'tunables',
          () => <String, dynamic>{},
        ) as Map<String, dynamic>)['column.width'] = told;
        Remote.adopt(RemoteConfig.parse(jsonEncode(doc)));
      }
      SharedPreferences.setMockInitialValues({
        'knowit.onboarded': true,
        'knowit.pushAsked': true,
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester, 20);
      await tester.tap(find.byKey(const ValueKey('tab-Explore')).first);
      await _settle(tester);

      // The screen, to everything inside the app, is the column.
      final Rect column = tester.getRect(find.byType(ExploreScreen));
      expect(column.width, closeTo(wide, 4));
      expect(
        MediaQuery.sizeOf(tester.element(find.byType(ExploreScreen))),
        Size(wide, size.height),
      );
      await _downThePage(tester);

      // Books and courses, to the last book.
      final Finder books = find.byKey(const ValueKey('page-learn-off'));
      await tester.ensureVisible(books);
      await _settle(tester, 4);
      await tester.tap(books);
      await _settle(tester);
      await _downThePage(tester, screens: 40);

      // A subject's page, with its path.
      final Finder subject = find.byKey(
        const ValueKey('subject-Economics-off'),
      );
      await tester.ensureVisible(subject);
      await _settle(tester, 4);
      await tester.tap(subject);
      await _settle(tester);
      await _downThePage(tester);
      await tester.pumpWidget(const SizedBox());
      await _settle(tester, 4);
    });
  }

  // The menu is laid where the finger is, and a finger is told from the
  // window's edge, not from the column's.
  for (final (String name, Size size) in const [
    ('a phone', Size(390, 844)),
    ('an iPad of 13 inches', Size(1032, 1376)),
  ]) {
    testWidgets('held, the small player offers Close by the finger on $name', (
      tester,
    ) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      VoicePlayer.audio = false;
      VoicePlayer.instance.debugReset();
      BookPlayerRoom.reset();
      addTearDown(() {
        VoicePlayer.instance.debugReset();
        BookPlayerRoom.reset();
      });
      CourseCatalog.adopt(
        CoursesDoc.parse(
          File('test/data/courses_fixture.json').readAsStringSync(),
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(Brightness.dark),
          navigatorKey: BookPlayerRoom.navigator,
          navigatorObservers: [BookPlayerRoom.routes],
          builder: (context, child) =>
              PhoneFrame(child: VoicePlayerHost(child: child!)),
          home: const Scaffold(),
        ),
      );
      VoicePlayer.instance.debugShow(
        kCourses[3],
        kCourses[3].lessons[2],
        at: const Duration(seconds: 30),
        playing: false,
      );
      await _settle(tester);
      final Rect mini = tester.getRect(
        find.byKey(const ValueKey('mini-voice-player')),
      );
      final Offset finger = Offset(mini.left + 40, mini.center.dy);
      await tester.longPressAt(finger);
      await _settle(tester, 6);
      final Finder close = find.byKey(const ValueKey('mini-dock-close'));
      final Rect menu = tester.getRect(close);
      expect(menu.left, greaterThanOrEqualTo(mini.left - 12));
      expect((menu.left - finger.dx).abs(), lessThan(60));
      expect(menu.bottom, lessThan(size.height));
      await tester.tap(close);
      await _settle(tester, 12);
      expect(VoicePlayer.instance.lesson, isNull);
      await tester.pumpWidget(const SizedBox());
      await _settle(tester, 4);
    });
  }
}
