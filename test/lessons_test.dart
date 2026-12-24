// The courses to read (lib/courses/lesson_page.dart): the ones published are
// whole; one is read from its page to its end; what the free plan opens.
//
//   flutter test test/lessons_test.dart
import 'dart:io';

import 'package:astuto/courses/course_catalog.dart';
import 'package:astuto/courses/course_progress.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/courses/courses_screen.dart';
import 'package:astuto/courses/lesson_page.dart';
import 'package:astuto/explore/blocks/core/continue_block.dart';
import 'package:astuto/explore/blocks/core/learn_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/screens/paywall_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'explore/core_harness.dart';

Future<void> _wait(WidgetTester tester) async {
  for (int i = 0; i < 14; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(loadFonts);
  setUp(() {
    CourseCatalog.adopt(
      CoursesDoc.parse(File('web/courses/courses.json').readAsStringSync()),
    );
    CourseProgress.instance.resetForTests();
  });
  tearDown(() {
    CourseCatalog.reset();
    CourseProgress.instance.resetForTests();
    courseReader = null;
  });

  test('every course published is whole', () {
    expect(kCourses, isNotEmpty);
    for (final Course c in kCourses) {
      expect(c.end, isNotNull, reason: c.id);
      for (final Lesson l in c.lessons) {
        expect(l.art, startsWith('<svg '), reason: l.id);
        expect(l.rule, isNotNull, reason: l.id);
        expect(l.ask, isNotNull, reason: l.id);
        expect(l.heads, isNotEmpty, reason: l.id);
      }
    }
  });

  test('only courses of lessons stand on the shelf: the one under way first, '
      'and in Continue', () async {
    final AppState app = await readyApp();
    final List<Object> shelf = courseShelf(app);
    expect(shelf, everyElement(isA<Course>()));
    expect(shelf, hasLength(kCourses.length));
    final Course last = shelf.last as Course;
    CourseProgress.instance.resetForTests([last.lessons.first.id]);
    expect(courseShelf(app).first, last);
    final Started s = startedOf(app).first;
    expect(s.course, last);
    expect(s.next, 1);
    CourseProgress.instance.resetForTests([for (final l in last.lessons) l.id]);
    expect(courseShelf(app).last, last);
    expect(startedOf(app).where((s) => s.course != null), isEmpty);
  });

  test(
    'the first course begun is free whole, of the others one lesson',
    () async {
      courseReader = await readyApp();
      final [Course a, Course b, ...] = kCourses;
      expect(lessonOpen(b, 3), isTrue);
      CourseProgress.instance.resetForTests([a.lessons.first.id]);
      expect(lessonOpen(a, 3), isTrue);
      expect(lessonOpen(b, 0), isTrue);
      expect(lessonOpen(b, 1), isFalse);
      courseReader = await readyApp({'knowit.plus': true});
      expect(lessonOpen(b, 1), isTrue);
    },
  );

  Future<void> pump(WidgetTester tester, Widget home, {double text = 1}) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(text)),
          child: child!,
        ),
        home: home,
      ),
    );
    await _wait(tester);
  }

  Future<void> tap(WidgetTester tester, String key) async {
    final Finder f = find.byKey(ValueKey(key));
    await tester.ensureVisible(f);
    await _wait(tester);
    await tester.tap(f);
    await _wait(tester);
  }

  testWidgets('read from its page to its end', (tester) async {
    courseReader = await readyApp();
    final Course c = kCourses.first;
    await pump(tester, CourseScreen(course: c));
    await tap(tester, 'course-go');
    for (final (int i, Lesson l) in c.lessons.indexed) {
      expect(find.text(l.title), findsOneWidget);
      expect(CourseProgress.instance.isDone(l.id), isFalse);
      expect(find.byKey(const ValueKey('lesson-why')), findsNothing);
      await tap(tester, 'lesson-ask-${i.isEven ? l.ask!.answer : 0}');
      expect(find.text(l.ask!.why), findsOneWidget);
      await tap(tester, 'lesson-done');
      expect(CourseProgress.instance.isDone(l.id), isTrue);
    }
    expect(find.text(c.end!), findsOneWidget);
    await tap(tester, 'course-end-go');
    expect(find.byKey(const ValueKey('course-go')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a second course stops at the plans after its first lesson', (
    tester,
  ) async {
    courseReader = await readyApp();
    final [Course a, Course b, ...] = kCourses;
    CourseProgress.instance.resetForTests([a.lessons.first.id]);
    await pump(tester, CourseScreen(course: b));
    await tap(tester, 'course-go');
    await tap(tester, 'lesson-done');
    expect(find.byType(PaywallScreen), findsOneWidget);
  });

  testWidgets('nothing runs over with large text', (tester) async {
    courseReader = await readyApp();
    for (final Course c in kCourses) {
      await pump(tester, CourseScreen(course: c), text: 1.4);
      await pump(tester, ReadingPage(course: c, at: 0), text: 1.4);
      await pump(tester, CourseEndPage(course: c), text: 1.4);
      expect(tester.takeException(), isNull, reason: c.id);
    }
  });
}
