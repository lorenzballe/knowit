// Explore's challenges: the tiles, and each game's three moments — what it
// is, a round under way, how it went — on a 402 by 874 phone at night.
//
//   SHOTS=after flutter test tool/games_shots.dart --update-goldens
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/explore/blocks/bets/bets_day.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/state/explore_play.dart';
import 'package:astuto/widgets/explore/game_feel.dart';

import '../test/explore/core_harness.dart';

const Map<String, (String, int)> _games = {
  'sixty': ('sixty', 0),
  'bets-bigger': ('bigger', 0),
  'bets-range': ('range', 0),
  'in-order': ('in-order', 0),
};

void main() {
  setUpAll(loadFonts);
  final String tag = Platform.environment['SHOTS'] ?? 'before';
  const Size phone = Size(402, 874);
  setUp(() {
    // ignore: invalid_use_of_visible_for_testing_member
    ExplorePlay.resetForTest();
    BetsDay.resetForTest();
  });

  Finder prefixed(String p) => find.byWidgetPredicate(
    (w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith(p),
  );
  Finder rx(RegExp r) => find.byWidgetPredicate(
    (w) => w.key is ValueKey<String> && r.hasMatch((w.key! as ValueKey<String>).value),
  );

  Future<void> frames(WidgetTester t, [int n = 8]) async {
    for (int i = 0; i < n; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> pump(WidgetTester t, {bool paper = false}) async {
    final CoreHost host = CoreHost(await readyApp());
    host.pushScreen = (route) =>
        t.state<NavigatorState>(find.byType(Navigator).first).push(route);
    await BetsDay.instance.load();
    await pumpSections(
      t,
      host,
      [ExploreSection.fromJson({'id': 'quick-games', 'block': 'quick-games'})],
      size: phone,
      paper: paper,
    );
    await t.pump();
  }

  Future<void> snap(WidgetTester t, String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('shots/games/$tag-$name.png'),
  );

  String? feedbackOf;
  Future<bool> tapAny(WidgetTester t, Finder f, {bool all = false}) async {
    final n = f.evaluate().length;
    if (n == 0) return false;
    for (int i = 0; i < (all ? n : 1); i++) {
      final int told = GameFeel.told.value.n;
      await t.tap(f.at(i), warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 60));
      await t.pump(const Duration(milliseconds: 90));
      if (feedbackOf != null && GameFeel.told.value.n != told) {
        final String name = feedbackOf!;
        feedbackOf = null;
        await snap(t, '$name-4-feedback');
      }
      await frames(t, 2);
    }
    return true;
  }

  Future<void> autoplay(WidgetTester t, String id) async {
    if (id == 'sixty') {
      // Two answers, then the clock.
      for (int i = 0; i < 3; i++) {
        await tapAny(t, find.byKey(ValueKey(i.isEven ? 'sixty-true' : 'sixty-false')));
      }
      await t.pump(const Duration(seconds: 61));
      await frames(t, 8);
      return;
    }
    for (int k = 0; k < 40; k++) {
      if (find.byKey(ValueKey('$id-score')).evaluate().isNotEmpty) break;
      await tapAny(t, prefixed('$id-claim-'));
      await tapAny(t, prefixed('$id-card-'), all: true);
      await tapAny(t, prefixed('$id-half-'));
      await tapAny(t, prefixed('$id-more-'));
      await tapAny(t, find.byKey(ValueKey('$id-true')));
      await tapAny(t, find.byKey(ValueKey('$id-after')));
      await tapAny(t, find.byKey(ValueKey('$id-step-10')));
      await tapAny(t, rx(RegExp('^$id-.+-w0\$')));
      await tapAny(t, rx(RegExp('^$id-.+-o1\$')));
      await tapAny(t, rx(RegExp('^$id-.+-k1\$')));
      await tapAny(t, rx(RegExp('^$id-[^-]+-[0-9]+\$')));
      await tapAny(t, prefixed('$id-bet-'));
      await tapAny(t, prefixed('$id-lock'));
      await tapAny(t, find.byKey(ValueKey('$id-check')));
      await tapAny(t, find.byKey(ValueKey('$id-confirm')));
      await tapAny(t, rx(RegExp('^$id-stair-.*')));
      await tapAny(t, find.byKey(ValueKey('$id-sure-70')));
      await tapAny(t, find.byKey(ValueKey('$id-sure-80')));
      await tapAny(t, find.byKey(ValueKey('$id-sure-60')));
      await frames(t, 12);
      await tapAny(t, find.byKey(ValueKey('$id-next-card')));
      await tapAny(t, find.byKey(ValueKey('$id-next')));
      await frames(t, 6);
    }
    await frames(t, 8);
  }

  testWidgets('tiles', (t) async {
    await pump(t);
    await t.pump(const Duration(milliseconds: 600));
    await snap(t, 'tiles');
  });
  testWidgets('tiles light', (t) async {
    await pump(t, paper: true);
    await t.pump(const Duration(milliseconds: 600));
    await snap(t, 'tiles-light');
  });

  for (final MapEntry<String, (String, int)> g in _games.entries) {
    testWidgets(g.key, (t) async {
      await pump(t);
      final (String id, int page) = g.value;
      if (page > 0) {
        await t.tap(find.byKey(ValueKey('challenge-dot-$page')));
        await t.pumpAndSettle();
      }
      await t.tap(find.byKey(ValueKey('challenge-${g.key}')));
      await frames(t, 10);
      await snap(t, '${g.key}-1-intro');
      await t.tap(find.byKey(ValueKey('$id-play')));
      await t.pump(const Duration(milliseconds: 100));
      await t.pump(const Duration(milliseconds: 250));
      await snap(t, '${g.key}-1b-countdown');
      await frames(t, 24);
      await snap(t, '${g.key}-2-play');
      feedbackOf = g.key;
      await autoplay(t, id);
      await snap(t, '${g.key}-3-result');
    });
  }
  testWidgets('light', (t) async {
    await pump(t, paper: true);
    await t.tap(find.byKey(const ValueKey('challenge-bets-range')));
    await frames(t, 10);
    await snap(t, 'light-1-intro');
    await t.tap(find.byKey(const ValueKey('range-play')));
    await frames(t, 26);
    await snap(t, 'light-2-play');
    feedbackOf = null;
    await autoplay(t, 'range');
    await snap(t, 'light-3-result');
  });
}
