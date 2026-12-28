/// What a step of ten cards opens on, and how the rest of it follows.
library;

import 'package:astuto/data/card_json.dart';
import 'package:astuto/data/genres.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/explore/blocks/core/paths_block.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:flutter_test/flutter_test.dart';

final Genre _theme = kGenres['economics']!.first;

Pill _card(String id, String level, {int pick = 0, String strand = 's'}) =>
    cardFromJson({
      ...cardToJson(PillBank.live.firstWhere((p) => p.isGraded && !p.hasPage)),
      'id': id,
      'genre': _theme.id,
      'strand': '${_theme.id}.$strand',
      'difficulty': level,
      'pick': pick,
    });

List<List<String>> _parts(List<Pill> bank) => [
  for (final CardPath p in partsOf(_theme, 'economics', bank))
    [for (final Pill c in p.cards) c.id],
];

void main() {
  tearDown(Remote.reset);

  /// Twenty cards of a theme: ten easy, ten medium, each of a thing apart.
  List<Pill> twenty({Map<String, int> picks = const {}}) => [
    for (int i = 0; i < 20; i++)
      _card(
        'c${i.toString().padLeft(2, '0')}',
        i < 10 ? 'easy' : 'medium',
        pick: picks['c${i.toString().padLeft(2, '0')}'] ?? 0,
        strand: 's$i',
      ),
  ];

  test('every ten opens on the best, then goes from easy to hard', () {
    final List<List<String>> parts = _parts(
      twenty(picks: {'c15': 2, 'c07': 1, 'c18': 2, 'c03': 1}),
    );
    expect(parts.first.take(3), ['c15', 'c18', 'c00']);
    expect(parts.last.take(2), ['c03', 'c07']);
    expect(parts.expand((p) => p).toSet(), hasLength(20));
  });

  test('a hard card never opens a ten, however good', () {
    final List<Pill> bank = [
      ...twenty(),
      _card('best-and-hard', 'hard', pick: 2, strand: 'h'),
    ];
    expect(_parts(bank).first.first, 'c00');
  });

  test('two on the same thing are never in a row while another waits', () {
    final List<Pill> bank = [
      for (int i = 0; i < 5; i++) _card('a$i', 'easy', strand: 'a'),
      for (int i = 0; i < 5; i++) _card('b$i', 'easy', strand: 'b'),
    ];
    expect(_parts(bank).single, [
      'a0', 'b0', 'a1', 'b1', 'a2', 'b2', 'a3', 'b3', 'a4', 'b4', //
    ]);
  });

  test('the document has the last word on what a ten opens on', () {
    Remote.adopt(
      RemoteConfig(
        hash: 'test',
        schema: 1,
        parts: {
          'paths': {
            'first': {
              _theme.id: ['c12', 'not-in-the-bank', 'c04'],
              '${_theme.id}/2': ['c19'],
            },
          },
        },
      ),
    );
    final List<List<String>> parts = _parts(twenty(picks: {'c15': 2}));
    expect(parts.first.take(3), ['c12', 'c04', 'c00']);
    expect(parts.last.first, 'c19');
    expect(parts.expand((p) => p).toSet(), hasLength(20));
  });

  test('fewer than ten cards are no path', () {
    expect(_parts(twenty().take(9).toList()), isEmpty);
  });
}
