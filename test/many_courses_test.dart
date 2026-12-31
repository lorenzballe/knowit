// Many courses to a subject, as they come from the server with no build: none
// is out of reach on the page of all of them, the shelf shows the reader's
// own subjects first and another course of each as the weeks go by, a
// subject's page says whose courses they are, and a course finished leads to
// the next of its subject.
//
//   flutter test test/many_courses_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:astuto/courses/course_catalog.dart';
import 'package:astuto/courses/course_progress.dart';
import 'package:astuto/courses/course_wide.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/courses/courses_screen.dart';
import 'package:astuto/courses/lesson_page.dart';
import 'package:astuto/explore/blocks/core/books_block.dart' show SubjectChips;
import 'package:astuto/explore/blocks/core/learn_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/paths/path_search.dart';
import 'package:astuto/paths/paths.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/ui.dart' show BackCircle;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'explore/core_harness.dart';

typedef Json = Map<String, Object?>;

/// The published courses, and [each] made up in every one of [subjects],
/// each the first of the published under a name of its own.
CoursesDoc _many(List<String> subjects, {int each = 4, bool alone = false}) {
  final Json doc =
      jsonDecode(File('web/courses/courses.json').readAsStringSync()) as Json;
  final List<Object?> own = doc['courses']! as List<Object?>;
  Json made(String subject, int n) {
    final Json c = jsonDecode(jsonEncode(own.first)) as Json;
    c
      ..['id'] = '$subject-$n'
      ..['subject'] = subject
      ..['title'] = '$subject, course $n'
      ..['themes'] = const <Object?>[];
    for (final Object? part in c['parts']! as List<Object?>) {
      for (final Object? l in (part! as Json)['lessons']! as List<Object?>) {
        final Json lesson = l! as Json;
        lesson['id'] = '$subject-$n-${lesson['id']}';
      }
    }
    return c;
  }

  doc
    ..['hash'] = 'many-${subjects.join('.')}-$each'
    ..['courses'] = [
      if (!alone) ...own,
      for (final String s in subjects)
        for (int n = 1; n <= each; n++) made(s, n),
    ];
  return CoursesDoc.parse(jsonEncode(doc));
}

const List<String> _subjects = [
  'history',
  'economics',
  'art',
  'science',
  'music',
  'food',
];

void _finish(Course c) => CourseProgress.instance.resetForTests([
  for (final Lesson l in c.lessons) l.id,
]);

Future<void> _wait(WidgetTester tester, [int times = 10]) async {
  for (int i = 0; i < times; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _pump(WidgetTester tester, Widget home) async {
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildAstutoTheme(Brightness.dark),
      home: home,
    ),
  );
  await _wait(tester);
}

Finder _key(String k) => find.byKey(ValueKey(k));

