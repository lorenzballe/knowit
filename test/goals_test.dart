// Courses with a goal (lib/goals/): the document's own are read whole; one
// walked from its first questions to the check a week later; what the free
// plan opens.
//
//   flutter test test/goals_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:astuto/goals/goal_progress.dart';
import 'package:astuto/explore/blocks/core/learn_block.dart' show courseShelf;
import 'package:astuto/explore/blocks/core/paths_block.dart' show CardPath;
import 'package:astuto/goals/goal_run.dart';
import 'package:astuto/goals/goals.dart';
import 'package:astuto/goals/goals_screens.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/paywall_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/pill_card_stack.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'explore/core_harness.dart';

Map<String, Object?> _document() =>
    jsonDecode(File('remote/goals.json').readAsStringSync())
        as Map<String, Object?>;

void _adopt(Object? goals) {
  Remote.baseline = RemoteConfig(
    hash: 'goals',
    schema: kRemoteSchema,
    parts: {
      // The courses of cards stand on the shelf only where it says so.
      'app': {
        'tunables': {'courses.decks': 1},
      },
      'goals': goals,
    },
  );
  Remote.reset();
}

Future<void> _wait(WidgetTester tester) async {
  for (int i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(loadFonts);
  setUp(() {
    _adopt(_document());
    GoalProgress.instance.resetForTests();
  });
  tearDown(() => _adopt(null));

  GoalPath goal(String id) => kGoals.firstWhere((g) => g.id == id);

  test('the document\'s own courses are read whole, each with its picture', () {
    final List<Object?> said = _document()['goals']! as List<Object?>;
    expect(kGoals.length, said.length);
    for (final GoalPath g in kGoals) {
      expect(g.steps, hasLength(3), reason: g.id);
      expect(g.art, isNotNull, reason: g.id);
      for (final GoalStep s in g.steps) {
        expect(s.cards, hasLength(3), reason: g.id);
        expect(s.prove.length, greaterThanOrEqualTo(2), reason: g.id);
      }
    }
    expect({for (final g in kGoals) g.color}, hasLength(kGoals.length));
  });

  test('a course this build cannot show whole is left out', () {
    for (final (String key, Object bad) in <(String, Object)>[
      ('cards', ['no-such-card']),
      ('later', {'q': 'x'}),
      ('prove', <Object>[]),
    ]) {
      final Map<String, Object?> doc = _document();
      (((doc['goals']! as List).first as Map)['steps'] as List).first[key] =
          bad;
      _adopt(doc);
      expect(kGoals.map((g) => g.id), isNot(contains('prices')), reason: key);
    }
    _adopt({'goals': 'nonsense'});
    expect(kGoals, isEmpty);
  });

  test('the first course is free whole, the next asks for Astute+', () async {
    final AppState app = await readyApp();
    expect(goalOpen(app, goal('prices')), isTrue);
    GoalProgress.instance.resetForTests(const {
      'another': GoalStand(first: [0, 0, 0]),
      'prices': GoalStand(first: [0, 0, 0]),
    });
    expect(goalOpen(app, goal('prices')), isFalse);
    GoalProgress.instance.resetForTests(const {
      'prices': GoalStand(first: [0, 0, 0]),
    });
    expect(goalOpen(app, goal('prices')), isTrue);
  });

  test('one shelf: with a goal first, then the best themes; the page of all '
      'has every theme, each once', () async {
    final AppState app = await readyApp();
    final List<Object> shelf = courseShelf(app);
    expect(shelf.first, goal('prices'));
    final Set<String> best = kBestThemes.toSet();
    final Iterable<CardPath> themes = shelf.whereType<CardPath>();
    expect(themes, hasLength(best.length));
    expect(themes.map((t) => t.genre.id).toSet(), best);
    final List<Object> every = courseShelf(app, every: true);
    expect(every.toSet(), hasLength(every.length));
    expect(every.length, greaterThan(shelf.length));
    expect(
      every
          .whereType<CardPath>()
          .take(best.length)
          .map((t) => t.genre.id)
          .toSet(),
      best,
    );
  });

  Future<AppState> open(WidgetTester tester, String id) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final AppState app = await readyApp();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        home: GoalScreen(app: app, goal: goal(id)),
      ),
    );
    await _wait(tester);
    return app;
  }

  Future<void> throwCard(WidgetTester tester) async {
    final Rect r = tester.getRect(find.byType(PillCardStack));
    await tester.flingFrom(
      Offset(r.center.dx, r.top + 90),
      const Offset(-320, 0),
      900,
    );
    await _wait(tester);
  }

  Future<void> tap(WidgetTester tester, String key) async {
    final Finder f = find.byKey(ValueKey(key));
    await tester.ensureVisible(f);
    await tester.tap(f);
    await _wait(tester);
  }

  /// Answers [ask], right or not, and goes on where it is judged.
  Future<void> answer(
    WidgetTester tester,
    GoalAsk ask, {
    bool right = true,
    bool judged = true,
  }) async {
    await tap(
      tester,
      'ask-${right ? ask.answer : (ask.answer + 1) % ask.options.length}',
    );
    if (!judged) return;
    expect(find.byKey(const ValueKey('ask-why')), findsOneWidget);
    await tap(tester, 'goal-next');
  }

  Future<void> step(WidgetTester tester, GoalStep s) async {
    await tap(tester, 'goal-go');
    // The answer given before starting, now judged.
    expect(find.text('Your first answer'), findsOneWidget);
    await tap(tester, 'goal-next');
    for (int i = 0; i < s.cards.length; i++) {
      await throwCard(tester);
    }
    expect(find.byType(GoalRulePage), findsOneWidget);
    await tap(tester, 'goal-next');
    await answer(tester, s.practice);
  }

  testWidgets('walked whole: what was missed is gone over again and asked in '
      'another case, then once more a week later', (tester) async {
    await open(tester, 'prices');
    final GoalPath g = goal('prices');
    GoalStand stand() => GoalProgress.instance.of('prices');

    await tap(tester, 'goal-go');
    for (final (int i, GoalStep s) in g.steps.indexed) {
      await answer(tester, s.open, right: i == 0, judged: false);
    }
    expect(firstRight(g), {0});
    expect(find.text('1 of 3'), findsOneWidget);

    for (final GoalStep s in g.steps) {
      await step(tester, s);
    }
    expect(stand().steps, {0, 1, 2});

    await tap(tester, 'goal-go');
    for (final (int i, GoalStep s) in g.steps.indexed) {
      await answer(tester, s.prove.first, right: i != 1);
    }
    expect(find.byType(GoalDoneScreen), findsOneWidget);
    expect(find.text('Not there yet.'), findsOneWidget);
    expect(stand().reached, isFalse);
    expect(stand().steps, {0, 2});
    await tap(tester, 'goal-done-go');

    await step(tester, g.steps[1]);
    await tap(tester, 'goal-go');
    await answer(tester, g.steps[1].prove[1]);
    expect(find.text('You see through prices now.'), findsOneWidget);
    expect(stand().reached, isTrue);

    expect(laterOn(g)!.isAfter(DateTime.now()), isTrue);
    GoalProgress.instance.resetForTests({
      'prices': stand().copyWith(
        provedOn: DateTime.now().subtract(const Duration(days: 8)),
      ),
    });
    await tester.pumpWidget(const SizedBox());
    await open(tester, 'prices');
    await tap(tester, 'goal-go');
    for (final GoalStep s in g.steps) {
      await answer(tester, s.later);
    }
    expect(find.text('It stayed with you.'), findsOneWidget);
    expect(laterOn(g), isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('left half way, the questions count for nothing', (tester) async {
    await open(tester, 'prices');
    await tap(tester, 'goal-go');
    await answer(tester, goal('prices').steps.first.open, judged: false);
    await tap(tester, 'goal-close');
    expect(GoalProgress.instance.of('prices').begun, isFalse);
  });

  testWidgets('a second course stops at the plans after its questions', (
    tester,
  ) async {
    GoalProgress.instance.resetForTests(const {
      'another': GoalStand(first: [0, 0, 0]),
      'prices': GoalStand(first: [0, 0, 0]),
    });
    await open(tester, 'prices');
    await tap(tester, 'goal-go');
    expect(find.byType(PaywallScreen), findsOneWidget);
  });

  test('kept on the phone, and read back', () {
    final GoalStand s = GoalStand(
      first: const [1, 0, 2],
      steps: const {0, 1},
      proven: const {0},
      tries: 2,
      provedOn: DateTime(2026, 12, 23),
      kept: const {1},
    );
    final GoalStand back = GoalStand.fromJson(
      jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>,
    );
    expect(back.toJson(), s.toJson());
  });
}
