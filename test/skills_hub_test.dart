import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/learn_for.dart';
import 'package:astuto/data/skills.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/remote/remote_books.dart';
import 'package:astuto/remote/remote_screens.dart';
import 'package:astuto/screens/skills_hub_screen.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/skills_sheet.dart';
import 'package:astuto/widgets/training.dart';

import 'explore/core_harness.dart';

void main() {
  tearDown(Remote.reset);

  void adopt(Map<String, Object?> books) => Remote.adopt(
    RemoteConfig.parse(
      jsonEncode({
        'schema': 1,
        'hash': 'skills-books',
        'app': null,
        'strings': <String, Object?>{},
        'explore': null,
        'looks': null,
        'books': books,
      }),
    ),
  );

  test('the books chosen for a skill come from the server, else the build', () {
    expect(skillBookIds(Skill.money), kSkillBooks[Skill.money]);
    adopt({
      'skills': {
        'money': ['the-little-book-of-common-sense-investing', 'zero-to-one'],
      },
    });
    expect(RemoteBooks.forSkill('money'), [
      'the-little-book-of-common-sense-investing',
      'zero-to-one',
    ]);
    expect(
      skillBookIds(Skill.money).first,
      'the-little-book-of-common-sense-investing',
    );
    expect(skillBookIds(Skill.focus), kSkillBooks[Skill.focus]);
  });

  testWidgets('Your journey\'s other skills open the one list, where a tap '
      'picks; a skill\'s page has its books', (tester) async {
    tester.view.physicalSize = const Size(402, 874) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final app = await tester.runAsync(
      () => readyApp({
        'knowit.skills': ['decisions'],
      }),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.light),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => openSkills(context, app!, from: 'journey others'),
            child: const Text('go'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.byType(SkillsSheet), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('profile-skills-money')));
    await tester.pumpAndSettle();
    expect(app!.skills, contains('money'));
    await tester.tap(find.byKey(const ValueKey('profile-skills-money')));
    await tester.pumpAndSettle();
    expect(app.skills, isNot(contains('money')));
    await tester.tap(find.byKey(const ValueKey('profile-skills-done')));
    await tester.pumpAndSettle();
    expect(find.byType(SkillsSheet), findsNothing);

    SkillScreen.open(
      tester.element(find.text('go')),
      app,
      Skill.money,
      from: 'test',
    );
    await tester.pumpAndSettle();
    // What to do today stands at the top, then the moves, a book, all the
    // cards last.
    // From anywhere but Your journey, the library: no score on it.
    expect(find.byKey(const ValueKey('skill-steps')), findsNothing);
    expect(find.byKey(const ValueKey('skill-train')), findsNothing);
    expect(find.textContaining('0 of 5'), findsNothing);
    final Finder page = find
        .descendant(
          of: find.byType(SkillScreen),
          matching: find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          ),
        )
        .first;
    for (final String key in [
      'skill-book-the-psychology-of-money',
      'skill-cards',
    ]) {
      await tester.scrollUntilVisible(
        find.byKey(ValueKey(key)),
        200,
        scrollable: page,
      );
    }
    // Your journey is Astute+'s: locked on the free plan, open with it.
    final Finder door = find.byKey(const ValueKey('skill-record'));
    Finder on(IconData icon) =>
        find.descendant(of: door, matching: find.byIcon(icon));
    await tester.scrollUntilVisible(door, 200, scrollable: page);
    expect(on(Icons.lock_rounded), findsOneWidget);
    await tester.runAsync(() => app.applyEntitlement(true));
    await tester.pumpAndSettle();
    expect(on(Icons.lock_rounded), findsNothing);
    await tester.ensureVisible(door);
    await tester.pumpAndSettle();
    await tester.tap(door);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('skill-steps')), findsOneWidget);
    Navigator.of(tester.element(find.byType(SkillScreen).last)).pop();
    await tester.pumpAndSettle();
    // From Your journey, the record, with the library a tap away.
    SkillScreen.open(
      tester.element(find.byType(SkillScreen)),
      app,
      Skill.money,
      from: 'journey',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('skill-steps')), findsOneWidget);
    expect(find.byKey(const ValueKey('skill-train')), findsNothing);
    expect(find.byKey(const ValueKey('skill-library')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the first run asks for the skills last: Skip while none is '
      'picked, then the button goes on', (tester) async {
    expect(
      OnboardingRemote.next('loves', lovesOn: true, skillsOn: true),
      'skills',
    );
    expect(
      OnboardingRemote.next('skills', lovesOn: true, skillsOn: true),
      isNull,
    );
    tester.view.physicalSize = const Size(402, 874) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final app = await tester.runAsync(() => readyApp({}));
    int on = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.light),
        home: SkillsSheet.firstRun(app: app!, onDone: () => on++),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('Skip'));
    expect(on, 1);
    await tester.tap(find.byKey(const ValueKey('profile-skills-critical')));
    await tester.pump(const Duration(seconds: 2));
    expect(app.skills, ['critical']);
    await tester.tap(find.text('Start reading'));
    expect(on, 2);
    expect(tester.takeException(), isNull);
  });
}
