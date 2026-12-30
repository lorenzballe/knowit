// Going back: the page under the one that is left has the news already, from
// the first of it that is seen. Until 29 December 2026 it was drawn as it
// had been, slid in whole, and changed half a second after.
//
// Each page is left and its words are read at the first frame, then again
// once everything has come to rest: they must be the same words, and say
// what the reader has just done.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/books/player_room.dart';
import 'package:astuto/books/summary_reader.dart';
import 'package:astuto/courses/course_progress.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/courses/courses_screen.dart';
import 'package:astuto/courses/lesson_page.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/explore/blocks/core/books_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/paths/path_view.dart';
import 'package:astuto/paths/paths.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/deck_viewer_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/state/quick_prefs.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/leaving.dart';

import 'explore/core_harness.dart';
import 'paths/plain.dart';

Future<void> _settle(WidgetTester tester, [int times = 12]) async {
  for (int i = 0; i < times; i++) {
    await tester.pump(const Duration(milliseconds: 80));
  }
}

Finder _key(String k) => find.byKey(ValueKey(k), skipOffstage: false);

/// Every word of what [page] finds, whether or not it is in sight.
List<String> _words(WidgetTester tester, Finder page) => [
  for (final RichText t in tester.widgetList<RichText>(
    find.descendant(
      of: page,
      matching: find.byType(RichText, skipOffstage: false),
      skipOffstage: false,
    ),
  ))
    t.text.toPlainText(),
];

Future<void> _open(WidgetTester tester, Widget home) async {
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
  await _settle(tester);
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(_key(key));
  await _settle(tester, 3);
  await tester.tap(_key(key));
  await _settle(tester);
}

/// Leaves the page on top and reads [under] at once, then at rest.
Future<List<String>> _back(WidgetTester tester, Finder under) async {
  tester.state<NavigatorState>(find.byType(Navigator).first).pop();
  await tester.pump();
  final List<String> first = _words(tester, under);
  await _settle(tester, 20);
  expect(first, _words(tester, under), reason: 'nothing changes by itself');
  return first;
}

LearnPath get _path => everySubjectPath().firstWhere(
  (p) =>
      p.chapters.first.steps.length > 2 &&
      p.chapters.first.steps[0] is CardsStep &&
      p.chapters.first.steps[1] is CardsStep,
);

