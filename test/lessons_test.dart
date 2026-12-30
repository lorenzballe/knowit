// The courses to read (lib/courses/lesson_page.dart): the ones published are
// whole; one is read from its page to its end; what the free plan opens.
//
//   flutter test test/lessons_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:astuto/courses/course_catalog.dart';
import 'package:astuto/courses/course_progress.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/courses/courses_screen.dart';
import 'package:astuto/courses/lesson_page.dart';
import 'package:astuto/courses/voice.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/explore/blocks/core/books_block.dart' show SubjectChips;
import 'package:astuto/explore/blocks/core/continue_block.dart';
import 'package:astuto/explore/blocks/core/learn_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/deck_viewer_screen.dart';
import 'package:astuto/screens/paywall_screen.dart';
import 'package:astuto/screens/subject_home_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel;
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
      for (final (int at, Lesson l) in c.lessons.indexed) {
        expect(l.art, startsWith('courses/${l.id}-'), reason: l.id);
        // What makes it wanted, at the foot of the lesson before.
        if (at > 0) expect(l.hook, isNotNull, reason: l.id);
        // The last asks about the four before it, and only asks.
        expect(l.check, l == c.lessons.last, reason: l.id);
        if (l.check) {
          final List<LessonAsk> asks = [...l.stops.whereType<LessonAsk>()];
          expect(asks, hasLength(4), reason: l.id);
          for (final LessonAsk q in asks) {
            expect(q.why, isNotEmpty, reason: '${l.id}: ${q.question}');
          }
          continue;
        }
        expect(l.rule, isNotNull, reason: l.id);
        expect(l.ask, isNotNull, reason: l.id);
        expect(l.heads, isNotEmpty, reason: l.id);
      }
    }
  });

  test('only courses of lessons stand on the shelf; the one under way is in '
      'the row to go on with, and leads the page of all of them', () async {
    final AppState app = await readyApp();
    final List<Object> shelf = courseShelf(app);
    expect(shelf, everyElement(isA<Course>()));
    expect(shelf, hasLength(kCourses.length));
    final Course last = shelf.last as Course;
    CourseProgress.instance.resetForTests([last.lessons.first.id]);
    // On the shelf its place goes to something new.
    expect(courseShelf(app).last, last);
    expect(courseShelf(app, every: true).first, last);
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
      // The one question of a lesson, and the four of the last.
      for (final (int n, LessonAsk q)
          in l.stops.whereType<LessonAsk>().indexed) {
        final String name = n == 0 ? 'lesson-ask' : 'lesson-ask$n';
        await tap(tester, '$name-${i.isEven ? q.answer : 0}');
        expect(find.text(q.why), findsOneWidget);
      }
      // What comes after says its name and what it asks.
      final Finder hook = find.byKey(const ValueKey('lesson-hook'));
      if (i + 1 < c.lessons.length) {
        expect(tester.widget<Text>(hook).data, c.lessons[i + 1].hook);
        expect(find.text(c.lessons[i + 1].title), findsOneWidget);
      } else {
        expect(hook, findsNothing);
      }
      await tap(tester, 'lesson-done');
      expect(CourseProgress.instance.isDone(l.id), isTrue);
    }
    expect(find.text(c.end!), findsOneWidget);
    await tap(tester, 'course-end-go');
    expect(find.byKey(const ValueKey('course-go')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the last lesson has nothing to hear, and the voice does not '
      'go on to it', (tester) async {
    courseReader = await readyApp();
    final Course c = kCourses.first;
    final int last = c.lessons.length - 1;
    await pump(tester, ReadingPage(course: c, at: last - 1));
    expect(
      find.byKey(ValueKey('listen-${c.lessons[last - 1].id}')),
      findsOneWidget,
    );
    await pump(tester, ReadingPage(course: c, at: last));
    expect(find.byKey(ValueKey('listen-${c.lessons[last].id}')), findsNothing);
    expect(nextLessonOf(c, c.lessons[last - 1]), isNull);
    expect(upNextOf(c, c.lessons.first), [
      for (int i = 1; i < last; i++) c.lessons[i],
    ]);
  });

  testWidgets('the server can take the voice away (lessonAudio): the lesson '
      'is read as before', (tester) async {
    courseReader = await readyApp();
    Remote.adopt(
      RemoteConfig.parse(
        jsonEncode({
          'schema': 1,
          'hash': 'no-voice',
          'app': {
            'flags': {'lessonAudio': false},
          },
        }),
      ),
    );
    addTearDown(Remote.reset);
    final Course c = kCourses.first;
    await pump(tester, ReadingPage(course: c, at: 0));
    expect(find.byKey(ValueKey('listen-${c.lessons.first.id}')), findsNothing);
    expect(find.text(c.lessons.first.title), findsOneWidget);
    expect(find.byKey(const ValueKey('lesson-done')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a source tapped opens the page it names', (tester) async {
    courseReader = await readyApp();
    final List<String> opened = [];
    const MethodChannel links = MethodChannel(
      'plugins.flutter.io/url_launcher',
    );
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(links, (call) async {
      if (call.method == 'launch') {
        opened.add((call.arguments as Map)['url'] as String);
      }
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(links, null));
    final Course c = kCourses.first;
    final LessonSource s = c.lessons.first.sources.first;
    await pump(tester, ReadingPage(course: c, at: 0));
    final Finder line = find.text(s.title);
    await tester.ensureVisible(line);
    await _wait(tester);
    await tester.tap(line);
    await _wait(tester);
    expect(opened, [s.url]);
  });

  testWidgets('the courses have their subjects to narrow them by, over them, '
      'from as many as the document says', (tester) async {
    final AppState app = courseReader = await readyApp();
    // The owner, 29 December 2026: "sopra ci metti le materie".
    expect(kCourses.length, greaterThanOrEqualTo(kCoursesFilters.value));
    await pump(tester, MiniCoursesScreen(app: app));
    expect(find.byType(SubjectChips), findsOneWidget);

    Remote.adopt(
      RemoteConfig.parse(
        jsonEncode({
          'schema': 1,
          'hash': 'lessons-filters',
          'app': {
            'tunables': {'courses.filters': 40},
          },
        }),
      ),
    );
    addTearDown(Remote.reset);
    await pump(tester, MiniCoursesScreen(app: app, key: UniqueKey()));
    expect(find.byType(SubjectChips), findsNothing);
  });

  testWidgets('a course is a step of its subject\'s path, and opens '
      'straight from it', (tester) async {
    final AppState app = courseReader = await readyApp();
    final Course c = kCourses.first;
    Remote.adopt(
      RemoteConfig.parse(
        jsonEncode({
          'schema': 1,
          'hash': 'lessons-path',
          'paths': {
            'subjects': {
              c.subject.key: {
                'line': {'en': 'See further.'},
                'chapters': [
                  {
                    'id': 'one',
                    'title': {'en': 'One'},
                    'steps': ['course:${c.id}'],
                  },
                ],
              },
            },
          },
        }),
      ),
    );
    addTearDown(Remote.reset);
    await pump(tester, SubjectHomeScreen(app: app, topicKey: c.subject.key));
    // The path is its picture: a stop opens its chapter.
    final Finder one = find.byKey(const ValueKey('path-open-one'));
    await tester.scrollUntilVisible(
      one,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await _wait(tester);
    await tester.tap(one);
    await _wait(tester);
    final Finder row = find.byKey(ValueKey('path-step-course:${c.id}'));
    await tester.scrollUntilVisible(
      row,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await Scrollable.ensureVisible(tester.element(row), alignment: .5);
    await _wait(tester);
    await tester.tap(row);
    await _wait(tester);
    expect(find.byType(CourseScreen), findsOneWidget);
    expect(find.text(c.title), findsWidgets);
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

  testWidgets('everything a course\'s file can put between the paragraphs is '
      'drawn, and what this build does not know is passed over', (
    tester,
  ) async {
    courseReader = await readyApp();
    const String svg =
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10">'
        '<rect width="10" height="10" fill="#FF0000"/></svg>';
    final String card = PillBank.live.first.id;
    final Course c = courseFromJson({
      'id': 'made',
      'subject': 'economics',
      'title': 'Made',
      'line': 'x',
      'color': '#3A0CA3',
      'cover': svg,
      'parts': [
        {
          'title': 'One',
          'lessons': [
            {
              'id': 'made-1',
              'title': 'All of them',
              'kind': 'read',
              'minutes': 2,
              'paragraphs': ['First.', 'Second.'],
              'stops': [
                {
                  'kind': 'ask',
                  'after': 0,
                  'q': 'Q1',
                  'options': ['a', 'b'],
                  'answer': 0,
                  'why': 'Because a.',
                },
                {
                  'kind': 'guess',
                  'after': 1,
                  'q': 'Q2',
                  'min': 0,
                  'max': 100,
                  'step': 5,
                  'answer': 45,
                  'unit': '{n}%',
                  'why': 'Because 45.',
                },
                {
                  'kind': 'art',
                  'after': 1,
                  'art': svg,
                  'shape': 1.4,
                  'line': 'A red square.',
                },
                {
                  'kind': 'figure',
                  'after': 1,
                  'big': '7 in 10',
                  'line': 'of them',
                },
                {
                  'kind': 'quote',
                  'after': 2,
                  'text': 'Said well.',
                  'by': 'Someone',
                },
                {'kind': 'card', 'after': 2, 'card': card},
                {'kind': 'hologram', 'after': 2},
                {
                  'kind': 'ask',
                  'after': 9,
                  'q': 'Q3',
                  'options': ['a', 'b'],
                  'answer': 1,
                  'why': 'Because b.',
                },
              ],
            },
          ],
        },
      ],
    })!;
    expect(c.color, const Color(0xFF3A0CA3));
    expect(c.lessons.single.stops, hasLength(7));
    for (final double text in [1.0, 1.6]) {
      await pump(
        tester,
        ReadingPage(key: UniqueKey(), course: c, at: 0),
        text: text,
      );
      await tap(tester, 'lesson-ask-0');
      expect(find.text('Because a.'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
      await tap(tester, 'lesson-guess1-lock');
      expect(find.text('45%'), findsOneWidget);
      expect(find.text('Because 45.'), findsOneWidget);
      await tap(tester, 'lesson-ask6-1');
      expect(find.text('Because b.'), findsOneWidget);
      for (final String said in [
        'A red square.',
        '7 in 10',
        'Said well.',
        'Someone',
      ]) {
        expect(find.text(said), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    }
    await tap(tester, 'lesson-card-$card');
    expect(find.byType(DeckViewerScreen), findsOneWidget);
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
