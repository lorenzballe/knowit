import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/pill.dart';
import '../remote/widget_knobs.dart';
import '../theme.dart';
import 'small_print.dart';
import 'subject_icon.dart';

/// Two of the home-screen widgets as the phone draws them, the card across
/// it and the streak beside it, for the sheet that offers them
/// (widget_ask.dart).
///
/// The widgets themselves are the phone's own and cannot be put on a page of
/// the app (ios/AstutWidget/AstutWidgetViews.swift; Android's
/// android/app/src/main/kotlin/com/astuto/app). These are set with the same
/// measures, by the same rule and on the same numbers from the server
/// ([WidgetKnobs]), at the size the phone gives a widget: what the reader is
/// shown is what arrives. Change one, change the three.
///
/// The words keep to the size the widget has them at, whatever the reader's
/// text size: the widget does.

/// The size the phone gives a widget, in points.
abstract final class HomeWidgetSize {
  /// The one across the screen, by the phone's own screen, as an iPhone
  /// has them. An Android phone sizes its own, and near these.
  static Size medium(Size screen) => switch (screen.width) {
    >= 428 => const Size(364, 170),
    >= 414 => const Size(360, 169),
    >= 390 => const Size(338, 158),
    >= 360 => screen.height < 700 ? const Size(321, 148) : const Size(329, 155),
    _ => const Size(292, 141),
  };

  /// The square one: as tall as the other, so two of them stand under it.
  static Size small(Size screen) => Size.square(medium(screen).height);
}

/// The app's cream and its paper at night, as the widgets have them, and the
/// ground of a hard card (hard_ring.dart).
const Color _cream = Color(0xFFF2F1EC);
const Color _night = Color(0xFF141416);
const Color _hard = Color(0xFF0B0B0D);
const Color _flame = Color(0xFFFF7A1A);

/// The margin a widget keeps, and how round the phone cuts its corners.
const double _margin = 16;
const double _corner = 23;

/// The day's next card on a widget: its subject over its question, the
/// question whole and as large as the room takes, and a foot with the streak
/// and the day's five where the question leaves it one.
class HomeCardFace extends StatelessWidget {
  const HomeCardFace({
    super.key,
    required this.card,
    required this.subject,
    required this.size,
    required this.foot,
    this.dots = const [],
    this.hard = false,
  });

  final Pill card;

  /// Its subject's name in the reader's language.
  final String subject;
  final Size size;

  /// The line at the foot: the days in a row.
  final String foot;

  /// The day's five, read or not.
  final List<bool> dots;

  /// Drawn dark and ringed in its colour, as the app draws a hard card.
  final bool hard;

