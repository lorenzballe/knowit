// The card that comes next in Explore's feed and in the deck past a card
// opened there (lib/data/next_cards.dart): good cards first, six in ten for
// the reader, never two alike close together, bent by what they open, keep
// and pass over; what the feed remembers (lib/explore/feed_memory.dart); and
// the deck that never ends, dealt so.
//
//   flutter test test/next_cards_test.dart
//
// With SAY=1 in the environment it prints what the first cards of a few
// readers' feeds are made of, beside the feed as it was.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/day_rules.dart';
import 'package:astuto/data/next_cards.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/data/score.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/data/video_cards.dart';
import 'package:astuto/explore/endless_deck.dart';
import 'package:astuto/explore/feed_memory.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';

final List<Pill> _bank = [
  for (final Pill p in PillBank.cards)
    if (videoCardOf(p) == null) p,
];

final Map<String, String> _keyOf = {
  for (final e in kTopics.entries) e.value.name: e.key,
};

/// Every subject on, [loves] at full and the others at half.
Map<String, double> _mix(List<String> loves) => {
  for (final String t in kTopics.keys)
    if (t != 'thinking') t: loves.contains(t) ? 1.0 : 0.5,
};

/// The first [n] cards of a stream for [who], who only looks.
List<Pill> _stream(
  FlowReader who,
  int n, {
  String seed = 'a day',
  bool oneSubject = false,
  bool tiles = false,
  List<Pill>? of,
}) {
  final NextCards next = NextCards(
    seed: seed,
    reader: () => who,
    oneSubject: oneSubject,
    tiles: tiles,
  );
  final List<Pill> left = [...of ?? _bank], out = [];
  while (out.length < n) {
    final Pill? p = next.of(left, before: out);
    if (p == null) break;
    left.remove(p);
    out.add(p);
  }
  return out;
}

Map<String, double> _taste(Map<String, double> points) => learnTaste(
  points,
  PillBank.byId,
  topicKey: (p) => _keyOf[p.topic],
  power: kTastePower.value.toDouble(),
);

int _of(List<Pill> cards, bool Function(Pill) yes) => cards.where(yes).length;

/// The genre with the most good cards.
String _richest() {
  final Map<String, int> size = {};
  for (final Pill p in _bank) {
    if (markOf(p) > 0 && p.genre.isNotEmpty) {
      size[p.genre] = (size[p.genre] ?? 0) + 1;
    }
  }
  return size.keys.reduce((a, b) => size[b]! > size[a]! ? b : a);
}

