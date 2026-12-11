// Which is bigger?, Bet a range and In order on a screen of its own,
// its tile among Explore's challenges: what it is, a round played the way
// its mechanic asks, and how it went — and each counted exactly as on its
// shelf: the pick of Spot the false one kept for the day and recorded as
// the card's answer, the claims of True or false answered as the cards'
// own, every bet laid as its tile lays it, under the game's own section,
// with the same drafts, the same how sure, the same notes. The three
// games of time keep their round for the day, deal the same round to
// everyone, and play again with the day's next. Motion reduced, and a
// large text size on a small phone, every screen still whole.
//
//   flutter test test/explore/challenge_games_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/analytics.dart';
import 'package:astuto/data/dated_lines.dart';
import 'package:astuto/explore/blocks/bets/bets_day.dart';
import 'package:astuto/explore/blocks/bets/deal.dart';
import 'package:astuto/explore/blocks/core/shelves.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/state/explore_play.dart';
import 'package:astuto/widgets/explore/challenge_screen.dart';

import 'core_harness.dart';

ExploreSection get _challenges =>
    ExploreSection.fromJson({'id': 'quick-games', 'block': 'quick-games'});

/// What the analytics were told.
class _Said implements AnalyticsSink {
  final List<(String, Map<String, Object>)> events = [];

  Iterable<Map<String, Object>> of(String event) => [
    for (final e in events)
      if (e.$1 == event) e.$2,
  ];

  @override
  Future<void> capture(String event, Map<String, Object> properties) async =>
      events.add((event, properties));

  @override
  Future<void> screen(String name) async {}

  @override
  Future<void> identify(String id, Map<String, Object> properties) async {}

  @override
  Future<void> reset() async {}

  @override
  Future<void> register(String key, Object value) async {}

  @override
  Future<void> setCollecting(bool on) async {}

  @override
  Future<void> setPerson(
    Map<String, Object> set,
    Map<String, Object> setOnce,
  ) async {}

  @override
  Future<void> error(
    Object error,
    StackTrace? stack,
    Map<String, Object> properties,
  ) async {}
}

/// The page of the challenges each game's tile is on.
const Map<String, int> _page = {
  'bets-bigger': 0,
  'bets-range': 0,
  'in-order': 0,
};

