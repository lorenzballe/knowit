// The courses travel with the site, not with a build (CourseCatalog): read
// from the document tool/courses/bundle.py publishes, kept current from the
// site's note, the copy built in when there is nothing newer, and every way
// to the courses out of sight while there is no course.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/courses/course_catalog.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/courses/courses_screen.dart';
import 'package:astuto/courses/theme_course.dart';
import 'package:astuto/data/card_page_store.dart';
import 'package:astuto/data/embedded_courses.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/screens/mix_screen.dart' show kMixSubjects;
import 'package:astuto/theme.dart';

/// A document of courses as the bundler writes it.
String doc(String hash, List<Object?> courses) =>
    jsonEncode({'schema': 1, 'hash': hash, 'courses': courses});

Map<String, Object?> course(
  String id, {
  String subject = 'science',
  List<Map<String, Object?>>? lessons,
  List<String> themes = const [],
}) => {
  'id': id,
  'subject': subject,
  'title': 'Course $id',
  'line': 'The line of $id.',
  'themes': themes,
  'parts': [
    {
      'title': 'First part',
      'lessons':
          lessons ??
          [
            {
              'id': '$id-1',
              'title': 'Lesson one',
              'kind': 'listen',
              'minutes': 5,
              'paragraphs': ['One.', 'Two.'],
              'sources': [
                {'title': 'A book', 'url': 'https://example.org/a'},
              ],
            },
          ],
    },
  ],
};

Widget app(Widget home) => MaterialApp(
  debugShowCheckedModeBanner: false,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: buildAstutoTheme(Brightness.dark),
  home: home,
);

void main() {
  tearDown(CourseCatalog.reset);

  test('a document is read whole: parts, lessons, kinds, sources, themes', () {
    final CoursesDoc d = CoursesDoc.parse(
      doc('h1', [
        course('c-one', themes: ['science.how_science_knows']),
      ]),
    );
    expect(d.hash, 'h1');
    final Course c = d.courses.single;
    expect(c.subject.key, 'science');
    expect(c.title, 'Course c-one');
    expect(c.themes, ['science.how_science_knows']);
    final Lesson l = c.lessons.single;
    expect(l.kind, LessonKind.listen);
    expect(l.minutes, 5);
    expect(l.script, 'Lesson one\n\nOne.\n\nTwo.');
    expect(l.sources.single.title, 'A book');
    expect(l.sources.single.url, 'https://example.org/a');
  });

  test('a course that cannot be shown is left out, alone', () {
    final CoursesDoc d = CoursesDoc.parse(
      doc('h1', [
        course('fine'),
        course('no-subject', subject: 'astrology'),
        course(
          'no-words',
          lessons: [
            {'id': 'x-1', 'title': 'Empty', 'paragraphs': <String>[]},
          ],
        ),
        course('fine'), // the same id twice: the first stands
        {'id': 'broken'},
        'not a course',
      ]),
    );
    expect(d.courses.map((c) => c.id), ['fine']);
  });

  test('what is not a document this build reads throws', () {
    expect(() => CoursesDoc.parse('[]'), throwsFormatException);
    expect(
      () => CoursesDoc.parse(jsonEncode({'schema': 1, 'courses': []})),
      throwsFormatException,
    );
    expect(
      () => CoursesDoc.parse(
        jsonEncode({'schema': 99, 'hash': 'h', 'courses': []}),
      ),
      throwsFormatException,
    );
  });

  test('the copy built in is the published one, and reads', () {
    final String site = File('web/courses/courses.json').readAsStringSync();
    expect(
      kEmbeddedCourses,
      site,
      reason: 'run python3 tool/courses/bundle.py',
    );
    expect(CoursesDoc.parse(site).hash, jsonDecode(site)['hash']);
    // The server reads the very same bytes (functions/src/voice.ts).
    expect(File('functions/data/courses.json').readAsStringSync(), site);
  });

  test('the fixture courses are what the tests start from', () {
    expect(kCourses, isNotEmpty);
    expect(coursesOf('maths').length, 2);
    expect(hasCourses, isTrue);
  });

  test('a newer document on the site is fetched, kept and taken up', () async {
    final List<String> asked = [];
    final String newer = doc('h2', [course('new-one')]);
    final MemoryPageStore store = MemoryPageStore();
    CourseCatalog.adopt(CoursesDoc.none);
    CourseCatalog.store = store;
    CourseCatalog.fetch = (url) async {
      asked.add(url);
      if (url == kCoursesVersionUrl) return jsonEncode({'hash': 'h2'});
      if (url == kCoursesUrl) return newer;
      return null;
    };
    final int before = CourseCatalog.revision.value;
    expect(await CourseCatalog.refresh(force: true), isTrue);
    expect(kCourses.map((c) => c.id), ['new-one']);
    expect(CourseCatalog.revision.value, before + 1);
    expect(store.pages['courses.json'], newer);
    // The note names it again: only the note is asked.
    asked.clear();
    expect(await CourseCatalog.refresh(force: true), isFalse);
    expect(asked, [kCoursesVersionUrl]);

    // The next start takes up what was kept before asking anything.
    CourseCatalog.adopt(CoursesDoc.none);
    expect(kCourses, isEmpty);
    await CourseCatalog.restore();
    expect(kCourses.map((c) => c.id), ['new-one']);
  });

  test('offline, a stale cache or a broken document leave the courses in '
      'hand', () async {
    final List<String> ids = kCourses.map((c) => c.id).toList();
    CourseCatalog.fetch = (url) async => null;
    expect(await CourseCatalog.refresh(force: true), isFalse);
    CourseCatalog.fetch = (url) async => url == kCoursesVersionUrl
        ? jsonEncode({'hash': 'h3'})
        : doc('h2', [course('stale')]);
    expect(await CourseCatalog.refresh(force: true), isFalse);
    CourseCatalog.fetch = (url) async =>
        url == kCoursesVersionUrl ? null : '{not json';
    expect(await CourseCatalog.refresh(force: true), isFalse);
    CourseCatalog.fetch = (url) async => throw const SocketException('down');
    expect(await CourseCatalog.refresh(force: true), isFalse);
    expect(kCourses.map((c) => c.id), ids);
  });

  test('a theme leads to a course only through the courses themselves', () {
    CourseCatalog.adopt(
      CoursesDoc.parse(
        doc('h4', [
          course('rome', subject: 'history', themes: ['history.ancient_rome']),
        ]),
      ),
    );
    expect(courseForTheme('history.ancient_rome')?.id, 'rome');
    CourseCatalog.adopt(CoursesDoc.none);
    expect(courseForTheme('history.ancient_rome'), isNull);
  });

  testWidgets('with no course, the index says they are on their way', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    CourseCatalog.adopt(CoursesDoc.none);
    await tester.pumpWidget(app(const CoursesScreen()));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('no-courses')), findsOneWidget);
    expect(find.text('Courses are on their way'), findsOneWidget);

    await tester.pumpWidget(
      app(SubjectCoursesScreen(subject: kMixSubjects.first)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('no-courses')), findsOneWidget);
  });

  testWidgets('a course from the document opens, and a lesson shows its '
      'sources', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final Course c = kCourses.first;
    await tester.pumpWidget(app(CourseScreen(course: c)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.text(c.title), findsWidgets);

    await tester.pumpWidget(app(LessonScreen(course: c, lesson: c.lessons[0])));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('lesson-sources')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Fixture source · example.org'), findsOneWidget);
  });
}
