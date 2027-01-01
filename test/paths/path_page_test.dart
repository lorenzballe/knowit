/// A path as a reader walks it: its page, a step from its first card to its
/// end, what is Astute+'s and what is not, a chapter's questions, and the
/// two lists of paths.
///
/// It reads the paths the build embeds and names none of them: they are the
/// document's to change (remote/paths.json).
library;

import 'dart:convert';

import 'package:astuto/courses/course_progress.dart';
import 'package:astuto/courses/cover_print.dart' show CoverPrint;
import 'package:astuto/data/skills.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/explore/blocks/core/path_block.dart';
import 'package:astuto/explore/blocks/core/paths_block.dart'
    show PathMore, kPathFree;
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/paths/chapter_page.dart';
import 'package:astuto/paths/chapter_end.dart';
import 'package:astuto/paths/path_rows.dart';
import 'package:astuto/paths/path_steps.dart';
import 'package:astuto/paths/path_view.dart';
import 'package:astuto/paths/paths.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/deck_viewer_screen.dart';
import 'package:astuto/screens/paywall_screen.dart';
import 'package:astuto/screens/skills_hub_screen.dart';
import 'package:astuto/screens/subject_home_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/explore/explore_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../explore/core_harness.dart';
import 'plain.dart';

final AppLocalizations en = lookupAppLocalizations(const Locale('en'));

Future<void> _settle(WidgetTester tester, [int times = 10]) async {
  for (int i = 0; i < times; i++) {
    await tester.pump(const Duration(milliseconds: 80));
  }
}

Finder _key(String k) => find.byKey(ValueKey(k), skipOffstage: false);

/// A subject's path that begins with cards, goes on with cards, and closes
/// its first chapter with questions: most of them do.
LearnPath get _path => everySubjectPath().firstWhere((p) {
  final List<PathStep> first = p.chapters.first.steps;
  return first.length > 2 &&
      first[0] is CardsStep &&
      first[1] is CardsStep &&
      first.last is CheckStep;
});

/// What marks [pill]'s answer right.
String _right(Pill pill) => switch (pill.challenge) {
  PickOne(:final int correct) => '$correct',
  TypeNumber(:final num answer) || Estimate(:final num answer) => '$answer',
  _ => '1|',
};

Future<void> _pump(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildAstutoTheme(Brightness.dark),
      home: page,
    ),
  );
  await _settle(tester);
}

/// The page of [path] alone.
Future<void> _page(
  WidgetTester tester,
  AppState app,
  LearnPath path, {
  bool contents = false,
}) => _pump(
  tester,
  Scaffold(
    body: SafeArea(
      child: SingleChildScrollView(
        child: PathView(
          key: ValueKey('${path.id} $contents'),
          app: app,
          path: path,
          contents: contents,
        ),
      ),
    ),
  ),
);

int _docs = 0;

/// The build's own document, but with a path's page in words, as it was
/// before its picture and still is where there is none.
void _inWords() =>
    _with({'path.road': false, 'path.sign': false, 'path.signCards': false});

/// The same, but with the drawn road and the chapters' sheets, as they were
/// before the signs and still are where the document says so.
void _onTheRoad() => _with({'path.sign': false, 'path.signCards': false});

void _with(Map<String, bool> flags) {
  final Map<String, Object?> app = plain.parts['app']! as Map<String, Object?>;
  Remote.adopt(
    RemoteConfig(
      schema: 1,
      hash: 'path-words-${_docs++}',
      parts: {
        ...plain.parts,
        'app': {
          ...app,
          'flags': {...?app['flags'] as Map<String, Object?>?, ...flags},
        },
      },
    ),
  );
}

/// Opens [step] of [path] from the path's picture: its chapter's stop, then
/// its line on the chapter's sheet.
Future<void> _step(WidgetTester tester, LearnPath path, PathStep step) async {
  final PathChapter chapter = path.everyChapter.firstWhere(
    (c) => c.steps.contains(step),
  );
  await _tap(tester, 'path-open-${chapter.id}');
  await _settle(tester);
  await _tap(tester, 'path-step-${step.id}');
}

/// Taps the thing with [key], wherever on the page it is.
Future<void> _tap(WidgetTester tester, String key) async {
  final Finder at = _key(key);
  expect(at, findsOneWidget, reason: key);
  await tester.ensureVisible(at);
  await _settle(tester, 3);
  await tester.tap(at);
  await _settle(tester);
}

/// The deck on top, thrown on by one card.
Future<void> _throw(WidgetTester tester) async {
  final Rect r = tester.getRect(find.byType(DeckViewerScreen));
  await tester.flingFrom(
    Offset(r.center.dx, r.top + 220),
    const Offset(-320, 0),
    900,
  );
  await _settle(tester, 16);
}

DeckViewerScreen _deck(WidgetTester tester) =>
    tester.widget(find.byType(DeckViewerScreen));

