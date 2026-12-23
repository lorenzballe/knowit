// Paths with a goal (lib/goals/): the document's own six are read whole; a
// path walked from the questions before to the before and after; what the
// free plan opens; and a second try asks other questions.
//
//   flutter test test/goals_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/goals/goal_progress.dart';
import 'package:astuto/goals/goals.dart';
import 'package:astuto/goals/goals_screens.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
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
    parts: {'goals': goals},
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

  test('the document\'s own paths are read whole, each with its picture', () {
    final List<Object?> said = _document()['goals']! as List<Object?>;
    expect(kGoals.length, said.length);
    for (final GoalPath g in kGoals) {
      expect(g.before.length, greaterThanOrEqualTo(3), reason: g.id);
      expect(g.after.length, greaterThanOrEqualTo(3), reason: g.id);
      expect(g.steps, hasLength(3), reason: g.id);
      expect(g.art, isNotNull, reason: g.id);
    }
    expect({for (final g in kGoals) g.color}, hasLength(kGoals.length));
  });

  test('a path this build cannot show is left out, the others stand', () {
    final Map<String, Object?> doc = _document();
    ((doc['goals']! as List).first as Map)['before'] = ['no-such-card'];
    _adopt(doc);
    expect(kGoals.map((g) => g.id), isNot(contains('prices')));
    expect(kGoals, isNotEmpty);
    _adopt({'goals': 'nonsense'});
    expect(kGoals, isEmpty);
  });

  test('reached: every new question right, or more than before', () {
    GoalStand s(int b, int a) =>
        GoalStand(before: b, beforeOf: 3, after: a, afterOf: 3);
    expect(s(1, 2).reached, isTrue);
    expect(s(3, 3).reached, isTrue);
    expect(s(2, 2).reached, isFalse);
    expect(s(2, 1).reached, isFalse);
  });

  test('the first path is free whole, the next asks for Astute+; a second '
      'try asks the questions not met', () async {
    final AppState app = await readyApp();
    expect(goalOpen(app, goal('sky')), isTrue);
    await GoalProgress.instance.put(
      'prices',
      const GoalStand(before: 1, beforeOf: 3),
    );
    expect(goalOpen(app, goal('prices')), isTrue);
    expect(goalOpen(app, goal('sky')), isFalse);
    final GoalPath g = goal('prices');
    final List<Pill> first = asksFrom(g.after, const GoalStand(), app);
    final List<Pill> again = asksFrom(
      g.after,
      GoalStand(met: {for (final Pill p in first) p.id}),
      app,
    );
    expect(first, hasLength(3));
    expect(again.take(2).toSet().intersection(first.toSet()), isEmpty);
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

  Future<void> answer(WidgetTester tester, Pill p, {required bool right}) async {
    final PickOne c = p.challenge as PickOne;
    final int at = right ? c.correct : (c.correct + 1) % c.options.length;
    await tester.tap(find.text(c.options[at]).last);
    await _wait(tester);
    if (find.text('80%').evaluate().isNotEmpty) {
      await tester.tap(find.text('80%').last);
      await _wait(tester);
    }
    await throwCard(tester);
  }

  testWidgets('walked whole: one right before, three steps, three right '
      'after, and the page that shows both', (tester) async {
    final AppState app = await open(tester, 'prices');
    final GoalPath g = goal('prices');
    Future<void> go() async {
      await tester.tap(find.byKey(const ValueKey('goal-go')));
      await _wait(tester);
    }

    await go();
    final List<Pill> before = g.before.take(3).toList();
    for (final (int i, Pill p) in before.indexed) {
      await answer(tester, p, right: i == 0);
    }
    expect(GoalProgress.instance.of('prices').before, 1);
    expect(find.text('1 of 3'), findsOneWidget);
    expect(app.answerFor(before.first.id), isNotNull);

    for (int s = 0; s < 3; s++) {
      await go();
      for (int i = 0; i < g.steps[s].cards.length; i++) {
        await throwCard(tester);
      }
      expect(GoalProgress.instance.of('prices').steps, contains(s));
    }

    await go();
    for (final Pill p in g.after.take(3)) {
      await answer(tester, p, right: true);
    }
    expect(find.byType(GoalDoneScreen), findsOneWidget);
    expect(find.text('You see through prices now.'), findsOneWidget);
    expect(find.text('1 of 3'), findsOneWidget);
    expect(find.text('3 of 3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('left half way, the questions count for nothing', (tester) async {
    await open(tester, 'prices');
    await tester.tap(find.byKey(const ValueKey('goal-go')));
    await _wait(tester);
    await answer(tester, goal('prices').before.first, right: true);
    await tester.binding.handlePopRoute();
    await _wait(tester);
    expect(GoalProgress.instance.of('prices').begun, isFalse);
  });

  testWidgets('a second path stops at the plans after its questions', (
    tester,
  ) async {
    GoalProgress.instance.resetForTests(const {
      'prices': GoalStand(before: 1, beforeOf: 3),
      'sky': GoalStand(before: 1, beforeOf: 3),
    });
    await open(tester, 'sky');
    expect(find.text('Unlock every path'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('goal-go')));
    await _wait(tester);
    expect(find.byType(PaywallScreen), findsOneWidget);
  });

  test('kept on the phone, and read back', () async {
    await readyApp();
    const GoalStand s = GoalStand(
      before: 1,
      beforeOf: 3,
      steps: {0, 1},
      met: {'a'},
    );
    final GoalStand back = GoalStand.fromJson(
      jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>,
    );
    expect(back.before, 1);
    expect(back.steps, {0, 1});
    expect(back.met, {'a'});
    expect(PillBank.live, isNotEmpty);
  });
}
