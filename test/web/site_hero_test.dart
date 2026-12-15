// The cards on the landing page's first screen (tool/site/README.md): the
// pool the page deals today's nine from, five on the phone's shelf and four
// around it, set in type as the app sets a question. Every one must be a
// card the app deals, a pick of three, with the bank's own words
// (tool/site/hero_pool.py copies them in), named for its subject as the
// page's script expects: the subject is read from the card's id, painted in
// the colour the page gives that subject, in the ink the app gives it.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/explore_mix.dart' show subjectKeyOf;
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/state/app_state.dart';

typedef _Entry = ({
  String id,
  String q,
  List<String> o,
  int c,
  String d,
  String k,
});

void main() {
  final String page = File('site/index.html').readAsStringSync();
  final int from = page.indexOf('// @pool');
  final int to = page.indexOf('// /@pool');
  final String block = page.substring(from, to);
  final String after = page.substring(to, page.indexOf('</script>', to));
  final String s = r'"((?:[^"\\]|\\.)*)"';
  final List<_Entry> pool = [
    for (final RegExpMatch m in RegExp(
      '\\{ id: $s, q: $s, o: \\[$s, $s, $s\\], c: (\\d), d: $s, k: $s \\}',
    ).allMatches(block))
      (
        id: jsonDecode('"${m.group(1)}"') as String,
        q: jsonDecode('"${m.group(2)}"') as String,
        o: [for (final int g in [3, 4, 5]) jsonDecode('"${m.group(g)}"') as String],
        c: int.parse(m.group(6)!),
        d: jsonDecode('"${m.group(7)}"') as String,
        k: jsonDecode('"${m.group(8)}"') as String,
      ),
  ];
  final Map<String, String> colours = {
    for (final RegExpMatch m in RegExp(
      r"(\w+): \['[^']+', '(#[0-9A-F]{6})'\]",
    ).allMatches(after))
      m.group(1)!: m.group(2)!,
  };
  final RegExpMatch? darkList = RegExp(r'const DARK = \[([^\]]*)\]').firstMatch(after);
  final Set<String> dark = {
    for (final RegExpMatch m in RegExp(r"'(\w+)'").allMatches(darkList?.group(1) ?? ''))
      m.group(1)!,
  };

  test('the pool is there, large enough for a different nine every day', () {
    // Every entry between the marks was read.
    expect(pool.length, RegExp(r'\{ id: ').allMatches(block).length);
    expect(pool.length, greaterThanOrEqualTo(54));
    expect({for (final e in pool) e.id}, hasLength(pool.length));
    // Nine a day, a different nine for at least six days running.
    expect(pool.length ~/ 9, greaterThanOrEqualTo(6));
    // Enough subjects for five different ones on the phone every day.
    expect(
      {for (final e in pool) e.id.split('-').first}.length,
      greaterThanOrEqualTo(9),
    );
    expect(darkList, isNotNull);
  });

  for (final _Entry e in pool) {
    test(e.id, () {
      final Pill? card = PillBank.byId(e.id);
      expect(card, isNotNull, reason: 'not in the bank');
      expect(
        PillBank.cards.any((p) => p.id == e.id),
        isTrue,
        reason: 'not dealt: retired, about a place, or a book',
      );
      expect(card!.mature, isFalse);
      final Challenge asked = card.challenge;
      expect(asked, isA<PickOne>(), reason: 'not a pick of three');
      final PickOne pick = asked as PickOne;
      expect(e.q, card.question);
      expect(e.o, pick.options);
      expect(e.c, pick.correct);
      expect(e.d, card.difficulty.name);
      expect(e.k, card.barMove);
      final String subject = e.id.split('-').first;
      expect(subjectKeyOf(card), subject);
      expect(colours[subject], AppState.hexOf(card.color), reason: subject);
      // Dark ink on a light colour, as the app inks the card.
      expect(
        dark.contains(subject),
        card.ink.computeLuminance() < 0.5,
        reason: '$subject: its ink',
      );
    });
  }
}