void main() {
  setUpAll(loadFonts);
  setUp(() {
    Remote.adopt(plain);
    CourseProgress.instance.resetForTests();
  });
  tearDown(Remote.reset);

  group('its page in words', () {
    setUp(_inWords);

    testWidgets('says what it leads to, where the reader is, and what to do '
        'now; the chapter they are in stands open, another opens on a tap', (
      tester,
    ) async {
      final AppState app = await readyApp();
      final LearnPath path = _path;
      await _page(tester, app, path);
      expect(tester.takeException(), isNull);
      final [PathChapter first, PathChapter second, ...] = path.chapters;

      expect(
        pathPromise(tester.element(_key('path-promise')), path),
        pathWords(path.line, 'en'),
      );
      expect(
        find.descendant(
          of: _key('path-go'),
          matching: find.text(
            stepTitle(tester.element(_key('path-go')), first.steps.first),
          ),
        ),
        findsOneWidget,
      );
      for (final PathStep s in first.steps) {
        expect(_key('path-step-${s.id}'), findsOneWidget, reason: s.id);
      }
      for (final PathChapter c in path.chapters) {
        expect(find.text(pathWords(c.title, 'en')!), findsOneWidget);
      }
      expect(_key('path-step-${second.steps.first.id}'), findsNothing);

      await _tap(tester, 'path-open-${second.id}');
      expect(_key('path-step-${second.steps.first.id}'), findsOneWidget);
      await _tap(tester, 'path-open-${second.id}');
      await _settle(tester);
      expect(_key('path-step-${second.steps.first.id}'), findsNothing);
    });

    testWidgets('goes on where the reader was: the chapter and the step they '
        'left halfway', (tester) async {
      final AppState app = await readyApp({'knowit.plus': true});
      final LearnPath path = _path;
      final [PathChapter first, PathChapter second, ...] = path.chapters;
      for (final PathStep s in first.steps) {
        app.pathMarks[s is CheckStep ? 'check:${s.id}' : 'done:${s.id}'] =
            s is CheckStep ? '4/5' : '1';
      }
      final CardsStep on = second.steps.whereType<CardsStep>().first;
      app.seenIds.addAll(on.cards.take(3).map((p) => p.id));
      await _page(tester, app, path);
      expect(tester.widget<Text>(_key('path-where')).data, contains('2'));
      // The first chapter is behind them, and closed; the second is open.
      expect(_key('path-step-${first.steps.first.id}'), findsNothing);
      expect(_key('path-step-${on.id}'), findsOneWidget);
    });

    test(
      'a last chapter of books alone says how many, never "0 more steps"',
      () {
        for (final LearnPath path in everySubjectPath()) {
          for (final PathChapter c in path.everyChapter) {
            if (c.steps.isEmpty) {
              expect(c.isDeeper, isTrue, reason: path.id);
              expect(c.books, isNotEmpty, reason: path.id);
            }
          }
        }
      },
    );

    testWidgets('and its line on the page is that number', (tester) async {
      final LearnPath path = everySubjectPath().firstWhere(
        (p) => p.deeper != null && p.deeper!.steps.isEmpty,
      );
      final PathChapter deeper = path.deeper!;
      final AppState app = await readyApp();
      await pumpSections(
        tester,
        CoreHost(app, subject: kTopics[path.id]!.name),
        sectionsOf([
          {'id': 'path', 'block': 'path'},
        ]),
        size: const Size(390, 2400),
      );
      expect(find.text(en.pathMoreSteps(0)), findsNothing);
      expect(find.text(en.libraryBooks(deeper.books.length)), findsOneWidget);
    });

    testWidgets('as a page of contents every chapter is a line, closed, and '
        'the whole of it takes little more than half a screen', (tester) async {
      final AppState app = await readyApp();
      for (final LearnPath path in everySubjectPath()) {
        await _page(tester, app, path, contents: true);
        expect(tester.takeException(), isNull, reason: path.id);
        for (final PathChapter c in path.everyChapter) {
          expect(_key('path-open-${c.id}'), findsOneWidget, reason: c.id);
          for (final PathStep s in c.steps) {
            expect(_key('path-step-${s.id}'), findsNothing, reason: s.id);
          }
        }
        expect(_key('path-go'), findsOneWidget, reason: path.id);
        final double tall = tester.getSize(find.byType(PathView)).height;
        expect(tall, lessThan(844 * 0.75), reason: '${path.id}: $tall');
      }
      // One opens on its steps, and closes again.
      final LearnPath path = _path;
      await _page(tester, app, path, contents: true);
      final PathChapter first = path.chapters.first;
      await _tap(tester, 'path-open-${first.id}');
      for (final PathStep s in first.steps) {
        expect(_key('path-step-${s.id}'), findsOneWidget, reason: s.id);
      }
      await _tap(tester, 'path-open-${first.id}');
      expect(_key('path-step-${first.steps.first.id}'), findsNothing);
    });

    testWidgets('fits a small phone in the longest languages at large text, '
        'open and as a page of contents', (tester) async {
      final AppState app = await readyApp();
      for (final (String tongue, bool contents) in [
        for (final String t in ['de', 'pl', 'ru', 'pt']) ...[
          (t, false),
          (t, true),
        ],
      ]) {
        tester.view.physicalSize = const Size(320, 568) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey('$tongue $contents'),
            locale: Locale(tongue),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: buildAstutoTheme(Brightness.light),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.4)),
              child: child!,
            ),
            home: Scaffold(
              body: SingleChildScrollView(
                child: PathView(app: app, path: _path, contents: contents),
              ),
            ),
          ),
        );
        await _settle(tester);
        expect(tester.takeException(), isNull, reason: tongue);
      }
    });
  });

  group('its picture', () {
    setUp(_onTheRoad);

    testWidgets('every path has one: what it promises, the next step, and a '
        'stop for each chapter, all on the first screen', (tester) async {
      final AppState app = await readyApp();
      for (final LearnPath path in [
        ...everySubjectPath(),
        ...everySkillPath(),
      ]) {
        await _page(tester, app, path);
        expect(tester.takeException(), isNull, reason: path.id);
        expect(_key('path-road-${path.id}'), findsOneWidget, reason: path.id);
        final BuildContext at0 = tester.element(_key('path-road-${path.id}'));
        expect(
          find.text(pathPromise(at0, path)),
          findsOneWidget,
          reason: path.id,
        );
        expect(_key('path-go'), findsOneWidget, reason: path.id);
        final Rect scene = tester.getRect(_key('path-road-${path.id}'));
        expect(scene.height, lessThan(844 * 0.82), reason: path.id);
        for (final PathChapter c in path.everyChapter) {
          final Finder stop = _key('path-open-${c.id}');
          expect(stop, findsOneWidget, reason: c.id);
          // Whole on the picture, a band as wide as it and large enough for
          // a finger, with nothing between one and the next.
          final Rect at = tester.getRect(stop);
          expect(scene.expandToInclude(at), scene, reason: c.id);
          expect(at.width, scene.width, reason: c.id);
          expect(at.height, greaterThanOrEqualTo(31), reason: c.id);
          // Its steps are on the sheet it opens, not here.
          for (final PathStep s in c.steps) {
            expect(_key('path-step-${s.id}'), findsNothing, reason: s.id);
          }
        }
      }
    });

    testWidgets('until its picture is there, the picture’s own light stands '
        'in its place', (tester) async {
      final AppState app = await readyApp();
      for (final LearnPath path in everySubjectPath().take(3)) {
        await _page(tester, app, path);
        final Finder dusk = _key('path-dusk-${path.id}');
        final BoxDecoration light =
            tester.widget<DecoratedBox>(dusk).decoration as BoxDecoration;
        expect((light.gradient! as LinearGradient).colors, path.tone);
        // Where the picture will be, so that nothing moves when it comes.
        expect(
          tester.getRect(dusk),
          tester.getRect(
            find.descendant(
              of: _key('path-road-${path.id}'),
              matching: find.byType(CoverPrint),
            ),
          ),
        );
      }
    });

    testWidgets('a stop opens its chapter, with every step and the book that '
        'goes with it', (tester) async {
      final AppState app = await readyApp();
      final LearnPath path = _path;
      await _page(tester, app, path);
      final PathChapter second = path.chapters[1];
      await _tap(tester, 'path-open-${second.id}');
      expect(_key('path-chapter-sheet'), findsOneWidget);
      for (final PathStep s in second.steps) {
        expect(_key('path-step-${s.id}'), findsOneWidget, reason: s.id);
      }
      for (final book in second.books) {
        expect(_key('path-book-${book.id}'), findsOneWidget, reason: book.id);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('a chapter stands on the foot of the screen, all of it in '
        'view, on the one way on from it', (tester) async {
      // The bars of a phone with a notch, at its three pixels a point.
      tester.view.padding = const FakeViewPadding(top: 141, bottom: 102);
      addTearDown(tester.view.reset);
      final AppState app = await readyApp();
      final LearnPath path = _path;
      final PathChapter first = path.chapters.first;
      await _page(tester, app, path);
      await _tap(tester, 'path-open-${first.id}');
      final Rect sheet = tester.getRect(_key('path-chapter-sheet'));
      expect((sheet.left, sheet.right, sheet.bottom), (0.0, 390.0, 844.0));
      // Its first step is the reader's own: it starts there, over the home
      // bar, and nothing of the chapter is out of sight.
      final Rect go = tester.getRect(_key('path-sheet-go'));
      expect(go.bottom, lessThan(844 - 34));
      expect(_key('path-open-all'), findsNothing);
      for (final PathStep s in first.steps) {
        expect(
          tester.getRect(_key('path-step-${s.id}')).bottom,
          lessThanOrEqualTo(go.top),
          reason: s.id,
        );
      }
      await _tap(tester, 'path-sheet-go');
      expect(_deck(tester).deck, (first.steps.first as CardsStep).cards);
      expect(tester.takeException(), isNull);
    });

    testWidgets('where what comes next is Astute+, the button opens every '
        'path', (tester) async {
      final AppState app = await readyApp();
      final LearnPath path = _path;
      app.pathMarks['done:${path.steps.first.id}'] = '1';
      await _page(tester, app, path);
      await _tap(tester, 'path-open-${path.chapters.first.id}');
      final Finder all = find.descendant(
        of: _key('path-chapter-sheet'),
        matching: _key('path-open-all'),
      );
      expect(all, findsOneWidget);
      expect(tester.getSize(all).height, greaterThanOrEqualTo(48));
      expect(_key('path-sheet-go'), findsNothing);
      await tester.tap(all);
      await _settle(tester);
      expect(find.byType(PaywallScreen), findsOneWidget);
    });

    testWidgets('and floats over it where the document says so', (
      tester,
    ) async {
      serverSays(flags: {'sheet.whole': false});
      addTearDown(Remote.reset);
      // The bars of a phone with a notch, at its three pixels a point.
      tester.view.padding = const FakeViewPadding(top: 141, bottom: 102);
      addTearDown(tester.view.reset);
      final AppState app = await readyApp();
      final LearnPath path = _path;
      await _page(tester, app, path);
      await _tap(tester, 'path-open-${path.chapters.first.id}');
      final Rect sheet = tester.getRect(_key('path-chapter-sheet'));
      expect(sheet.left, greaterThan(0));
      expect(sheet.bottom, lessThan(844));
      expect(tester.takeException(), isNull);
    });

    testWidgets('opens at once on the chapter that was asked for', (
      tester,
    ) async {
      final AppState app = await readyApp();
      final LearnPath path = _path;
      final PathChapter last = path.chapters.last;
      await _pump(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            child: PathView(app: app, path: path, chapter: last.id),
          ),
        ),
      );
      await _settle(tester);
      expect(_key('path-chapter-sheet'), findsOneWidget);
      expect(_key('path-step-${last.steps.first.id}'), findsOneWidget);
    });

    testWidgets('fits a small phone in the longest languages, and gives way '
        'to the words where the type is too large for it', (tester) async {
      final AppState app = await readyApp();
      for (final (String tongue, double type) in [
        for (final String t in ['de', 'pl', 'ru', 'pt', 'fr', 'tr'])
          for (final double s in [1, 1.2, 1.6]) (t, s),
      ]) {
        tester.view.physicalSize = const Size(320, 568) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey('$tongue $type'),
            locale: Locale(tongue),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: buildAstutoTheme(Brightness.dark),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(type)),
              child: child!,
            ),
            home: Scaffold(
              body: SingleChildScrollView(
                child: PathView(app: app, path: _path),
              ),
            ),
          ),
        );
        await _settle(tester);
        expect(tester.takeException(), isNull, reason: '$tongue $type');
        expect(
          _key('path-road-${_path.id}'),
          type > 1.5 ? findsNothing : findsOneWidget,
          reason: '$tongue $type',
        );
      }
    });
  });

  group('the way on under the road', () {
    testWidgets('says the chapter the road says, and opens its page, where '
        'the steps are', (tester) async {
      final AppState app = await readyApp();
      await _page(tester, app, _path);
      final PathChapter first = _path.chapters.first;
      final String title = pathWords(first.title, 'en')!;
      final Finder go = _key('path-go');
      expect(find.descendant(of: go, matching: find.text(title)), findsOne);
      expect(
        find.descendant(
          of: go,
          matching: find.textContaining(
            en.pathChapterOf(1, _path.chapters.length),
          ),
        ),
        findsOne,
      );
      await _tap(tester, 'path-go');
      expect(
        tester.widget<ChapterPage>(find.byType(ChapterPage)).chapter,
        first.id,
      );
    });
  });

  group('a step', () {
    testWidgets('the first is free whole: read to its end, it says so and '
        'leads on to the next', (tester) async {
      _with({'path.byChapter': false});
      final AppState app = await readyApp();
      final LearnPath path = _path;
      final CardsStep first = path.chapters.first.steps.first as CardsStep;
      final CardsStep second = path.chapters.first.steps[1] as CardsStep;
      app.seenIds.addAll(
        first.cards.take(first.cards.length - 1).map((p) => p.id),
      );
      await _page(tester, app, path);
      await _tap(tester, 'path-go');
      final DeckViewerScreen deck = _deck(tester);
      expect(deck.deck, first.cards);
      expect(deck.initialIndex, first.cards.length - 1);
      expect(deck.source, 'path');
      expect(deck.end, isA<PathStepEnd>());
      // Taken up from here on: the first of the reader's paths.
      expect(yourPaths(app, const []).first.id, path.id);

      await _throw(tester);
      expect(_key('path-step-end').hitTestable(), findsOneWidget);
      expect(find.text(en.pathStepDone), findsOneWidget);
      expect(PathReader(app).isDone(first), isTrue);
      // The path is the page under it: back is back to it.
      expect((_deck(tester).end! as PathStepEnd).home, isTrue);
      await _tap(tester, 'path-next');
      await _settle(tester);
      // On the free plan the next opens on its first cards, and the card
      // after them offers the rest.
      final DeckViewerScreen next = _deck(tester);
      expect(next.deck, second.cards.take(kPathFree));
      expect(next.of, second.cards.length);
      expect(next.end, isA<PathMore>());
    });

    testWidgets('with Astute+ every step opens whole', (tester) async {
      final AppState app = await readyApp({'knowit.plus': true});
      final LearnPath path = _path;
      final CardsStep second = path.chapters.first.steps[1] as CardsStep;
      await _page(tester, app, path);
      expect(_key('path-open-all'), findsNothing);
      await _step(tester, path, second);
      expect(_deck(tester).deck, second.cards);
      expect(_deck(tester).end, isA<PathStepEnd>());
    });

    testWidgets('the free cards of a step read, it opens on the card that '
        'offers the rest, and that opens the plans', (tester) async {
      final AppState app = await readyApp();
      final LearnPath path = _path;
      final CardsStep second = path.chapters.first.steps[1] as CardsStep;
      app.seenIds.addAll(second.cards.take(kPathFree).map((p) => p.id));
      app.pathMarks['done:${path.steps.first.id}'] = '1';
      await _page(tester, app, path);
      await _step(tester, path, second);
      expect(_deck(tester).initialIndex, kPathFree);
      expect(find.byType(PathMore).hitTestable(), findsOneWidget);
      await tester.tap(find.text(en.pathOpenAll).last);
      await _settle(tester);
      expect(find.byType(PaywallScreen), findsOneWidget);
    });
  });

  group('the cards of a chapter', () {
    /// A path whose second chapter opens on cards, and those cards.
    (LearnPath, PathChapter, CardsStep) second() {
      final LearnPath path = everySubjectPath().firstWhere(
        (p) => p.name != 'thinking' && p.chapters[1].steps.first is CardsStep,
      );
      final PathChapter chapter = path.chapters[1];
      return (path, chapter, chapter.steps.first as CardsStep);
    }

    testWidgets('wear its shade of the subject, and so does the card after '
        'them', (tester) async {
      final AppState app = await readyApp({'knowit.plus': true});
      final (LearnPath path, PathChapter chapter, CardsStep step) = second();
      final TopicStyle style = kTopics[path.name]!;
      app.seenIds.addAll(
        step.cards.take(step.cards.length - 1).map((p) => p.id),
      );
      await _page(tester, app, path);
      await _step(tester, path, step);
      final List<Pill> deck = _deck(tester).deck;
      expect(deck.map((p) => p.id), step.cards.map((p) => p.id));
      expect(deck.map((p) => p.color).toSet(), {chapter.shade});
      expect(deck.map((p) => p.ink).toSet(), {style.ink});
      // The cards everywhere else are as they were.
      expect(step.cards.map((p) => p.color).toSet(), {style.color});

      await _throw(tester);
      final Container end = tester.widget(_key('path-step-end'));
      expect((end.decoration! as BoxDecoration).color, chapter.shade);
      expect(tester.takeException(), isNull);
    });

    testWidgets('are the subject’s own colour in the first', (tester) async {
      final AppState app = await readyApp();
      final LearnPath path = _path;
      await _page(tester, app, path);
      await _step(tester, path, path.steps.first);
      expect(_deck(tester).deck.map((p) => p.color).toSet(), {
        kTopics[path.name]!.color,
      });
    });

    testWidgets('as much of it as the document says', (tester) async {
      final AppState app = await readyApp({'knowit.plus': true});
      final (LearnPath path, PathChapter chapter, _) = second();
      final Color own = kTopics[path.name]!.color;
      expect(shadeOf(path, chapter), chapter.shade);
      expect(shadeOf(path, path.chapters.first), isNull);
      for (final (int much, Color? worn) in [
        (50, Color.lerp(own, chapter.shade, 0.5)),
        (0, null),
      ]) {
        final Map<String, Object?> said =
            plain.parts['app']! as Map<String, Object?>;
        Remote.adopt(
          RemoteConfig(
            schema: 1,
            hash: 'shade-$much',
            parts: {
              ...plain.parts,
              'app': {
                ...said,
                'tunables': {
                  ...?said['tunables'] as Map<String, Object?>?,
                  'path.shade': much,
                },
              },
            },
          ),
        );
        expect(shadeOf(path, chapter), worn);
        final List<Pill> cards = (chapter.steps.first as CardsStep).cards;
        final List<Pill> read = shaded(path, chapter, cards);
        expect(read.first.color, worn ?? own);
        if (worn == null) expect(read, same(cards));
      }
      app.dispose();
    });

    test('and a card of another subject keeps its own', () {
      final (LearnPath path, PathChapter chapter, CardsStep step) = second();
      final Pill other = everySubjectPath()
          .firstWhere((p) => p.name != path.name && p.name != 'thinking')
          .steps
          .whereType<CardsStep>()
          .first
          .cards
          .first;
      final List<Pill> read = shaded(path, chapter, [step.cards.first, other]);
      expect(read.first.color, chapter.shade);
      expect(read.last, same(other));
    });

    test('and Thinking’s are graphite by day, all of them', () {
      final LearnPath path = subjectPath('thinking')!;
      expect(shadeOf(path, path.chapters[1]), path.chapters[1].shade);
      DayGround.on = true;
      addTearDown(() => DayGround.on = false);
      expect(shadeOf(path, path.chapters[1]), isNull);
    });
  });

  group('before its turn', () {
    testWidgets('a step says which one comes first, and leads there', (
      tester,
    ) async {
      _with({'path.signCards': true});
      final AppState app = await readyApp();
      final LearnPath path = _path;
      final [PathStep first, PathStep second, ...] = path.steps.toList();
      await _page(tester, app, path);
      // On its page no chapter wears a padlock: those ahead are only unlit.
      expect(find.byIcon(Icons.lock_rounded), findsNothing);
      final PathChapter chapter = path.chapters.first;
      await _tap(tester, 'path-open-${chapter.id}');
      // On the chapter's, every step but the one the reader is at does.
      expect(
        find.byIcon(Icons.lock_rounded),
        findsNWidgets(chapter.steps.length - 1),
      );
      await _tap(tester, 'path-step-${second.id}');
      expect(_key('path-first'), findsOneWidget);
      expect(find.byType(DeckViewerScreen), findsNothing);
      expect(
        find.text(
          en.pathFirst(stepTitle(tester.element(_key('path-first')), first)),
        ),
        findsOneWidget,
      );
      await _tap(tester, 'path-first-go');
      expect(_deck(tester).deck, (first as CardsStep).cards);
      expect(tester.takeException(), isNull);
    });

    testWidgets('it can be skipped to with Astute+', (tester) async {
      final AppState app = await readyApp();
      final LearnPath path = _path;
      await _page(tester, app, path);
      await _step(tester, path, path.chapters[1].steps.first);
      await _tap(tester, 'path-first-skip');
      expect(find.byType(PaywallScreen), findsOneWidget);
      expect(find.byType(DeckViewerScreen), findsNothing);
    });

    testWidgets('where the one that comes first is Astute+’s too, the offer '
        'comes at once', (tester) async {
      final AppState app = await readyApp();
      final LearnPath path = _path;
      app.pathMarks['done:${path.steps.first.id}'] = '1';
      expect(PathReader(app).isLocked(path, path.steps.elementAt(1)), isTrue);
      await _page(tester, app, path);
      await _step(tester, path, path.steps.elementAt(2));
      expect(_key('path-first'), findsNothing);
      expect(find.byType(PaywallScreen), findsOneWidget);
    });

    testWidgets('with Astute+ nothing is shut', (tester) async {
      final AppState app = await readyApp({'knowit.plus': true});
      await _page(tester, app, _path);
      expect(find.byIcon(Icons.lock_rounded), findsNothing);
      await _step(tester, _path, _path.chapters.last.steps.first);
      expect(find.byType(DeckViewerScreen), findsOneWidget);
    });
  });

  group('a chapter’s questions', () {
    testWidgets('are of its own themes, are scored apart from the reader’s '
        'answers, and lead on', (tester) async {
      final AppState app = await readyApp({'knowit.plus': true});
      final LearnPath path = _path;
      final PathChapter first = path.chapters.first;
      final CheckStep check = first.steps.last as CheckStep;
      await _page(tester, app, path);
      await _step(tester, path, check);
      final DeckViewerScreen deck = _deck(tester);
      expect(deck.deck, hasLength(kPathQuestions.value));
      expect(deck.answering, isTrue);
      // Of what the chapter was about: its own cards, or others of the same
      // themes where they are too few.
      final Set<String> themes = {
        for (final PathStep s in first.steps)
          if (s is CardsStep) ...s.cards.map((p) => p.genre),
      };
      expect(themes.containsAll(deck.deck.map((p) => p.genre)), isTrue);
      expect(deck.deck.every((p) => p.isGraded), isTrue);

      for (final (int i, Pill p) in deck.deck.indexed) {
        deck.onAnswered!(p, i == 0 ? 'zz' : _right(p), null);
      }
      deck.onEnd!();
      await _settle(tester, 16);
      final int of = deck.deck.length;
      expect(app.pathMarks['check:${check.id}'], '${of - 1}/$of');
      expect(find.byType(PathCheckEnd), findsOneWidget);
      expect(_key('path-score'), findsOneWidget);
      // Most of them right: on to what is next, never back to the start.
      // Others to try are a line under it.
      expect(_key('path-next'), findsOneWidget);
      expect(_key('path-again'), findsOneWidget);
      // The reader's own answers are not touched by a check.
      expect(app.answers, isEmpty);
      await _tap(tester, 'path-back');
      await _settle(tester);
      expect(find.byType(PathCheckEnd), findsNothing);
      expect(PathReader(app).isDone(check), isTrue);
    });

    testWidgets('few right: again is offered, and nothing is lost by it', (
      tester,
    ) async {
      final AppState app = await readyApp({'knowit.plus': true});
      final LearnPath path = _path;
      final CheckStep check = path.chapters.first.steps.last as CheckStep;
      await _page(tester, app, path);
      await _step(tester, path, check);
      final DeckViewerScreen deck = _deck(tester);
      for (final Pill p in deck.deck) {
        deck.onAnswered!(p, 'zz', null);
      }
      deck.onEnd!();
      await _settle(tester, 16);
      expect(_key('path-next'), findsNothing);
      await _tap(tester, 'path-again');
      expect(_deck(tester).deck, hasLength(kPathQuestions.value));
    });

    testWidgets('how many right open the way on is the server\'s '
        '(path.passPct)', (tester) async {
      final AppState app = await readyApp({'knowit.plus': true});
      final LearnPath path = _path;
      Future<void> end(List<bool> right, int pass) async {
        final Map<String, Object?> parts = plain.parts;
        final Map<String, Object?> doc = parts['app']! as Map<String, Object?>;
        Remote.adopt(
          RemoteConfig(
            schema: 1,
            hash: 'pass-$pass-${_docs++}',
            parts: {
              ...parts,
              'app': {
                ...doc,
                'tunables': {
                  ...?(doc['tunables'] as Map?)?.cast<String, Object?>(),
                  'path.passPct': pass,
                },
              },
            },
          ),
        );
        await _pump(
          tester,
          PathCheckEnd(
            key: UniqueKey(),
            app: app,
            path: path,
            check: path.chapters.first.steps.last as CheckStep,
            asked: [
              for (final PathStep s in path.chapters.first.steps)
                if (s is CardsStep) ...s.cards,
            ].take(right.length).toList(),
            right: right,
          ),
        );
      }

      const List<bool> two = [true, false, true, false, false];
      await end(two, 60);
      expect(_key('path-next'), findsNothing);
      expect(_key('path-again'), findsOneWidget);
      await end(two, 40);
      expect(_key('path-next'), findsOneWidget);
      // The words over it ask for others to try, so they are there too.
      expect(find.text(en.pathCheckSome), findsOneWidget);
      expect(_key('path-again'), findsOneWidget);
      // At nought the way on is there with none right.
      await end(const [false, false, false], 0);
      expect(_key('path-next'), findsOneWidget);
      // All of them asked for, one wrong is others to try.
      await end(const [true, true, false], 100);
      expect(_key('path-next'), findsNothing);
      expect(_key('path-again'), findsOneWidget);
      // As built, most of them right is the way on, and others to try under
      // it; with all of them right there is nothing to do again.
      await end(const [true, true, true, false, false], 60);
      expect(_key('path-next'), findsOneWidget);
      expect(_key('path-again'), findsOneWidget);
      await end(const [true, true, true], 60);
      expect(_key('path-next'), findsOneWidget);
      expect(_key('path-again'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('on the free plan they are Astute+’s until the steps before '
        'them are done', (tester) async {
      final AppState app = await readyApp();
      final LearnPath path = _path;
      final PathChapter first = path.chapters.first;
      final CheckStep check = first.steps.last as CheckStep;
      expect(PathReader(app).isLocked(path, check), isTrue);
      app.pathMarks['done:${first.steps.first.id}'] = '1';
      await _page(tester, app, path);
      await _step(tester, path, check);
      expect(find.byType(PaywallScreen), findsOneWidget);
      for (final PathStep s in first.steps) {
        if (s is! CheckStep) app.pathMarks['done:${s.id}'] = '1';
      }
      expect(PathReader(app).isLocked(path, check), isFalse);
    });
  });

  group('on Explore', () {
    testWidgets('a subject opens on its path, and Explore for all does not '
        'have one', (tester) async {
      final AppState app = await readyApp();
      final List<ExploreSectionJson> json = [
        {'id': 'path', 'block': 'path'},
        {'id': 'your-paths', 'block': 'your-paths'},
      ];
      final String name = kTopics[_path.name]!.name;
      await pumpSections(
        tester,
        CoreHost(app, subject: name),
        sectionsOf(json),
        size: const Size(390, 844),
      );
      expect(_key('path-of-${_path.id}'), findsOneWidget);
      expect(_key('your-paths-all'), findsNothing);
      await pumpSections(
        tester,
        CoreHost(app),
        sectionsOf(json),
        size: const Size(390, 844),
      );
      expect(_key('path-of-${_path.id}'), findsNothing);
      expect(_key('your-paths-all'), findsOneWidget);
    });

    testWidgets('your paths: three, none with another’s next step; the arrow '
        'opens the chapter the reader is in, the row the path', (tester) async {
      final AppState app = await readyApp({
        'knowit.skills': <String>['money'],
      });
      final CoreHost host = CoreHost(app);
      await pumpSections(
        tester,
        host,
        sectionsOf([
          {'id': 'your-paths', 'block': 'your-paths'},
        ]),
        size: const Size(390, 844),
      );
      final List<LearnPath> own = yourPaths(app, subjectsWanted(app));
      expect(find.byType(YourPathRow), findsNWidgets(3));
      expect(own, hasLength(3));
      expect({
        for (final LearnPath p in own) PathReader(app).next(p)!.id,
      }, hasLength(3));

      // A subject's row turns Explore to the subject, where its path is.
      final LearnPath subject = own.firstWhere((p) => p.skill == null);
      await _tap(tester, 'your-path-${subject.id}');
      expect(host.subjects, [kTopics[subject.name]!.name]);
      await _tap(tester, 'your-path-go-${subject.id}');
      final PathReader reader = PathReader(app);
      expect(
        tester.widget<ChapterPage>(find.byType(ChapterPage)).chapter,
        reader.chapterOf(subject, reader.next(subject)!).id,
      );
      expect(find.byType(DeckViewerScreen), findsNothing);
    });

    testWidgets('a step taken from there and read to its end goes back to the '
        'path, not to Explore; so does the one after it', (tester) async {
      _with({'path.byChapter': false});
      final AppState app = await readyApp({
        'knowit.plus': true,
        'knowit.skills': <String>['money'],
      });
      final LearnPath path = yourPaths(app, const []).first;
      expect(path.skill, isNotNull);
      final List<CardsStep> two = path.chapters.first.steps
          .whereType<CardsStep>()
          .take(2)
          .toList();
      for (final CardsStep s in two) {
        app.seenIds.addAll(s.cards.take(s.cards.length - 1).map((p) => p.id));
      }
      final CoreHost host = CoreHost(app);
      await pumpSections(
        tester,
        host,
        sectionsOf([
          {'id': 'your-paths', 'block': 'your-paths'},
        ]),
        size: const Size(390, 844),
      );
      await _tap(tester, 'your-path-go-${path.id}');
      await _throw(tester);
      expect((_deck(tester).end! as PathStepEnd).home, isFalse);
      await _tap(tester, 'path-next');
      await _settle(tester);
      expect((_deck(tester).end! as PathStepEnd).home, isFalse);
      await _throw(tester);
      await _tap(tester, 'path-back');
      await _settle(tester);
      expect(find.byType(DeckViewerScreen), findsNothing);
      expect(find.byType(SkillScreen), findsOneWidget);
      expect(find.byType(PathView), findsOneWidget);
    });

    testWidgets('see all: every skill’s and every subject’s, each a tap from '
        'its page', (tester) async {
      final AppState app = await readyApp();
      await _pump(tester, EveryPathScreen(app: app));
      final Set<String> ids = {
        for (final LearnPath p in [...everySkillPath(), ...everySubjectPath()])
          'every-path-${p.id}',
      };
      final Set<String> met = {};
      // The skills', then the subjects': a switch over the posters.
      for (int side = 0; side < 2; side++) {
        if (side > 0) await _tap(tester, 'every-path-side-$side');
        for (int i = 0; i < 12; i++) {
          for (final Element e in find.byWidgetPredicate((w) {
            final Key? k = w.key;
            return k is ValueKey<String> && ids.contains(k.value);
          }).evaluate()) {
            met.add((e.widget.key! as ValueKey<String>).value);
          }
          await tester.drag(_key('every-path'), const Offset(0, -500));
          await _settle(tester, 2);
        }
        await tester.drag(_key('every-path'), const Offset(0, 9000));
        await _settle(tester, 4);
      }
      expect(met, ids);
      expect(ids, hasLength(Skill.values.length + kTopics.length));

      await _pump(tester, EveryPathScreen(key: UniqueKey(), app: app));
      await _tap(tester, 'every-path-${everySkillPath().first.id}');
      expect(find.byType(SkillScreen), findsOneWidget);
      expect(find.byType(PathView), findsOneWidget);
    });

    testWidgets('a subject’s own page has it under its number', (tester) async {
      final AppState app = await readyApp();
      await _pump(tester, SubjectHomeScreen(app: app, topicKey: _path.name));
      expect(find.byType(PathView, skipOffstage: false), findsOneWidget);
    });
  });

  group('a section gives way to a newer block', () {
    test('everywhere, or only on a subject’s page, or only for all; never to '
        'one this build does not draw', () {
      ({bool all, bool subject}) of(Object? by) {
        final s = sectionsOf([
          {'id': 'old', 'block': 'text', 'replacedBy': ?by},
        ]).single;
        return (all: isReplaced(s), subject: isReplaced(s, subjectPage: true));
      }

      expect(of(null), (all: false, subject: false));
      expect(of('path'), (all: true, subject: true));
      expect(of({'subject': 'path'}), (all: false, subject: true));
      expect(of({'all': 'books-courses'}), (all: true, subject: false));
      expect(of('a-block-from-later'), (all: false, subject: false));
      expect(of(jsonDecode('{"subject": 3}')), (all: false, subject: false));
    });
  });

  test('the blocks are the build’s', () {
    expect(const PathBlock().name, 'path');
    expect(const YourPathsBlock().name, 'your-paths');
  });
}

typedef ExploreSectionJson = Map<String, Object?>;
