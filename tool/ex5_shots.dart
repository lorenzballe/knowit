// Temporary: Explore with today's challenge at the top, invite and done.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/explore/blocks/bets/answers.dart' show plainResponse;
import 'package:astuto/explore/blocks/bets/bets_day.dart';
import 'package:astuto/explore/blocks/bets/daily_deal.dart';
import 'package:astuto/explore/blocks/bets/deal.dart' show answerOf;
import 'package:astuto/explore/blocks/bets/three.dart';
import 'package:astuto/main.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/state/explore_play.dart';
import 'package:astuto/widgets/web/card_thumb.dart';

Future<void> _loadFonts() async {
  final fonts = {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
    'MaterialIcons':
        '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  };
  for (final e in fonts.entries) {
    final loader = FontLoader(e.key);
    final bytes = await File(e.value).readAsBytes();
    loader.addFont(Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)));
    await loader.load();
  }
}

ImageProvider _local(Uri url) {
  final String path = url.path.startsWith('/cards/')
      ? url.path.substring('/cards/'.length)
      : url.path;
  final File file = File('web/cards/$path');
  return MemoryImage(file.existsSync() ? file.readAsBytesSync() : Uint8List(0));
}

void _playedFive(DateTime now) {
  final List<Pill> five = DailyDeal.five(now);
  for (final (int i, Pill p) in five.indexed) {
    final bool aim = i != 2;
    final String said = switch (p.challenge) {
      PickOne(:final correct, :final options) =>
        '${aim ? correct : (correct + 1) % options.length}',
      _ => plainResponse(((answerOf(p)?.value ?? 50) + (aim ? 0 : 30))
          .roundToDouble().clamp(0, 100).toDouble()),
    };
    BetsDay.instance.place(Bet(
      kind: kDailyBet, section: 'three', pill: p.id, said: said,
      right: p.challenge.accepts(said),
      facts: {'pts': dailyPoints(p, said), 'step': i + 1, 'of': five.length, 'game': 'five'},
    ));
  }
  BetsDay.instance.keepDraft('daily:five:at', five.length);
}

Future<void> _settle(WidgetTester t, [int n = 14]) async {
  for (int f = 0; f < n; f++) {
    await t.pump(const Duration(milliseconds: 90));
  }
}

Future<void> _pictures(WidgetTester tester) async {
  for (int round = 0; round < 3; round++) {
    await tester.runAsync(() async {
      for (final Element e in find.byType(Image).evaluate().toList()) {
        try {
          await precacheImage((e.widget as Image).image, e, onError: (_, _) {});
        } catch (_) {}
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await _settle(tester, 6);
  }
}

void main() {
  setUpAll(() async {
    await _loadFonts();
    CardThumb.image = _local;
  });
  const out = '/tmp/claude-0/s/601910392173';
  for (final bool done in [false, true]) {
    for (final bool paper in [false, true]) {
      final name = 'ex5-${done ? 'done' : 'invite'}-${paper ? 'light' : 'dark'}';
      testWidgets(name, (tester) async {
        tester.view.physicalSize = const Size(390, 844) * 3;
        tester.view.devicePixelRatio = 3;
        const pad = FakeViewPadding(top: 47 * 3, bottom: 34 * 3);
        tester.view.padding = pad;
        tester.view.viewPadding = pad;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.localeTestValue = const Locale('it');
        tester.platformDispatcher.localesTestValue = const [Locale('it')];
        addTearDown(tester.platformDispatcher.clearLocaleTestValue);
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        // ignore: invalid_use_of_visible_for_testing_member
        ExplorePlay.resetForTest();
        // ignore: invalid_use_of_visible_for_testing_member
        SharedPreferences.setMockInitialValues({
          'knowit.onboarded': true,
          if (paper) 'knowit.theme': 'light',
        });
        final now = DateTime.now();
        // ignore: invalid_use_of_visible_for_testing_member
        BetsDay.resetForTest(clock: () => now);
        // ignore: invalid_use_of_visible_for_testing_member
        ThreeDays.resetForTest();
        await tester.runAsync(BetsDay.instance.load);
        await tester.runAsync(ThreeDays.instance.load);
        if (done) _playedFive(now);
        await tester.pumpWidget(const AstutoApp());
        await _settle(tester);
        await tester.tap(find.byKey(const ValueKey('tab-Explore')));
        await _settle(tester);
        await _pictures(tester);
        await expectLater(find.byType(MaterialApp).first,
            matchesGoldenFile('$out/$name.png'));
      });
    }
  }
}