  @override
  Widget build(BuildContext context) {
    final Color ink = hard ? _cream : card.ink;
    final Color name = hard ? card.color : quietInk(ink, 0.72);
    final _Plan plan = _Plan.of(card.question, size);
    final _Step step = plan.step;
    final double head = WidgetKnobs.kHead.value.toDouble();
    return Container(
      width: size.width,
      height: size.height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: card.color,
        borderRadius: BorderRadius.circular(_corner),
      ),
      child: Stack(
        children: [
          if (hard)
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _hard,
                    borderRadius: BorderRadius.circular(_corner - 2),
                  ),
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.all(step.edge),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (step.head && head > 0) ...[
                  _Head(
                    mark: SubjectIcon(
                      subject: card.topic,
                      size: head + 3,
                      ink: name,
                    ),
                    name: subject,
                    size: head,
                    color: name,
                  ),
                  SizedBox(height: step.gap),
                ],
                // One part of the room left over above the question and two
                // below, where the eye lands on a page.
                SizedBox(height: (plan.down - plan.words.height) * 0.33),
                _Words(plan.words, ink),
                const Spacer(),
                if (step.foot && WidgetKnobs.kFoot.value > 0)
                  _Foot(text: foot, dots: dots, color: quietInk(ink, 0.72)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The days in a row on a widget, large, and the week under them: seven
/// dots, filled for a day read through, the last one the day's own.
class HomeStreakFace extends StatelessWidget {
  const HomeStreakFace({
    super.key,
    required this.streak,
    required this.title,
    required this.week,
    required this.size,
  });

  final int streak;

  /// "Day streak", in the reader's language.
  final String title;

  /// The seven days, oldest first: read through or not, and the day's
  /// initial.
  final List<(bool, String)> week;
  final Size size;

  static const double _dot = 10;

  @override
  Widget build(BuildContext context) {
    final double name = math.max(WidgetKnobs.kHead.value.toDouble(), 11);
    final double across = size.width - 2 * _margin;
    final double wide = _wide('$streak', _numeral(62));
    // Under the flame and over the first day, a numeral's own air at its
    // left taken off.
    final double numeral = math.min(62, 62 * across / math.max(wide, 1));
    return Container(
      width: size.width,
      height: size.height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _night,
        borderRadius: BorderRadius.circular(_corner),
      ),
      child: Stack(
        children: [
          // Two of the paywall's lights: teal beside the corner, violet
          // from it.
          for (final (Alignment at, double reach, Color light) in [
            (const Alignment(-0.6, -1), 110.0, const Color(0x332DE0D2)),
            (const Alignment(0.8, -0.9), 140.0, const Color(0x618B6CFF)),
          ])
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: at,
                    radius: reach / size.shortestSide,
                    colors: [light, light.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(_margin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Head(
                  mark: Icon(
                    Icons.local_fire_department_rounded,
                    size: name + 3,
                    color: _flame,
                  ),
                  name: title,
                  size: name,
                  color: _cream.withValues(alpha: 0.92),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Transform.translate(
                      offset: const Offset(-2, 0),
                      child: Text(
                        '$streak',
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.visible,
                        textScaler: TextScaler.noScaling,
                        style: _numeral(numeral).copyWith(
                          height: 1,
                          leadingDistribution: TextLeadingDistribution.even,
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final (int i, (bool read, String initial))
                        in week.indexed)
                      SizedBox(
                        width: _dot,
                        height: _dot + 17,
                        child: Column(
                          children: [
                            _Dot(
                              size: _dot,
                              full: read,
                              stroke: i == 6 ? 1.7 : 1.4,
                              color: _cream.withValues(
                                alpha: read
                                    ? 1
                                    : i == 6
                                    ? 0.92
                                    : 0.4,
                              ),
                            ),
                            const SizedBox(height: 4),
                            SizedBox(
                              height: 13,
                              child: OverflowBox(
                                maxWidth: 24,
                                child: Text(
                                  initial,
                                  maxLines: 1,
                                  softWrap: false,
                                  textScaler: TextScaler.noScaling,
                                  style: AppText.body(
                                    size: 10.5,
                                    weight: FontWeight.w600,
                                    height: 1,
                                    color: _cream.withValues(
                                      alpha: i == 6 ? 0.95 : 0.62,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static TextStyle _numeral(double size) => AppText.display(
    size: size,
    weight: FontWeight.w600,
    spacing: -2,
    color: _cream,
  );
}

/// The row every widget opens on: a mark, and a name three points smaller.
class _Head extends StatelessWidget {
  const _Head({
    required this.mark,
    required this.name,
    required this.size,
    required this.color,
  });

  final Widget mark;
  final String name;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: size + 3,
    child: Row(
      children: [
        // The drawings keep a little air at their left: taken off, the mark
        // stands over the question's first letter.
        Transform.translate(offset: const Offset(-1.5, 0), child: mark),
        const SizedBox(width: 4.5),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              name,
              maxLines: 1,
              softWrap: false,
              textScaler: TextScaler.noScaling,
              style: AppText.body(
                size: size,
                weight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// The line at the card's foot, and what it ends on: the day's five, or the
/// app's name.
class _Foot extends StatelessWidget {
  const _Foot({required this.text, required this.dots, required this.color});

  final String text;
  final List<bool> dots;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final double size = WidgetKnobs.kFoot.value.toDouble();
    final int end = WidgetKnobs.kFootEnd.value;
    return SizedBox(
      height: size + 3,
      child: Row(
        children: [
          Transform.translate(
            offset: const Offset(-1.5, 0),
            child: Icon(
              Icons.local_fire_department_rounded,
              size: size + 2,
              color: color,
            ),
          ),
          const SizedBox(width: 2.5),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                text,
                maxLines: 1,
                softWrap: false,
                textScaler: TextScaler.noScaling,
                style: AppText.body(
                  size: size,
                  weight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ),
          if (end == 1)
            for (final bool read in dots) ...[
              const SizedBox(width: 5),
              _Dot(size: 8, full: read, stroke: 1.4, color: color),
            ]
          else if (end == 2)
            Text(
              'Astute',
              maxLines: 1,
              softWrap: false,
              textScaler: TextScaler.noScaling,
              style: AppText.display(size: size + 1.5, color: color),
            ),
        ],
      ),
    );
  }
}

/// A dot, full or a ring inside its own edge.
class _Dot extends StatelessWidget {
  const _Dot({
    required this.size,
    required this.full,
    required this.stroke,
    required this.color,
  });

  final double size;
  final bool full;
  final double stroke;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: full ? color : null,
      border: full ? null : Border.all(color: color, width: stroke),
    ),
  );
}

/// A set question, line by line as it was measured.
class _Words extends StatelessWidget {
  const _Words(this.set, this.color);

  final _Setting set;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final String line in set.lines)
        SizedBox(
          height: set.pitch,
          child: Text(
            line,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.visible,
            textScaler: TextScaler.noScaling,
            style: _question(set.size).copyWith(
              color: color,
              height: set.pitch / set.size,
              leadingDistribution: TextLeadingDistribution.even,
            ),
          ),
        ),
    ],
  );
}

/// The display face as a widget's question wears it: the app's own tracking
/// (pill_card.dart) from the least size a card there is set at, and less and
/// less under it, or small letters clot.
TextStyle _question(double size) => AppText.display(
  size: size,
  weight: FontWeight.w600,
  spacing: size >= 21
      ? -0.4 - 0.028 * size
      : -0.15 - 0.093 * math.max(0, size - 12),
);

double _wide(String text, TextStyle style) {
  final TextPainter ruler = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
  final double wide = ruler.width;
  ruler.dispose();
  return wide;
}

/// A question broken into the lines it is drawn in, and their size.
class _Setting {
  const _Setting(this.lines, this.size, this.pitch);

  final List<String> lines;
  final double size;

  /// The height of a line.
  final double pitch;

  double get height => lines.length * pitch;

  /// [text] at the largest size from [most] down to [least] at which all of
  /// it stands in [room], a word broken nowhere but at a hyphen and only
  /// where nothing else will do; null where none does, unless [anyway].
  static _Setting? fit(
    String text,
    Size room, {
    required double most,
    required double least,
    bool anyway = false,
  }) {
    final double air = WidgetKnobs.kAir.value / 100;
    double size = math.max(most, least);
    while (true) {
      final bool last = size <= least;
      final List<String>? lines = _lines(text, size, room.width - 1);
      if (lines != null && lines.length * size * air <= room.height + 0.01) {
        return _Setting(lines, size, size * air);
      }
      if (last) {
        if (!anyway) return null;
        final int stand = math.max(1, (room.height / (size * air)).floor());
        return _Setting(
          (_lines(text, size, room.width - 1, splitting: true) ?? [text])
              .take(stand)
              .toList(),
          size,
          size * air,
        );
      }
      size = math.max(least, size - 0.5);
    }
  }

  /// Where a line may end: after a space or a dash, or between two letters
  /// of a script written without spaces.
  static final RegExp _ends = RegExp(
    r'\s+|[-\u2010-\u2015/](?=\S)|(?<=[\u2E80-\uFFEF])(?=[\u2E80-\u2FFF\u3003-\uFEFF])',
  );

  static List<String>? _lines(
    String text,
    double size,
    double width, {
    bool splitting = false,
  }) {
    final TextStyle style = _question(size);
    final List<int> ends = [
      for (final RegExpMatch m in _ends.allMatches(text))
        if (m.end > 0) m.end,
      text.length,
    ];
    final List<String> out = [];
    int start = 0;
    int next = 0;
    while (start < text.length) {
      // As far as the line reaches, and as far as it does without ending in
      // the middle of a word.
      int end = start;
      int clean = start;
      while (next < ends.length &&
          _wide(text.substring(start, ends[next]).trimRight(), style) <=
              width) {
        end = ends[next];
        if (end == text.length || text[end - 1] != '-') clean = end;
        next++;
      }
      if (end == start) return null;
      if (!splitting && clean > start && clean < end) {
        end = clean;
        next = ends.indexOf(clean) + 1;
      }
      out.add(text.substring(start, end).trim());
      start = end;
    }
    return out;
  }
}

/// One way of laying the card out. They are tried in order and the first
/// that holds the question whole is the one drawn, so what is decoration
/// makes room before a word is lost.
class _Step {
  const _Step(
    this.edge, {
    this.head = true,
    this.foot = false,
    required this.least,
  });

  final double edge;
  final bool head;
  final bool foot;

  /// How small the question may get before the next way is tried.
  final double least;

  double get gap => edge <= 12 ? 6 : 8;
}

/// How the card came to be laid out.
class _Plan {
  const _Plan(this.step, this.words, this.down);

  final _Step step;
  final _Setting words;

  /// The room between the head and the foot.
  final double down;

  static _Plan of(String question, Size size) {
    final double most = WidgetKnobs.kMedium.value.toDouble();
    final double least = WidgetKnobs.kLeast.value.toDouble();
    final double head = WidgetKnobs.kHead.value.toDouble();
    final double foot = WidgetKnobs.kFoot.value.toDouble();
    final double near = math.min(_margin, WidgetKnobs.kEdge.value.toDouble());
    final List<_Step> steps = [
      _Step(_margin, foot: true, least: math.max(least, most * 0.7)),
      _Step(_margin, least: math.max(least, most * 0.62)),
      _Step(near, least: least),
      _Step(near, head: false, least: least),
    ];
    Size room(_Step step) => Size(
      size.width - 2 * step.edge,
      size.height -
          2 * step.edge -
          (step.head && head > 0 ? head + 3 + step.gap : 0) -
          (step.foot && foot > 0 ? foot + 3 + 7 : 0),
    );
    for (final _Step step in steps) {
      final Size free = room(step);
      final _Setting? words = _Setting.fit(
        question,
        free,
        most: most,
        least: step.least,
        anyway: identical(step, steps.last),
      );
      if (words != null) return _Plan(step, words, free.height);
    }
    throw StateError('the last way takes any question');
  }
}
