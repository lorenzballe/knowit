// The cards the home-screen widgets turn through, day after day (wheelOn,
// lib/data/pills_repository.dart): something new every morning, and good ones.
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/models/pill.dart';
import 'package:flutter_test/flutter_test.dart';

const int _many = 8;

DateTime _day(int i) => DateTime(2026, 12, 30 + i);

void main() {
  test('no two days of a fortnight share a card, all year round', () {
    final List<Set<String>> days = [
      for (int i = 0; i < 365; i++)
        {for (final Pill p in wheelOn(_day(i), many: _many)) p.id},
    ];
    expect(days.every((d) => d.length == _many), isTrue);
    for (int i = 0; i < days.length; i++) {
      for (int j = i + 1; j < i + kWheelDays && j < days.length; j++) {
        expect(days[i].intersection(days[j]), isEmpty, reason: '$i and $j');
      }
    }
    // And the good ones all have their turn.
    final Set<String> seen = days.expand((d) => d).toSet();
    final Iterable<Pill> good = PillBank.live.where((p) => p.pick > 0);
    expect(good.where((p) => seen.contains(p.id)).length, greaterThan(400));
  });

  test('three of the best judged a day, and none nobody chose', () {
    for (int i = 0; i < 60; i++) {
      final List<Pill> cards = wheelOn(_day(i), many: _many);
      expect(cards.where((p) => p.pick > 1), hasLength(3), reason: '$i');
      expect(cards.every((p) => p.pick > 0), isTrue, reason: '$i');
      // Eight cards, eight subjects, but for a day now and then.
      expect(cards.map((p) => p.topic).toSet().length, greaterThan(5));
      // The best of them in the evening.
      expect(cards[_many - 2].pick, 2);
    }
  });

  test('one read already makes room for another, and the rest stay', () {
    final DateTime day = _day(3);
    final List<Pill> built = wheelOn(day, many: _many);
    final Set<String> read = {built[1].id, built[6].id};
    final List<Pill> after = wheelOn(
      day,
      many: _many,
      left: (p) => read.contains(p.id),
    );
    expect(after, hasLength(_many));
    final Set<String> ids = {for (final Pill p in after) p.id};
    expect(ids.intersection(read), isEmpty);
    expect(
      ids.intersection({for (final Pill p in built) p.id}),
      hasLength(_many - 2),
    );
    // A reader who has read nearly all of them still has a full one.
    final List<Pill> left = PillBank.live.where((p) => p.pick == 1).toList();
    final Set<String> last = {for (final Pill p in left.take(9)) p.id};
    expect(
      wheelOn(day, many: _many, left: (p) => !last.contains(p.id)),
      hasLength(_many),
    );
  });

  test('the server’s own list goes round in its order', () {
    final List<String> ids = [
      for (final Pill p in PillBank.live.take(20)) p.id,
    ];
    final List<String> first = [
      for (int i = 0; i < 40; i++)
        for (final Pill p in wheelOn(_day(i), many: _many, named: ids)) p.id,
    ];
    expect(first.toSet(), ids.toSet());
    expect(wheelOn(_day(0), many: _many, named: ['no-such-card']), isEmpty);
  });
}
