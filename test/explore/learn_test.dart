// Learn: one section, three formats, each with how long it takes.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/courses/course_box.dart' show CourseBox;
import 'package:astuto/courses/course_progress.dart';
import 'package:astuto/courses/course_wide.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/courses/theme_course.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/explore/blocks/core/books_block.dart' show SubjectChips;
import 'package:astuto/explore/blocks/core/learn_block.dart'
    show LearnCourseCard, MiniCoursesScreen;
import 'package:astuto/explore/blocks/core/paths_block.dart';
import 'package:astuto/explore/catalogue.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/widgets/explore/explore_engine.dart' show isReplaced;
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/l10n/l10n.dart';
import 'package:astuto/paths/path_steps.dart' show PathBars;
import 'package:astuto/theme.dart';
import 'package:astuto/screens/card_path_screen.dart';
import 'package:astuto/state/app_state.dart';

import 'core_harness.dart';

void main() {
  // The app's own faces: the test's square ones are twice as wide.
  setUpAll(loadFonts);
  learnCompat();
  testWidgets('the courses stand wide, one beside the other, the next one\'s '
      'edge in sight: each its picture, its subject, how long; a tap opens '
      'it', (tester) async {
    CourseProgress.instance.resetForTests();
    final AppState app = await readyApp();
    for (final (Size phone, double type, String tongue) in const [
      (Size(390, 844), 1.0, 'en'),
      (Size(320, 568), 1.0, 'de'),
      (Size(320, 568), 1.6, 'pl'),
    ]) {
      final CoreHost host = CoreHost(app, language: tongue);
      await pumpSections(
        tester,
        host,
        [
          ExploreSection.fromJson({
            'id': 'learn',
            'block': 'learn',
            'books': false,
          }),
        ],
        size: phone,
        text: type,
        locale: Locale(tongue),
      );
      expect(tester.takeException(), isNull, reason: '$phone $type $tongue');
      expect(find.byType(LearnCourseCard), findsNothing);
      final Rect first = tester.getRect(find.byType(CourseWide).first);
      final Rect second = tester.getRect(find.byType(CourseWide).at(1));
      // Wide, never the covers two to a row; larger words take the height
      // they need.
      expect(first.width, greaterThan(first.height * (type > 1 ? 1 : 1.3)));
      expect(first.left, 20);
      expect(second.left, greaterThan(first.right));
      expect(second.left, lessThan(phone.width - 6));
      final Course course = tester
          .widget<CourseWide>(find.byType(CourseWide).first)
          .course;
      final AppLocalizations l = lookupAppLocalizations(Locale(tongue));
      expect(find.text(l.subjectOf(course.subject.name)), findsWidgets);
      if (type > 1) {
        await tester.pumpWidget(const SizedBox());
        continue;
      }
      await tester.tap(find.byType(CourseWide).first);
      await tester.pump();
      expect(host.notes.last.$2, 'course opened');
      expect(host.notes.last.$3, {'course': course.id});
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('every course on its page, one to a row and as wide as it, the '
      'subjects over them; one picked leaves its own, All brings them back', (
    tester,
  ) async {
    CourseProgress.instance.resetForTests();
    final AppState app = await readyApp();
    tester.view.physicalSize = const Size(390, 1900) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        home: MiniCoursesScreen(app: app),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    List<Course> shown() => [
      for (final CourseWide w in tester.widgetList<CourseWide>(
        find.byType(CourseWide),
      ))
        w.course,
    ];
    expect(shown().toSet(), kCourses.toSet());
    final List<Rect> at = [
      for (int i = 0; i < kCourses.length; i++)
        tester.getRect(find.byType(CourseWide).at(i)),
    ];
    for (final (int i, Rect r) in at.indexed) {
      expect(r.left, 20);
      expect(r.width, 350);
      if (i > 0) expect(r.top - at[i - 1].bottom, 14);
    }
    // The subjects are over the first of them.
    final Finder chips = find.byType(SubjectChips);
    expect(tester.getRect(chips).bottom, lessThanOrEqualTo(at.first.top));

    final Course one = kCourses.last;
    final Finder chip = find.byKey(
      ValueKey('library-subject-${one.subject.name}'),
    );
    final Finder row = find.descendant(
      of: chips,
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(chip, 120, scrollable: row);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(chip);
    await tester.pump(const Duration(milliseconds: 400));
    expect(shown().toSet(), {
      for (final Course c in kCourses)
        if (c.subject == one.subject) c,
    });
    final Finder all = find.byKey(const ValueKey('library-subject-all'));
    await tester.drag(chips, const Offset(2000, 0));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(all);
    await tester.pump(const Duration(milliseconds: 400));
    expect(shown().toSet(), kCourses.toSet());
    expect(tester.takeException(), isNull);
  });

  testWidgets('a course under way says how many of its lessons are done, one '
      'finished that it is done', (tester) async {
    final AppState app = await readyApp();
    final Course begun = kCourses.first, whole = kCourses[1];
    CourseProgress.instance.resetForTests([
      begun.lessons.first.id,
      for (final Lesson x in whole.lessons) x.id,
    ]);
    addTearDown(CourseProgress.instance.resetForTests);
    await pumpSections(tester, CoreHost(app), [
      ExploreSection.fromJson({
        'id': 'learn',
        'block': 'learn',
        'books': false,
      }),
    ], size: const Size(2400, 844));
    Finder on(Course c) => find.byKey(ValueKey('course-${c.id}'));
    expect(
      find.descendant(
        of: on(begun),
        matching: find.text('1 of ${begun.lessons.length} lessons'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: on(begun), matching: find.byType(PathBars)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: on(whole), matching: find.byType(PathBars)),
      findsNothing,
    );
  });

  testWidgets('with the covers back (courses.wide off) Learn shows every kind '
      'of course on one shelf, and the books', (tester) async {
    serverSays(flags: {'courses.wide': false});
    final AppState app = await readyApp();
    await pumpSections(tester, CoreHost(app), [
      ExploreSection.fromJson({'id': 'learn', 'block': 'learn'}),
    ]);
    expect(tester.takeException(), isNull);
    expect(find.text('Learn'), findsOneWidget);
    // Mini-courses and courses share one shelf, with no head of their own.
    expect(find.text('Mini-courses'), findsNothing);
    expect(find.byKey(const ValueKey('learn-shelf')), findsOneWidget);
    expect(find.byType(LearnCourseCard), findsWidgets);
  });

  testWidgets('with the covers back, a subject with one course says what it '
      'gives beside its cover, and that opens it too; where there is no room, '
      'the cover alone', (tester) async {
    serverSays(flags: {'courses.wide': false});
    final AppState app = await readyApp();
    final Course only = kCourses.firstWhere(
      (c) => kCourses.where((o) => o.subject == c.subject).length == 1,
    );
    for (final (Size phone, double text, bool words) in const [
      (Size(390, 844), 1.0, true),
      (Size(375, 667), 1.0, true),
      (Size(320, 568), 1.3, false),
    ]) {
      final CoreHost host = CoreHost(app, subject: only.subject.name);
      await pumpSections(
        tester,
        host,
        [
          ExploreSection.fromJson({
            'id': 'learn',
            'block': 'learn',
            'books': 0,
          }),
        ],
        size: phone,
        text: text,
      );
      expect(tester.takeException(), isNull, reason: '$phone at $text');
      final Finder line = find.text(only.line, findRichText: true);
      expect(find.byType(LearnCourseCard), findsOneWidget);
      expect(line, words ? findsWidgets : findsNothing);
      if (!words) continue;
      expect(
        tester.getTopLeft(line.first).dx,
        greaterThan(tester.getTopRight(find.byType(LearnCourseCard)).dx),
      );
      expect(tester.getTopRight(line.first).dx, lessThan(phone.width));
      await tester.tap(line.first);
      await tester.pump();
      expect(host.notes.last.$2, 'course opened');
      expect(host.notes.last.$3, {'course': only.id});
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('with no course published, Learn shows mini-courses and books '
      'and no way to the courses', (tester) async {
    CourseCatalog.adopt(CoursesDoc.none);
    addTearDown(CourseCatalog.reset);
    final AppState app = await readyApp();
    await pumpSections(tester, CoreHost(app), [
      ExploreSection.fromJson({'id': 'learn', 'block': 'learn'}),
    ]);
    expect(tester.takeException(), isNull);
    expect(find.text('Learn'), findsOneWidget);
    expect(find.byKey(const ValueKey('learn-shelf')), findsOneWidget);
    expect(find.byType(CourseBox), findsWidgets);
    // A course is more than its cards: its cover never counts them.
    expect(find.text('10 cards'), findsNothing);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('course-'),
      ),
      findsNothing,
    );
    // Every mini-course is still one tap away (owner, 20 December 2026).
    expect(find.byKey(const ValueKey('learn-all')), findsOneWidget);
  });

  testWidgets('once a course is published, Learn leads to the courses', (
    tester,
  ) async {
    final CoursesDoc fixture = CourseCatalog.doc;
    CourseCatalog.adopt(CoursesDoc.none);
    addTearDown(CourseCatalog.reset);
    final AppState app = await readyApp();
    await pumpSections(tester, CoreHost(app), [
      ExploreSection.fromJson({'id': 'learn', 'block': 'learn'}),
    ]);
    CourseCatalog.adopt(fixture);
    await pumpSections(tester, CoreHost(app), [
      ExploreSection.fromJson({'id': 'learn', 'block': 'learn'}),
    ]);
    expect(find.byKey(const ValueKey('learn-all')), findsOneWidget);
  });

  test('a theme leads to the course that names it, and to none otherwise', () {
    for (final Course c in kCourses) {
      for (final String genre in c.themes) {
        expect(courseForTheme(genre)?.id, c.id, reason: genre);
      }
    }
    expect(courseForTheme('economics.no_such_theme'), isNull);
  });

  testWidgets('a mini-course whose theme has a course ends on "Continue '
      'with the course"', (tester) async {
    final AppState app = await readyApp();
    final CardPath path = pathsOf(
      PillBank.live,
      today: DateTime(2026, 11, 16),
      limit: 400,
    ).firstWhere((p) => courseForTheme(p.genre.id) != null);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        home: CardPathScreen(app: app, path: path),
      ),
    );
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('CONTINUE WITH THE COURSE'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('CONTINUE WITH THE COURSE'), findsOneWidget);
  });
}

/// The sections of the served Explore document.
List<ExploreSection> _served(String path) => [
  for (final Object? s
      in (jsonDecode(File(path).readAsStringSync()) as Map)['sections'] as List)
    ExploreSection.fromJson((s as Map).cast<String, Object?>()),
];

void learnCompat() {
  for (final String doc in [
    'remote/explore.json',
    'remote/examples/explore-today.json',
  ]) {
    test(
      '$doc: a build without the learn block still gets paths and '
      'courses; a build with it gets learn alone, or what took its place',
      () {
        final List<ExploreSection> all = _served(doc);
        bool drawable(ExploreSection s) =>
            kExploreBlocks.containsKey(s.block) && !isReplaced(s);
        // An old build: it does not know `learn`, and reads no `replacedBy`.
        final ExploreBlock learn = kExploreBlocks.remove('learn')!;
        try {
          final Set<String> old = {
            for (final s in all)
              if (kExploreBlocks.containsKey(s.block)) s.block,
          };
          expect(old, containsAll(['paths', 'courses']));
          expect(old, isNot(contains('learn')));
          // Even a parser that did read it keeps them while learn is unknown.
          expect(
            all.where((s) => s.block == 'paths' && drawable(s)),
            isNotEmpty,
          );
        } finally {
          kExploreBlocks['learn'] = learn;
        }
        final Set<String> now = {
          for (final s in all)
            if (drawable(s)) s.block,
        };
        expect(now.contains('learn') || now.contains('books-courses'), isTrue);
        expect(now, isNot(contains('paths')));
        expect(now, isNot(contains('courses')));
      },
    );
  }
}
