// Explore's top list says what readers kept, so it is real readers' counts
// and nothing else: no crowd made up under them. Until real readers make a
// list worth showing — five cards, three readers each — Astute's own top
// ten stands in its place, in the same frame and the same row, on the same
// numbers and under its own name: ten of the best cards, the same for
// everyone, ten others every Monday, with a month beside the week that is ten
// others again. Once readers make their list, it is the one it always was. A server's Explore from before has its lists dropped,
// and the phone ranks its own counts; loved since the start keeps to the
// same numbers.
//
//   flutter test test/explore/top_list_test.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/card_json.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/explore/blocks/core/feed_block.dart';
import 'package:astuto/explore/blocks/core/shelf_blocks.dart';
import 'package:astuto/explore/blocks/core/shelves.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/served.dart';
import 'package:astuto/sync/tally.dart';
import 'package:astuto/widgets/explore/first_shelves.dart';
import 'package:astuto/widgets/explore/poster_card.dart'
    show PosterCard, drawnFirst;

import 'core_harness.dart';

/// The days a count is filed under, [days] closed days back from now.
String _ago(int days) =>
    tallyDay(DateTime.now().subtract(Duration(days: days)));

/// [n] cards of the bank of [topic] (any when none), from [skip].
List<Pill> _cards(int n, {String? topic, int skip = 0}) => PillBank.cards
    .where((p) => topic == null || p.topic == topic)
    .skip(skip)
    .take(n)
    .toList();

/// Counts as the store holds them, read, and made the app's list.
Future<Tallies> _counted(
  WidgetTester tester,
  Map<String, Map<String, int>> days, {
  Map<String, int> totals = const {},
}) async {
  // The settled days are kept on the phone: a phone to keep them on.
  SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
  final MemoryTallyStore store = MemoryTallyStore(days);
  store.totals.addAll(totals);
  final Tallies tallies = Tallies(storeOverride: store);
  Tallies.useForTest(tallies);
  addTearDown(() => Tallies.useForTest(Tallies()));
  await tester.runAsync(tallies.refresh);
  return tallies;
}

/// Each of [cards] held by [readers], on one closed day.
Map<String, int> _held(List<Pill> cards, int readers) => {
  for (final Pill p in cards) p.id: readers,
};

final Finder _picks = find.byKey(const ValueKey('top-picks'));
final Finder _readers = find.byKey(const ValueKey('top-readers'));

/// Every place drawn with a number on it.
final Finder _numbered = find.byWidgetPredicate(
  (w) => w is TopPlace && w.rank != null,
);

