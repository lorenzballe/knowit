// Explore's challenges: the tiles, and every game through its moments — the
// round as it opens, a card or a button under the finger, a right answer
// and a wrong one as they are told, the clock near its end where there is
// one, and how it went — on a 402 by 874 iPhone with its real insets, at
// night, and each game's opening once more on the day's paper.
//
//   SHOTS=after flutter test tool/games_shots.dart --update-goldens
//
// A camera, not a check: it lives outside test/ so CI never runs it. The
// pictures land in tool/shots/games/.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/explore/blocks/bets/bets_day.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/state/explore_play.dart';
import 'package:astuto/widgets/explore/crossword_game.dart';
import 'package:astuto/widgets/explore/game_feel.dart';

import '../test/explore/core_harness.dart';

/// Each game's tile, and the page of the pager it is on.
const Map<String, int> _games = {
  'sixty': 0,
  'bets-bigger': 0,
  'bets-range': 0,
  'in-order': 0,
  'crossword': 1,
};

void main() {
  setUpAll(loadFonts);
  final String tag = Platform.environment['SHOTS'] ?? 'after';
  const Size phone = Size(402, 874);
  setUp(() {
    // ignore: invalid_use_of_visible_for_testing_member
    ExplorePlay.resetForTest();
    // ignore: invalid_use_of_visible_for_testing_member
    BetsDay.resetForTest();
  });

  Finder prefixed(String p) => find.byWidgetPredicate(
    (w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith(p),
  );
  Finder key(String k) => find.byKey(ValueKey(k));

  Future<void> frames(WidgetTester t, [int n = 8]) async {
    for (int i = 0; i < n; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> pump(WidgetTester t, {bool paper = false}) async {
    final CoreHost host = CoreHost(await readyApp());
    host.pushScreen = (route) =>
        t.state<NavigatorState>(find.byType(Navigator).first).push(route);
    await BetsDay.instance.load();
    // An iPhone 17's insets: the island above, the home bar below.
    t.view.padding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
    t.view.viewPadding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
    addTearDown(t.view.resetPadding);
    addTearDown(t.view.resetViewPadding);
    addTearDown(t.view.resetViewInsets);
    await pumpSections(
      t,
      host,
      [
        ExploreSection.fromJson({'id': 'quick-games', 'block': 'quick-games'}),
      ],
      size: phone,
      paper: paper,
    );
    await t.pump();
  }

  Future<void> snap(WidgetTester t, String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('shots/games/$tag-$name.png'),
  );

  Future<void> open(WidgetTester t, String game, {bool paper = false}) async {
    await pump(t, paper: paper);
    final int page = _games[game]!;
    if (page > 0) {
      await t.tap(key('challenge-dot-$page'));
      await t.pumpAndSettle();
    }
    await t.tap(key('challenge-$game'));
    await frames(t, 24);
  }

  /// [f] held under the finger, photographed, and let go.
  Future<void> held(WidgetTester t, Finder f, String name) async {
    final TestGesture g = await t.startGesture(t.getCenter(f.first));
    await t.pump(const Duration(milliseconds: 120));
    await t.pump(const Duration(milliseconds: 160));
    await snap(t, name);
    await g.cancel();
    await frames(t, 4);
  }

  /// [f] tapped; the verdict, if one is told, photographed once it has
  /// landed, under `right` or `wrong`, each once.
  final Set<String> told = {};
  Future<bool> answer(WidgetTester t, Finder f, String game) async {
    if (f.evaluate().isEmpty) return false;
    final int before = GameFeel.told.value.n;
    await t.tap(f.first, warnIfMissed: false);
    await frames(t, 7);
    if (GameFeel.told.value.n != before) {
      final String v = GameFeel.told.value.right ? 'right' : 'wrong';
      if (told.add('$game-$v')) await snap(t, '$game-3-$v');
    }
    return true;
  }

  testWidgets('tiles', (t) async {
    await pump(t);
    await t.pump(const Duration(milliseconds: 600));
    await snap(t, 'tiles');
  });

  testWidgets('sixty', (t) async {
    await open(t, 'sixty');
    await snap(t, 'sixty-1-start');
    await held(t, key('sixty-true'), 'sixty-2-pressed');
    // Answers until both verdicts have been seen, alternating.
    for (int i = 0; i < 6 && told.length < 2; i++) {
      await answer(t, key(i.isEven ? 'sixty-true' : 'sixty-false'), 'sixty');
      await frames(t, 12);
    }
    // Near the end of the minute.
    await t.pump(const Duration(seconds: 50));
    await t.pump(const Duration(milliseconds: 60));
    await snap(t, 'sixty-4-late');
    await t.pump(const Duration(seconds: 12));
    await frames(t, 20);
    await snap(t, 'sixty-5-result');
  });

  testWidgets('bets-bigger', (t) async {
    await open(t, 'bets-bigger');
    await snap(t, 'bets-bigger-1-start');
    await held(t, prefixed('bigger-half-'), 'bets-bigger-2-pressed');
    for (int k = 0; k < 8; k++) {
      if (key('bigger-score').evaluate().isNotEmpty) break;
      final Finder halves = prefixed('bigger-half-');
      if (halves.evaluate().length >= 2 &&
          key('bigger-next-card').evaluate().isEmpty) {
        await answer(t, halves.at(k.isEven ? 0 : 1), 'bets-bigger');
        await frames(t, 4);
      }
      if (key('bigger-next-card').evaluate().isNotEmpty) {
        await t.tap(key('bigger-next-card'));
        await frames(t, 12);
      }
    }
    await frames(t, 20);
    await snap(t, 'bets-bigger-5-result');
  });

  testWidgets('bets-range', (t) async {
    await open(t, 'bets-range');
    await snap(t, 'bets-range-1-start');
    await held(t, prefixed('range-bet-'), 'bets-range-2-pressed');
    for (int k = 0; k < 12; k++) {
      if (key('range-score').evaluate().isNotEmpty) break;
      if (key('range-next-card').evaluate().isNotEmpty) {
        await t.tap(key('range-next-card'));
        await frames(t, 12);
        continue;
      }
      // Alternate the widest and the narrowest bet.
      final Finder w = find.byWidgetPredicate(
        (x) =>
            x.key is ValueKey<String> &&
            RegExp(r'^range-.+-w\d$')
                .hasMatch((x.key! as ValueKey<String>).value),
      );
      if (w.evaluate().length > 1) {
        await t.tap(k.isEven ? w.last : w.first, warnIfMissed: false);
        await frames(t, 2);
      }
      if (!await answer(t, prefixed('range-bet-'), 'bets-range')) break;
      await frames(t, 4);
    }
    await frames(t, 20);
    await snap(t, 'bets-range-5-result');
  });

  testWidgets('in-order', (t) async {
    await open(t, 'in-order');
    await snap(t, 'in-order-1-start');
    final Finder cards = prefixed('in-order-card-');
    await t.tap(cards.at(2));
    await frames(t, 4);
    await held(t, cards.at(0), 'in-order-2-pressed');
    await t.tap(cards.at(0));
    await frames(t, 6);
    await t.tap(cards.at(3));
    await t.tap(cards.at(1));
    await frames(t, 8);
    await snap(t, 'in-order-2b-ready');
    await t.tap(key('in-order-check'));
    await frames(t, 10);
    await snap(t, 'in-order-3-told');
    await frames(t, 40);
    await snap(t, 'in-order-5-result');
  });

  testWidgets('crossword', (t) async {
    await open(t, 'crossword');
    await snap(t, 'crossword-1-start');
    await held(t, key('crossword-begin'), 'crossword-2-pressed');
    await t.tap(key('crossword-begin'));
    // The phone's keyboard, up, as it is on the phone.
    t.view.viewInsets = const FakeViewPadding(bottom: 336 * 3);
    await frames(t, 12);
    final CrosswordChallenge game = t
        .widget<CrosswordBoard>(find.byType(CrosswordBoard))
        .game;
    final first = game.grid.entries.first;
    for (int i = 0; i < first.cells.length - 1; i++) {
      final s = first.cells[i];
      await t.enterText(
        key('crossword-input'),
        '​${game.grid.solutionAt(s.$1, s.$2)}',
      );
      await t.pump();
    }
    await frames(t, 6);
    await snap(t, 'crossword-3-typing');
    t.view.viewInsets = FakeViewPadding.zero;
    await frames(t, 6);
    for (int i = 0; i < 200 && !game.over; i++) {
      await t.tap(key('crossword-reveal'));
      await t.pump(const Duration(milliseconds: 16));
    }
    await frames(t, 40);
    await snap(t, 'crossword-5-result');
  });

  for (final String game in _games.keys) {
    testWidgets('$game light', (t) async {
      await open(t, game, paper: true);
      await snap(t, '$game-6-light');
    });
  }
}
