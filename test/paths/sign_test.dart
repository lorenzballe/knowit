/// A path that goes by its sign: its card on the subject's page, the page of
/// a chapter, and what a chapter's questions end on.
///
/// The path is made up here, of what every build has (themes, a course, a
/// book), so that what the document says of one today changes nothing.
library;

import 'dart:convert';
import 'dart:io';

import 'package:astuto/courses/course_progress.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/explore/blocks/core/books_block.dart';
import 'package:astuto/explore/blocks/core/path_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/l10n/l10n.dart';
import 'package:astuto/paths/act_screen.dart';
import 'package:astuto/paths/chapter_end.dart';
import 'package:astuto/paths/chapter_page.dart';
import 'package:astuto/paths/path_cards.dart';
import 'package:astuto/paths/path_steps.dart';
import 'package:astuto/paths/path_view.dart';
import 'package:astuto/paths/paths.dart';
import 'package:astuto/paths/sign.dart';
import 'package:astuto/paths/sign_card.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/paywall_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../explore/core_harness.dart';

typedef Json = Map<String, Object?>;

Json _file(String path) => jsonDecode(File(path).readAsStringSync()) as Json;

final Json _examples =
    _file('remote/examples/steps-one-of-each.json')['steps']! as Json;

/// A step told, as the examples have it, that is called [title] and answers
/// [ask].
Json _told(String example, String title, Object ask) => {
  ..._examples[example]! as Json,
  'title': {'en': title},
  'ask': ask,
};

/// The course that stands beside the first chapter.
final Course _course = kCourses.first;

/// Economics in three chapters: one told and in cards, with a course beside
/// it, a book and questions of its own; two of cards; the last a name long
/// enough to need two lines.
RemoteConfig _document({Json flags = const {}}) {
  final Json doc = _file('web/remote/config.json');
  final Json steps = doc['steps']! as Json;
  doc['steps'] = {
    ...steps,
    'steps': {
      'the-tag': _told('prices-first-number', 'The first number you see', {
        'en': 'Why does the tag still show the old price?',
        'it': 'Perché il cartellino mostra ancora il vecchio prezzo?',
      }),
      'the-shop': _told('prices-anchor', 'What the shop hopes', {
        'en': 'What is the dear one there for?',
      }),
    },
    'asks': {
      'one': [
        for (int i = 0; i < 6; i++)
          {
            'question': 'A lamp costs $i more than the one beside it.',
            'then': 'Which is the dearer?',
            'answers': ['The first', 'The other', 'Neither'],
            'right': i % 3,
            'why': 'The first, by $i.',
          },
      ],
    },
  };
  final Json subjects = (doc['paths']! as Json)['subjects']! as Json;
  final Json path = subjects['economics']! as Json;
  path['chapters'] = [
    {
      'id': 'one',
      'title': {'en': 'Never overpay', 'it': 'Non pagare mai troppo'},
      'walk': ['step:the-tag', 'step:the-shop', 'pricing_tricks'],
      'beside': [
        {'course': _course.id, 'after': 2},
      ],
      'steps': ['pricing_tricks'],
      'books': ['nudge'],
    },
    {
      'id': 'two',
      'title': {'en': 'Make it last', 'it': 'Fallo durare'},
      'sign': path['sign'],
      'steps': ['everyday_costs', 'spot_a_bad_deal'],
    },
    {
      'id': 'three',
      'title': {'en': 'What the headlines will not tell you about markets'},
      'steps': ['markets_and_hype'],
    },
  ];
  final Json app = doc['app']! as Json;
  doc['app'] = {
    ...app,
    'flags': {...?app['flags'] as Json?, 'path.signCards': true, ...flags},
  };
  doc['hash'] = 'sign-test-${flags.keys.join()}-${flags.values.join()}';
  return RemoteConfig.parse(jsonEncode(doc));
}

LearnPath get _path => subjectPath('economics')!;
PathChapter get _one => _path.chapters.first;

Finder _key(String k) => find.byKey(ValueKey(k), skipOffstage: false);

