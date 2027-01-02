/// Six posters that fill a page, two a row ([StartPosters]), and the six of
/// what a reader may want to train ([SkillPoster]): one flat ground each, two
/// clean rings of light behind, and one thing anybody knows at a glance. A
/// chess knight for deciding, a coin going into its slot for money, two faces
/// for people, a microphone for speaking, a mask on its stick for what is
/// false, an arrow in its target for attention. In the hand of the first
/// question's cards (ReasonPainter, lib/screens/personalize_screen.dart).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:path_parsing/path_parsing.dart';

import '../data/skills.dart' show Skill;
import '../theme.dart';
import 'start_look.dart';

/// One poster of a page: its ground, what is written on it and its drawing.
class StartPoster {
  const StartPoster({
    required this.id,
    required this.name,
    required this.says,
    required this.ground,
    required this.art,
    required this.on,
    required this.onTap,
    this.dark = false,
  });

  final Key id;

  /// Two short lines.
  final String name;

  /// What a screen reader says of it.
  final String says;
  final Color ground;

  /// Its drawing, as far in as the animation says.
  final CustomPainter Function(Animation<double> shown) art;
  final bool on;
  final VoidCallback onTap;

  /// Whether its words are dark: on the yellow, where white does not read.
  final bool dark;
}

/// The posters of a page, two a row, as tall as the page lets them: each
/// drawing comes in after the one before it; one picked gets a tick at its
/// corner, and the others step back into the dark.
class StartPosters extends StatelessWidget {
  const StartPosters({super.key, required this.all});

  final List<StartPoster> all;

