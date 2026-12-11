import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/card_json.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/explore/daily_rows.dart';
import 'package:astuto/explore/endless_deck.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/screens/deck_viewer_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/explore/card_tiles.dart';
import 'package:astuto/data/video_cards.dart';
import 'package:astuto/widgets/path_door.dart' show pathOfCard;
import 'package:astuto/widgets/pill_card_stack.dart';

/// Explore's decks never end, deal unread first and never repeat until the
/// pool is through; the card is the same size whatever line is under it;
/// only a card where progress matters (a book's idea) wears its tick; and a few rows change with the day.
void main() {
  final List<Pill> bank = [
    for (final Pill p in PillBank.cards)
      if (videoCardOf(p) == null) p,
  ];

  // One of a book's ideas: where progress matters, so it keeps its tick.
  final Pill idea = cardFromJson({
    ...cardToJson(bank[5]),
    'book': {
      'id': 'a-book',
      'title': 'A Book',
      'author': 'An Author',
      'year': 2001,
      'part': 1,
    },
  });

  group('EndlessDeal', () {
    test('never runs out, no repeat until the pool is through', () {
      final List<Pill> pool = bank.take(40).toList();
      final List<Pill> row = pool.take(5).toList();
      final deal = EndlessDeal(shelf: row, done: (_) => false, bank: pool);
      final List<String> first = [for (final Pill p in deal.next(35)) p.id];
      expect(first.toSet().length, 35, reason: 'no repeats in a round');
      expect(first.toSet().intersection(row.map((p) => p.id).toSet()), isEmpty);
      // Past the pool: still dealing, many rounds over.
      for (var i = 0; i < 50; i++) {
        expect(deal.next(7), hasLength(7));
      }
    });

    test('a new round does not open with a card just read', () {
      final List<Pill> pool = bank.take(30).toList();
      final deal = EndlessDeal(shelf: const [], done: (_) => false, bank: pool);
      final List<String> round = [for (final p in deal.next(30)) p.id];
      final List<String> next = [for (final p in deal.next(5)) p.id];
      expect(next.toSet().intersection(round.skip(18).toSet()), isEmpty);
    });

    test('same subject first, unread before read, oldest read first', () {
      final Pill seed = bank.first;
      final List<Pill> same = [
        for (final p in bank)
          if (p.topic == seed.topic && p.genre == seed.genre && p != seed) p,
      ];
      expect(same.length, greaterThan(3));
      final Set<String> done = {same[0].id, same[1].id};
      final deal = EndlessDeal(
        shelf: [seed],
        done: (p) => done.contains(p.id),
        lastSeen: (p) =>
            p.id == same[0].id ? 100 : (p.id == same[1].id ? 5 : null),
        bank: bank,
      );
      final List<Pill> got = deal.next(same.length);
      expect(got.every((p) => p.topic == seed.topic), isTrue);
      final int unread = same.length - 2;
      expect(got.take(unread).any((p) => done.contains(p.id)), isFalse);
      expect(got[unread].id, same[1].id, reason: 'read longest ago first');
      expect(got[unread + 1].id, same[0].id);
    });
  });

  group('the day\'s rows', () {
    test('change from one day to the next, the same all day', () {
      final DateTime a = DateTime(2026, 12, 11, 8);
      final DateTime b = DateTime(2026, 12, 12, 8);
      expect(dailyBlocks(a), dailyBlocks(DateTime(2026, 12, 11, 23)));
      expect(dailyBlocks(a), isNotEmpty);
      expect(
        dailyBlocks(a).toSet().intersection(dailyBlocks(b).toSet()),
        isEmpty,
      );
    });

    test('never twice, and the area of the day for a reader with none', () {
      const sections = [
        ExploreSection(id: 'cover', block: 'cover'),
        ExploreSection(id: 'u', block: 'unmask'),
        ExploreSection(id: 'feed', block: 'feed'),
      ];
      final out = withDailyRows(
        sections,
        DateTime(2026, 12, 11),
        goalPicked: false,
      );
      final blocks = [for (final s in out) s.block];
      expect(blocks.where((b) => b == 'unmask'), hasLength(1));
      expect(blocks, contains('goal'));
      expect(blocks.last, 'feed');
      expect({for (final s in out) s.id}, hasLength(out.length));
    });
  });

  group('deck viewer', () {
    Future<AppState> app0(Set<String> seen) async {
      SharedPreferences.setMockInitialValues({
        'knowit.onboarded': true,
        'knowit.seenIds': seen.toList(),
      });
      final AppState app = AppState();
      await app.init();
      return app;
    }

    Widget host(
      AppState app,
      List<Pill> deck, {
      List<Pill> Function(int)? more,
    }) => MediaQuery(
      data: const MediaQueryData(size: Size(402, 874)),
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        home: DeckViewerScreen(
          app: app,
          deck: deck,
          title: 'Explore',
          source: 'explore',
          countsAsRead: true,
          more: more,
        ),
      ),
    );

    testWidgets('endless: no total, keeps dealing past the row', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final AppState app = await app0(const {});
      final List<Pill> row = bank.take(3).toList();
      final deal = EndlessDeal(shelf: row, done: (_) => false, bank: bank);
      await tester.pumpWidget(host(app, row, more: deal.next));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('1'), findsWidgets);
      expect(find.textContaining('/'), findsNothing);
      expect(find.byKey(const ValueKey('deck-end')), findsNothing);
    });

    testWidgets('the card is one size whatever the line under it', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final AppState app = await app0(const {});
      final Pill inPath = bank.firstWhere((p) => pathOfCard(p) != null);
      final Pill alone = bank.firstWhere((p) => pathOfCard(p) == null);
      final List<Size> sizes = [];
      // A path's door under one; under the others, lines of every length.
      for (final List<Pill> deck in [
        [inPath],
        [alone],
        [alone, inPath, bank[2]],
      ]) {
        await tester.pumpWidget(host(app, deck));
        await tester.pump(const Duration(milliseconds: 400));
        expect(
          tester.getSize(find.byKey(const ValueKey('viewer-foot'))).height,
          DeckViewerScreen.footHeight,
        );
        sizes.add(tester.getSize(find.byType(PillCardStack)));
      }
      expect(sizes.toSet(), hasLength(1));
    });

    testWidgets('an Explore card read before wears no tick', (tester) async {
      final AppState app = await app0({bank[0].id});
      await tester.pumpWidget(host(app, [bank[0], bank[1]]));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(DeckViewerScreen.doneKey), findsNothing);
    });

    testWidgets('a book idea read before wears the tick', (tester) async {
      final AppState app = await app0({idea.id});
      await tester.pumpWidget(host(app, [idea, bank[1]]));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(DeckViewerScreen.doneKey), findsOneWidget);
    });
  });

  Widget tile(Pill p) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: buildAstutoTheme(Brightness.dark),
    home: Center(
      child: SizedBox(
        height: 200,
        child: CardTile(pill: p, size: TileSize.m, read: true),
      ),
    ),
  );

  testWidgets('an ordinary tile read wears no tick and is not dimmed', (
    tester,
  ) async {
    final Pill p = bank.firstWhere((p) => p.book == null);
    await tester.pumpWidget(tile(p));
    expect(find.byKey(ValueKey('explore-read-${p.id}')), findsNothing);
    expect(
      find.descendant(of: find.byType(Quieter), matching: find.byType(Opacity)),
      findsNothing,
    );
  });

  testWidgets('a book idea read wears the badge and is quieter', (
    tester,
  ) async {
    final Pill p = idea;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        home: Center(
          child: SizedBox(
            height: 200,
            child: CardTile(pill: p, size: TileSize.m, read: true),
          ),
        ),
      ),
    );
    expect(find.byKey(ValueKey('explore-read-${p.id}')), findsOneWidget);
    expect(find.byType(Opacity), findsWidgets);
  });
}