void main() {
  setUpAll(loadFonts);
  setUp(() {
    Remote.adopt(plain);
    CourseProgress.instance.resetForTests();
    BookPlayerRoom.reset();
  });
  tearDown(Remote.reset);

  group('a step of a path left halfway', () {
    late AppState app;
    late CardsStep step;

    Future<void> open(WidgetTester tester) async {
      app = await readyApp();
      final LearnPath path = _path;
      final PathChapter chapter = path.chapters.first;
      step = chapter.steps.first as CardsStep;
      await _open(
        tester,
        Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              child: PathView(app: app, path: path),
            ),
          ),
        ),
      );
      await _tap(tester, 'path-open-${chapter.id}');
      await _tap(tester, 'path-step-${step.id}');
      expect(find.byType(DeckViewerScreen), findsOneWidget);
    }

    final String sheet = 'path-chapter-sheet';

    testWidgets('its chapter counts the card that was open, at once', (
      tester,
    ) async {
      await open(tester);
      final List<String> now = await _back(tester, _key(sheet));
      expect(app.seenIds, contains(step.cards.first.id));
      expect(now.join(' · '), contains('1 of ${step.cards.length}'));
    });

    testWidgets('and from the first touch of a swipe back', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      await open(tester);
      final TestGesture finger = await tester.startGesture(
        const Offset(3, 500),
      );
      await finger.moveBy(const Offset(24, 0));
      await tester.pump();
      await finger.moveBy(const Offset(60, 0));
      await tester.pump();
      expect(find.byType(DeckViewerScreen), findsOneWidget);
      expect(
        _words(tester, _key(sheet)).join(' · '),
        contains('1 of ${step.cards.length}'),
      );
      await finger.up();
      await _settle(tester, 20);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('and the small player comes back with it', (tester) async {
      await open(tester);
      expect(BookPlayerRoom.away, isTrue);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pump();
      expect(BookPlayerRoom.away, isFalse);
      await _settle(tester, 20);
      // Once: a second screen of cards is still counted as one.
      BookPlayerRoom.cardsOpened();
      expect(BookPlayerRoom.away, isTrue);
      BookPlayerRoom.cardsClosed();
    });
  });

  testWidgets('a book left halfway down a part: its page says how far', (
    tester,
  ) async {
    final AppState app = await readyApp({'knowit.plus': true});
    final CardBook book = booksOf(
      PillBank.live,
      today: app.today,
    ).firstWhere((b) => b.id == 'sapiens');
    await _open(tester, BookScreen(app: app, book: book));
    final List<String> before = _words(
      tester,
      find.byType(BookScreen, skipOffstage: false),
    );
    await _tap(tester, 'summary-read');
    expect(find.byType(SummaryReaderScreen), findsOneWidget);
    for (int i = 0; i < 6; i++) {
      await tester.drag(
        find.byKey(const ValueKey('summary-page-0')),
        const Offset(0, -500),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await _settle(tester);
    final List<String> now = await _back(
      tester,
      find.byType(BookScreen, skipOffstage: false),
    );
    expect(now, isNot(before));
    expect(app.summaries.placeOf('sapiens')!.through, greaterThan(0));
  });

  testWidgets('a lesson read to its end: the course has it done', (
    tester,
  ) async {
    final AppState app = await readyApp({'knowit.plus': true});
    courseReader = app;
    addTearDown(() => courseReader = null);
    final Course course = kCourses.first;
    await _open(tester, CourseScreen(course: course));
    final Finder page = find.byType(CourseScreen, skipOffstage: false);
    final List<String> before = _words(tester, page);
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push<void>(
          MaterialPageRoute<void>(
            builder: (_) => ReadingPage(course: course, at: 0),
          ),
        );
    await _settle(tester);
    for (int i = 0; i < 30; i++) {
      await tester.drag(find.byType(ReadingPage), const Offset(0, -700));
      await tester.pump(const Duration(milliseconds: 40));
    }
    await _settle(tester);
    expect(CourseProgress.instance.isDone(course.lessons.first.id), isTrue);
    expect(await _back(tester, page), isNot(before));
  });

  testWidgets('says it as the page is popped, not as it is gone', (
    tester,
  ) async {
    int left = 0, gone = 0;
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    final NavigatorState nav = tester.state(find.byType(Navigator));
    Route<void> page() => MaterialPageRoute<void>(
      builder: (_) => Leaving(
        onLeave: () => left++,
        onGone: () => gone++,
        child: const SizedBox(),
      ),
    );
    nav.push(page());
    await tester.pumpAndSettle();
    expect((left, gone), (0, 0));
    nav.pop();
    await tester.pump();
    expect((left, gone), (1, 1));
    await tester.pumpAndSettle();
    expect((left, gone), (1, 1));
    // One that is replaced is never popped: it is gone all the same, once.
    nav.push(page());
    await tester.pumpAndSettle();
    nav.pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const SizedBox()),
    );
    await tester.pumpAndSettle();
    expect(gone, 2);
  });

  test('nothing waits for the phone to write', () async {
    SharedPreferences.setMockInitialValues({'a': 1});
    final SharedPreferences disk = await SharedPreferences.getInstance();
    final QuickPrefs prefs = QuickPrefs(disk);
    int turns = 0;
    Future<void> writes() async {
      for (int i = 0; i < 12; i++) {
        await prefs.setInt('a', i);
        await prefs.setStringList('b', ['$i']);
      }
      turns = -1;
    }

    writes();
    // Before any timer, or frame, could run.
    await Future<void>.value();
    for (int i = 0; i < 100 && turns >= 0; i++) {
      turns++;
      await Future<void>.value();
    }
    expect(turns, -1);
    expect(prefs.getInt('a'), 11);
    expect(prefs.getStringList('b'), ['11']);
    await Future<void>.delayed(Duration.zero);
    expect(disk.getInt('a'), 11);
  });
}
