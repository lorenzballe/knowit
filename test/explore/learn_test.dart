// Learn: one section, three formats, each with how long it takes.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/courses/theme_course.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/explore/blocks/core/paths_block.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/screens/card_path_screen.dart';
import 'package:astuto/state/app_state.dart';

import 'core_harness.dart';

void main() {
  testWidgets('Learn shows mini-courses, courses and books, each with its '
      'time, and mini-courses carry their level', (tester) async {
    final AppState app = await readyApp();
    await pumpSections(tester, CoreHost(app), [
      ExploreSection.fromJson({'id': 'learn', 'block': 'learn'}),
    ]);
    expect(tester.takeException(), isNull);
    expect(find.text('Learn'), findsOneWidget);
    expect(find.text('Mini-courses'), findsOneWidget);
    expect(find.text('Courses'), findsOneWidget);
    expect(find.text('10 cards · ~10 min'), findsWidgets);
    expect(find.textContaining('Level '), findsWidgets);
    expect(find.byKey(const ValueKey('learn-courses')), findsOneWidget);
  });

  test('every theme mapped to a course names a real course and theme', () {
    for (final String genre in kThemeCourse.keys) {
      expect(courseForTheme(genre), isNotNull, reason: genre);
    }
  });

  testWidgets('a mini-course whose theme has a course ends on "Continue '
      'with the course"', (tester) async {
    final AppState app = await readyApp();
    final CardPath path = pathsOf(
      PillBank.live,
      today: DateTime(2026, 11, 16),
      limit: 400,
    ).firstWhere((p) => courseForTheme(p.genre.id) != null);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        home: CardPathScreen(app: app, path: path),
      ),
    );
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('CONTINUE WITH THE COURSE'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('CONTINUE WITH THE COURSE'), findsOneWidget);
  });
}
