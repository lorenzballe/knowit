// Inside your subjects: the themes a subject is made of, on Explore.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/topics.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/screens/card_path_screen.dart';
import 'package:astuto/screens/deck_viewer_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/widgets/explore/card_tiles.dart' show CardTile;
import 'package:astuto/widgets/explore/first_shelves.dart' show ShelfFrame;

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
    // Subjects with themes of a card or two among theirs, and Thinking,
    // whose cards have no theme: the steps of its path take turns.
    for (final String subject in [
      'Technology',
      'History',
      'Weird facts',
      'Thinking',
    ]) {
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
        expect({for (final Pill p in cards) p.topic}, {subject});
        titles.add(tester.widget<ShelfFrame>(find.byType(ShelfFrame)).title);
      }
      expect(titles.length, greaterThan(3), reason: subject);
    }
  });

  testWidgets('every subject has its theme of the day', (tester) async {
    final DateTime on = DateTime(2026, 12, 29, 9);
    final AppState app = await readyApp(const {}, () => on);
    for (final TopicStyle subject in kTopics.values) {
      await pumpSections(tester, CoreHost(app, subject: subject.name), [
        ExploreSection.fromJson({'id': 'theme-day', 'block': 'theme-day'}),
      ]);
      expect(tester.takeException(), isNull, reason: subject.name);
      expect(find.byType(CardTile), findsWidgets, reason: subject.name);
    }
  });

  testWidgets('See all opens the theme, whatever its size', (tester) async {
    // Weird facts has themes of a few cards, too few for a path of ten;
    // Thinking's are the steps of its path.
    final Set<Type> opened = {};
    for (final (String subject, int days) in [
      ('Weird facts', 8),
      ('Thinking', 2),
    ]) {
      for (int day = 0; day < days; day++) {
        final DateTime on = DateTime(2026, 12, 28 + day, 9);
        final AppState app = await readyApp(const {}, () => on);
        await pumpSections(tester, CoreHost(app, subject: subject), [
          ExploreSection.fromJson({'id': 'theme-day', 'block': 'theme-day'}),
        ]);
        await tester.tap(
          find.byWidgetPredicate(
            (w) =>
                w.key is ValueKey &&
                '${(w.key! as ValueKey).value}'.startsWith('theme-day-all-'),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        final bool path = find.byType(CardPathScreen).evaluate().isNotEmpty;
        final bool deck = find.byType(DeckViewerScreen).evaluate().isNotEmpty;
        expect(path || deck, isTrue, reason: '$subject, $on');
        opened.add(path ? CardPathScreen : DeckViewerScreen);
        tester.state<NavigatorState>(find.byType(Navigator).first).pop();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
      }
    }
    expect(opened, {CardPathScreen, DeckViewerScreen});
  });
}
