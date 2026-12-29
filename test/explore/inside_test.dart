// Inside your subjects: the themes a subject is made of, on Explore.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/widgets/explore/card_tiles.dart' show CardTile;

import 'core_harness.dart';

void main() {
  testWidgets('the shelf shows themes of the mix, a tile each', (tester) async {
    final AppState app = await readyApp();
    await pumpSections(tester, CoreHost(app), [
      ExploreSection.fromJson({'id': 'inside', 'block': 'inside'}),
    ]);
    expect(find.text('Inside your subjects'), findsNothing);
    await pumpSections(tester, CoreHost(app), [
      ExploreSection.fromJson({
        'id': 'inside',
        'block': 'inside',
        'everywhere': true,
      }),
    ]);
    expect(tester.takeException(), isNull);
    expect(find.text('Inside your subjects'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey &&
            '${(w.key! as ValueKey).value}'.startsWith('inside-'),
      ),
      findsWidgets,
    );
  });

  testWidgets('narrowed to a subject, only its themes', (tester) async {
    final AppState app = await readyApp();
    // The page names the subject as its chip does, `Science`.
    await pumpSections(tester, CoreHost(app, subject: 'Science'), [
      ExploreSection.fromJson({'id': 'inside', 'block': 'inside'}),
    ]);
    expect(tester.takeException(), isNull);
    expect(find.text('Inside your subjects'), findsNothing);
    final Iterable<Element> tiles = find
        .byWidgetPredicate(
          (w) =>
              w.key is ValueKey &&
              '${(w.key! as ValueKey).value}'.startsWith('inside-'),
        )
        .evaluate();
    expect(tiles, isNotEmpty);
    for (final Element e in tiles) {
      expect(
        '${(e.widget.key! as ValueKey).value}',
        startsWith('inside-science.'),
      );
    }
  });

  testWidgets('the theme of the day: one on every subject’s page, every day, '
      'with a row of cards in it, the best of them not read yet first', (
    tester,
  ) async {
    final List<ExploreSection> theme = [
      ExploreSection.fromJson({'id': 'theme-day', 'block': 'theme-day'}),
    ];
    // Subjects with themes of a card or two among theirs.
    for (final String subject in ['Technology', 'History', 'Weird facts']) {
      final Set<String> titles = {};
      for (int day = 0; day < 12; day++) {
        final DateTime on = DateTime(2026, 12, 28 + day, 9);
        final AppState app = await readyApp(const {}, () => on);
        final CoreHost host = CoreHost(app, subject: subject);
        await pumpSections(tester, host, theme, size: const Size(3000, 844));
        expect(tester.takeException(), isNull);
        final List<Pill> cards = [
          for (final CardTile t in tester.widgetList<CardTile>(
            find.byType(CardTile),
          ))
            t.pill,
        ];
        expect(cards.length, greaterThan(2), reason: '$subject, $on');
        final List<int> picks = [for (final Pill p in cards) p.pick];
        expect(
          picks,
          [...picks]..sort((a, b) => b - a),
          reason: '$subject, $on',
        );
        titles.add(cards.first.genre!);
      }
      expect(titles.length, greaterThan(3), reason: subject);
    }
  });
}
