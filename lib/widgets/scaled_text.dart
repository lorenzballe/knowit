import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'balanced_text.dart';

/// Type set as large as the box will take.
///
/// A card whose question is set at a fixed size looks designed only for the
/// question that happens to be the length it was designed around. Anything
/// shorter floats in a void, which is the single thing that makes a
/// full-bleed card read as a placeholder rather than a page. Sizing the type
/// to the space instead means a short question becomes a poster and a long
/// one stays readable, and the card is full either way.
class ScaledText extends StatelessWidget {
  final String text;

  /// [text] as it is drawn.
  String get _held => countsHeld(text);

  /// The band the type may move in, as the reader sees it. It never goes
  /// below [min]: past that, filling the box costs more than it buys and
  /// the text scrolls instead.
  final double min;
  final double max;

  /// Built at whatever size is chosen. A callback rather than a style so the
  /// optical-size axis and the tracking can follow the size, which is the
  /// whole reason a variable face is worth carrying.
  final TextStyle Function(double size) styleFor;

  final Alignment alignment;

  /// Whether its lines are broken evenly ([BalancedText]), so that the last
  /// is not a word on its own; never a line more for it.
  final bool even;

  /// Whether it takes only the height its words do, and not all it is given.
  final bool hug;

  const ScaledText({
    super.key,
    required this.text,
    required this.styleFor,
    this.min = 20,
    this.max = 46,
    this.alignment = Alignment.bottomLeft,
    this.even = false,
    this.hug = false,
  });

  /// Whether [text] at [size] fits [width] by [height] as it will be drawn:
  /// at the reader's text size, in the reader's direction, and with no word
  /// broken across two lines.
  ///
  /// Measured at a text size of one, the size chosen fitted the box only
  /// for a reader who never touched the setting: a step or two up, the
  /// question was drawn larger than it had been measured and was cut off
  /// in its own box. Measured without the style the words inherit
  /// ([inherited]), words in a style that leaves its spacing to the page
  /// were drawn wider than measured, ran a line longer, and were cut the
  /// same way.
  bool _fits(
    double size,
    double width,
    double height,
    TextScaler scaler,
    TextDirection direction,
    String longest,
    TextStyle inherited,
  ) {
    final TextStyle style = inherited.merge(styleFor(size));
    final painter = TextPainter(
      text: TextSpan(text: _held, style: style),
      textDirection: direction,
      textScaler: scaler,
    )..layout(maxWidth: width);
    final bool fits = painter.height <= height && painter.width <= width;
    painter.dispose();
    if (!fits) return false;
    // A word wider than the line is broken in the middle, which no size
    // should buy: "tempera / tures".
    final word = TextPainter(
      text: TextSpan(text: longest, style: style),
      textDirection: direction,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final bool whole = word.width <= width;
    word.dispose();
    return whole;
  }

  /// The longest word, as it sets: the one a narrow box breaks first.
  String _longestWord(TextDirection direction, TextStyle inherited) {
    String longest = '';
    double widest = 0;
    for (final String w in _held.split(RegExp(r'\s+'))) {
      final painter = TextPainter(
        text: TextSpan(text: w, style: inherited.merge(styleFor(max))),
        textDirection: direction,
        maxLines: 1,
      )..layout();
      if (painter.width > widest) {
        widest = painter.width;
        longest = w;
      }
      painter.dispose();
    }
    return longest;
  }

  /// The size [text] is set at [width] wide when its box gives it all the
  /// height it asks for: [max], or as large as lets its longest word keep
  /// to its line — found as the widget finds it, so a box made as tall as
  /// the text stands at this size holds it whole at this size.
  static double sizeFor(
    String text, {
    required TextStyle Function(double size) styleFor,
    required double min,
    required double max,
    required double width,
    required TextScaler scaler,
    required TextDirection direction,
    TextStyle inherited = const TextStyle(),
  }) => ScaledText(
    text: text,
    styleFor: styleFor,
    min: min,
    max: max,
  )._fit(width, double.maxFinite, scaler, direction, inherited);

  /// Largest size that still fits, to within a tenth of a point.
  ///
  /// Between [min] and [max] as sizes the reader sees: [max] grows with
  /// their text size where the box has room for it, and [min] does not, so
  /// a reader with larger text still gets the whole question, at the
  /// smallest size it was designed for, rather than a third of it.
  double _fit(
    double width,
    double height,
    TextScaler scaler,
    TextDirection direction,
    TextStyle inherited,
  ) {
    if (!width.isFinite || !height.isFinite || width <= 0 || height <= 0) {
      return min;
    }
    // The floor is [min] as the reader sees it, and as a last resort three
    // quarters of it: a long question at the largest text sizes did not fit
    // even at [min] and was cut, which no size should buy.
    final double floor = math.min(min, min * min / scaler.scale(min)) * 0.75;
    final String longest = _longestWord(direction, inherited);
    bool fits(double size) =>
        _fits(size, width, height, scaler, direction, longest, inherited);
    if (fits(max)) return max;
    var lo = floor;
    var hi = max;
    while (hi - lo > 0.1) {
      final mid = (lo + hi) / 2;
      if (fits(mid)) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return lo;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = _fit(
          constraints.maxWidth,
          constraints.maxHeight,
          MediaQuery.textScalerOf(context),
          Directionality.of(context),
          DefaultTextStyle.of(context).style,
        );
        // Measured against the bounded box, then rendered in a scroll view:
        // when it fits there is nothing to scroll, and when even [min] was
        // too big the question stays reachable instead of being clipped.
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: hug ? 0 : constraints.maxHeight,
            ),
            child: Align(
              alignment: alignment,
              child: even
                  ? BalancedText(text, style: styleFor(size))
                  : Text(_held, style: styleFor(size)),
            ),
          ),
        );
      },
    );
  }
}
