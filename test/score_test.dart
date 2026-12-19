// The gestures as a lean, and the day's five in the order of a day
// (lib/data/score.dart).
//
//   flutter test test/score_test.dart
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/score.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/state/reading_log.dart';

void main() {
  group('A tally', () {
    test('is a half, and believed not at all, with nothing in it', () {
      final t = Tally();
      expect(t.liking, 0.5);
      expect(t.lean, 0);
    });

    test('one tap moves it a little, many a lot, never all the way', () {
      final one = Tally()..add(kLikedPoints);
      final many = Tally();
      for (var i = 0; i < 40; i++) {
        many.add(kLikedPoints);
      }
      expect(one.lean, greaterThan(0));
      expect(one.lean, lessThan(0.05));
      expect(many.lean, greaterThan(0.75));
      expect(many.lean, lessThan(1));
    });

    test('for and against cancel out', () {
      final t = Tally()
        ..add(kLikedPoints)
        ..add(kThrownPoints);
      expect(t.lean, 0);
    });
  });

  test('the subjects lean as their cards were met', () {
    final leans = subjectLeans({
      'a': 2,
      'b': 2,
      'c': -2,
    }, (id) => id == 'c' ? 'maths' : 'art');
    expect(leans['art'], greaterThan(0));
    expect(leans['maths'], lessThan(0));
    expect(leans['art']!.abs(), greaterThan(leans['maths']!.abs()));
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