Future<void> _settle(WidgetTester tester, [int times = 10]) async {
  for (int i = 0; i < times; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tap(WidgetTester tester, String key) async {
  expect(_key(key), findsOneWidget, reason: key);
  await tester.ensureVisible(_key(key));
  await tester.tap(_key(key));
  await _settle(tester);
}

/// Shows [page] on a phone of [size] with its bars, over nothing.
Future<void> _show(
  WidgetTester tester,
  Widget page, {
  String language = 'en',
  Size size = const Size(390, 844),
  double text = 1,
  Brightness light = Brightness.dark,
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  tester.view.padding = const FakeViewPadding(top: 141, bottom: 102);
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildAstutoTheme(light),
      home: page,
    ),
  );
  await _settle(tester);
}

Future<void> _card(
  WidgetTester tester,
  AppState app, {
  String language = 'en',
  Size size = const Size(390, 844),
  double text = 1,
}) => _show(
  tester,
  Scaffold(
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: PathView(app: app, path: _path),
      ),
    ),
  ),
  language: language,
  size: size,
  text: text,
);

Future<void> _chapter(
  WidgetTester tester,
  AppState app,
  PathChapter chapter, {
  String language = 'en',
  Size size = const Size(390, 844),
  double text = 1,
}) => _show(
  tester,
  ChapterPage(app: app, path: _path, chapter: chapter.id),
  language: language,
  size: size,
  text: text,
);

/// Writes down that everything of [chapter] was done.
Future<void> _walk(AppState app, PathChapter chapter) => app.markPaths({
  for (final PathStep s in chapter.steps)
    s is CheckStep ? 'check:${s.id}' : 'done:${s.id}': s is CheckStep
        ? '4/5'
        : '1',
});

double _top(WidgetTester tester, String key) =>
    tester.getRect(_key(key).first).top;