  @override
  Widget build(BuildContext context) {
    final StartGeo geo = StartGeo.of(context);
    final int rows = (all.length + 1) ~/ 2;
    final double gap = geo.pick(10, middle: 9, small: 8);
    final bool any = all.any((p) => p.on);
    return Padding(
      padding: EdgeInsets.only(top: geo.pick(17, middle: 13, small: 9)),
      // The words share their card with a drawing: larger letters are
      // followed only as far as they stay clear of it.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.06,
        child: LayoutBuilder(
          builder: (context, box) {
            final double w = (box.maxWidth - gap) / 2;
            final double h = math.min(
              (box.maxHeight - gap * (rows - 1)) / math.max(1, rows),
              w * 1.12,
            );
            final TextStyle style = AppText.display(
              size: geo.pick(21, middle: 20, small: 19),
              weight: FontWeight.w600,
              height: 1.1,
              spacing: -0.35,
            );
            final TextStyle names = style.copyWith(
              fontSize: startOneSize(
                context,
                [for (final StartPoster p in all) p.name],
                style,
                width: w - 46,
                lines: 2,
                least: 14,
              ),
            );
            return Column(
              children: [
                for (int r = 0; r < rows; r++) ...[
                  if (r > 0) SizedBox(height: gap),
                  SizedBox(
                    height: h,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (int c = 0; c < 2; c++) ...[
                          if (c > 0) SizedBox(width: gap),
                          SizedBox(
                            width: w,
                            child: r * 2 + c < all.length
                                ? Rise(
                                    1,
                                    after: (r * 2 + c) * 52,
                                    child: _PosterCard(
                                      key: all[r * 2 + c].id,
                                      poster: all[r * 2 + c],
                                      place: r * 2 + c,
                                      any: any,
                                      style: names,
                                    ),
                                  )
                                : null,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PosterCard extends StatelessWidget {
  const _PosterCard({
    super.key,
    required this.poster,
    required this.place,
    required this.any,
    required this.style,
  });

  final StartPoster poster;

  /// Where it stands among them: its drawing comes in after those before it.
  final int place;

  /// Whether one is picked, this or another.
  final bool any;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final StartGeo geo = StartGeo.of(context);
    final double from = math.min(0.14 + 0.06 * place, 0.46);
    final Animation<double> shown =
        StartMotion.maybeOf(context)?.enter.drive(
          CurveTween(curve: Interval(from, math.min(1, from + 0.6))),
        ) ??
        const AlwaysStoppedAnimation<double>(1);
    return StartTap(
      onTap: poster.onTap,
      picked: poster.on,
      label: poster.says,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(geo.pick(24, small: 20)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: poster.ground),
            RepaintBoundary(child: CustomPaint(painter: poster.art(shown))),
            Positioned(
              left: 16,
              top: geo.pick(14, small: 12),
              child: Text(
                poster.name,
                style: style.copyWith(
                  color: poster.dark ? const Color(0xFF1D1400) : Colors.white,
                ),
              ),
            ),
            AnimatedOpacity(
              opacity: any && !poster.on ? 0.58 : 0,
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              child: const ColoredBox(color: Colors.black),
            ),
            Positioned(
              right: 12,
              top: 12,
              child: StartTick(
                on: poster.on,
                size: 25,
                disc: Colors.white,
                // The ground's own colour, a deeper yellow where the
                // ground's would not read on white.
                ink: poster.dark ? const Color(0xFFB97A00) : poster.ground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SkillPoster extends CustomPainter {
  SkillPoster(this.skill, this.shown) : super(repaint: shown);

  final Skill skill;

  /// The drawing coming in, 0 to 1: the rings open, then what stands on them
  /// arrives from where such a thing would.
  final Animation<double> shown;

  /// The size they are drawn at. On a card of another shape a drawing keeps
  /// its own, at the card's foot and right.
  static const Size grid = Size(166, 169);

  static const Map<Skill, Color> grounds = {
    Skill.decisions: Color(0xFF2563FF),
    Skill.money: Color(0xFFFFB000),
    Skill.people: Color(0xFF7A3DFF),
    Skill.talk: Color(0xFF079A6B),
    Skill.fakes: Color(0xFFF5264F),
    Skill.focus: Color(0xFFFF6A1A),
  };

  static const int _cream = 0xFFFFF3DC;
  static const int _yellow = 0xFFFFC93C;

  @override
  void paint(Canvas canvas, Size size) {
    final double u = size.height / grid.height, t = shown.value;
    double part(int i) =>
        Curves.easeOutCubic.transform((t * 1.5 - 0.17 * i).clamp(0.0, 1.0));
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    if (skill == Skill.people) {
      _people(canvas, size, u, part);
    } else {
      canvas
        ..translate(size.width - grid.width * u, 0)
        ..scale(u);
      switch (skill) {
        case Skill.decisions:
          _knight(canvas, part);
        case Skill.money:
          _coin(canvas, part);
        case Skill.talk:
          _microphone(canvas, part);
        case Skill.fakes:
          _mask(canvas, part);
        case Skill.focus:
          _target(canvas, part);
        default:
          break;
      }
    }
    canvas.restore();
  }

  static Paint _fill(int c) => Paint()..color = Color(c);

  static Paint _line(int c, double wide) => Paint()
    ..color = Color(c)
    ..style = PaintingStyle.stroke
    ..strokeWidth = wide
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  static void _rings(
    Canvas canvas,
    Offset c,
    int outer,
    int inner,
    double Function(int i) part, {
    double wide = 86,
    double near = 61,
  }) => canvas
    ..drawCircle(c, wide * part(0), _fill(outer))
    ..drawCircle(c, near * part(1), _fill(inner));

  void _knight(Canvas canvas, double Function(int i) part) {
    _rings(canvas, const Offset(112, 112), 0xFF4C83FF, 0xFF7CA6FF, part);
    canvas
      ..save()
      ..translate(62, 44 + 130 * (1 - part(2)))
      ..drawPath(_p(_horse), _fill(_cream))
      ..drawPath(_p(_mane), _fill(_yellow))
      ..drawCircle(const Offset(37, 36), 3.4, _fill(0xFF0B1B66))
      ..drawLine(
        const Offset(12, 64),
        const Offset(19, 62),
        _line(0xFF0B1B66, 2.6),
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(14, 95, 74, 12),
          const Radius.circular(5),
        ),
        _fill(0xFF0B1B66),
      )
      ..drawPath(
        _p('M8 130 v-12 a9 9 0 0 1 9-9 h68 a9 9 0 0 1 9 9 v12 z'),
        _fill(0xFF0B1B66),
      )
      ..restore();
  }

  void _coin(Canvas canvas, double Function(int i) part) {
    _rings(canvas, const Offset(112, 108), 0xFFFFC340, 0xFFFFD777, part);
    // It comes down from above, and its foot is already in the slot.
    final double down = -64 * (1 - part(2));
    canvas
      ..save()
      ..clipRect(const Rect.fromLTWH(0, 0, 166, 139))
      ..translate(0, down)
      ..drawRect(const Rect.fromLTWH(104, 62, 10, 88), _fill(0xFFF0560C))
      ..drawCircle(const Offset(114, 106), 44, _fill(0xFFF0560C))
      ..drawCircle(const Offset(104, 106), 44, _fill(_cream))
      ..drawCircle(const Offset(104, 106), 35.5, _line(0xFFFF8A2E, 3.2));
    final Paint sign = _line(0xFFF0560C, 6);
    canvas
      ..drawLine(const Offset(92, 120), const Offset(116, 90), sign)
      ..drawCircle(const Offset(93, 95), 6.2, sign)
      ..drawCircle(const Offset(115, 115), 6.2, sign)
      ..restore()
      ..drawRect(
        const Rect.fromLTWH(0, 140, 166, 30),
        Paint()..color = grounds[Skill.money]!,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(27 + 145 * (1 - part(1)), 134, 150, 12),
          const Radius.circular(6),
        ),
        _fill(0xFF3A2200),
      );
  }

  void _people(
    Canvas canvas,
    Size size,
    double u,
    double Function(int i) part,
  ) {
    final Offset c = Offset(size.width / 2, 123 * u);
    canvas
      ..drawCircle(c, 84 * u * part(0), _fill(0xFF9462FF))
      ..drawCircle(c, 58 * u * part(1), _fill(0xFFB694FF));
    final double away = 62 * (1 - part(2));
    canvas
      ..save()
      ..translate(0, 5 * u)
      ..scale(u)
      ..translate(-away, 0)
      ..drawPath(_p(_face), _fill(0xFFFF8FB8))
      ..restore()
      ..save()
      ..translate(size.width, 5 * u)
      ..scale(-u, u)
      ..translate(-away, 0)
      ..drawPath(_p(_face), _fill(0xFF2A0B78))
      ..restore();
  }

  void _microphone(Canvas canvas, double Function(int i) part) {
    const Offset c = Offset(110, 104);
    _rings(canvas, c, 0xFF12AE7B, 0xFF35C894, part);
    final double k = part(2);
    canvas
      ..save()
      ..translate(c.dx, c.dy + 120 * (1 - k))
      ..rotate((14 + 20 * (1 - k)) * 0.0174533)
      ..translate(-c.dx, -c.dy)
      ..drawPath(_p('M76 96 v8 a34 34 0 0 0 68 0 v-8'), _line(0xFF04352B, 7))
      ..drawLine(
        const Offset(110, 138),
        const Offset(110, 190),
        _line(0xFF04352B, 7),
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(87, 44, 46, 78),
          const Radius.circular(23),
        ),
        _fill(_cream),
      )
      ..drawPath(_p('M87 84 h46 v15 a23 23 0 0 1 -46 0 z'), _fill(_yellow))
      ..drawLine(
        const Offset(98, 61),
        const Offset(122, 61),
        _line(0xFF04352B, 3.6),
      )
      ..drawLine(
        const Offset(98, 71),
        const Offset(122, 71),
        _line(0xFF04352B, 3.6),
      )
      ..drawRect(const Rect.fromLTWH(87, 81, 46, 5.5), _fill(0xFF04352B))
      ..restore();
  }

  void _mask(Canvas canvas, double Function(int i) part) {
    _rings(canvas, const Offset(106, 110), 0xFFFF5575, 0xFFFF8799, part);
    // Up along its own stick.
    final double k = 1 - part(2);
    canvas
      ..save()
      ..translate(-34 * k, 112 * k)
      ..drawLine(
        const Offset(150, 112),
        const Offset(124, 197),
        _line(_yellow, 7),
      )
      ..translate(106, 104)
      ..rotate(-8 * 0.0174533)
      ..translate(-106, -104)
      ..drawPath(_p(_domino), _fill(_cream))
      ..drawPath(_p(_half), _fill(_yellow))
      ..drawPath(
        _p('M66 97 C72 87 88 87 94 99 C86 107 73 107 66 97 Z'),
        _fill(0xFF4A0620),
      )
      ..drawPath(
        _p('M146 97 C140 87 124 87 118 99 C126 107 139 107 146 97 Z'),
        _fill(0xFF4A0620),
      )
      ..restore();
  }

  void _target(Canvas canvas, double Function(int i) part) {
    const Offset c = Offset(100, 122);
    final double in_ = part(1);
    canvas
      ..drawCircle(c, 86 * part(0), _fill(0xFFFF8743))
      ..drawCircle(c, 60 * in_, _fill(_cream))
      ..drawCircle(c, 44.5 * in_, _fill(0xFFFF6A1A))
      ..drawCircle(c, 29.5 * in_, _fill(_cream))
      ..drawCircle(c, 14.5 * in_, _fill(0xFF3A1200));
    // The arrow comes in straight, along its own line.
    final double k = 1 - part(3);
    canvas
      ..save()
      ..translate(74 * k, -94 * k)
      ..drawLine(c, const Offset(137, 75), _line(0xFF3A1200, 5))
      ..drawPath(
        _p('M128 86 L127 69 L139 54 L141 69 L156 74 L143 88 Z'),
        _fill(_yellow),
      )
      ..restore();
  }

  static const String _horse =
      'M77 96 C85 70 88 41 63 21 L60 5 L48 17 C35 19 27 29 21 41 L6 57 '
      'C2 62 3 70 10 73 L19 76 C27 73 34 69 44 67 C43 78 27 82 24 96 Z';
  static const String _mane =
      'M77 96 C85 70 88 41 63 21 L60 5 C59 12 58 17 57 24 C72 42 71 70 62 '
      '96 Z';
  static const String _face =
      'M-6 70 C8 58 30 60 40 76 C45 85 44 92 44 98 C46 104 52 111 57 119 '
      'C58 123 55 125 50 125 C50 128 51 130 53 133 C53 136 51 137 48 138 '
      'C51 140 52 143 50 146 C48 148 48 150 49 154 C50 161 43 165 35 165 '
      'L30 180 L-6 180 Z';
  static const String _domino =
      'M52 92 C52 72 74 68 88 76 C100 83 112 83 124 76 C138 68 160 72 160 '
      '92 C160 116 144 128 129 123 C118 119 114 111 106 111 C98 111 94 119 '
      '83 123 C68 128 52 116 52 92 Z';
  static const String _half =
      'M106 81 C113 81 118 79.5 124 76 C138 68 160 72 160 92 C160 116 144 '
      '128 129 123 C118 119 114 111 106 111 Z';

  static Path _p(String data) => startPath(data);

  @override
  bool shouldRepaint(SkillPoster old) =>
      old.skill != skill || old.shown != shown;
}

final Map<String, Path> _paths = {};

/// An outline written as an SVG's, read once.
Path startPath(String data) => _paths.putIfAbsent(data, () {
  final _Proxy to = _Proxy();
  writeSvgPathDataToPath(data, to);
  return to.path;
});

class _Proxy extends PathProxy {
  final Path path = Path();
  @override
  void moveTo(double x, double y) => path.moveTo(x, y);
  @override
  void lineTo(double x, double y) => path.lineTo(x, y);
  @override
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) => path.cubicTo(x1, y1, x2, y2, x3, y3);
  @override
  void close() => path.close();
}
