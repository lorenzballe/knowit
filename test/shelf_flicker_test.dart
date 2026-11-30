import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/daily.dart' show dealDay;
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/l10n/l10n.dart';
import 'package:astuto/screens/today_done_view.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';

/// The shelf's flicker: a card that came to the front, or left it, was
/// built anew, its picture with it, which came up again over the grey.
void main() {
  testWidgets('a card keeps its face as it comes to the front and leaves it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final DateTime now = DateTime.now();
    final List<String> deck = dealDay(
      date: now,
    ).cards.take(kPillsPerDay).map((p) => p.id).toList();
    SharedPreferences.setMockInitialValues({
      'knowit.onboarded': true,
      'knowit.todayDate': dateKey(now),
      'knowit.todayDeckIds': deck,
      'knowit.todayIndex': deck.length,
      'knowit.lastCompletionDate': dateKey(now),
      'knowit.completedDates': [dateKey(now)],
      'knowit.seenIds': deck,
    });
    final AppState app = AppState();
    await app.init();

    final ValueNotifier<int> at = ValueNotifier(0);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        home: Scaffold(
          body: ValueListenableBuilder<int>(
            valueListenable: at,
            builder: (context, k, _) => TodayDoneView(
              app: app,
              at: k,
              onPick: (_) {},
              heading: (line: 'Day 1', aside: null),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    Element second() =>
        find.byKey(ValueKey('shelf-face-${deck[1]}-front')).evaluate().single;
    final Element aside = second();
    at.value = 1;
    await tester.pump(const Duration(milliseconds: 300));
    expect(identical(second(), aside), isTrue, reason: 'to the front');
    at.value = 2;
    await tester.pump(const Duration(milliseconds: 300));
    expect(identical(second(), aside), isTrue, reason: 'and away again');
    expect(tester.takeException(), isNull);
  });
}
