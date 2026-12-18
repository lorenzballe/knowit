// Photographs the retention designs as the app wires them
// (lib/retention/retention_live.dart): the level on the card being read,
// the day's end, answering better, the week, and Journey's two chapters.
// On a 402 by 874 phone, at night and on paper.
//
//   SHOTS=/some/folder LANG_SHOT=it flutter test tool/retention_wired_shots.dart --update-goldens
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart' show dateKey;
import 'package:astuto/data/topics.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/retention/retention_live.dart';
import 'package:astuto/screens/journey_screen.dart';
import 'package:astuto/screens/today_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';

import '../test/explore/core_harness.dart';

final String _out = Platform.environment['SHOTS'] ?? 'shots/retention-wired';
final Locale _locale = Locale(Platform.environment['LANG_SHOT'] ?? 'it');
final DateTime _now = DateTime(2026, 12, 17, 21, 10); // a Thursday
DateTime _clock() => _now;

String _d(int ago) => dateKey(DateTime(_now.year, _now.month, _now.day - ago));

Map<String, Object> _prefs() {
  final List<String> history = [
    for (final p in PillBank.cards.where((p) => p.topic == kTopics['history']!.name).take(60)) p.id,
  ];
  final List<String> science = [
    for (final p in PillBank.cards.where((p) => p.topic == kTopics['science']!.name).take(30)) p.id,
  ];
  final List<String> space = [
    for (final p in PillBank.cards.where((p) => p.topic == kTopics['space']!.name).take(14)) p.id,
  ];
  // Eight days of answers, history getting better: 4 of 8 at first, 7 of 8
  // lately.
  final List<Map<String, Object?>> js = [];
  const List<int> rightOf = [4, 4, 5, 5, 6, 6, 7, 7];
  for (int day = 0; day < 8; day++) {
    for (int i = 0; i < 8; i++) {
      js.add({'c': null, 'k': i < rightOf[day], 'p': history[(day * 7 + i) % 60], 'd': _d(7 - day)});
    }
  }
  return {
    'knowit.seenIds': [...history.take(40), ...science.take(18), ...space.take(8)],
    'knowit.judgements': jsonEncode(js),
    'knowit.completedDates': [_d(10), _d(9), _d(8), _d(7), _d(3), _d(2), _d(1)],
    'knowit.jollyDays': [_d(5)],
    'knowit.jollies': 1,
    'knowit.streak': 3,
    'knowit.lastCompletionDate': _d(1),
  };
}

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

  Future<void> take(WidgetTester tester, String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('$_out/$name.png'),
  );

  for (final bool dark in [true, false]) {
    final String tag = dark ? 'dark' : 'light';
    testWidgets('wired $tag', (tester) async {
      phone(tester);
      final AppState state = await readyApp(_prefs(), _clock);

      await tester.pumpWidget(app(Scaffold(body: SafeArea(child: TodayScreen(app: state))), dark));
      await settle(tester);
      await take(tester, '1-card-level-$tag');

      // The day read.
      state.todayIndex = state.todaysDeck.length;
      state.seenIds.addAll(state.todaysDeck.map((p) => p.id));
      for (final (String k, Widget w) in [
        ('2-day-end', DayEndScreen(app: state)),
        ('3-improving', ImprovingScreen(app: state, data: improvementOf(state)!)),
        ('4-week-goal', WeekGoalScreen(app: state)),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(app(w, dark));
        await settle(tester);
        await take(tester, '$k-$tag');
      }

      for (final bool plus in [false, true]) {
        final AppState who = plus ? await readyApp({..._prefs(), 'knowit.plus': true}, _clock) : state;
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(app(JourneyScreen(app: who, onBack: () {}), dark));
        await settle(tester);
        await tester.dragUntilVisible(
          find.byKey(const ValueKey('journey-week-goal')),
          find.byType(Scrollable).first,
          const Offset(0, -300),
        );
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -120));
        await settle(tester);
        await take(tester, '5-journey${plus ? '-plus' : ''}-$tag');
      }
    });
  }
}
