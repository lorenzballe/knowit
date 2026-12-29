// The cards on the landing page's first screen (tool/site/README.md): the
// drawn cards the phone there deals five of at every visit, touched and
// thrown away as in the app. Every one must be a card the app deals and draws
// with its own page, in the bank's own words, named for its subject, painted
// in the colour the app gives that subject and in the ink the app gives it
// (site/assets/pile.js; tool/site/hero_pool.py copies the words in).

import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/explore_mix.dart' show subjectKeyOf;
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/state/app_state.dart';

void main() {
  final String script = File('site/assets/pile.js').readAsStringSync();
  final String block = script.substring(
    script.indexOf('// @pool'),
    script.indexOf('// /@pool'),
  );
  // One card a line, written as JSON with its keys bare: quoted, it is JSON.
  final RegExp key = RegExp(r'([{,] )(id|s|m|c|first|q): ');
  final List<Map<String, Object?>> pool = [
    for (final String l in block.split('\n'))
      if (l.trimLeft().startsWith('{ id: '))
        jsonDecode(
          l
              .trim()
              .replaceAll(RegExp(r',$'), '')
              .replaceAllMapped(key, (m) => '${m[1]}"${m[2]}": '),
        ) as Map<String, Object?>,
  ];
  // Each subject's name, colour and ink, as the script has them.
  final Map<String, ({String name, String colour, String ink})> subjects = {
    for (final RegExpMatch m in RegExp(
      r"(\w+): \['([^']+)', '(#[0-9A-F]{6})', (DARK|LIGHT), [A-Z]+\]",
    ).allMatches(script))
      m.group(1)!: (name: m.group(2)!, colour: m.group(3)!, ink: m.group(4)!),
  };
  final RegExpMatch inks = RegExp(
    r"const DARK = '(\d+) (\d+) (\d+)', LIGHT = '(\d+) (\d+) (\d+)';",
  ).firstMatch(script)!;
  Color ink(int from) => Color.fromARGB(
        255,
        int.parse(inks.group(from)!),
        int.parse(inks.group(from + 1)!),
        int.parse(inks.group(from + 2)!),
      );
  final Map<String, Color> inkOf = {'DARK': ink(1), 'LIGHT': ink(4)};

  test('every card is read, and there are enough for ten visits', () {
    expect(pool, hasLength(RegExp(r'\{ id: ').allMatches(block).length));
    expect(pool.length, greaterThanOrEqualTo(50));
    expect({for (final c in pool) c['id']}, hasLength(pool.length));
    // A visit opens on one of the marked ones.
    expect(pool.where((c) => c['first'] == 1).length, greaterThanOrEqualTo(5));
  });

  for (final Map<String, Object?> c in pool) {
    final String id = c['id']! as String;
    test(id, () {
      final Pill? card = PillBank.byId(id);
      expect(card, isNotNull, reason: 'not in the bank');
      expect(
        PillBank.cards.any((p) => p.id == id),
        isTrue,
        reason: 'not dealt: retired, about a place, or a book',
      );
      expect(card!.mature, isFalse);
      expect(card.web, isNotNull, reason: 'not a drawn card');
      expect(card.web!.showable, isTrue, reason: 'its page asks for a newer app');
      // With a book's apostrophe, as the card's own page sets it.
      expect(c['q'], card.question.replaceAll("'", '’'));
      expect(File('web/cards/pages/$id.html').existsSync(), isTrue);
      expect(File('web/cards/thumbs/large/$id-front.webp').existsSync(), isTrue);

      final String subject = c['s']! as String;
      expect(subjectKeyOf(card), subject);
      final shown = subjects[subject]!;
      expect(shown.name, card.topic);
      expect(shown.colour, AppState.hexOf(card.color), reason: subject);
      expect(
        inkOf[shown.ink]!.computeLuminance() < .5,
        card.ink.computeLuminance() < .5,
        reason: '$subject: its ink',
      );
      // A ground of the page's own, where the bank says one.
      final Color? ground = card.web!.ground;
      if (ground != null) expect(c['c'], AppState.hexOf(ground));
    });
  }
}
