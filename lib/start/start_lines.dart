/// The flame of the page that sets the goal, drawn in little lines: five of
/// them, one inside the other, red at the edge and yellow round the number.
/// The outer ones are broken into dashes that climb to its tips, in the hand
/// of the ring of days round it; held, every line shortens into sparks, and
/// on the next page the flame is made of those (start_flame.dart).
///
/// (Owner, 2 January 2027: "at first it is drawn, stylised with the little
/// lines, but well done; then, when you have promised, of particles".)
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme.dart';
import 'start_flame.dart' show flamePath;

class LineFlame extends StatefulWidget {
  const LineFlame({
    super.key,
    required this.days,
    required this.size,
    this.held = 0,
  });

  final int days;

  /// Its height.
  final double size;

  /// How far the button under it is held, 0 to 1.
  final double held;

  @override
  State<LineFlame> createState() => _LineFlameState();
}

class _LineFlameState extends State<LineFlame>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(
    (t) => _time.value = t.inMicroseconds / 1e6,
  );
  final ValueNotifier<double> _time = ValueNotifier(0);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _ticker.stop();
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double u = widget.size / 24;
    final double set = u * (widget.days > 9 ? 5.7 : 6.6);
    return Semantics(
      label: '${widget.days}',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: widget.size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _LinesPainter(_time, held: widget.held),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 16.4 * u - set / 2,
              child: Text(
                '${widget.days}',
                textAlign: TextAlign.center,
                textScaler: TextScaler.noScaling,
                style:
                    AppText.display(
                      size: set,
                      height: 1,
                      weight: FontWeight.w700,
                      spacing: -0.035 * set,
                      color: const Color(0xFFFFF6DF),
                    ).copyWith(
                      fontFeatures: const [
                        ui.FontFeature.liningFigures(),
                        ui.FontFeature.tabularFigures(),
                      ],
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One side of one line, from the foot to the tip, and the dashes on it.
class _Side {
  _Side(this.metric, this.dashes, this.period, this.speed);

  final ui.PathMetric metric;

  /// Where each begins and how long it is.
  final List<(double, double)> dashes;
  final double period, speed;
}

class _LinesPainter extends CustomPainter {
  _LinesPainter(this.time, {required this.held}) : super(repaint: time);

  final ValueNotifier<double> time;
  final double held;

  /// How far inside the flame's edge each line runs, on its 24-unit grid.
  static const List<double> _in = [0.3, 1.1, 1.9, 2.7, 3.5];

  static const List<Color> _inks = [
    Color(0xFFF5332B),
    Color(0xFFFF5F22),
    Color(0xFFFF8A22),
    Color(0xFFFFB02C),
    Color(0xFFFFD54A),
  ];

  /// The dashes of each line: the shortest, the longest, the space between;
  /// with no space the line is whole.
  static const List<(double, double, double)> _cut = [
    (0.5, 1.9, 1.05),
    (1.6, 3.6, 1),
    (3.4, 6.2, 1),
    (1.4, 1.4, 0),
    (1.2, 1.2, 0),
  ];

  static const double _wide = 0.38;

  /// The line that runs [inside] the flame's edge all the way round, from its
  /// tip.
  static List<Offset> _line(List<(Offset, Offset)> edge, double inside) => [
    for (final (Offset p, Offset way) in edge)
      if (p + way * inside case final Offset q
          when edge.every(
            (e) => (e.$1 - q).distanceSquared > math.pow(inside - 0.03, 2),
          ))
        q,
  ];

  /// The flame's edge, and which way is in at each of its points; round a
  /// corner the way turns little by little.
  static List<(Offset, Offset)> _edge() {
    final ui.PathMetric m = flamePath().computeMetrics().first;
    final List<(Offset, Offset)> made = [];
    double? before;
    for (double l = 0; l < m.length; l += 0.14) {
      final ui.Tangent t = m.getTangentForOffset(l)!;
      // Clockwise, so in is a quarter turn on.
      final double way = math.atan2(t.vector.dx, -t.vector.dy);
      if (before != null) {
        double turn = way - before;
        while (turn > math.pi) {
          turn -= 2 * math.pi;
        }
        while (turn < -math.pi) {
          turn += 2 * math.pi;
        }
        final int steps = (turn.abs() / 0.12).floor();
        for (int i = 1; i < steps; i++) {
          final double a = before + turn * i / steps;
          made.add((t.position, Offset(math.cos(a), math.sin(a))));
        }
      }
      made.add((t.position, Offset(math.cos(way), math.sin(way))));
      before = way;
    }
    return made;
  }

  static final List<List<_Side>> _sides = () {
    final List<(Offset, Offset)> edge = _edge();
    final math.Random r = math.Random(21);
    return [
      for (final (int i, double inside) in _in.indexed)
        () {
          final List<Offset> line = _line(edge, inside);
          int foot = 0;
          for (int p = 0; p < line.length; p++) {
            if (line[p].dy > line[foot].dy) foot = p;
          }
          final (double least, double most, double apart) = _cut[i];
          _Side side(List<Offset> points) {
            final ui.PathMetric m = (Path()..addPolygon(points, false))
                .computeMetrics()
                .first;
            final List<(double, double)> dashes = [];
            double at = 0;
            while (at < m.length + most) {
              final double long = least + r.nextDouble() * (most - least);
              dashes.add((at, long));
              at += long + apart;
            }
            return _Side(m, dashes, at, 1.5 - i * 0.25);
          }

          return [
            side(line.sublist(0, foot + 1).reversed.toList()),
            side([...line.sublist(foot), line.first]),
          ];
        }(),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.height / 24)
      ..translate(0, -0.3);
    // Held, a line is as long as what is left of it: at the end, a dot.
    final double left = 1 - Curves.easeInOutCubic.transform(held.clamp(0, 1));
    for (final (int i, List<_Side> sides) in _sides.indexed) {
      final Paint ink = Paint()
        ..color = _inks[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = _wide * (1 + 0.35 * (1 - left))
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      for (final _Side s in sides) {
        final double long = s.metric.length;
        final double gone = time.value * s.speed * (1 + 3 * held);
        for (final (double at, double length) in s.dashes) {
          // Where it ends, so that one comes out of the foot little by little.
          final double end = (at + length + gone) % s.period;
          final double middle = end - length / 2;
          final double a = math.max(0, middle - length / 2 * left);
          final double b = math.min(long, middle + length / 2 * left);
          if (a > long || b < a) continue;
          canvas.drawPath(s.metric.extractPath(a, math.max(b, a + 0.01)), ink);
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LinesPainter old) => old.held != held;
}
