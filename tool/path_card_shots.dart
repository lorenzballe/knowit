// Photographs every path's card of the row to go on with
// (lib/paths/path_cards.dart) on one sheet, to see at a glance that no sun is
// cut and no line is too long for it.
//
//   OUT=/some/folder TONGUE=de PAPER=true \
//     flutter test tool/path_card_shots.dart --update-goldens
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/courses/course_catalog.dart';
import 'package:astuto/courses/course_progress.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/data/books.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/explore/blocks/core/continue_block.dart' show Started;
import 'package:astuto/explore/blocks/core/going_block.dart' show StartedCard;
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/paths/path_cards.dart';
import 'package:astuto/paths/paths.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/web/card_thumb.dart';

import '../test/explore/core_harness.dart' show loadFonts, readyApp;

void main() {
  final Map<String, String> env = Platform.environment;
  final String out = env['OUT'] ?? 'shots';
  final String tongue = env['TONGUE'] ?? 'en';
  final bool paper = env['PAPER'] == 'true';

  // The six courses, two lessons in, and a dozen books, one idea read.
  testWidgets('the courses and the books under way', (tester) async {
    await tester.runAsync(loadFonts);
    Remote.adopt(Remote.embedded);
    CourseCatalog.adopt(
      CoursesDoc.parse(File('web/courses/courses.json').readAsStringSync()),
    );
    const int across = 3;
    final List<CardBook> books = booksOf(
      PillBank.live,
      today: DateTime(2026, 12, 29),
    );
    final List<Started> begun = [
      for (final Course c in kCourses) Started.course(c, read: 2, next: 2),
      for (int i = 0; i < 12; i++)
        Started.book(books[i * 4], read: 1, next: 1, at: 1),
    ];
    tester.view
      ..physicalSize = Size(
        across * 312.0 + 12,
        (begun.length / across).ceil() * 248 + 12,
      )
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    debugDisableShadows = false;
    CardThumb.image = (url) => MemoryImage(
      File(
        'web/cards/${url.pathSegments.sublist(url.pathSegments.indexOf('cards') + 1).join('/')}',
      ).readAsBytesSync(),
    );
    CourseProgress.instance.resetForTests([
      for (final Course c in kCourses)
        for (final Lesson l in c.lessons.take(2)) l.id,
    ]);
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(tongue),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(paper ? Brightness.light : Brightness.dark),
        debugShowCheckedModeBanner: false,
        home: Builder(
          builder: (context) => Material(
            color: context.p.surface,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final Started s in begun)
                    SizedBox(
                      width: 300,
                      height: 236,
                      child: StartedCard(
                        started: s,
                        locked: false,
                        onTap: () {},
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      for (int i = 0; i < 10; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 60));
        await tester.pump(const Duration(milliseconds: 200));
      }
    });
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$out/begun-cards-$tongue.png'),
    );
    debugDisableShadows = true;
  });

  testWidgets('every path as a card', (tester) async {
    await tester.runAsync(loadFonts);
    Remote.adopt(Remote.embedded);
    CourseCatalog.adopt(
      CoursesDoc.parse(File('web/courses/courses.json').readAsStringSync()),
    );
    final int across = int.parse(env['ACROSS'] ?? '6');
    final double dpr = double.parse(env['DPR'] ?? '1');
    final List<LearnPath> paths = [...everySkillPath(), ...everySubjectPath()];
    final Size sheet = Size(
      across * 312.0 + 12,
      ((paths.length / across).ceil()) * 248 + 12,
    );
    tester.view
      ..physicalSize = sheet * dpr
      ..devicePixelRatio = dpr;
    addTearDown(tester.view.reset);
    debugDisableShadows = false;
    late AppState app;
    await tester.runAsync(() async => app = await readyApp());
    // A few cards of each read, so that the line under the title is long.
    for (final LearnPath p in paths) {
      if (PathReader(app).next(p) case final CardsStep s) {
        app.seenIds.addAll(s.cards.take(4).map((c) => c.id));
      }
    }
    final PathReader reader = PathReader(app);
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(tongue),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(paper ? Brightness.light : Brightness.dark),
        debugShowCheckedModeBanner: false,
        home: Builder(
          builder: (context) => Material(
            color: context.p.surface,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final LearnPath p in paths)
                    if (reader.next(p) case final PathStep s)
                      SizedBox(
                        width: 300,
                        height: 236,
                        child: PathCard(
                          path: p,
                          reader: reader,
                          step: s,
                          onTap: () {},
                          onGo: () {},
                        ),
                      ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      for (int i = 0; i < 8; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 60));
        await tester.pump(const Duration(milliseconds: 200));
      }
    });
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$out/path-cards-$tongue.png'),
    );
    debugDisableShadows = true;
  });
}