void main() {
  setUpAll(loadFonts);
  late _Said said;
  setUp(() async {
    // ignore: invalid_use_of_visible_for_testing_member
    ExplorePlay.resetForTest();
    BetsDay.resetForTest();
    said = _Said();
    Analytics.useForTest(said);
  });
  tearDown(() => Analytics.useForTest(null));

  Finder prefixed(String prefix) => find.byWidgetPredicate(
    (w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith(prefix),
  );

  /// The id in the first key that starts with [prefix].
  String idAfter(WidgetTester tester, String prefix) =>
      (tester.widget(prefixed(prefix).first).key! as ValueKey<String>).value
          .substring(prefix.length);

  Future<void> frames(WidgetTester tester, [int n = 8]) async {
    for (int i = 0; i < n; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Explore's challenges for [host], the screens a tile opens pushed as
  /// the Explore screen pushes them, the day's bets read.
  Future<void> pumpChallenges(
    WidgetTester tester,
    CoreHost host, {
    bool calm = false,
    Size size = const Size(375, 667),
    double text = 1,
  }) async {
    host.pushScreen = (route) =>
        tester.state<NavigatorState>(find.byType(Navigator).first).push(route);
    await BetsDay.instance.load();
    await pumpSections(
      tester,
      host,
      [_challenges],
      calm: calm,
      size: size,
      text: text,
    );
    await tester.pump();
  }

  /// Opens [game] out of its tile, turning to its page first, and waits
  /// for its screen to be all the way up.
  Future<void> open(WidgetTester tester, String game) async {
    final int page = _page[game]!;
    if (page > 0) {
      await tester.tap(find.byKey(ValueKey('challenge-dot-$page')));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(ValueKey('challenge-$game')));
    await frames(tester, 10);
  }

  Future<void> play(WidgetTester tester, String id) async {
    await tester.tap(find.byKey(ValueKey('$id-play')));
    // The 3-2-1, then the round.
    await frames(tester, 26);
  }

  /// The way on, once a round is told, until the score.
  Future<void> next(WidgetTester tester, String id) async {
    await tester.tap(find.byKey(ValueKey('$id-next-card')));
    await frames(tester, 6);
  }

  String scoreLabel(WidgetTester tester, String id) => tester
      .getSemantics(find.byKey(ValueKey('$id-score')))
      .label;

  group('the games of the cards', () {
    testWidgets('Which is bigger?: a pair at a time, the bet laid on the '
        'pair as the tile lays it, both cards counted read', (tester) async {
      final CoreHost host = CoreHost(await readyApp());
      await pumpChallenges(tester, host);
      await open(tester, 'bets-bigger');
      await play(tester, 'bigger');
      final String a = idAfter(tester, 'bigger-half-');
      await tester.tap(prefixed('bigger-half-').first);
      await frames(tester, 4);
      final Bet bet = BetsDay.instance.betOn('bigger', a)!;
      expect(bet.section, 'quick-games-bets-bigger');
      expect(bet.said, '0');
      expect(
        host.notes.where((n) => n.$2 == 'bet revealed'),
        hasLength(2),
      );
      expect(host.notes.first.$1, 'quick-games-bets-bigger');
      expect(find.byKey(const ValueKey('bigger-next-card')), findsOneWidget);
    });
  });

  group('the games of bets', () {
    testWidgets('Bet a range: a width and a guess, the bet laid as the tile '
        'lays it', (tester) async {
      final CoreHost host = CoreHost(await readyApp());
      await pumpChallenges(tester, host);
      await open(tester, 'bets-range');
      await play(tester, 'range');
      final String id = idAfter(tester, 'range-bet-');
      await tester.tap(find.byKey(ValueKey('range-$id-w0')));
      await frames(tester, 2);
      await tester.tap(find.byKey(ValueKey('range-bet-$id')));
      await frames(tester, 3);
      final Bet bet = BetsDay.instance.betOn('range', id)!;
      expect(bet.facts['w'], 0);
      expect(bet.facts['half'], kRangeWidths.first.half);
      expect(bet.facts['lo'], 50 - kRangeWidths.first.half);
      expect(bet.said, '50');
      expect(host.answered.single, (id, '50'));
    });

    testWidgets('a round of bets played to its end: the score from the bets '
        'laid, the cards again, and on its shelf the same bets told',
        (tester) async {
      final CoreHost host = CoreHost(await readyApp());
      await pumpChallenges(tester, host);
      await open(tester, 'bets-range');
      await play(tester, 'range');
      for (int card = 0; card < 4; card++) {
        final String id = idAfter(tester, 'range-bet-');
        await tester.tap(find.byKey(ValueKey('range-bet-$id')));
        await frames(tester, 3);
        await next(tester, 'range');
      }
      expect(find.byKey(const ValueKey('range-score')), findsOneWidget);
      expect(find.byKey(const ValueKey('range-verdict')), findsOneWidget);
      expect(find.byKey(const ValueKey('range-tomorrow')), findsOneWidget);
      final List<Bet> bets = [
        for (final Bet b in BetsDay.instance.slip)
          if (b.kind == 'range') b,
      ];
      expect(bets, hasLength(4));
      // Opened again: how it went.
      await tester.tap(find.byKey(const ValueKey('range-close')));
      await tester.pumpAndSettle();
      await open(tester, 'bets-range');
      expect(find.byKey(const ValueKey('range-score')), findsOneWidget);
    });
  });

  group('the games of time', () {
    testWidgets('In order: four moments tapped in the order they happened, '
        'kept for the day; the same round for everybody; played again, '
        'the day\'s next round', (tester) async {
      final CoreHost host = CoreHost(await readyApp());
      final TimeDeal deal = ExploreShelves.of(host).time;
      final List<DatedLine> round = deal.round(TimeGame.order, 0);
      expect(round, hasLength(4));
      // The same round for anybody else today.
      final CoreHost other = CoreHost(await readyApp());
      expect(
        [for (final d in ExploreShelves.of(other).time.round(TimeGame.order, 0))
          d.pill.id],
        [for (final d in round) d.pill.id],
      );
      await pumpChallenges(tester, host);
      await open(tester, 'in-order');
      expect(host.screens.single.block, 'in-order');
      await play(tester, 'in-order');
      expect(said.of('explore in-order started').single, {'round': 0});
      expect(find.text('Tap the moment that came first.'), findsOneWidget);
      final List<DatedLine> truth = [...round]
        ..sort((a, b) => a.year.compareTo(b.year));
      // The year is not on the screen until the order is checked.
      for (final DatedLine d in round) {
        expect(find.textContaining('${d.year}'), findsNothing);
      }
      for (final DatedLine d in truth) {
        await tester.tap(find.byKey(ValueKey('in-order-card-${d.pill.id}')));
        await tester.pump();
      }
      expect(find.text('All placed.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('in-order-check')));
      await frames(tester, 3);
      expect(ExplorePlay.instance['in-order'], {
        'r': 0,
        'ids': [for (final d in round) d.pill.id],
        'a': [
          [for (final d in truth) d.pill.id],
        ],
      });
      expect(said.of('explore in-order finished').single, {
        'right': 4,
        'round': 0,
      });
      await frames(tester, 25);
      expect(scoreLabel(tester, 'in-order'), '4 of 4');
      expect(find.text('Every one in its place.'), findsOneWidget);
      // Played again: the day's second round, other moments.
      await tester.tap(find.byKey(const ValueKey('in-order-again')));
      await frames(tester, 26);
      final List<DatedLine> second = deal.round(TimeGame.order, 1);
      expect(
        second.map((d) => d.pill.id).toSet().intersection(
          round.map((d) => d.pill.id).toSet(),
        ),
        isEmpty,
      );
      expect(
        find.byKey(ValueKey('in-order-card-${second.first.pill.id}')),
        findsOneWidget,
      );
      expect(said.of('explore in-order started').last, {'round': 1});
    });

  });

  group('every screen, for every reader', () {
    testWidgets('with motion reduced a round ends at once, nothing flying',
        (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final CoreHost host = CoreHost(await readyApp());
      final List<DatedLine> round = ExploreShelves.of(
        host,
      ).time.round(TimeGame.order, 0);
      await pumpChallenges(tester, host, calm: true);
      await tester.tap(find.byKey(const ValueKey('challenge-in-order')));
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('in-order-play')));
      await tester.pump();
      await tester.pump();
      for (final DatedLine d in round) {
        await tester.tap(find.byKey(ValueKey('in-order-card-${d.pill.id}')));
        await tester.pump();
      }
      await tester.tap(find.byKey(const ValueKey('in-order-check')));
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const ValueKey('in-order-score')), findsOneWidget);
    });

    for (final (String game, String id) in const [
      ('bets-bigger', 'bigger'),
      ('bets-range', 'range'),
      ('in-order', 'in-order'),
    ]) {
      testWidgets('$game at 2x on 360 by 740: what it is and the round, '
          'whole', (tester) async {
        final CoreHost host = CoreHost(await readyApp());
        await pumpChallenges(
          tester,
          host,
          size: const Size(360, 740),
          text: 2,
        );
        await open(tester, game);
        expect(tester.takeException(), isNull, reason: '$game, what it is');
        expect(find.byType(ChallengeScreen), findsOneWidget);
        await tester.ensureVisible(find.byKey(ValueKey('$id-play')));
        await tester.pump();
        await tester.tap(find.byKey(ValueKey('$id-play')));
        await frames(tester, 26);
        expect(tester.takeException(), isNull, reason: '$game, the round');
      });
    }
  });
}