void main() {
  setUpAll(loadFonts);
  setUp(() {
    CourseCatalog.adopt(_many(_subjects));
    CourseProgress.instance.resetForTests();
  });
  tearDown(() {
    CourseCatalog.reset();
    CourseProgress.instance.resetForTests();
    courseReader = null;
  });

  test('the page of all of them leaves none out, however many', () async {
    final AppState app = await readyApp();
    CourseCatalog.adopt(_many(_subjects, each: 12));
    expect(kCourses.length, greaterThan(70));
    final List<Object> every = courseShelf(app, every: true);
    expect(every.toSet(), kCourses.toSet());
    expect(every, hasLength(kCourses.length));
    expect(
      courseShelf(app, subject: 'History', every: true),
      hasLength(12),
      reason: 'and a subject\'s, all of its own',
    );
  });

  test('two of a subject stand apart, and the reader\'s own come first', () {
    CourseCatalog.adopt(_many(_subjects, alone: true));
    final List<Course> shelf = shelfCourses(most: null, mine: {'music', 'art'});
    String of(int i) => shelf[i].subject.key;
    expect({of(0), of(1)}, {'music', 'art'});
    expect(shelf, hasLength(24));
    for (int i = 0; i < 24; i += 6) {
      expect({for (int k = i; k < i + 6; k++) of(k)}, _subjects.toSet());
    }
  });

  test('each week another of a subject\'s leads, and in as many weeks as it '
      'has, all of them have', () {
    CourseCatalog.adopt(_many(_subjects, alone: true));
    final Set<String> led = {
      for (int week = 0; week < 4; week++)
        shelfCourses(turn: week)
            .firstWhere((c) => c.subject.key == 'history')
            .id,
    };
    expect(led, {'history-1', 'history-2', 'history-3', 'history-4'});
    // And another subject leads the shelf, the reader's own all the same.
    expect({
      for (int week = 0; week < 6; week++)
        shelfCourses(turn: week).first.subject.key,
    }, _subjects.toSet());
    expect(
      {
        for (int week = 0; week < 6; week++)
          shelfCourses(turn: week, mine: {'music', 'art'}).first.subject.key,
      },
      {'music', 'art'},
    );
    for (int week = 0; week < 5; week++) {
      final List<Course> shelf = shelfCourses(most: null, turn: week);
      expect(shelf.toSet(), hasLength(kCourses.length), reason: 'week $week');
    }
  });

  test('the shelf turns by the days the document says, and the ones it names '
      'stand before the others', () async {
    final AppState app = await readyApp();
    CourseCatalog.adopt(_many(_subjects, alone: true));
    List<Object> shelf([List<String> first = const []]) =>
        courseShelf(app, limit: 12, first: first);
    final List<Object> named = shelf(['food-3', 'no-such', 'art-2', 'food-3']);
    expect(
      [for (final Object c in named.take(2)) (c as Course).id],
      ['food-3', 'art-2'],
    );
    expect(named, hasLength(12));
    expect(named.toSet(), hasLength(12));
    // Only those of the subject whose page it is.
    expect(
      (courseShelf(app, subject: 'Art', first: ['food-3', 'art-4']).first
              as Course)
          .id,
      'art-4',
    );
    // One read whole is not put first again.
    _finish(courseById('food-3')!);
    expect((shelf(['food-3', 'art-2']).first as Course).id, 'art-2');

    CourseProgress.instance.resetForTests();
    addTearDown(Remote.reset);
    serverSays(numbers: {'courses.turnDays': 0});
    expect(shelf().first, shelfCourses(mine: app.pickedTopics).first);
  });

  testWidgets('from a dozen they stand by subject, a row each; "See all" '
      'opens one alone, and the way back is to its row', (tester) async {
    final AppState app = courseReader = await readyApp();
    expect(kCourses.length, greaterThanOrEqualTo(kCoursesBySubject.value));
    await _pump(tester, MiniCoursesScreen(app: app));
    expect(tester.takeException(), isNull);
    expect(find.byType(SubjectChips), findsOneWidget);

    // Down to History's row, whose way to all of them is beside its name.
    final Finder list = find.descendant(
      of: _key('mini-courses-all'),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      _key('courses-all-of-History'),
      300,
      scrollable: list.first,
    );
    await tester.ensureVisible(_key('courses-all-of-History'));
    await tester.pump();
    await tester.tap(_key('courses-all-of-History'));
    await _wait(tester);
    expect(find.byType(MiniCoursesScreen), findsOneWidget);
    expect(find.byType(SubjectChips), findsNothing, reason: 'one subject');
    for (int n = 1; n <= 2; n++) {
      expect(_key('course-history-$n'), findsOneWidget, reason: '$n');
    }
    await tester.scrollUntilVisible(
      _key('course-history-4'),
      300,
      scrollable: list.first,
    );
    expect(_key('course-history-4'), findsOneWidget);

    // And back, to the very row it was opened from.
    await tester.tap(find.byType(BackCircle).hitTestable());
    await _wait(tester);
    expect(_key('courses-all-of-History').hitTestable(), findsOneWidget);
  });

  testWidgets('a subject picked at the edge of the row comes whole into '
      'sight, and its courses from the first', (tester) async {
    final AppState app = courseReader = await readyApp();
    await _pump(tester, MiniCoursesScreen(app: app));
    final double edge =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;
    Rect at(String name) =>
        tester.getRect(find.byKey(ValueKey('library-subject-$name')));
    final String cut = (courseShelf(app, every: true).cast<Course>())
        .map((c) => c.subject.name)
        .toSet()
        .firstWhere((name) => at(name).left > edge);
    // Carried in until only its first letters show, and touched there.
    await tester.drag(
      find.byType(SubjectChips),
      Offset(edge - 70 - at(cut).left, 0),
    );
    await _wait(tester);
    expect(at(cut).right, greaterThan(edge));
    await tester.tapAt(at(cut).centerLeft + const Offset(14, 0));
    await _wait(tester);
    expect(at(cut).left, greaterThan(0));
    expect(at(cut).right, lessThan(edge));
    expect(find.byType(CourseWide), findsWidgets);
    expect(_key('courses-of-$cut'), findsNothing);
  });

  testWidgets('fewer than a dozen stand one after the other, as they did', (
    tester,
  ) async {
    final AppState app = courseReader = await readyApp();
    CourseCatalog.adopt(_many(const ['history'], each: 3));
    expect(kCourses.length, lessThan(kCoursesBySubject.value));
    await _pump(tester, MiniCoursesScreen(app: app));
    expect(_key('courses-of-Economics'), findsNothing);
    expect(find.byType(CourseWide), findsWidgets);
  });

  testWidgets('a subject\'s own page of them says whose they are', (
    tester,
  ) async {
    final AppState app = courseReader = await readyApp();
    await _pump(tester, MiniCoursesScreen(app: app, subject: 'History'));
    expect(find.text('History'), findsOneWidget);
    expect(find.byType(SubjectChips), findsNothing);
    expect(_key('course-history-1'), findsOneWidget);
  });

  testWidgets('a course finished leads to the next of its subject, in its '
      'place; the last of them to none', (tester) async {
    final AppState app = courseReader = await readyApp({'knowit.plus': true});
    final Course first = courseById('history-1')!;
    _finish(first);
    expect(courseAfter(first)!.id, 'history-2');

    await _pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => openCourse(context, first),
          child: Text('open ${app.seenIds.length}'),
        ),
      ),
    );
    await tester.tap(find.byType(TextButton));
    await _wait(tester);
    Navigator.of(tester.element(find.byType(CourseScreen)))
        .push(AstuteRoute<void>(builder: (_) => CourseEndPage(course: first)));
    await _wait(tester);
    // On the page's own button, with no scrolling, the way to the others
    // under it.
    final Finder next = _key('course-next-history-2');
    expect(next.hitTestable(), findsOneWidget);
    expect(find.text('Next in History'), findsOneWidget);
    expect(find.text('Choose another').hitTestable(), findsOneWidget);
    await tester.tap(next);
    await _wait(tester);
    final CourseScreen page = tester.widget(find.byType(CourseScreen));
    expect(page.course.id, 'history-2');
    // In its place: one step back is where the first was opened from.
    Navigator.of(tester.element(find.byType(CourseScreen))).pop();
    await _wait(tester);
    expect(find.byType(CourseScreen), findsNothing);
    expect(find.byType(CourseEndPage), findsNothing);

    CourseProgress.instance.resetForTests([
      for (final Course c in coursesOf('history'))
        for (final Lesson l in c.lessons) l.id,
    ]);
    expect(courseAfter(first), isNull);
    await _pump(tester, CourseEndPage(course: first));
    expect(find.text('Choose the next course'), findsOneWidget);
    expect(find.text('Choose another'), findsNothing);
  });

  test('none of them is a step of the subject\'s path, and a search finds '
      'every one', () {
    final LearnPath path = pathById('history')!;
    expect(
      path.everyChapter.expand((c) => c.steps).whereType<LessonsStep>(),
      isEmpty,
    );
    expect(
      {for (final PathFound f in coursesFound()) f.id},
      containsAll(['course:history-1', 'course:history-2', 'course:history-4']),
    );
  });
}
