// The paths with a goal, photographed: Explore's shelf, every path, one
// path at its start, under way and locked, and the two ends.
//
//   flutter test tool/goals_shots.dart --update-goldens
import 'dart:convert';
import 'dart:io';

import 'package:astuto/goals/goal_progress.dart';
import 'package:astuto/goals/goals.dart';
import 'package:astuto/goals/goals_screens.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/widgets/explore/explore_engine.dart';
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

  const GoalStand half = GoalStand(before: 1, beforeOf: 3, steps: {0});
  const GoalStand won = GoalStand(
    before: 1,
    beforeOf: 3,
    after: 3,
    afterOf: 3,
    steps: {0, 1, 2},
  );
  const GoalStand lost = GoalStand(
    before: 2,
    beforeOf: 3,
    after: 2,
    afterOf: 3,
    steps: {0, 1, 2},
  );

  final Map<String, (Map<String, GoalStand>, String, Widget Function(AppState))>
  shots = {
    'explore': (
      {'prices': half},
      'en',
      (app) => Builder(
        builder: (context) {
          final CoreHost host = CoreHost(app, language: 'en');
          return Scaffold(
            body: CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: SizedBox(height: 40)),
                ExploreSliver(
                  host: host,
                  slots: exploreSlots(context, host, [
                    for (final String b in ['goals', 'learn', 'skills'])
                      ExploreSection.fromJson({'id': b, 'block': b}),
                  ], app.remoteContext('en')),
                ),
              ],
            ),
          );
        },
      ),
    ),
    'all': ({'prices': half}, 'en', (app) => GoalsScreen(app: app)),
    'all-long': ({}, 'en', (app) => GoalsScreen(app: app)),
    'start': ({}, 'en', (app) => _page(app, 'prices')),
    'half': ({'prices': half}, 'en', (app) => _page(app, 'prices')),
    'locked': (
      {'prices': half, 'sky': const GoalStand(before: 1, beforeOf: 3)},
      'en',
      (app) => _page(app, 'sky'),
    ),
    'done': ({'prices': won}, 'en', (app) => _done('prices')),
    'not-yet': ({'sky': lost}, 'en', (app) => _done('sky')),
    'half-de': ({'numbers': half}, 'de', (app) => _page(app, 'numbers')),
    'all-small': ({'prices': won}, 'it', (app) => GoalsScreen(app: app)),
    'start-small': ({}, 'it', (app) => _page(app, 'money')),
    'done-small': ({'numbers': won}, 'it', (app) => _done('numbers')),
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

GoalPath _goal(String id) => kGoals.firstWhere((g) => g.id == id);
Widget _page(AppState app, String id) => GoalScreen(app: app, goal: _goal(id));
Widget _done(String id) => GoalDoneScreen(goal: _goal(id));
