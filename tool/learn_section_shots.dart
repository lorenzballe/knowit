// Learn in Explore: mini-courses, courses and books, each with its time,
// photographed in a phone frame, and a mini-course's page ending on
// "Continue with the course".
//
//   FLUTTER_ROOT=... flutter test tool/learn_section_shots.dart \
//     --update-goldens
//
// A camera, not a check: it lives outside test/ so CI never runs it. The
// pictures land in tool/shots/learn/; copy them to assets/brand/review/.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/courses/courses.dart';
import 'package:astuto/courses/theme_course.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/explore/blocks/core/paths_block.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/screens/card_path_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/explore/explore_engine.dart';
import 'package:astuto/widgets/web/card_thumb.dart';
import 'package:astuto/sync/book_audio_client.dart';

import '../test/explore/core_harness.dart';

const Size _phone = Size(390, 844);
const Size _canvas = Size(470, 924);

/// The phone: a dark bezel, rounded, the screen inside it.
Widget _frame(Widget screen, Brightness b) => ColoredBox(
  color: b == Brightness.dark
      ? const Color(0xFF1B1D22)
      : const Color(0xFFE9E6DF),
  child: Center(
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0C),
        borderRadius: BorderRadius.circular(62),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(50),
        child: SizedBox.fromSize(
          size: _phone,
          child: MediaQuery(
            data: const MediaQueryData(
              size: _phone,
              padding: EdgeInsets.only(top: 54, bottom: 34),
            ),
            child: screen,
          ),
        ),
      ),
    ),
  ),
);

Future<void> _shot(
  WidgetTester tester,
  Widget Function(BuildContext) screen,
  String name, {
  Locale locale = const Locale('it'),
  Brightness b = Brightness.dark,
  Future<void> Function()? then,
}) async {
  tester.view.physicalSize = _canvas * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final GlobalKey key = GlobalKey();
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildAstutoTheme(b),
      debugShowCheckedModeBanner: false,
      home: RepaintBoundary(
        key: key,
        child: _frame(Builder(builder: screen), b),
      ),
    ),
  );
  // The covers decoded off the fake clock, as a phone has them.
  for (int i = 0; i < 3; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
    await tester.pump(const Duration(milliseconds: 200));
  }
  for (int i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
  if (then != null) {
    await then();
    for (int i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }
  await expectLater(
    find.byKey(key),
    matchesGoldenFile('shots/learn/$name.png'),
  );
}

Widget _explore(BuildContext context, AppState app, String lang) {
  final CoreHost host = CoreHost(app, language: lang);
  return Scaffold(
    body: CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: SizedBox(height: 62)),
        ExploreSliver(
          host: host,
          slots: exploreSlots(context, host, [
            ExploreSection.fromJson({'id': 'learn', 'block': 'learn'}),
          ], app.remoteContext(lang)),
        ),
      ],
    ),
  );
}

void main() {
  setUpAll(loadFonts);
  // Courses are published with the site; these shots use the tests' fixture.
  CourseCatalog.adopt(
    CoursesDoc.parse(File('test/data/courses_fixture.json').readAsStringSync()),
  );
  // The books' real covers from the site's folder, and the voice there.
  final Map<String, ImageProvider> covers = {};
  setUp(() {
    BookAudioClient.reachable = () => true;
    CardThumb.image = (url) => covers.putIfAbsent(
      url.pathSegments.last,
      () => MemoryImage(
        File('web/cards/covers/${url.pathSegments.last}').readAsBytesSync(),
      ),
    );
  });

  for (final (String lang, Brightness b, String name) in [
    ('it', Brightness.dark, 'learn-it'),
    ('en', Brightness.dark, 'learn-en'),
    ('it', Brightness.light, 'learn-it-light'),
    ('en', Brightness.light, 'learn-en-light'),
  ]) {
    testWidgets(name, (tester) async {
      final AppState app = await readyApp();
      await _shot(
        tester,
        (context) => _explore(context, app, lang),
        name,
        locale: Locale(lang),
        b: b,
      );
    });
  }

  for (final (Brightness b, String name) in [
    (Brightness.dark, 'learn-mini-course-top'),
    (Brightness.light, 'learn-mini-course-top-light'),
  ]) {
    testWidgets(name, (tester) async {
      final AppState app = await readyApp();
      final CardPath path = pathsOf(
        PillBank.live,
        today: DateTime(2026, 12, 12),
        limit: 400,
      ).firstWhere((p) => courseForTheme(p.genre.id) != null);
      await _shot(
        tester,
        (context) => CardPathScreen(app: app, path: path),
        name,
        b: b,
      );
    });
  }

  testWidgets('learn-mini-course', (tester) async {
    final AppState app = await readyApp();
    final CardPath path = pathsOf(
      PillBank.live,
      today: DateTime(2026, 12, 12),
      limit: 400,
    ).firstWhere((p) => courseForTheme(p.genre.id) != null);
    await _shot(
      tester,
      (context) => CardPathScreen(app: app, path: path),
      'learn-mini-course',
      then: () async {
        await tester.drag(find.byType(ListView).first, const Offset(0, -900));
      },
    );
  });
}
