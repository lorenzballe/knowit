// Photographs Today's challenge question by question, as it is played on
// Explore: asked, picked, and locked in, with what the others said on the
// same card. A made-up crowd, never shown to anybody.
//
//   flutter test tool/day_question_shots.dart --update-goldens \
//     --dart-define=OUT=/some/folder [--dart-define=PHONE=big|se] \
//     [--dart-define=LANG_SHOT=en] [--dart-define=MANY=1240] \
//     [--dart-define=TEXT=1] [--dart-define=DAY=0] [--dart-define=WRONG=1]
//
// MANY: how many have played (0 nobody, -1 no server). DAY: how many days
// on from 2 January 2027, which asks every kind. WRONG: answered wrong. A camera, not a check:
// it lives outside test/ so CI never runs it.
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/pills_repository.dart' show dateKey;
import 'package:astuto/explore/blocks/bets/bets_day.dart';
import 'package:astuto/explore/blocks/bets/daily_deal.dart';
import 'package:astuto/explore/blocks/bets/deal.dart' show answerOf;
import 'package:astuto/explore/blocks/bets/three.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/crowd.dart';
import 'package:astuto/sync/daily_crowd.dart';
import 'package:astuto/theme.dart';

import '../test/explore/bets_host.dart';

const String _out = String.fromEnvironment('OUT');
const String _phone = String.fromEnvironment('PHONE', defaultValue: 'big');
const String _lang = String.fromEnvironment('LANG_SHOT', defaultValue: 'en');
const int _many = int.fromEnvironment('MANY', defaultValue: 1240);
const int _skip = int.fromEnvironment('DAY');
const bool _wrong = String.fromEnvironment('WRONG') == '1';
const String _text = String.fromEnvironment('TEXT', defaultValue: '1');

const Map<String, (Size, double, double)> _phones = {
  'big': (Size(390, 844), 47, 34),
  'se': (Size(375, 667), 20, 0),
  'max': (Size(430, 932), 59, 34),
};

/// 2 January 2027: its five ask picks of three, a pair and a share.
final DateTime _day = DateTime(2027, 1, 2 + _skip, 12);

List<int> _bell(int n, double mean, double sd, int total) {
  final List<double> w = [
    for (int i = 0; i < n; i++)
      math.exp(-math.pow(i - mean, 2) / (2 * sd * sd)),
  ];
  final double all = w.fold(0, (s, v) => s + v);
  return [for (final v in w) (v / all * total).floor()];
}

DailyCounts _crowd(List<Pill> five) {
  final Map<String, DailyItemCounts> items = {};
  int k = 0;
  const List<List<double>> three = [
    [0.44, 0.41, 0.15],
    [0.23, 0.58, 0.19],
    [0.81, 0.13, 0.06],
  ];
  const List<List<double>> two = [
    [0.38, 0.62],
    [0.71, 0.29],
  ];
  for (final Pill p in five) {
    switch (p.challenge) {
      case PickOne c:
        final List<double> shares = c.options.length == 2
            ? two[k % two.length]
            : three[k % three.length];
        k++;
        final List<int> by = List.filled(c.options.length, 0);
        for (int i = 0; i < c.options.length; i++) {
          by[(c.correct + i) % c.options.length] =
              (shares[i % shares.length] * _many).round();
        }
        items[p.id] = DailyItemCounts(
          n: by.fold(0, (s, v) => s + v),
          right: by[c.correct],
          picks: by,
        );
      default:
        final double answer = answerOf(p)?.value ?? 40;
        final List<int> by = _bell(11, (answer + 14) / 10, 1.9, _many);
        double sum = 0;
        for (int i = 0; i < 11; i++) {
          sum += by[i] * math.min(100, i * 10 + 5);
        }
        items[p.id] = DailyItemCounts(
          n: by.fold(0, (s, v) => s + v),
          right: by[(answer / 10).floor().clamp(0, 10)],
          guesses: by,
          sum: sum,
        );
    }
  }
  return DailyCounts(
    players: _many,
    scores: _bell(51, 27, 9, _many),
    items: items,
  );
}

