// The courses with a goal, photographed: every one, one at its start and
// under way, the pages it is walked on, and its marks.
//
//   flutter test tool/goals_shots.dart --update-goldens
import 'dart:convert';
import 'dart:io';

import 'package:astuto/goals/goal_progress.dart';
import 'package:astuto/data/genres.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/explore/blocks/core/learn_block.dart';
import 'package:astuto/explore/blocks/core/paths_block.dart';
import 'package:astuto/goals/goal_run.dart';
import 'package:astuto/goals/goals.dart';
import 'package:astuto/goals/goals_screens.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/card_path_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/explore/core_harness.dart';

void main() {
  setUpAll(() async {
    await loadFonts();
    Remote.baseline = RemoteConfig(
      hash: 'goals',
      schema: kRemoteSchema,
      parts: {
        'goals': jsonDecode(File('remote/goals.json').readAsStringSync()),
      },
    );
    Remote.reset();
  });

  const GoalStand half = GoalStand(first: [1, 0, 0], steps: {0});
  final GoalStand won = GoalStand(
    first: const [1, 0, 0],
    steps: const {0, 1, 2},
    proven: const {0, 1, 2},
    tries: 2,
    provedOn: DateTime.now(),
  );
  const GoalStand missed = GoalStand(
    first: [1, 0, 0],
    steps: {0, 2},
    proven: {0, 2},
    tries: 1,
  );
  final GoalStand kept = won.copyWith(kept: const {0, 1, 2});
  GoalStep step(int i) => _goal('prices').steps[i];
  void none() {}

  final Map<String, (Map<String, GoalStand>, String, Widget Function(AppState))>
  shots = {
    'all': ({'prices': half}, 'en', (app) => MiniCoursesScreen(app: app)),
    'start': ({}, 'en', (app) => _page(app, 'prices')),
    'first': (
      {},
      'en',
      (app) => GoalAskPage(
        goal: _goal('prices'),
        ask: step(1).open,
        at: 1,
        of: 3,
        onDone: (_) {},
      ),
    ),
    'answered': (
      {'prices': half},
      'en',
      (app) => GoalAskPage(
        goal: _goal('prices'),
        ask: step(1).open,
        given: 0,
        onDone: (_) {},
      ),
    ),
    'rule': (
      {'prices': half},
      'en',
      (app) => GoalRulePage(goal: _goal('prices'), step: 1, onNext: none),
    ),
    'rule-1': (
      {'prices': half},
      'en',
      (app) => GoalRulePage(goal: _goal('prices'), step: 0, onNext: none),
    ),
    'rule-3': (
      {'prices': half},
      'en',
      (app) => GoalRulePage(goal: _goal('prices'), step: 2, onNext: none),
    ),
    'half': ({'prices': half}, 'en', (app) => _page(app, 'prices')),
    'whole': ({'prices': won}, 'en', (app) => _page(app, 'prices')),
    'done': ({'prices': won}, 'en', (app) => _done('prices')),
    'not-yet': ({'prices': missed}, 'en', (app) => _done('prices')),
    'kept': ({'prices': kept}, 'en', (app) => _done('prices')),
    'theme': ({}, 'en', (app) => _theme(app, 0)),
    'theme-half': ({}, 'en', (app) => _theme(app, 3)),
    'half-small': ({'prices': half}, 'de', (app) => _page(app, 'prices')),
    'kept-small': ({'prices': kept}, 'it', (app) => _done('prices')),
    'rule-small': (
      {'prices': half},
      'en',
      (app) => GoalRulePage(goal: _goal('prices'), step: 2, onNext: none),
    ),
    'answered-small': (
      {'prices': half},
      'en',
      (app) => GoalAskPage(
        goal: _goal('prices'),
        ask: step(1).open,
        given: 0,
        onDone: (_) {},
      ),
    ),
  };

  for (final e in shots.entries) {
    testWidgets(e.key, (tester) async {
      final bool small = e.key.endsWith('small');
      final Size size = small
          ? const Size(320, 700)
          : e.key.endsWith('long')
          ? const Size(390, 1040)
          : const Size(390, 844);
      tester.view.physicalSize = size * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final AppState app = await readyApp();
      GoalProgress.instance.resetForTests(e.value.$1);
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(e.value.$2),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(Brightness.dark),
          debugShowCheckedModeBanner: false,
          home: MediaQuery(
            data: MediaQueryData(
              size: size,
              padding: small
                  ? const EdgeInsets.only(top: 20)
                  : const EdgeInsets.only(top: 59, bottom: 34),
            ),
            child: e.value.$3(app),
          ),
        ),
      );
      for (int i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('shots/goals/${e.key}.png'),
      );
    });
  }
}

Widget _theme(AppState app, int read) {
  final CardPath path = partsOf(
    kGenres['history']!.firstWhere(
      (g) => g.id == 'history.decisions_that_changed_history',
    ),
    'history',
    PillBank.live,
  ).first;
  app.seenIds.addAll(path.cards.take(read).map((p) => p.id));
  return CardPathScreen(app: app, path: path);
}

GoalPath _goal(String id) => kGoals.firstWhere((g) => g.id == id);
Widget _page(AppState app, String id) => GoalScreen(app: app, goal: _goal(id));
Widget _done(String id) => GoalDoneScreen(goal: _goal(id));
