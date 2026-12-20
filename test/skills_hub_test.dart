import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/learn_for.dart';
import 'package:astuto/data/skills.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/remote/remote_books.dart';
import 'package:astuto/screens/skills_hub_screen.dart';
import 'package:astuto/screens/skills_screen.dart';
import 'package:astuto/theme.dart';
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

  testWidgets('Your journey\'s other skills open the hub; a tile opens the '
      'skill\'s page with its books; the picker is one tap away', (
    tester,
  ) async {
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
    expect(find.byType(SkillsHubScreen), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('skills-tile-money')));
    await tester.pumpAndSettle();
    expect(find.byType(SkillScreen), findsOneWidget);
    expect(
      find.byKey(const ValueKey('skill-book-the-psychology-of-money')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('skill-train')), findsOneWidget);
    Navigator.of(tester.element(find.byType(SkillScreen))).pop();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('skills-hub-pick')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    // The hub is where one chooses: no other screen, a tile picks.
    await tester.tap(find.byKey(const ValueKey('skills-hub-pick')));
    await tester.pumpAndSettle();
    expect(find.byType(SkillsScreen), findsNothing);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('skills-tile-money')),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('skills-tile-money')));
    await tester.pumpAndSettle();
    expect(find.byType(SkillScreen), findsNothing);
    expect(app!.skills, contains('money'));
    await tester.tap(find.byKey(const ValueKey('skills-tile-money')));
    await tester.pumpAndSettle();
    expect(app.skills, isNot(contains('money')));
    expect(tester.takeException(), isNull);
  });
}
