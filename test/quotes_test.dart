// The words are typed with straight quotes; the two typefaces draw them
// turned (tool/fonts/quotes.py). Held here in the engine the app runs on: a
// text typed straight is drawn, to the pixel, as the same text typed with a
// book's quotes.

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/theme.dart';

/// Typed, and how it must look: the cases of tool/fonts/quotes.py.
const Map<String, String> _cases = {
  "don't": 'don’t',
  "It's a circle": 'It’s a circle',
  "l'idea, dell'arte": 'l’idea, dell’arte',
  "Astute'un": 'Astute’un',
  "the students' names": 'the students’ names',
  "the painter's 'Impression', twice": 'the painter’s ‘Impression’, twice',
  "'Potatoes': the fries": '‘Potatoes’: the fries',
  "'small' is": '‘small’ is',
  "'About 2%': the fee": '‘About 2%’: the fee',
  "'30% off'": '‘30% off’',
  "a '3 nm' chip": 'a ‘3 nm’ chip',
  "the late '80s, Italia '90, Black '47 and":
      'the late ’80s, Italia ’90, Black ’47 and',
  "rock 'n' roll": 'rock ’n’ roll',
  "give 'em time": 'give ’em time',
  '"Compared to what?" is': '“Compared to what?” is',
  'He said "no."': 'He said “no.”',
  '("Fine")': '(“Fine”)',
  'the "\'70% chance\' trap"': 'the “‘70% chance’ trap”',
  "in 1987's film": 'in 1987’s film',
  'one line\n"Two" and \'three\'': 'one line\n“Two” and ‘three’',
};

const Color _black = Color(0xFF000000);

/// The app's own three hands, as the theme sets them.
final Map<String, TextStyle> _styles = {
  'a title': AppText.display(size: 30, spacing: -.6, color: _black),
  'a small title': AppText.display(size: 15, color: _black),
  'running words': AppText.body(size: 17, color: _black),
  'a small label': AppText.label(size: 13, color: _black),
};

/// The words as they are drawn, black on white, to the pixel.
Future<Uint8List> _drawn(TextSpan words) async {
  final TextPainter p = TextPainter(
    text: words,
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: 900);
  final ui.PictureRecorder r = ui.PictureRecorder();
  final Canvas c = Canvas(r);
  c.drawColor(const Color(0xFFFFFFFF), BlendMode.src);
  p.paint(c, const Offset(8, 8));
  final ui.Image i = await r.endRecording().toImage(920, 120);
  final ByteData d = (await i.toByteData())!;
  return d.buffer.asUint8List();
}

void main() {
  setUpAll(() async {
    for (final String f in const ['Fraunces', 'Figtree']) {
      final loader = FontLoader(f);
      loader.addFont(
        File('assets/fonts/$f.ttf')
            .readAsBytes()
            .then((b) => ByteData.sublistView(b)),
      );
      await loader.load();
    }
  });

  _styles.forEach((name, style) {
    testWidgets('$name draws the turned quotes', (t) async {
      await t.runAsync(() async {
        for (final MapEntry<String, String> c in _cases.entries) {
          final Uint8List typed = await _drawn(
            TextSpan(text: c.key, style: style),
          );
          final Uint8List book = await _drawn(
            TextSpan(text: c.value, style: style),
          );
          expect(typed, book, reason: '$name: ${c.key}');
        }
      });
    });
  });

  testWidgets('minutes and seconds stay as typed', (t) async {
    await t.runAsync(() async {
      final TextStyle s = _styles['running words']!;
      expect(
        await _drawn(TextSpan(text: '4\'33" of silence', style: s)),
        isNot(await _drawn(TextSpan(text: '4’33” of silence', style: s))),
      );
    });
  });

  testWidgets('an apostrophe after a word in another style is still one', (
    t,
  ) async {
    await t.runAsync(() async {
      final TextStyle s = _styles['running words']!;
      TextSpan name(String rest) => TextSpan(
        style: s,
        children: [
          TextSpan(
            text: 'Cage',
            style: s.copyWith(
              fontVariations: const [FontVariation('wght', 800)],
            ),
          ),
          TextSpan(text: rest),
        ],
      );
      expect(await _drawn(name("'s work")), await _drawn(name('’s work')));
      expect(await _drawn(name("', twice")), await _drawn(name('’, twice')));
    });
  });
}
