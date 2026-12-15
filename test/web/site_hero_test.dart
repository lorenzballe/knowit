// The cards on the landing page's first screen (tool/site/README.md): the
// pool the page deals today's nine from, five on the phone's shelf and four
// around it, set in type as the app sets a question. Every one must be a
// card the app deals, a pick of three, with the bank's own words and,
// turned over, its answer and its chart
// (tool/site/hero_pool.py copies them in), named for its subject as the
// page's script expects: the subject is read from the card's id, painted in
// the colour the page gives that subject, in the ink the app gives it.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/explore_mix.dart' show subjectKeyOf;
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/models/diagram.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/state/app_state.dart';

typedef _Entry = ({
  String id,
  String q,
  List<String> o,
  int c,
  String d,
  String k,
  String a,
  Map<String, Object?>? g,
});

void main() {
  final String page = File('site/index.html').readAsStringSync();
  final int from = page.indexOf('// @pool');
  final int to = page.indexOf('// /@pool');
  final String block = page.substring(from, to);
  final String after = page.substring(to, page.indexOf('</script>', to));
  // One card a line, written as JSON with its keys bare: quoted, it is JSON.
  final RegExp key = RegExp(r'([{,\[] ?)(id|q|o|c|d|k|a|g|t|u|r|n): ');
  final List<_Entry> pool = [
    for (final String l in block.split('\n'))
      if (l.trimLeft().startsWith('{ id: '))
        (() {
          final String json = l
              .trim()
              .replaceAll(RegExp(r',$'), '')
              .replaceAllMapped(key, (m) => '${m[1]}"${m[2]}": ');
          final Map<String, Object?> m = jsonDecode(json) as Map<String, Object?>;
          return (
            id: m['id']! as String,
            q: m['q']! as String,
            o: (m['o']! as List<Object?>).cast<String>(),
            c: m['c']! as int,
            d: m['d']! as String,
            k: m['k']! as String,
            a: m['a']! as String,
            g: m['g'] as Map<String, Object?>?,
          );
        })(),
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

  // The drawn ones (hero_pool.py, PAGES): one in front on the phone every
  // day, the bank's own page, live once in front.
  final int pFrom = page.indexOf('// @pages');
  final int pTo = page.indexOf('// /@pages');
  final List<Map<String, Object?>> drawn = [
    for (final String l in page.substring(pFrom, pTo).split('\n'))
      if (l.trimLeft().startsWith('{ p: '))
        jsonDecode(
          l
              .trim()
              .replaceAll(RegExp(r',$'), '')
              .replaceAllMapped(RegExp(r'([{,] ?)(p|q|l): '), (m) => '${m[1]}"${m[2]}": '),
        ) as Map<String, Object?>,
  ];

  test('a drawn card for every day', () {
    expect(pFrom, greaterThan(0));
    expect(drawn.length, greaterThanOrEqualTo(pool.length ~/ 9));
    expect({for (final d in drawn) d['p']}, hasLength(drawn.length));
  });

  for (final Map<String, Object?> d in drawn) {
    test('drawn: ${d['p']}', () {
      final String id = d['p']! as String;
      final Pill? card = PillBank.byId(id);
      expect(card, isNotNull, reason: 'not in the bank');
      expect(PillBank.cards.any((p) => p.id == id), isTrue, reason: 'not dealt');
      expect(card!.mature, isFalse);
      expect(card.web, isNotNull, reason: 'not a drawn card');
      expect(card.web!.showable, isTrue);
      expect(card.web!.ground, isNull, reason: 'drawn on its subject, as the page paints it');
      expect(d['q'], card.question);
      expect(d['l'], card.web!.label);
      expect(File('web/cards/pages/$id.html').existsSync(), isTrue);
      expect(File('web/cards/thumbs/large/$id-front.webp').existsSync(), isTrue);
      final String subject = id.split('-').first;
      expect(subjectKeyOf(card), subject);
      expect(colours[subject], AppState.hexOf(card.color), reason: subject);
    });
  }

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
      // Turned over: the answer in the bank's words, and its chart, drawn
      // as the app draws bars or a split, from the bank's own figures.
      expect(e.a, card.answer);
      final Diagram? drawn = card.diagram;
      if (drawn is BarsDiagram || drawn is SplitDiagram) {
        expect(e.g, isNotNull, reason: 'its chart is left out');
        final List<DiagramItem> items = drawn is BarsDiagram
            ? drawn.items
            : (drawn as SplitDiagram).parts;
        expect(e.g!['t'], drawn is BarsDiagram ? 'bars' : 'split');
        expect(e.g!['u'], drawn is BarsDiagram ? drawn.unit : (drawn as SplitDiagram).unit);
        expect(e.g!['n'], drawn!.caption);
        if (drawn is BarsDiagram) expect(drawn.log, isFalse, reason: 'drawn on a straight axis');
        final List<Object?> rows = e.g!['r']! as List<Object?>;
        expect(rows, hasLength(items.length));
        for (int i = 0; i < items.length; i++) {
          final List<Object?> row = rows[i]! as List<Object?>;
          expect(row[0], items[i].label);
          expect((row[1]! as num).toDouble(), items[i].value);
          expect(row.length == 3, items[i].highlight, reason: items[i].label);
        }
      } else {
        expect(e.g, isNull, reason: 'a chart the app does not draw on the card');
      }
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
