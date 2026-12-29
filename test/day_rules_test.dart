// What every day is dealt by, whatever the mix and the taste
// (lib/data/day_rules.dart): the good cards first, the loved ones spread
// out, a card of a subject the reader loves every day, an easier day after
// days away or a bad one, and no five cards that are one card told five
// times. First rule by rule, then a month of mornings of the whole app.
//
//   flutter test test/day_rules_test.dart
//
// With SAY=1 in the environment the months print what each stretch of days
// was made of.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/daily.dart';
import 'package:astuto/data/day_rules.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/served.dart';

final DateTime _from = DateTime(2027, 1, 4);

/// Every subject on, [loves] at full and the others at half: the mix of a
/// reader who said what they love and touched nothing else.
Map<String, double> _mix(List<String> loves, {List<String>? also}) => {
  for (final String t in also ?? kTopics.keys)
    if (t != 'thinking') t: loves.contains(t) ? 1.0 : 0.5,
};

Set<String> _topicsOf(Map<String, double> mix) => {...mix.keys, 'thinking'};

/// [days] of the phone's dealer, one after the other, each day's cards read.
List<List<Pill>> _run(
  Map<String, double> mix, {
  required int days,
  DayRecipe Function(int day, Set<String> read)? recipe,
  int own = kPillsPerDay,
  Set<String> read = const {},
  int from = 0,
}) {
  final Set<String> seen = {...read};
  final List<List<Pill>> out = [];
  for (int d = 0; d < days; d++) {
    final Deal deal = dealDay(
      date: _from.add(Duration(days: d)),
      topics: _topicsOf(mix),
      weights: mix,
      mix: mix,
      exclude: seen,
      own: own,
      day: from + d,
      recipe: recipe?.call(d, seen) ?? const DayRecipe(loved: 1),
    );
    out.add(deal.cards);
    seen.addAll(deal.cards.map((p) => p.id));
  }
  return out;
}

int _marked(List<Pill> cards, bool Function(int) mark) =>
    cards.where((p) => mark(markOf(p))).length;

bool _hard(Pill p) => p.isGraded && p.difficulty == Difficulty.hard;

String _tally(List<List<Pill>> days) {
  double per(int Function(List<Pill>) of) =>
      days.fold(0, (n, d) => n + of(d)) / days.length;
  final int withLoved = days.where((d) => _marked(d, (m) => m >= 2) > 0).length;
  return 'loved ${per((d) => _marked(d, (m) => m >= 2)).toStringAsFixed(2)}'
      '  kept ${per((d) => _marked(d, (m) => m == 1)).toStringAsFixed(2)}'
      '  neither ${per((d) => _marked(d, (m) => m <= 0)).toStringAsFixed(2)}'
      '  a loved one on ${(100 * withLoved / days.length).round()}% of days'
      '  subjects ${per((d) => d.map((p) => p.topic).toSet().length).toStringAsFixed(1)}';
}

Future<AppState> _open(DateTime at, Map<String, Object> prefs) async {
  SharedPreferences.setMockInitialValues(prefs);
  final AppState app = AppState(
    clock: () => at,
    hasPermission: () async => false,
    askPermission: () async => false,
    arm: (_) async {},
    disarm: () async {},
    pushWidget: (_) async {},
  );
  await app.init();
  return app;
}

Future<Map<String, Object>> _kept() async {
  final SharedPreferences p = await SharedPreferences.getInstance();
  return {for (final String k in p.getKeys()) k: p.get(k)!};
}

/// The server, handing the same day to whoever asks.
class _Hands implements ServedStore {
  _Hands(this.cards);
  final List<Pill> cards;
  @override
  Future<ServedDay?> day(String uid, String date) async =>
      ServedDay(date: date, cards: cards, own: const {}, reviews: const {});
  @override
  Future<ServedDay?> askDay(String uid, String date, {required int tz}) =>
      day(uid, date);
  @override
  Future<ServedExplore?> explore(String uid) async => null;
  @override
  Future<List<Pill>> search(String query) async => const [];
}

/// The morning of a reader past the first week who loves [loves], opened on
/// the [five] the server dealt.
Future<AppState> _served(List<String> loves, List<Pill> five) async {
  final Served before = Served.instance;
  Served.useForTest(Served(storeOverride: _Hands(five), uidOverride: 'u'));
  addTearDown(() => Served.useForTest(before));
  final DateTime on = _from.add(const Duration(days: 20, hours: 9));
  final AppState app = await _open(on, {
    'knowit.onboarded': true,
    'knowit.firstDays': true,
    'knowit.loved': loves,
    'knowit.lovesSeeded': true,
    'knowit.topics': [..._mix(loves).keys, 'thinking'],
    'knowit.topicWeights': jsonEncode(_mix(loves)),
    'knowit.completedDates': [
      for (int back = 1; back <= 14; back++)
        dateKey(on.subtract(Duration(days: back))),
    ],
  });
  addTearDown(app.dispose);
  return app;
}

