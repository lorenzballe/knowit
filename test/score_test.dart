// The gestures as a lean, and the day's five in the order of a day
// (lib/data/score.dart).
//
//   flutter test test/score_test.dart
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/score.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/state/reading_log.dart';

const Map<String, double> _parity = {
  'space-landing-sites-3': 2,
  'sport-streaks-2': -2,
  'economics-anchoring-6': 0,
  'technology-charging-4': 1,
  'thinking-h2': 0,
  'medicine-symptoms-9': 2,
  'language-spin-2': -1,
};
const Map<String, double> _parityTaste = {
  'topic:economics': -0.075170206,
  'genre:economics.pricing_tricks': -0.105238288,
  'era:recent': 0.024510449,
  'hook:practical': -0.030068082,
  'mood:practical': -0.145618057,
  'topic:thinking': -0.067914318,
  'era:timeless': -0.091803921,
  'hook:number': -0.310856056,
  'mood:wonder': -0.027165727,
  'topic:space': 1.755022330,
  'genre:space.the_moon': 2.457031261,
  'era:twentieth': 0.125495581,
  'hook:puzzle': -0.227319553,
  'topic:sport': -2.323321211,
};

void main() {
  final keyOf = {for (final e in kTopics.entries) e.value.name: e.key};
  Map<String, double> learn(Map<String, double> points, [double power = 12]) =>
      learnTaste(
        points,
        PillBank.byId,
        topicKey: (p) => keyOf[p.topic],
        power: power,
      );

  group('The taste learned', () {
    final Pill one = PillBank.live.firstWhere((p) => p.traits.length > 6);

    test('a like counts at once, what it is about before how it is told', () {
      final t = learn({one.id: 2});
      expect(t['genre:${one.genre}'], greaterThan(0.8));
      expect(t['genre:${one.genre}']!, greaterThan(t['hook:${one.hook}']!));
      final back = learn({one.id: -2});
      expect(
        back['genre:${one.genre}'],
        closeTo(-t['genre:${one.genre}']!, 1e-9),
      );
    });

    test('nothing from silence alone, nor with the power at nothing', () {
      expect(learn({one.id: 0}), isEmpty);
      expect(learn({one.id: 2}, 0), isEmpty);
    });

    test('the sums are the server\'s, to the last digits', () {
      // The same reader as in functions/src/deal.test.ts.
      final t = learn(_parity);
      _parityTaste.forEach((k, v) => expect(t[k], closeTo(v, 1e-6), reason: k));
    });
  });

  group('The day in roles', () {
    test('keeps the five, opens on a read and asks second', () {
      final List<Pill> reads = PillBank.cards
          .where((p) => !p.asksSomething)
          .take(3)
          .toList();
      final List<Pill> asks = PillBank.cards
          .where((p) => p.asksSomething && p.isGraded)
          .take(2)
          .toList();
      final List<Pill> day = [...asks, ...reads];
      final List<Pill> out = arrangeByRoles(day, (p) => p.id.length * 1.0);
      expect(out.toSet(), day.toSet());
      expect(out, hasLength(5));
      expect(out.first.asksSomething, isFalse);
      expect(out[1].asksSomething, isTrue);
      expect(out.last.asksSomething, isFalse);
    });

    test('puts the card least the reader\'s in the middle', () {
      final List<Pill> reads = PillBank.cards
          .where((p) => !p.asksSomething)
          .take(4)
          .toList();
      final Pill ask = PillBank.cards.firstWhere(
        (p) => p.asksSomething && p.isGraded,
      );
      final Map<String, double> liking = {
        for (var i = 0; i < reads.length; i++) reads[i].id: i + 1.0,
        ask.id: 9,
      };
      final List<Pill> out = arrangeByRoles([
        ...reads,
        ask,
      ], (p) => liking[p.id]!);
      expect(out[1], ask);
      expect(liking[out[2].id]! < liking[out[3].id]!, isTrue);
    });

    test('leaves a short day as it came', () {
      final List<Pill> three = PillBank.cards.take(3).toList();
      expect(arrangeByRoles(three, (_) => 1), three);
    });
  });

  test('a read fades with its age, and a card read again counts most', () {
    const int now = 1800000000;
    CardReadEntry read(String id, int daysAgo, {bool reread = false}) =>
        CardReadEntry(
          id: id,
          at: now - daysAgo * 86400,
          msFront: 3000,
          msBack: 9000,
          flips: 1,
          backPct: 100,
          reread: reread,
        );
    final points = readPoints([
      read('new', 0),
      read('old', kHalfLifeDays),
      read('again', 0, reread: true),
    ], now);
    expect(points['new'], kHeldPoints);
    expect(points['old'], closeTo(kHeldPoints / 2, 1e-9));
    expect(points['again'], kRereadPoints);
  });
}