void main() {
  setUpAll(loadFonts);
  setUp(() {
    Remote.adopt(_document());
    CourseProgress.instance.resetForTests();
  });
  tearDown(Remote.reset);

  group('its card', () {
    testWidgets('says what it leads to, has a line for each chapter, and one '
        'way on, under the chapter the reader is in', (tester) async {
      final AppState app = await readyApp();
      await _card(tester, app);
      expect(find.byType(SignCard), findsOneWidget);
      expect(find.byType(PathSign), findsWidgets);
      final BuildContext at = tester.element(_key('path-promise'));
      expect(find.text(pathPromise(at, _path)), findsOneWidget);
      for (final PathChapter c in _path.everyChapter) {
        expect(_key('path-open-${c.id}'), findsOneWidget, reason: c.id);
      }
      expect(
        find.descendant(
          of: _key('path-go'),
          matching: find.text('The first number you see'),
        ),
        findsOneWidget,
      );
      expect(
        _top(tester, 'path-go'),
        greaterThan(_top(tester, 'path-open-one')),
      );
      expect(_top(tester, 'path-go'), lessThan(_top(tester, 'path-open-two')));
      expect(tester.takeException(), isNull);
    });

    testWidgets('its way on opens the step; a chapter opens its own page, and '
        'back is the path', (tester) async {
      final AppState app = await readyApp();
      await _card(tester, app);
      await _tap(tester, 'path-go');
      expect(find.byType(ActScreen), findsOneWidget);
      Navigator.of(tester.element(find.byType(ActScreen))).pop();
      await _settle(tester);
      await _tap(tester, 'path-open-two');
      final ChapterPage page = tester.widget(find.byType(ChapterPage));
      expect(page.chapter, 'two');
      await tester.binding.handlePopRoute();
      await _settle(tester);
      expect(find.byType(ChapterPage), findsNothing);
      expect(find.byType(SignCard), findsOneWidget);
    });

    testWidgets('the first chapter walked, the way on is the second’s', (
      tester,
    ) async {
      final AppState app = await readyApp();
      await _walk(app, _one);
      await _card(tester, app);
      final BuildContext at = tester.element(_key('path-go'));
      expect(
        find.descendant(
          of: _key('path-go'),
          matching: find.text(stepTitle(at, _path.chapters[1].steps.first)),
        ),
        findsOneWidget,
      );
      expect(
        _top(tester, 'path-go'),
        greaterThan(_top(tester, 'path-open-two')),
      );
      expect(
        _top(tester, 'path-go'),
        lessThan(_top(tester, 'path-open-three')),
      );
    });

    testWidgets('is the drawn road again where the document says so', (
      tester,
    ) async {
      Remote.adopt(_document(flags: {'path.signCards': false}));
      final AppState app = await readyApp();
      await _card(tester, app);
      expect(find.byType(SignCard), findsNothing);
      expect(_key('path-go'), findsOneWidget);
    });

    testWidgets('fits a small phone in the longest languages at large text', (
      tester,
    ) async {
      final AppState app = await readyApp();
      for (final String language in const ['de', 'ru', 'fr', 'ja']) {
        await _card(
          tester,
          app,
          language: language,
          size: const Size(320, 568),
          text: 1.6,
        );
        expect(tester.takeException(), isNull, reason: language);
      }
    });

    testWidgets('and a poster of the paths wears it too', (tester) async {
      final AppState app = await readyApp();
      await _show(
        tester,
        Scaffold(
          body: Center(
            child: SizedBox(
              width: 300,
              height: 236,
              child: PathCard(
                path: _path,
                reader: PathReader(app),
                step: _one.steps.first,
                onTap: () {},
                onGo: () {},
              ),
            ),
          ),
        ),
      );
      expect(find.byType(PathSign), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('a chapter’s page', () {
    testWidgets('has its steps in their order, the first open, the course '
        'beside the step it goes with, and its book', (tester) async {
      final AppState app = await readyApp();
      await _chapter(tester, app, _one);
      final List<String> down = [
        'path-chapter-title',
        'path-step-${_one.steps[0].id}',
        'path-step-${_one.steps[1].id}',
        'path-aside-${_course.id}',
        for (final PathStep s in _one.steps.skip(2)) 'path-step-${s.id}',
        'path-book-nudge',
      ];
      double last = -1;
      for (final String key in down) {
        expect(_key(key), findsOneWidget, reason: key);
        expect(_top(tester, key), greaterThan(last), reason: key);
        last = _top(tester, key);
      }
      // One way on, and it is the first step's.
      expect(
        find.descendant(
          of: _key('path-step-${_one.steps.first.id}'),
          matching: _key('path-sheet-go'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('a course beside it is no step: the chapter is whole without '
        'it', (tester) async {
      final AppState app = await readyApp();
      expect(
        _one.steps.whereType<LessonsStep>().where((s) => s.course == _course),
        isEmpty,
      );
      expect(_one.beside.single.course, _course);
      await _walk(app, _one);
      expect(PathReader(app).isWhole(_one), isTrue);
    });

    testWidgets('its book opens the book', (tester) async {
      final AppState app = await readyApp();
      await _chapter(tester, app, _one);
      await _tap(tester, 'path-book-nudge');
      expect(find.byType(BookScreen), findsOneWidget);
    });

    testWidgets('the step to take says what it answers, in the reader’s '
        'language or not at all', (tester) async {
      final AppState app = await readyApp();
      const String english = 'Why does the tag still show the old price?';
      await _chapter(tester, app, _one);
      expect(find.text(english), findsOneWidget);
      await _chapter(tester, app, _one, language: 'it');
      expect(
        find.text('Perché il cartellino mostra ancora il vecchio prezzo?'),
        findsOneWidget,
      );
      await _chapter(tester, app, _one, language: 'de');
      expect(find.text(english), findsNothing);
      // Only the step to take does.
      await _chapter(tester, app, _one);
      expect(find.text('What is the dear one there for?'), findsNothing);
      Remote.adopt(_document(flags: {'path.stepAsk': false}));
      await _chapter(tester, app, _one);
      expect(find.text(english), findsNothing);
    });

    testWidgets('a step done, the one after it is open', (tester) async {
      final AppState app = await readyApp();
      await _chapter(tester, app, _one);
      PathReader(app).finish(_one.steps.first as ActStep);
      await _settle(tester);
      expect(
        find.descendant(
          of: _key('path-step-${_one.steps[1].id}'),
          matching: _key('path-sheet-go'),
        ),
        findsOneWidget,
      );
      expect(find.text('What is the dear one there for?'), findsOneWidget);
    });

    testWidgets('all of it done, the chapter after it is the way on', (
      tester,
    ) async {
      final AppState app = await readyApp({'knowit.plus': true});
      await _chapter(tester, app, _one);
      expect(_key('path-next-chapter'), findsNothing);
      await _walk(app, _one);
      await _settle(tester);
      expect(_key('path-sheet-go'), findsNothing);
      await _tap(tester, 'path-next-chapter-go');
      final ChapterPage page = tester.widget(find.byType(ChapterPage));
      expect(page.chapter, 'two');
    });

    testWidgets('the chapter after another takes its place: back is the path', (
      tester,
    ) async {
      final AppState app = await readyApp({'knowit.plus': true});
      await _walk(app, _one);
      await _card(tester, app);
      await _tap(tester, 'path-open-one');
      await _tap(tester, 'path-next-chapter-go');
      expect(
        tester.widget<ChapterPage>(find.byType(ChapterPage)).chapter,
        'two',
      );
      await tester.binding.handlePopRoute();
      await _settle(tester);
      expect(find.byType(ChapterPage), findsNothing);
      expect(find.byType(SignCard), findsOneWidget);
    });

    testWidgets('on the free plan it says what is Astute+’s, and opens the '
        'plans; with it, nothing is said', (tester) async {
      final AppState app = await readyApp();
      await _chapter(tester, app, _one);
      expect(
        find.descendant(
          of: find.byType(ChapterPage),
          matching: find.byIcon(Icons.lock_rounded),
        ),
        findsWidgets,
      );
      await _tap(tester, 'path-open-all');
      expect(find.byType(PaywallScreen), findsOneWidget);
      final AppState plus = await readyApp({'knowit.plus': true});
      await _chapter(tester, plus, _one);
      expect(_key('path-open-all'), findsNothing);
      expect(find.byIcon(Icons.lock_rounded), findsNothing);
    });

    testWidgets('stands whole on the screen, and never moves for a line', (
      tester,
    ) async {
      final AppState app = await readyApp();
      for (final String language in const ['en', 'it', 'de', 'ja']) {
        await _chapter(tester, app, _one, language: language);
        final ScrollableState page = tester.state(
          find
              .descendant(
                of: find.byType(ChapterPage),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        expect(page.position.maxScrollExtent, 0, reason: language);
        expect(tester.takeException(), isNull, reason: language);
      }
    });

    testWidgets('and goes under the finger, whole, on a small phone at large '
        'text', (tester) async {
      final AppState app = await readyApp();
      for (final PathChapter c in _path.chapters) {
        await _chapter(
          tester,
          app,
          c,
          language: 'ru',
          size: const Size(320, 568),
          text: 1.6,
        );
        expect(tester.takeException(), isNull, reason: c.id);
        await tester.ensureVisible(_key('path-open-all'));
        await _settle(tester, 3);
        expect(tester.takeException(), isNull, reason: c.id);
      }
    });
  });

  group('what a chapter ends on', () {
    CheckStep check() => _one.steps.whereType<CheckStep>().single;

    Future<void> end(WidgetTester tester, AppState app, List<bool> right) {
      PathReader(app).answered(check(), right);
      return _show(
        tester,
        PathCheckEnd(app: app, path: _path, check: check(), right: right),
      );
    }

    test(
      'its questions are its own, and as many as the document says',
      () async {
        final AppState app = await readyApp();
        expect(check().own, 6);
        expect(PathReader(app).of(check()), kPathQuestions.value);
      },
    );

    test('answered before the steps are taken they leave the chapter open; a '
        'step put there since does not', () async {
      final AppState app = await readyApp({'knowit.plus': true});
      final PathReader reader = PathReader(app);
      final ActStep last = _one.steps.whereType<ActStep>().last;
      for (final PathStep s in _one.steps) {
        if (s is! CheckStep && s.id != last.id) {
          await app.markPaths({'done:${s.id}': '1'});
        }
      }
      // Straight to the questions, past the last thing to read.
      reader.answered(check(), const [true, false, false, false, false]);
      expect(reader.isDone(check()), isTrue);
      expect(reader.isWhole(_one), isFalse);
      expect(reader.next(_path)!.id, last.id);
      // Others tried, it is still to take; taken, the chapter is whole.
      reader.answered(check(), List.filled(5, true));
      expect(reader.isWhole(_one), isFalse);
      reader.finish(last);
      expect(reader.isWhole(_one), isTrue);
      expect(reader.chapterOf(_path, reader.next(_path)!).id, 'two');

      // Who had walked the chapter to its questions finds a step there since.
      final AppState other = await readyApp();
      final PathReader since = PathReader(other);
      await other.markPaths({'check:${check().id}': '4/5'});
      for (final PathStep s in _one.steps) {
        if (s is CardsStep) await other.markPaths({'done:${s.id}': '1'});
      }
      expect(since.isDone(last), isFalse);
      expect(since.cameLater(_one, last), isTrue);
      expect(since.isWhole(_one), isTrue);
    });

    testWidgets('answered before the steps are taken: how it went, and the '
        'step still to take', (tester) async {
      final AppState app = await readyApp({'knowit.plus': true});
      await end(tester, app, List.filled(5, true));
      await _settle(tester, 20);
      final BuildContext at = tester.element(_key('path-score'));
      expect(find.text(at.l10n.pathChapterDone), findsNothing);
      expect(find.text(at.l10n.gameShareScore(5, 5)), findsOneWidget);
      expect(
        find.descendant(
          of: _key('path-next'),
          matching: find.text('The first number you see'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('most of them right: how it went, and the next chapter’s '
        'first step', (tester) async {
      final AppState app = await readyApp({'knowit.plus': true});
      await _walk(app, _one);
      await end(tester, app, const [true, true, false, true, true]);
      await _settle(tester, 20);
      final BuildContext at = tester.element(_key('path-score'));
      expect(find.textContaining(at.l10n.gameShareScore(4, 5)), findsOneWidget);
      expect(
        find.descendant(
          of: _key('path-next'),
          matching: find.text('Make it last'),
        ),
        findsOneWidget,
      );
      // Another go is there, and does not stand in the way.
      expect(_key('path-again'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('few of them right: others to try come first', (tester) async {
      final AppState app = await readyApp({'knowit.plus': true});
      await _walk(app, _one);
      await end(tester, app, const [true, false, false, false, false]);
      await _settle(tester, 20);
      expect(_key('path-again'), findsOneWidget);
      expect(_key('path-next'), findsNothing);
      // And the way on is never shut: in words alone, by its name.
      expect(
        find.descendant(
          of: _key('path-on'),
          matching: find.textContaining('Make it last'),
        ),
        findsOneWidget,
      );
      await _tap(tester, 'path-on');
      expect(find.byType(PathCheckEnd), findsNothing);
      expect(find.byType(ChapterPage), findsOneWidget);
      expect(find.text('Make it last'), findsOneWidget);
    });

    testWidgets('all right, and nothing is offered again', (tester) async {
      final AppState app = await readyApp({'knowit.plus': true});
      await _walk(app, _one);
      await end(tester, app, List.filled(5, true));
      await _settle(tester, 20);
      expect(_key('path-again'), findsNothing);
      expect(_key('path-next'), findsOneWidget);
    });

    testWidgets('holds on a small phone at large text, by day', (tester) async {
      final AppState app = await readyApp();
      await _walk(app, _one);
      for (final List<bool> right in [
        List.filled(10, true),
        List.filled(10, false),
      ]) {
        await _show(
          tester,
          PathCheckEnd(app: app, path: _path, check: check(), right: right),
          language: 'de',
          size: const Size(320, 568),
          text: 1.6,
          light: Brightness.light,
        );
        await _settle(tester, 24);
        expect(tester.takeException(), isNull);
      }
    });
  });

  test('the block is the build’s', () {
    expect(const PathBlock().name, 'path');
  });
}