/// A reader's [days] mornings of the whole app, from the first, each opened
/// on what the last one left and read to its end.
Future<List<List<Pill>>> _live(
  List<String> loves, {
  required int days,
  bool plus = false,
}) async {
  Map<String, Object> prefs = {
    'knowit.onboarded': true,
    'knowit.firstDays': true,
    'knowit.loved': loves,
    'knowit.lovesSeeded': true,
    'knowit.plus': plus,
    'knowit.topics': [..._mix(loves).keys, 'thinking'],
    'knowit.topicWeights': jsonEncode(_mix(loves)),
  };
  final List<List<Pill>> out = [];
  for (int d = 0; d < days; d++) {
    final AppState app = await _open(
      _from.add(Duration(days: d, hours: 9)),
      prefs,
    );
    out.add([...app.todaysDeck]);
    while (!app.todayCompleted) {
      await app.advance();
    }
    prefs = await _kept();
    app.dispose();
  }
  return out;
}

void main() {
  setUp(() {
    PillBank.reset();
    resetCalendar();
  });
  tearDown(Remote.reset);

  const List<String> loves = ['space', 'history', 'psychology'];
  final bool say = Platform.environment['SAY'] == '1';

  group('good first', () {
    test('while a good card is unread on the mix, none that nobody has '
        'judged is dealt', () {
      for (final int own in [kPillsPerDay, kOwnCardsFree]) {
        final List<List<Pill>> days = _run(_mix(loves), days: 30, own: own);
        for (final (int d, List<Pill> day) in days.indexed) {
          expect(day, hasLength(kPillsPerDay));
          expect(
            _marked(day, (m) => m <= 0),
            0,
            reason: 'own $own, day $d: ${day.map((p) => p.id)}',
          );
        }
      }
    });

    test('off, how good a card is only weighs, as it did', () {
      final List<List<Pill>> days = _run(
        _mix(loves),
        days: 30,
        recipe: (_, _) => const DayRecipe(goodFirst: false),
      );
      expect(
        days.fold<int>(0, (n, d) => n + _marked(d, (m) => m <= 0)),
        greaterThan(20),
      );
    });

    test('a day keeps its shape: two questions, one of them its page marks, '
        'and three to read', () {
      for (final int own in [kPillsPerDay, kOwnCardsFree]) {
        for (final List<Pill> day in _run(_mix(loves), days: 30, own: own)) {
          expect(day.where((p) => p.asksSomething), hasLength(2));
          expect(day.where((p) => p.asksSomething && p.isGraded), isNotEmpty);
          expect(
            day.where((p) => p.challenge is TakeASide).length,
            lessThan(2),
          );
        }
      }
    });

    test('the last good cards thin out: never five one day and none the '
        'next', () {
      // Three subjects alone hold few good ones: they run out in the month.
      final List<List<Pill>> days = _run(_mix(loves, also: loves), days: 60);
      final List<int> good = [
        for (final List<Pill> d in days) _marked(d, (m) => m > 0),
      ];
      expect(good.first, 5);
      expect(good.last, lessThan(3), reason: '$good');
      for (int d = 1; d < good.length; d++) {
        expect(good[d - 1] - good[d], lessThanOrEqualTo(2), reason: '$good');
      }
    });

    test('goodToday: all while there are plenty, one of each at the end', () {
      expect(goodToday((asks: 100, reads: 100), asking: 2, telling: 3), (
        asks: 2,
        reads: 3,
      ));
      expect(goodToday((asks: 11, reads: 21), asking: 2, telling: 3), (
        asks: 2,
        reads: 3,
      ));
      expect(goodToday((asks: 10, reads: 20), asking: 2, telling: 3), (
        asks: 1,
        reads: 2,
      ));
      expect(goodToday((asks: 0, reads: 1), asking: 2, telling: 3), (
        asks: 1,
        reads: 1,
      ));
    });
  });

  group('the loved ones', () {
    test('are one a day past the first week, while the mix has one', () {
      for (final int own in [kPillsPerDay, kOwnCardsFree]) {
        final List<List<Pill>> days = _run(_mix(loves), days: 40, own: own);
        for (final (int d, List<Pill> day) in days.indexed) {
          expect(_marked(day, (m) => m >= 2), 1, reason: 'own $own, day $d');
        }
      }
    });

    test('are the ones that ask as often as the ones that tell, by what is '
        'left of each', () {
      final List<Pill> loved = [
        for (final List<Pill> day in _run(
          _mix(loves),
          days: 40,
          own: kOwnCardsFree,
        ))
          ...day.where((p) => markOf(p) >= 2),
      ];
      final int asks = loved.where((p) => p.asksSomething).length;
      expect(asks, inInclusiveRange(8, 34), reason: '$asks of ${loved.length}');
    });
  });

  group('the recipe of a day', () {
    test('the first week spends the loved ones, and then they are one a '
        'day', () {
      DayRecipe on(int day) =>
          recipeFor(day: day, firstWeek: 7, away: 1, rough: false);
      expect(on(0).loved, isNull);
      expect(on(6).loved, isNull);
      expect(on(7).loved, 1);
      expect(on(7).gentle, isFalse);
      expect(on(7).back, isFalse);
    });

    test('past three days away, a day of coming back: one loved card more, '
        'and nothing hard', () {
      DayRecipe after(int? away) =>
          recipeFor(day: 20, firstWeek: 7, away: away, rough: false);
      expect(after(3).back, isFalse);
      expect(after(3).loved, 1);
      expect(after(4).back, isTrue);
      expect(after(4).loved, 2);
      expect(after(4).gentle, isTrue);
      expect(after(null).back, isFalse);
    });

    test('a bad day is followed by an easier one, with as many loved', () {
      final DayRecipe r = recipeFor(
        day: 20,
        firstWeek: 7,
        away: 1,
        rough: true,
      );
      expect(r.gentle, isTrue);
      expect(r.back, isFalse);
      expect(r.loved, 1);
    });

    test('with the switch off nothing is asked of the loved ones', () {
      final DayRecipe r = recipeFor(
        day: 20,
        firstWeek: 7,
        away: 9,
        rough: false,
        goodFirst: false,
      );
      expect(r.goodFirst, isFalse);
      expect(r.loved, isNull);
      expect(r.gentle, isTrue);
    });

    test('a gentle day has hardly a hard question', () {
      int hard({required bool gentle}) => _run(
        _mix(loves),
        days: 40,
        recipe: (_, _) => DayRecipe(loved: 1, gentle: gentle),
      ).fold(0, (n, d) => n + d.where(_hard).length);
      final int plain = hard(gentle: false);
      final int gentle = hard(gentle: true);
      expect(plain, greaterThan(8), reason: '$plain');
      expect(gentle * 3, lessThan(plain), reason: '$gentle against $plain');
    });

    test('a card at least of a subject the reader loves, every day', () {
      final Set<String> theirs = {
        for (final String k in loves) kTopics[k]!.name,
      };
      for (final int own in [kPillsPerDay, kOwnCardsFree]) {
        final List<List<Pill>> days = _run(
          _mix(loves),
          days: 40,
          own: own,
          recipe: (_, _) => DayRecipe(loved: 1, claimed: loves.toSet()),
        );
        for (final (int d, List<Pill> day) in days.indexed) {
          expect(
            day.any((p) => theirs.contains(p.topic)),
            isTrue,
            reason: 'own $own, day $d: ${day.map((p) => p.topic)}',
          );
        }
      }
    });
  });

  group('never one card told five times', () {
    test('two of a genre, or a true or false beside another, are rare', () {
      ({int genres, int bools}) run(int percent) {
        if (percent != 100) {
          Remote.adopt(
            RemoteConfig(
              hash: 'variety-$percent',
              schema: kRemoteSchema,
              parts: {
                'app': {
                  'tunables': {'deal.variety': percent},
                },
              },
            ),
          );
        }
        int genres = 0, bools = 0;
        for (final List<Pill> day in _run(_mix(loves), days: 40)) {
          final List<String> g = [
            for (final Pill p in day)
              if (p.genre.isNotEmpty) p.genre,
          ];
          genres += g.length - g.toSet().length;
          if (day.where(trueOrFalse).length > 1) bools++;
        }
        return (genres: genres, bools: bools);
      }

      final ({int bools, int genres}) steered = run(100);
      final ({int bools, int genres}) free = run(0);
      expect(steered.genres, lessThan(6), reason: '$steered against $free');
      expect(steered.genres, lessThanOrEqualTo(free.genres));
      expect(steered.bools, lessThanOrEqualTo(free.bools));
    });

    test('besides: alike in genre, move and opening waits longest', () {
      final List<Pill> cards = PillBank.cards;
      final Pill a = cards.firstWhere(
        (p) => p.genre.isNotEmpty && p.principle != Principle.none,
      );
      final Pill far = cards.firstWhere(
        (p) =>
            p.genre != a.genre &&
            p.principle != a.principle &&
            p.hook != a.hook &&
            p.mood != a.mood &&
            !trueOrFalse(p),
      );
      expect(besides(far, a), 1);
      expect(besides(a, a), lessThan(0.2));
    });
  });

  group('a day the server dealt, opened on the phone', () {
    final Set<String> theirs = {for (final String k in loves) kTopics[k]!.name};
    // As the server deals it: good cards, of a subject each, one of them
    // loved.
    List<Pill> five(int Function(int i) mark, bool Function(Pill) of) {
      final List<Pill> out = [];
      for (int i = 0; i < kPillsPerDay; i++) {
        out.add(
          PillBank.cards.firstWhere(
            (p) =>
                markOf(p) == mark(i) &&
                of(p) &&
                p.place == null &&
                p.buildsOn.isEmpty &&
                out.every((q) => q.topic != p.topic && q.genre != p.genre),
          ),
        );
      }
      return out;
    }

    test(
      'stays as good as it came, with a card of a subject they love',
      () async {
        final List<Pill> dealt = five(
          (i) => i == 0 ? 2 : 1,
          (p) => !theirs.contains(p.topic),
        );
        final AppState app = await _served(loves, dealt);
        expect(app.dealtBy, isNot('phone'));
        final List<Pill> day = app.todaysDeck;
        expect(day, hasLength(kPillsPerDay));
        expect(_marked(day, (m) => m <= 0), 0);
        expect(_marked(day, (m) => m >= 2), 1);
        expect(day.where((p) => theirs.contains(p.topic)), isNotEmpty);
        // What came in took the place of a card or two, not of the day.
        final Set<String> came = {for (final p in dealt) p.id};
        expect(
          day.where((p) => came.contains(p.id)).length,
          greaterThanOrEqualTo(kPillsPerDay - AppState.kLovedADay),
        );
      },
    );

    test(
      'is the server\'s own where the subjects they love are in it',
      () async {
        final List<Pill> dealt = [
          ...five(
            (i) => i == 0 ? 2 : 1,
            (p) => !theirs.contains(p.topic),
          ).take(3),
          for (final String name in theirs.take(2))
            PillBank.cards.firstWhere((p) => p.topic == name && markOf(p) == 1),
        ];
        final AppState app = await _served(loves, dealt);
        expect(
          {for (final p in app.todaysDeck) p.id},
          {for (final p in dealt) p.id},
        );
      },
    );
  });

  group('a month of mornings of the whole app', () {
    for (final bool plus in [false, true]) {
      test('${plus ? 'Astute+' : 'the free plan'}: good cards every day, a '
          'loved one most days', () async {
        final List<List<Pill>> days = await _live(loves, days: 32, plus: plus);
        final Set<String> theirs = {
          for (final String k in loves) kTopics[k]!.name,
        };
        if (say) {
          for (final (int a, int b) in [(0, 3), (3, 7), (7, 14), (14, 32)]) {
            // ignore: avoid_print
            print(
              '${plus ? 'PLUS' : 'FREE'} days ${a + 1}-$b  '
              '${_tally(days.sublist(a, b))}',
            );
          }
        }
        final Set<String> met = {};
        for (final (int d, List<Pill> day) in days.indexed) {
          expect(day, hasLength(kPillsPerDay), reason: 'day $d');
          expect(day.where((p) => !met.add(p.id)), isEmpty, reason: 'day $d');
          expect(
            _marked(day, (m) => m <= 0),
            0,
            reason: 'day $d: ${day.map((p) => '${p.id} ${markOf(p)}')}',
          );
          expect(
            day.any((p) => theirs.contains(p.topic)),
            isTrue,
            reason: 'day $d: ${day.map((p) => p.topic)}',
          );
        }
        // The first week spends them; after it, one a day and no more.
        final List<List<Pill>> past = days.sublist(kShowcaseDays);
        expect(past.every((d) => _marked(d, (m) => m >= 2) <= 1), isTrue);
        expect(
          past.where((d) => _marked(d, (m) => m >= 2) == 1).length,
          greaterThanOrEqualTo(past.length - 2),
        );
      });
    }
  });
}
