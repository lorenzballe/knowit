// Text whose lines are as even as the width allows: as many lines as at
// the full width, never one more, and no word left alone on the last.
//
//   flutter test test/balanced_text_test.dart
import 'dart:ui' show LineMetrics;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/widgets/balanced_text.dart';
import 'package:astuto/widgets/fit_text.dart';

/// In the test face every letter and space is a square as wide as the type
/// is tall, so a width is a count of characters.
const TextStyle _style = TextStyle(fontSize: 10, height: 1);

Widget _in(double width, String text, {TextScaler? scaler}) => Directionality(
  textDirection: TextDirection.ltr,
  child: MediaQuery(
    data: MediaQueryData(textScaler: scaler ?? TextScaler.noScaling),
    child: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: width,
        child: BalancedText(text, style: _style),
      ),
    ),
  ),
);

Size _set(WidgetTester tester) => tester.getSize(find.byType(RichText));

void main() {
  testWidgets('a line that wraps by one word is broken evenly', (tester) async {
    // 24 characters in 22: "aaaa bbbb cccc dddd" over "eeee" as it was.
    await tester.pumpWidget(_in(220, 'aaaa bbbb cccc dddd eeee'));
    final Size set = _set(tester);
    expect(set.height, 20, reason: 'still two lines');
    expect(set.width, lessThanOrEqualTo(150));
    expect(set.width, greaterThanOrEqualTo(140));
  });

  testWidgets('a line that fits stays one line, at the full width', (
    tester,
  ) async {
    await tester.pumpWidget(_in(220, 'aaaa bbbb'));
    expect(_set(tester), const Size(220, 10));
  });

  testWidgets('it never takes a line more than the full width does', (
    tester,
  ) async {
    for (final String text in [
      'aaaa bbbb cccc dddd eeee ffff gggg',
      'a bb ccc dddd eeeee ffffff ggggggg',
      'aaaaaaaaaaaa bb',
    ]) {
      for (final double width in [60.0, 130.0, 170.0, 230.0]) {
        await tester.pumpWidget(_in(width, text));
        final TextPainter plain = TextPainter(
          text: TextSpan(text: text, style: _style),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: width);
        expect(_set(tester).height, plain.height, reason: '"$text" in $width');
        plain.dispose();
      }
    }
  });

  testWidgets('a word that fits is never broken for it', (tester) async {
    // "aaaaaaaa/a bbbbbb" is evener than "aaaaaaaaa/bbbbbb", and two lines
    // too: the longest word keeps its line.
    await tester.pumpWidget(_in(120, 'aaaaaaaaa bbbbbb'));
    final Size set = _set(tester);
    expect(set.height, 20);
    expect(set.width, inInclusiveRange(90, 91));
  });

  testWidgets('the reader\'s text size is counted in', (tester) async {
    // At twice the size, 24 characters take 48 of 44 across: still two
    // lines, broken evenly.
    await tester.pumpWidget(
      _in(440, 'aaaa bbbb cccc dddd eeee', scaler: const TextScaler.linear(2)),
    );
    final Size set = _set(tester);
    expect(set.height, 40);
    expect(set.width, lessThanOrEqualTo(300));
  });

  group('a title that may give of its size for a line', () {
    Future<Size> set(
      WidgetTester tester,
      String text, {
      double saves = 1,
      double least = 5,
    }) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 220,
              child: FitText(
                text,
                style: _style,
                maxLines: 4,
                minSize: least,
                balanced: true,
                savesLine: saves,
              ),
            ),
          ),
        ),
      );
      return _set(tester);
    }

    testWidgets('comes down where that saves one, and no further than it '
        'must', (tester) async {
      // 24 characters in 22 at ten: at nine they are 216 across.
      const String text = 'aaaa bbbb cccc dddd eeee';
      expect((await set(tester, text)).height, 20);
      expect((await set(tester, text, saves: .88)).height, 9);
      // 26 of them would want eight, and that would be seen.
      expect((await set(tester, '$text ff', saves: .88)).height, 20);
      expect((await set(tester, '$text ff', saves: .8)).height, 8);
    });

    testWidgets('and never under the least there is', (tester) async {
      const String text = 'aaaa bbbb cccc dddd eeee';
      expect((await set(tester, text, saves: .5, least: 9.5)).height, 20);
      expect((await set(tester, 'aaaa bbbb', saves: .5)).height, 10);
    });
  });

  group('ProseText', () {
    Future<List<LineMetrics>> lines(
      WidgetTester tester,
      double width,
      String text,
    ) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: ProseText(text, style: _style),
            ),
          ),
        ),
      );
      final TextPainter painter = TextPainter(
        text: const TextSpan(text: ''),
        textDirection: TextDirection.ltr,
      )..text = TextSpan(text: text, style: _style);
      painter.layout(maxWidth: _set(tester).width);
      return painter.computeLineMetrics();
    }

    testWidgets('a last word by itself is given company, on as many lines', (
      tester,
    ) async {
      final List<LineMetrics> set = await lines(
        tester,
        220,
        'aaaa bbbb cccc dddd eeee',
      );
      expect(set, hasLength(2));
      expect(set.last.width, greaterThanOrEqualTo(90));
      expect(set.first.width, greaterThan(120), reason: 'not broken evenly');
    });

    testWidgets('what ends well keeps the whole width', (tester) async {
      await lines(tester, 220, 'aaaa bbbb cccc dddd eeee ffff gggg');
      expect(_set(tester).width, 220);
      await lines(tester, 220, 'aaaa bbbb');
      expect(_set(tester), const Size(220, 10));
    });

    testWidgets('where no width would do, it is left as it was', (
      tester,
    ) async {
      final List<LineMetrics> set = await lines(
        tester,
        220,
        'aaaaaaaaaaaaaaaaaaaaaa bb',
      );
      expect(set, hasLength(2));
      expect(_set(tester).width, 220);
    });
  });

  testWidgets(
    'a headline kept to its lines is broken evenly while it is whole, '
    'and keeps the width where it must be cut',
    (tester) async {
      Future<Size> set(String text) async {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 220,
                child: FitText(
                  text,
                  style: _style,
                  minSize: 8,
                  ellipsis: true,
                  balanced: true,
                ),
              ),
            ),
          ),
        );
        return _set(tester);
      }

      final Size even = await set('aaaa bbbb cccc dddd eeee');
      expect(even.height, 20);
      expect(even.width, lessThanOrEqualTo(150));
      final Size cut = await set(List.filled(20, 'aaaa').join(' '));
      expect(cut.height, 16, reason: 'two lines of the smallest type');
      expect(cut.width, greaterThan(200));
    },
  );
}