Future<void> _settle(WidgetTester tester, [int frames = 14]) async {
  for (int f = 0; f < frames; f++) {
    await tester.pump(const Duration(milliseconds: 90));
  }
}

Future<void> _shoot(WidgetTester tester, String name) async {
  expect(tester.takeException(), isNull);
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('$_out/$name-$_phone-$_lang.png'),
  );
}

void main() {
  setUpAll(() async {
    await loadBetsFonts();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => Directory.systemTemp.createTempSync('day').path,
        );
  });

  testWidgets('the five, question by question', (tester) async {
    final (Size size, double top, double bottom) = _phones[_phone]!;
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    final FakeViewPadding padding = FakeViewPadding(
      top: top * 3,
      bottom: bottom * 3,
    );
    tester.view.padding = padding;
    tester.view.viewPadding = padding;
    addTearDown(tester.view.reset);
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
    // ignore: invalid_use_of_visible_for_testing_member
    BetsDay.resetForTest(clock: () => _day);
    // ignore: invalid_use_of_visible_for_testing_member
    ThreeDays.resetForTest();
    // ignore: invalid_use_of_visible_for_testing_member
    CardCrowd.useForTest(CardCrowd(storeOverride: MemoryCrowdStore()));
    final AppState app = AppState(clock: () => _day);
    await tester.runAsync(app.init);
    await tester.runAsync(BetsDay.instance.load);
    await tester.runAsync(ThreeDays.instance.load);
    final List<Pill> five = DailyDeal.five(_day);
    if (_many >= 0) {
      final MemoryDailyStore store = MemoryDailyStore();
      if (_many > 0) {
        store.put(
          DailyGame.five(dateKey(_day)).keyFor([for (final p in five) p.id]),
          _crowd(five),
        );
      }
      // ignore: invalid_use_of_visible_for_testing_member
      DailyCrowd.useForTest(store);
    }
    final BetsTestHost host = BetsTestHost(app, language: _lang, records: true);
    await tester.pumpWidget(
      betsApp(
        Builder(
          builder: (context) => Scaffold(
            backgroundColor: context.p.surface,
            body: SafeArea(
              child: BetsPage(
                host: host,
                sections: [
                  ExploreSection.fromJson(const {
                    'id': 'three',
                    'block': 'three',
                  }),
                ],
              ),
            ),
          ),
        ),
        locale: const Locale(_lang),
        text: double.parse(_text),
      ),
    );
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('five-start')));
    await _settle(tester);
    for (int i = 0; i < five.length; i++) {
      final Pill p = five[i];
      final String kind = switch (p.challenge) {
        PickOne(:final options) => 'pick${options.length}',
        _ => 'share',
      };
      await _shoot(tester, '$i-$kind-0-asked');
      if (p.challenge case PickOne(:final correct, :final options)) {
        final int said = _wrong ? (correct + 1) % options.length : correct;
        await tester.tap(find.byKey(ValueKey('three-option-${p.id}-$said')));
      } else {
        final Rect track = tester.getRect(
          find.byKey(ValueKey('three-track-${p.id}')),
        );
        final double to = ((answerOf(p)?.value ?? 40) + (_wrong ? 31 : 4))
            .clamp(4, 96)
            .toDouble();
        await tester.dragFrom(
          track.center,
          Offset(track.width * (to / 100 - .5), 0),
        );
      }
      await _settle(tester, 6);
      final Finder lock = find.byKey(ValueKey('three-lock-${p.id}'));
      if (lock.evaluate().isNotEmpty) {
        await _shoot(tester, '$i-$kind-1-picked');
        await tester.tap(lock);
      }
      await tester.pump(const Duration(milliseconds: 90));
      await _settle(tester, 24);
      await _shoot(tester, '$i-$kind-2-told');
      await tester.tap(find.byKey(const ValueKey('three-next')));
      await _settle(tester, 12);
    }
    await _shoot(tester, '5-result');
    await tester.pumpWidget(const SizedBox());
  });
}