void main() {
  setUpAll(loadFonts);
  setUp(() => Served.useForTest(Served()));

  final List<ExploreSection> top = sectionsOf([
    {'id': 'top', 'block': 'top'},
  ]);

  group('until real readers make a list', () {
    testWidgets('Astute\'s top ten stands in its place, said to be Astute\'s, '
        'on its numbers, with the week and the month', (tester) async {
      await _counted(tester, {});
      final CoreHost host = CoreHost(await readyApp());
      // Wide enough for all ten at once.
      await pumpSections(tester, host, top, size: const Size(2200, 844));

      expect(_picks, findsOneWidget);
      expect(find.text('Astute’s top ten'), findsOneWidget);
      expect(
        find.text('The ten we’d show a friend first. New every Monday.'),
        findsOneWidget,
      );
      expect(_readers, findsNothing);
      expect(find.text('Top of the week'), findsNothing);
      // One to ten, as this week has them, and keyed apart from the list's.
      final List<Pill> ten = drawnFirst(topTenPills(DateTime.now()));
      void stands(List<Pill> cards) => expect(
        [
          for (final TopPlaced p in tester.widgetList<TopPlaced>(
            find.byType(TopPlaced),
          ))
            (p.rank, p.pill.id),
        ],
        [for (final (int i, Pill p) in cards.indexed) (i + 1, p.id)],
      );
      stands(ten);
      // The month's are ten others, still said to be Astute's, and not that
      // Monday changes them.
      expect(find.byType(WindowSwitch), findsOneWidget);
      await tester.tap(find.text('Month'));
      await tester.pump();
      final List<Pill> month = drawnFirst(topTenOfMonth(DateTime.now()));
      stands(month);
      expect(find.text('Astute’s top ten'), findsOneWidget);
      expect(find.text('The ten we’d show a friend first.'), findsOneWidget);
      await tester.tap(find.byKey(ValueKey('picks-${month.first.id}')));
      expect(host.opened, [('top', month.first.id)]);
      host.opened.clear();
      await tester.tap(find.text('Week'));
      await tester.pump();
      stands(ten);
      expect(find.byKey(ValueKey('top-${ten.first.id}')), findsNothing);
      // Nothing read yet: no count.
      expect(find.byKey(const ValueKey('top-ten-read')), findsNothing);

      await tester.tap(find.byKey(ValueKey('picks-${ten.first.id}')));
      expect(host.opened, [('top', ten.first.id)]);
    });

    testWidgets('a card read keeps its place, all ten read say when others '
        'come, and where there is the week alone the ten are counted', (
      tester,
    ) async {
      serverSays(flags: {'explore.topTenMonth': false});
      await _counted(tester, {});
      final List<Pill> ten = drawnFirst(topTenPills(DateTime.now()));
      final AppState app = await readyApp({
        'knowit.seenIds': [ten[2].id],
      });
      await pumpSections(
        tester,
        CoreHost(app),
        top,
        size: const Size(2200, 844),
      );
      expect(find.byType(WindowSwitch), findsNothing);
      expect(find.text('1/10'), findsOneWidget);
      expect(
        tester
            .widgetList<TopPlaced>(find.byType(TopPlaced))
            .map((p) => p.pill.id)
            .toList(),
        [for (final Pill p in ten) p.id],
      );
      final AppState done = await readyApp({
        'knowit.seenIds': [for (final Pill p in ten) p.id],
      });
      await pumpSections(tester, CoreHost(done), top);
      expect(find.text('10/10'), findsOneWidget);
      expect(
        find.text('All ten read. Ten new ones on Monday.'),
        findsOneWidget,
      );
    });

    testWidgets('its switch off, the plain row of picks, with no number', (
      tester,
    ) async {
      final RemoteConfig before = Remote.config;
      addTearDown(() => Remote.adopt(before));
      Remote.adopt(
        RemoteConfig.parse(
          jsonEncode({
            'schema': 1,
            'hash': 'top-ten-off',
            'app': {
              'flags': {'explore.topTen': false},
            },
            'strings': <String, Object?>{},
            'explore': null,
            'looks': null,
          }),
        ),
      );
      await _counted(tester, {});
      final CoreHost host = CoreHost(await readyApp());
      await pumpSections(tester, host, top, size: const Size(390, 844));
      expect(_picks, findsOneWidget);
      expect(find.text('Astute’s picks'), findsOneWidget);
      expect(find.text('Good cards to start with.'), findsOneWidget);
      expect(find.byType(TopPlace), findsWidgets);
      expect(_numbered, findsNothing);
      // The cards that ask the most, round the subjects, the same for
      // everybody this week: pickedPills.
      final List<Pill> picked = pickedPills(
        seed: 'picks:${weekSeed(DateTime.now())}',
        count: 40,
      ).take(10).toList();
      final Finder first = find.byKey(ValueKey('picks-${picked[0].id}'));
      final Finder second = find.byKey(ValueKey('picks-${picked[1].id}'));
      expect(tester.getCenter(first).dx, lessThan(tester.getCenter(second).dx));
      expect(picked.every((p) => !p.isAboutAPlace && p.book == null), isTrue);
    });

    testWidgets('and before the counts are read at all', (tester) async {
      Tallies.useForTest(Tallies());
      final CoreHost host = CoreHost(await readyApp());
      await pumpSections(tester, host, top);
      expect(Tallies.instance.answered, isFalse);
      expect(_picks, findsOneWidget);
      expect(_numbered, findsWidgets);
    });

    testWidgets('a section\'s own name for the readers\' list never stands '
        'over the picks', (tester) async {
      await _counted(tester, {});
      final CoreHost host = CoreHost(await readyApp());
      await pumpSections(
        tester,
        host,
        sectionsOf([
          {
            'id': 'top',
            'block': 'top',
            'title': {'en': 'What everyone is reading'},
            'subtitle': {'en': 'Most loved this week'},
          },
        ]),
      );
      expect(find.text('Astute’s top ten'), findsOneWidget);
      expect(find.text('What everyone is reading'), findsNothing);
      expect(find.text('Most loved this week'), findsNothing);
    });

    testWidgets('four cards, however many readers held them, are not a list, '
        'nor is any number of cards two readers held', (tester) async {
      await _counted(tester, {
        _ago(Tallies.closedAfter): {
          ..._held(_cards(4), 50),
          ..._held(_cards(8, skip: 4), 2),
        },
      });
      final CoreHost host = CoreHost(await readyApp());
      await pumpSections(tester, host, top);
      expect(_picks, findsOneWidget);
      expect(_readers, findsNothing);
    });

    testWidgets('in Italian, plainly Astute\'s', (tester) async {
      await _counted(tester, {});
      final CoreHost host = CoreHost(await readyApp(), language: 'it');
      await pumpSections(tester, host, top, locale: const Locale('it'));
      expect(find.text('La top ten di Astute'), findsOneWidget);
      expect(
        find.text('Le dieci da mostrare a un amico. Nuove ogni lunedì.'),
        findsOneWidget,
      );
    });

    testWidgets('a subject with no list of its own has the ten of that '
        'subject', (tester) async {
      await _counted(tester, {
        _ago(Tallies.closedAfter): _held(_cards(5, topic: 'Space'), 3),
      });
      final CoreHost host = CoreHost(await readyApp(), subject: 'History');
      await pumpSections(tester, host, top);
      expect(_picks, findsOneWidget);
      final List<String> keys = [
        for (final Element e
            in find
                .byWidgetPredicate(
                  (w) =>
                      w.key is ValueKey<String> &&
                      (w.key! as ValueKey<String>).value.startsWith('picks-') &&
                      !(w.key! as ValueKey<String>).value.startsWith(
                        'picks-read',
                      ),
                )
                .evaluate())
          (e.widget.key! as ValueKey<String>).value.substring('picks-'.length),
      ];
      expect(keys, isNotEmpty);
      expect(keys.every((id) => PillBank.byId(id)!.topic == 'History'), isTrue);
      expect(find.byType(WindowSwitch), findsOneWidget);
      // Its page says the subject already: the cards carry its mark alone.
      expect(find.text('HISTORY'), findsNothing);
    });
  });

  testWidgets('a subject with too few of the best for two lists has its week '
      'alone', (tester) async {
    await _counted(tester, {});
    final String few = kTopics.values
        .map((t) => t.name)
        .firstWhere((t) => topTenOfMonth(DateTime.now(), topic: t).isEmpty);
    await pumpSections(tester, CoreHost(await readyApp(), subject: few), top);
    expect(_picks, findsOneWidget);
    expect(find.byType(WindowSwitch), findsNothing);
  });

  group('Astute\'s ten of the month', () {
    test('are ten of the best too, none of the week\'s among them on any day, '
        'and others the next month', () {
      for (final DateTime first in [
        DateTime(2026, 12),
        DateTime(2027),
        DateTime(2027, 2),
      ]) {
        final List<Pill> month = topTenOfMonth(first);
        expect({for (final Pill p in month) p.id}, hasLength(kTopTenCards));
        expect({for (final Pill p in month) p.topic}.length, greaterThan(4));
        for (int day = 0; day < 28; day++) {
          final DateTime on = DateTime(first.year, first.month, 1 + day, 9);
          final Set<String> week = {for (final Pill p in topTenPills(on)) p.id};
          expect(
            topTenOfMonth(on).where((p) => week.contains(p.id)),
            isEmpty,
            reason: '$on',
          );
        }
        final Set<String> now = {for (final Pill p in month) p.id};
        expect(
          topTenOfMonth(DateTime(first.year, first.month + 1))
              .where((p) => now.contains(p.id))
              .length,
          lessThan(kTopTenCards ~/ 2),
          reason: '$first',
        );
      }
    });
  });

  group('Astute\'s ten of the week', () {
    final DateTime monday = DateTime(2026, 12, 28);

    test('are ten different cards, of the best in the bank, of many subjects, '
        'the same all week and for everyone', () {
      final List<Pill> ten = topTenPills(monday);
      expect({for (final Pill p in ten) p.id}, hasLength(kTopTenCards));
      expect(ten.every((p) => p.pick == 2), isTrue);
      expect({for (final Pill p in ten) p.topic}.length, greaterThan(5));
      for (int day = 1; day < 7; day++) {
        expect(
          topTenPills(monday.add(Duration(days: day, hours: 23))),
          ten,
          reason: 'day $day',
        );
      }
    });

    test('are ten others every Monday, until each of the best has had its '
        'turn', () {
      expect(topTenTurns(), isTrue);
      final int best = PillBank.cards.where((p) => p.pick == 2).length;
      final Set<String> seen = {};
      for (int week = 0; week < best ~/ kTopTenCards; week++) {
        final List<Pill> ten = topTenPills(DateTime(2026, 12, 28 + 7 * week));
        for (final Pill p in ten) {
          expect(seen.add(p.id), isTrue, reason: 'week $week, ${p.id}');
        }
      }
    });

    test('on every subject are ten of that subject, its best first; a line '
        'never promises others where the same would stand', () {
      for (final String topic in kTopics.values.map((t) => t.name).toSet()) {
        final List<Pill> ten = topTenPills(monday, topic: topic);
        expect(
          {for (final Pill p in ten) p.id},
          hasLength(kTopTenCards),
          reason: topic,
        );
        expect(ten.every((p) => p.topic == topic), isTrue, reason: topic);
        if (PillBank.cards.any((p) => p.topic == topic && p.pick == 2)) {
          expect(ten.first.pick, 2, reason: topic);
        }
        if (topTenTurns(topic: topic)) {
          final Set<String> now = {for (final Pill p in ten) p.id};
          final Iterable<Pill> next = topTenPills(
            monday.add(const Duration(days: 7)),
            topic: topic,
          );
          expect(
            next.where((p) => now.contains(p.id)).length,
            lessThan(kTopTenCards ~/ 2),
            reason: topic,
          );
        }
      }
    });
  });

  group('once real readers make one', () {
    testWidgets('five cards held by three readers each are the top of the '
        'week, numbered, at the picks\' height, and what fewer held is not on '
        'it', (tester) async {
      final List<Pill> five = _cards(5);
      final Pill few = _cards(1, skip: 5).single;
      await _counted(tester, {
        _ago(Tallies.closedAfter): {..._held(five, 3), few.id: 2},
        _ago(Tallies.closedAfter + 1): {five[0].id: 6},
      });
      final CoreHost host = CoreHost(await readyApp());
      await pumpSections(tester, host, top, size: const Size(390, 844));

      expect(_readers, findsOneWidget);
      expect(_picks, findsNothing);
      expect(find.text('Top of the week'), findsOneWidget);
      expect(
        find.text('Most liked, saved and said in the last 7 days'),
        findsOneWidget,
      );
      expect(find.byType(WindowSwitch), findsOneWidget);
      expect(_numbered, findsWidgets);
      final Finder first = find.byKey(ValueKey('top-${five[0].id}'));
      expect(first, findsOneWidget, reason: 'nine readers, the most');
      expect(find.byKey(ValueKey('top-${few.id}')), findsNothing);
      expect(tester.getSize(find.byType(TopRow)).height, 196);
      // No count printed: the order says it.
      expect(find.textContaining(RegExp(r'\d+ readers?')), findsNothing);
    });

    testWidgets('only the month has a list: it opens on the month\'s, and the '
        'week is Astute\'s ten', (tester) async {
      await _counted(tester, {
        _ago(Tallies.closedAfter + 12): _held(_cards(5), 3),
      });
      final CoreHost host = CoreHost(await readyApp());
      await pumpSections(tester, host, top);
      expect(find.text('Top of the month'), findsOneWidget);
      expect(
        find.text('Most liked, saved and said in the last 30 days'),
        findsOneWidget,
      );
      expect(find.text('Top of the week'), findsNothing);
      expect(_numbered, findsWidgets);
      await tester.tap(find.text('Week'));
      await tester.pump();
      expect(find.text('Astute’s top ten'), findsOneWidget);
      expect(_readers, findsNothing);
    });

    testWidgets('and with Astute\'s ten off, no switch to an empty week', (
      tester,
    ) async {
      serverSays(flags: {'explore.topTen': false});
      await _counted(tester, {
        _ago(Tallies.closedAfter + 12): _held(_cards(5), 3),
      });
      await pumpSections(tester, CoreHost(await readyApp()), top);
      expect(find.text('Top of the month'), findsOneWidget);
      expect(find.byType(WindowSwitch), findsNothing);
      expect(_numbered, findsWidgets);
    });

    testWidgets('a head with no switch keeps no room for one: the picks '
        'and the month alone stand at the same height', (tester) async {
      serverSays(flags: {'explore.topTen': false});
      const Size phone = Size(390, 844);
      await _counted(tester, {});
      await pumpSections(tester, CoreHost(await readyApp()), top, size: phone);
      // The row of cards is as tall as the posters on it; what stands over
      // it is what the two are to agree on.
      double head(Finder shelf) =>
          tester.getSize(shelf).height -
          tester.getSize(find.byType(TopRow)).height;
      final double picks = head(_picks);

      // The week and the month, with the switch between them.
      await _counted(tester, {_ago(Tallies.closedAfter): _held(_cards(5), 3)});
      await pumpSections(tester, CoreHost(await readyApp()), top, size: phone);
      expect(find.byType(WindowSwitch), findsOneWidget);
      expect(head(_readers), greaterThan(picks));

      // The month alone, with no switch: as the picks stood.
      await _counted(tester, {
        _ago(Tallies.closedAfter + 12): _held(_cards(5), 3),
      });
      await pumpSections(tester, CoreHost(await readyApp()), top, size: phone);
      expect(find.byType(WindowSwitch), findsNothing);
      // (Its link is a point taller than a bare name.)
      expect(head(_readers), closeTo(picks, 2));
    });
  });

  testWidgets('no card of the week or of the month stands again on a poster '
      'further down: the feed is dealt before the switch is drawn', (
    tester,
  ) async {
    final List<Pill> drawn = [
      for (final Pill p in PillBank.cards)
        if (PosterCard.fits(p)) p,
    ];
    await _counted(tester, {
      _ago(Tallies.closedAfter): _held(drawn.take(6).toList(), 4),
      _ago(Tallies.closedAfter + 12): _held(drawn.skip(6).take(6).toList(), 9),
    });
    final CoreHost host = CoreHost(await readyApp());
    await pumpSections(tester, host, const []);
    final BuildContext context = tester.element(find.byType(Scaffold));
    final ExploreShelves shelves = ExploreShelves.of(host);
    final Set<String> listed = {
      for (final bool month in const [false, true])
        for (final (Pill p, _) in shelves.top(month: month)) p.id,
    };
    expect(listed.length, greaterThan(6));
    // Built, not yet drawn: what is under the switch comes later.
    expect(
      const TopBlock().build(
        context,
        host,
        ExploreSection.fromJson(const {'id': 'top', 'block': 'top'}),
      ),
      isNotNull,
    );
    final FeedDeal deal = feedDeal(
      host,
      ExploreSection.fromJson(const {'id': 'feed', 'block': 'feed'}),
    );
    final FeedGrid grid = FeedGrid(390 - 40);
    int posters = 0;
    for (int i = 0; i < 24; i++) {
      final FeedLaid? band = deal.band(context, i, grid, isRead: host.isRead);
      if (band?.shape != FeedShape.posters) continue;
      for (final Pill p in band!.cards) {
        posters++;
        expect(listed, isNot(contains(p.id)));
      }
    }
    expect(posters, greaterThan(6));
  });

  group('the server\'s lists', () {
    Map<String, Object?> doc({required bool readersOnly}) {
      final List<Pill> seeded = _cards(3, skip: 40);
      Map<String, Object?> place(Pill p) => {
        'id': p.id,
        'readers': 1204,
        'card': cardToJson(p),
      };
      return {
        'day': '2026-11-26',
        'readersOnly': ?(readersOnly ? true : null),
        'topWeek': [for (final p in seeded) place(p)],
        'topMonth': [for (final p in seeded) place(p)],
        'loved': [for (final p in seeded) place(p)],
        'bySubject': {
          'space': {
            'week': [
              {'id': seeded[0].id, 'readers': 1204},
            ],
            'month': [],
            'loved': [],
          },
        },
      };
    }

    test('from a server from before, that laid a crowd under its counts, are '
        'dropped when read; the rest of its Explore stands', () {
      final ServedExplore old = ServedExplore.parse({
        ...doc(readersOnly: false),
        'today': [cardToJson(PillBank.cards.first)],
      }, null)!;
      expect(old.readersOnly, isFalse);
      expect(old.topWeek, isEmpty);
      expect(old.topMonth, isEmpty);
      expect(old.loved, isEmpty);
      expect(old.bySubject, isEmpty);
      expect(old.today, isNotEmpty);
    });

    test('from a server that says they are readers\' alone are kept', () {
      final ServedExplore now = ServedExplore.parse(
        doc(readersOnly: true),
        null,
      )!;
      expect(now.readersOnly, isTrue);
      expect(now.topWeek, hasLength(3));
      expect(now.bySubject['space']?.week, hasLength(1));
    });

    testWidgets('a server from before: the phone ranks its own counts, not the '
        'server\'s, and with too few of them shows the picks', (tester) async {
      final List<Pill> real = _cards(5, skip: 80);
      await _counted(tester, {_ago(Tallies.closedAfter): _held(real, 4)});
      Served.useForTest(
        Served(
          storeOverride: MemoryServedStore()
            ..shelves = ServedExplore.parse(doc(readersOnly: false), null),
          uidOverride: 'reader',
        ),
      );
      await tester.runAsync(() => Served.instance.explore(force: true));
      final ExploreShelves shelves = ExploreShelves(await readyApp())..begin();
      expect(shelves.served, isNotNull);
      expect([
        for (final (p, _) in shelves.top(month: false)) p.id,
      ], unorderedEquals([for (final p in real) p.id]));
      expect(shelves.top(month: false).every((t) => t.$2 == 4), isTrue);

      await _counted(tester, {});
      final ExploreShelves thin = ExploreShelves(await readyApp())..begin();
      expect(thin.top(month: false), isEmpty);
      expect(thin.picked, isNotEmpty);
    });

    testWidgets('a server that says so: its lists, as it sent them', (
      tester,
    ) async {
      await _counted(tester, {});
      Served.useForTest(
        Served(
          storeOverride: MemoryServedStore()
            ..shelves = ServedExplore.parse(doc(readersOnly: true), null),
          uidOverride: 'reader',
        ),
      );
      await tester.runAsync(() => Served.instance.explore(force: true));
      final ExploreShelves shelves = ExploreShelves(await readyApp())..begin();
      expect(shelves.top(month: false), hasLength(3));
    });
  });

  group('loved since the start', () {
    testWidgets('is no shelf until real readers make a list of it, and then '
        'the cards the reader has not read', (tester) async {
      final List<Pill> loved = _cards(6, skip: 120);
      await _counted(tester, {}, totals: _held(loved.take(4).toList(), 90));
      final ExploreShelves thin = ExploreShelves(await readyApp())..begin();
      expect(thin.loved, isEmpty);

      await _counted(tester, {}, totals: _held(loved, 3));
      final ExploreShelves shelves = ExploreShelves(
        await readyApp({
          'knowit.seenIds': [loved[0].id],
        }),
      )..begin();
      expect([
        for (final p in shelves.loved) p.id,
      ], unorderedEquals([for (final p in loved.skip(1)) p.id]));
    });
  });
}
