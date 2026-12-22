// Photographs the retention and skills designs in lib/retention/ (not wired
// into the app yet), and the two screens they refine as they are today
// (before): the area page "Utile per" and the onboarding's "Perché vuoi
// imparare?". On a 402 by 874 phone, at night and on paper.
//
//   SHOTS=/some/folder LANG_SHOT=it flutter test tool/retention_shots.dart --update-goldens
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astuto/screens/subject_home_screen.dart';
import 'package:astuto/retention/retention_live.dart';
import 'package:astuto/explore/blocks/core/subject_levels_block.dart';
import 'package:astuto/explore/explore_block.dart';

import 'package:astuto/data/goals.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/explore/blocks/core/subject_levels_block.dart' show SubjectLevelsBlock, subjectLevels;
import 'package:astuto/retention/levels_live.dart';
import 'package:astuto/retention/retention_v2.dart';
import 'package:astuto/retention/retention_v4.dart';
import 'package:astuto/retention/retention_v5.dart';
import 'package:astuto/retention/skill_screens.dart';
import 'package:astuto/retention/skills_v2.dart';
import 'package:astuto/retention/why_refined.dart';
import 'package:astuto/screens/area_screen.dart';
import 'package:astuto/screens/personalize_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';

import '../test/explore/core_harness.dart';

final String _out = Platform.environment['SHOTS'] ?? 'shots/retention';
final Locale _locale = Locale(Platform.environment['LANG_SHOT'] ?? 'it');

void main() {
  setUpAll(loadFonts);

  void phone(WidgetTester tester) {
    final view = tester.view;
    view.physicalSize = const Size(402, 874) * 3;
    view.devicePixelRatio = 3;
    view.padding = const FakeViewPadding(top: 62.0 * 3, bottom: 34.0 * 3);
    view.viewPadding = view.padding;
    addTearDown(view.reset);
  }

  Widget app(Widget home, bool dark) => MaterialApp(
    locale: _locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: buildAstutoTheme(dark ? Brightness.dark : Brightness.light),
    debugShowCheckedModeBanner: false,
    home: home,
  );

  Future<void> settle(WidgetTester tester) async {
    for (int i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  final Map<String, Widget> designs = {
    '01-subject-path': const PathV5(),
    '02-card-level-chip': const CardLevelV2(),
    '03-day-end-levels': const DayEndV5(),
    '04-level-up': const LevelUpV5(),
    '05-improving': const ImprovingV5(),
    '06-weekly-goal': const WeeklyV5(),
    '07-less-hint': const LessHintV2(),
    '08-less-toast': const LessToastV4(),
    '09-less-understood': const UnderstoodV4(),
    '10-weekly-suggestion': const SuggestionV5(),
    '11-skills-hub': const SkillsHubV2(),
    '12-skill-detail': const SkillDetailV2(),
    '14-usefulfor-after': const UsefulForRedesign(),
    '16-why-after': const WhyRefined(picked: -1),
    '17-why-after-picked': const WhyRefined(),
  };

  for (final bool dark in [true, false]) {
    final String tag = dark ? 'dark' : 'light';
    testWidgets('designs $tag', (tester) async {
      phone(tester);
      for (final MapEntry<String, Widget> d in designs.entries) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(app(d.value, dark));
        await settle(tester);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('$_out/${d.key}-$tag.png'),
        );
      }
    });

    testWidgets('before $tag', (tester) async {
      phone(tester);
      final AppState state = await readyApp();
      await tester.pumpWidget(
        app(AreaScreen(app: state, area: Goal.decide), dark),
      );
      await settle(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$_out/13-usefulfor-before-$tag.png'),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        app(PersonalizeScreen(app: state, onDone: () {}), dark),
      );
      await settle(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$_out/15-why-before-$tag.png'),
      );
    });

    testWidgets('wired $tag', (tester) async {
      phone(tester);
      final AppState state = await readyApp();
      for (final p in PillBank.cards.where((p) => p.topic == kTopics['history']!.name).take(40)) {
        state.seenIds.add(p.id);
      }
      final lv = subjectLevels(state).first;
      for (final (String k, Widget w) in [
        ('w1-path', SubjectPathScreen(app: state, subject: 'history', onRead: () {})),
        ('w2-level-up', LevelUpScreen(level: lv)),
        ('w3-subject', SubjectHomeScreen(app: state, topicKey: 'history')),
        ('w4-week', WeekGoalScreen(app: state)),
        ('w5-rows', Scaffold(body: SafeArea(child: Padding(padding: const EdgeInsets.all(20), child: SubjectLevelRows(app: state))))),
        ('w6-rings', Scaffold(body: SafeArea(child: Builder(builder: (context) => const SubjectLevelsBlock().build(context, CoreHost(state), ExploreSection.fromJson({'id': 'subject-levels', 'block': 'subject-levels'}))!)))),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(app(w, dark));
        await settle(tester);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('$_out/$k-$tag.png'));
      }
    });
  }
}