void main() {
  tearDown(Remote.reset);
  final bool say = Platform.environment['SAY'] == '1';

  group('the shares', () {
    test('of every hundred cards sixty are the reader\'s and twenty new to '
        'them, spread along the stream', () {
      final List<FlowPart> parts = [for (int i = 0; i < 100; i++) partAt(i)];
      expect(parts.where((p) => p == FlowPart.mine), hasLength(60));
      expect(parts.where((p) => p == FlowPart.fresh), hasLength(20));
      expect(parts.where((p) => p == FlowPart.everybody), hasLength(20));
      for (int i = 0; i + 10 <= 100; i++) {
        final Iterable<FlowPart> ten = parts.skip(i).take(10);
        expect(
          ten.where((p) => p == FlowPart.mine).length,
          inInclusiveRange(5, 7),
          reason: 'from $i',
        );
      }
    });

    test('the server moves them, and more than a hundred is a hundred', () {
      Remote.adopt(
        const RemoteConfig(
          hash: 'shares',
          schema: kRemoteSchema,
          parts: {
            'app': {
              'tunables': {'explore.forYouShare': 90, 'explore.newShare': 50},
            },
          },
        ),
      );
      final List<FlowPart> parts = [for (int i = 0; i < 100; i++) partAt(i)];
      expect(parts.where((p) => p == FlowPart.mine), hasLength(90));
      expect(parts.where((p) => p == FlowPart.fresh), hasLength(10));
    });
  });

  group('the stream', () {
    final List<String> loves = ['space', 'history', 'psychology'];
    final Set<String> loved = {for (final String t in loves) kTopics[t]!.name};

    test(
      'good cards before any nobody has judged, and never the same twice',
      () {
        final int good = _of(_bank, (p) => markOf(p) > 0);
        final List<Pill> cards = _stream(
          FlowReader.of(weights: _mix(loves)),
          good + 20,
        );
        expect({for (final p in cards) p.id}, hasLength(good + 20));
        expect(cards.take(good).every((p) => markOf(p) > 0), isTrue);
        expect(cards.skip(good).any((p) => markOf(p) > 0), isFalse);
      },
    );

    test('never two of a subject running, nor of a strand within eight', () {
      final List<Pill> cards = _stream(
        FlowReader.of(weights: _mix(loves)),
        200,
      );
      for (int i = 1; i < cards.length; i++) {
        expect(
          cards[i].topic,
          isNot(cards[i - 1].topic),
          reason: 'at $i: ${cards[i].id}',
        );
        for (int back = 1; back <= 8 && back <= i; back++) {
          if (cards[i].strand.isEmpty) break;
          expect(cards[i].strand, isNot(cards[i - back].strand));
        }
      }
    });

    test('more of what the reader loves, and still every subject', () {
      final List<Pill> theirs = _stream(
        FlowReader.of(weights: _mix(loves)),
        120,
      );
      final List<Pill> anyones = _stream(const FlowReader(), 120);
      final int more = _of(theirs, (p) => loved.contains(p.topic));
      expect(more, greaterThan(_of(anyones, (p) => loved.contains(p.topic))));
      expect(more, greaterThan(120 * .3));
      expect(more, lessThan(120 * .6));
      expect(
        {for (final p in theirs) p.topic}.length,
        greaterThanOrEqualTo(17),
      );
    });

    test('a genre liked comes up more, one thrown down less', () {
      final String genre = _richest();
      final Set<String> judged = {
        for (final Pill p
            in _bank.where((p) => p.genre == genre && markOf(p) <= 0).take(6))
          p.id,
      };
      expect(judged.length, greaterThan(2));
      final List<Pill> left = [
        for (final Pill p in _bank)
          if (!judged.contains(p.id)) p,
      ];
      int met(double points) => _of(
        _stream(
          FlowReader.of(
            weights: _mix(loves),
            taste: _taste({for (final String id in judged) id: points}),
          ),
          60,
          of: left,
        ),
        (p) => p.genre == genre,
      );
      expect(met(kLikedPoints), greaterThan(met(kThrownPoints)));
    });

    test('a card opened brings others like it in the next dozen, and the '
        'echo can be turned off from the server', () {
      final String genre = _richest();
      final Pill opened = _bank.firstWhere((p) => p.genre == genre);
      final List<Pill> left = [
        for (final Pill p in _bank)
          if (p != opened) p,
      ];
      int alike(List<Pill> reached) {
        int n = 0;
        for (int day = 0; day < 40; day++) {
          n += _of(
            _stream(
              FlowReader.of(weights: _mix(loves), reached: reached),
              12,
              seed: 'day $day',
              of: left,
            ),
            (p) => p.genre == genre,
          );
        }
        return n;
      }

      final int without = alike(const []), after = alike([opened]);
      expect(after, greaterThan(without * 1.3));
      Remote.adopt(
        const RemoteConfig(
          hash: 'no-echo',
          schema: kRemoteSchema,
          parts: {
            'app': {
              'tunables': {'explore.echo': 0},
            },
          },
        ),
      );
      expect(alike([opened]), without);
    });

    test('a subject that goes by unopened comes up less among tiles', () {
      final FlowReader who = FlowReader.of(weights: _mix(const ['economics']));
      int later({required bool tiles}) {
        int n = 0;
        for (int day = 0; day < 20; day++) {
          final List<Pill> cards = _stream(
            who,
            90,
            seed: 'day $day',
            tiles: tiles,
          );
          n += _of(cards.skip(40).toList(), (p) => p.topic == 'Economics');
        }
        return n;
      }

      // Nothing of the stream was opened, economics least of all: it was
      // laid the most.
      expect(later(tiles: true), lessThan(later(tiles: false)));
    });

    test('a subject turned off comes hardly ever, a genre turned off after '
        'all the rest', () {
      final Map<String, double> mix = _mix(loves)..remove('sport');
      final List<Pill> cards = _stream(FlowReader.of(weights: mix), 200);
      expect(_of(cards, (p) => p.topic == 'Sport'), lessThan(4));

      final String genre = _bank
          .firstWhere((p) => markOf(p) > 0 && p.genre.isNotEmpty)
          .genre;
      expect(
        _of(
          _stream(FlowReader.of(genresOff: {genre}), 300),
          (p) => p.genre == genre,
        ),
        0,
      );
    });

    test('what the feed showed before waits behind what it has not', () {
      final List<Pill> first = _stream(FlowReader.of(weights: _mix(loves)), 60);
      final Set<String> shown = {for (final p in first) p.id};
      final List<Pill> next = _stream(
        FlowReader.of(weights: _mix(loves), shown: shown),
        60,
        seed: 'the day after',
      );
      expect(next.any((p) => shown.contains(p.id)), isFalse);
      expect(next.every((p) => markOf(p) > 0), isTrue);
    });

    test('the same reader on the same day is dealt the same cards', () {
      FlowReader who() => FlowReader.of(weights: _mix(loves));
      expect(
        [for (final p in _stream(who(), 80)) p.id],
        [for (final p in _stream(who(), 80)) p.id],
      );
      expect([
        for (final p in _stream(who(), 80, seed: 'tomorrow')) p.id,
      ], isNot([for (final p in _stream(who(), 80)) p.id]));
    });

    test('on one subject\'s page: its good cards first, spread over its '
        'genres', () {
      final List<Pill> psychology = [
        for (final Pill p in _bank)
          if (p.topic == 'Psychology') p,
      ];
      final int good = _of(psychology, (p) => markOf(p) > 0);
      final List<Pill> cards = _stream(
        FlowReader.of(weights: _mix(loves)),
        60,
        oneSubject: true,
        of: psychology,
      );
      expect(cards.take(good).every((p) => markOf(p) > 0), isTrue);
      int running = 0;
      for (int i = 1; i < good; i++) {
        if (cards[i].genre == cards[i - 1].genre) running++;
      }
      expect(running, lessThanOrEqualTo(3));
    });

    test('a short question goes before a long one among tiles, whatever '
        'the subject, and the server can stop it', () {
      double cost(List<Pill> cards) =>
          cards.fold(0, (n, p) => n + headlineCost(p.question)) / cards.length;
      final FlowReader who = FlowReader.of(weights: _mix(loves));
      final double read = cost(_stream(who, 60));
      final List<Pill> tiles = _stream(who, 60, tiles: true);
      expect(cost(tiles), lessThan(read - .5));
      // Not one subject's questions, the shortest: as many subjects as ever.
      expect({for (final p in tiles) p.topic}.length, greaterThan(16));
      Remote.adopt(
        const RemoteConfig(
          hash: 'no-headlines',
          schema: kRemoteSchema,
          parts: {
            'app': {
              'tunables': {'explore.headlines': 0},
            },
          },
        ),
      );
      expect(cost(_stream(who, 60, tiles: true)), greaterThan(read - .4));
    });

    test('what the first cards are made of', () {
      String tally(List<Pill> cards, List<String> loves) {
        final Set<String> names = {for (final t in loves) kTopics[t]!.name};
        return 'good ${_of(cards, (p) => markOf(p) > 0)}'
            '  of the subjects they love ${_of(cards, (p) => names.contains(p.topic))}'
            '  subjects ${{for (final p in cards) p.topic}.length}'
            '  headlines ${_of(cards, (p) => headlineCost(p.question) <= 1)}'
            '  two of a subject running '
            '${[for (int i = 1; i < cards.length; i++) i].where((i) => cards[i].topic == cards[i - 1].topic).length}';
      }

      for (final List<String> loves in [
        ['space', 'history', 'psychology'],
        ['economics', 'technology', 'sport'],
        ['art', 'language', 'cinema'],
      ]) {
        final List<Pill> cards = _stream(
          FlowReader.of(weights: _mix(loves)),
          60,
          tiles: true,
        );
        if (say) {
          final Stopwatch watch = Stopwatch()..start();
          _stream(FlowReader.of(weights: _mix(loves)), 200, tiles: true);
          // ignore: avoid_print
          print(
            '${loves.join(', ')}: ${tally(cards, loves)}'
            '  ms a card ${(watch.elapsedMicroseconds / 200000).toStringAsFixed(2)}',
          );
        }
        expect(_of(cards, (p) => markOf(p) > 0), 60);
      }
    });
  });

  group('the feed\'s memory', () {
    test('is read back as it was written, and nonsense is no memory', () {
      final FeedMemory m = FeedMemory(dealt: '2026-12-29')
        ..pages['feed|'] = [
          (shape: 'posters', cards: ['a', 'b']),
          (shape: 'tallLeft', cards: ['c', 'd', 'e']),
        ]
        ..before.addAll(['x', 'y']);
      final FeedMemory back = FeedMemory.decode(m.encode());
      expect(back.dealt, m.dealt);
      expect(back.before, ['x', 'y']);
      final List<BandNote> bands = back.bandsOf('feed|', dealt: '2026-12-29');
      expect([for (final b in bands) b.shape], ['posters', 'tallLeft']);
      expect(bands.last.cards, ['c', 'd', 'e']);
      // Another day's bands are not this one's.
      expect(back.bandsOf('feed|', dealt: '2026-12-30'), isEmpty);
      for (final String? raw in [null, '', 'no', '[1]', '{"pages": 3}']) {
        expect(FeedMemory.decode(raw).pages, isEmpty, reason: '$raw');
      }
    });

    test('a new day turns what was laid into what was shown, once each, the '
        'last ones kept', () {
      final FeedMemory m = FeedMemory(dealt: 'one')
        ..pages['feed|'] = [
          (shape: 'pair', cards: ['c', 'a']),
        ]
        ..before.addAll(['a', 'b']);
      expect(m.turnTo('one', keep: 10), isFalse);
      expect(m.turnTo('two', keep: 2), isTrue);
      expect(m.pages, isEmpty);
      expect(m.before, ['c', 'a']);
      expect(m.turnTo('three', keep: 0), isTrue);
      expect(m.before, isEmpty);
    });
  });

  group('the deck that never ends', () {
    final FlowReader who = FlowReader.of(weights: _mix(const ['history']));

    test('good cards near the row, then good cards from further off, before '
        'any nobody has judged', () {
      final Pill seed = _bank.firstWhere(
        (p) => p.topic == 'Economics' && markOf(p) > 0,
      );
      final EndlessDeal deal = EndlessDeal(
        shelf: [seed],
        done: (_) => false,
        bank: _bank,
        reader: () => who,
      );
      final List<Pill> got = [for (int i = 0; i < 25; i++) ...deal.next(4)];
      expect(got.every((p) => markOf(p) > 0), isTrue);
      expect({for (final p in got) p.id}, hasLength(100));
      // More of the row's subject than of any other the reader asked no
      // more of.
      final Map<String, int> by = {};
      for (final Pill p in got.take(40)) {
        by[p.topic] = (by[p.topic] ?? 0) + 1;
      }
      final int near = by.remove('Economics')!;
      by.remove('History');
      expect(near, greaterThan(by.values.reduce((a, b) => a > b ? a : b)));
    });

    test('opened on a subject\'s page it stays in the subject while a card '
        'of it is unread, the good ones first', () {
      final List<Pill> cinema = [
        for (final Pill p in _bank)
          if (p.topic == 'Cinema') p,
      ];
      final EndlessDeal deal = EndlessDeal(
        shelf: [cinema.first],
        done: (_) => false,
        bank: _bank,
        reader: () => who,
        within: 'Cinema',
      );
      final List<Pill> got = deal.next(cinema.length + 10);
      expect(
        got.take(cinema.length - 1).every((p) => p.topic == 'Cinema'),
        isTrue,
      );
      final int good = _of(cinema.skip(1).toList(), (p) => markOf(p) > 0);
      expect(got.take(good).every((p) => markOf(p) > 0), isTrue);
      expect(got.last.topic, isNot('Cinema'));
      expect(markOf(got.last), greaterThan(0));
    });

    test('never runs out, never a card twice in a round, nor one just read '
        'at the start of the next', () {
      final List<Pill> pool = _bank.take(40).toList();
      final EndlessDeal deal = EndlessDeal(
        shelf: pool.take(5).toList(),
        done: (_) => false,
        bank: pool,
        reader: () => who,
      );
      final List<String> first = [for (final p in deal.next(35)) p.id];
      expect(first.toSet(), hasLength(35));
      expect(
        first.toSet().intersection({for (final p in pool.take(5)) p.id}),
        isEmpty,
      );
      final List<String> second = [for (final p in deal.next(5)) p.id];
      expect(second.toSet().intersection(first.skip(35 - 12).toSet()), isEmpty);
      for (int i = 0; i < 50; i++) {
        expect(deal.next(7), hasLength(7));
      }
    });

    test('the cards read come after all the others, the longest ago first', () {
      final List<Pill> pool = _bank.take(30).toList();
      final Map<String, int> on = {
        for (final (int i, Pill p) in pool.take(10).indexed) p.id: 100 - i,
      };
      final EndlessDeal deal = EndlessDeal(
        shelf: const [],
        done: (p) => on.containsKey(p.id),
        lastSeen: (p) => on[p.id],
        bank: pool,
        reader: () => who,
      );
      final List<Pill> got = deal.next(30);
      expect(got.take(20).any((p) => on.containsKey(p.id)), isFalse);
      expect(
        [for (final p in got.skip(20)) on[p.id]],
        [for (int day = 91; day <= 100; day++) day],
      );
    });
  });
}
