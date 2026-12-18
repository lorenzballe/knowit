import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/explore/blocks/core/subject_levels_block.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/retention/levels_live.dart';

import '../explore/core_harness.dart';

void main() {
  List<String> ids(String key, int n) => [
    for (final p in PillBank.cards.where((p) => p.topic == kTopics[key]!.name).take(n)) p.id,
  ];

  test('the first look only remembers; a level crossed after it is found once', () async {
    final app = await readyApp();
    app.seenIds.addAll(ids('history', 3)); // level 2
    expect(await SeenLevels.crossed(app), isNull);
    app.seenIds.addAll(ids('history', 12)); // 12 points: level 3
    final SubjectLevel? s = await SeenLevels.crossed(app);
    expect(s?.key, 'history');
    expect(s?.level, 3);
    await SeenLevels.mark(s!);
    expect(await SeenLevels.crossed(app), isNull);
  });

  testWidgets('holding a subject opens its path; its button narrows Explore', (tester) async {
    final app = await readyApp();
    app.seenIds.addAll(ids('history', 12));
    final host = CoreHost(app);
    await pumpSections(tester, host, [
      ExploreSection.fromJson({'id': 'subject-levels', 'block': 'subject-levels'}),
    ]);
    await tester.longPress(find.byKey(const ValueKey('subject-level-history-3')));
    await tester.pumpAndSettle();
    expect(find.byType(SubjectPathScreen), findsOneWidget);
    expect(find.text('Level 3'), findsWidgets);
    await tester.tap(find.text('Read History'));
    await tester.pumpAndSettle();
    expect(host.subjects, ['History']);
  });
}
