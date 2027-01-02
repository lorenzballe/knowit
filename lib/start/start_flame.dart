/// The streak's flame as the start draws it, and the same flame made of
/// sparks for the moment the goal is promised.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme.dart';
import 'start_digits.dart';

/// The flame's outline, on the 24-unit grid its parts are all drawn on: two
/// tongues, a round foot, one clean line.
Path flamePath() => Path()
  ..moveTo(13.5, 0.3)
  ..cubicTo(14.3, 5.2, 21, 8.1, 21, 14.9)
  ..arcToPoint(const Offset(3, 14.9), radius: const Radius.circular(9))
  ..cubicTo(3, 11.3, 4.7, 8.9, 6.4, 6.7)
  ..cubicTo(7, 8.9, 8, 10.1, 9.5, 10.7)
  ..cubicTo(9.3, 6.8, 10.9, 3, 13.5, 0.3)
  ..close();

/// The same gesture, smaller, inside it: as much of the outer one shows at
/// its sides as at its foot.
Path middlePath() => Path()
  ..moveTo(12.9, 5.9)
  ..cubicTo(13.5, 9.6, 19.3, 11.1, 19.3, 15.7)
  ..arcToPoint(const Offset(4.7, 15.7), radius: const Radius.circular(7.3))
  ..cubicTo(4.7, 13.3, 5.9, 11.7, 7, 10.4)
  ..cubicTo(7.5, 11.7, 8.4, 12.5, 9.6, 12.9)
  ..cubicTo(9.5, 10.2, 10.9, 7.7, 12.9, 5.9)
  ..close();

/// Its heart: a wide drop, where the number stands.
Path heartPath() => Path()
  ..moveTo(12.3, 10.6)
  ..cubicTo(12.9, 12.9, 17.6, 13.4, 17.6, 16.9)
  ..arcToPoint(const Offset(6.4, 16.9), radius: const Radius.circular(5.6))
  ..cubicTo(6.4, 13.8, 11.5, 13.7, 12.3, 10.6)
  ..close();

/// The flame's three colours, flat as everything drawn in the start is.
const Color kFlame = Color(0xFFF5332B);
const Color kFlameMiddle = Color(0xFFFF7A1F);
const Color kFlameHeart = Color(0xFFFFCF3A);

/// The streak's flame: three flat shapes one in the other, each with a clean
/// edge. [width] takes the air round it in: the flame itself is a shade over
/// half as wide.
class StartFlame extends StatelessWidget {
  const StartFlame({super.key, required this.width});

  final double width;

  static const double ratio = 32 / 34;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: width * ratio,
    child: const CustomPaint(painter: _FlamePainter()),
  );
}

/// The flame with the days in its heart.
class FlameNumber extends StatelessWidget {
  const FlameNumber(this.days, {super.key, required this.width});

  final int days;
  final double width;

  @override
  Widget build(BuildContext context) {
    final double u = width / 34;
    final double size = u * (days > 9 ? 7 : 7.8);
    return SizedBox(
      width: width,
      height: width * StartFlame.ratio,
      child: Stack(
        children: [
          StartFlame(width: width),
          Positioned(
            left: 0,
            right: 0,
            // The middle of the heart, a hair low as the eye wants it.
            top: 21 * u - size / 2,
            child: Text(
              '$days',
              textAlign: TextAlign.center,
              textScaler: TextScaler.noScaling,
              style:
                  AppText.display(
                    size: size,
                    height: 1,
                    spacing: -0.035 * size,
                    color: const Color(0xFF2B0906),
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
    );
  }
}

class _FlamePainter extends CustomPainter {
  const _FlamePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 34)
      ..translate(5, 4)
      ..drawPath(flamePath(), Paint()..color = kFlame)
      ..drawPath(middlePath(), Paint()..color = kFlameMiddle)
      ..drawPath(heartPath(), Paint()..color = kFlameHeart)
      ..restore();
  }

  @override
  bool shouldRepaint(_FlamePainter old) => false;
}

/// The sparks' colours, from the flame's edge to its heart.
const List<Color> _inks = [
  Color(0xFFF5332B),
  Color(0xFFFF5526),
  Color(0xFFFF7A1F),
  Color(0xFFFFA22B),
  Color(0xFFFFCF3A),
  Color(0xFFFFE27A),
  Color(0xFFFFF6DF),
];

/// A great many round sparks drawn in one go: whole discs with a clean edge,
/// at every size, never a soft one. A spark that comes or goes grows and
/// shrinks rather than fade.
class _Cloud {
  /// Radii are drawn to the nearest eighth of a point.
  static const int _sizes = 40;
  final List<List<double>> _at = [
    for (int i = 0; i < _inks.length * _sizes; i++) <double>[],
  ];

  void clear() {
    for (final List<double> l in _at) {
      l.clear();
    }
  }

  void add(double x, double y, double r, int ink) {
    final int size = (r * 8).round();
    if (size < 1) return;
    _at[ink * _sizes + math.min<int>(size, _sizes) - 1]
      ..add(x)
      ..add(y);
  }

  void paint(Canvas canvas) {
    for (final (int i, List<double> l) in _at.indexed) {
      if (l.isEmpty) continue;
      canvas.drawRawPoints(
        ui.PointMode.points,
        Float32List.fromList(l),
        Paint()
          ..color = _inks[i ~/ _sizes]
          ..strokeCap = StrokeCap.round
          ..strokeWidth = (i % _sizes + 1) / 4,
      );
    }
  }
}

/// What a spark does once it is in its place: one of an edge holds it, one
/// inside the flame climbs a little and is lit again, one of the number only
/// shimmers.
enum _Of { edge, fire, number }

class _Ember {
  _Ember(math.Random r, this.at, this.size, this.colour, this.of, Offset source)
    : phase = r.nextDouble() * 6.28,
      speed = 0.3 + r.nextDouble() * 0.5,
      wait = switch (of) {
        _Of.number => 0.5 + r.nextDouble() * 0.5,
        _ => r.nextDouble() * 0.55,
      },
      time = 0.75 + r.nextDouble() * 0.7,
      sway = (r.nextDouble() - 0.5) * 190,
      from = Offset(
        source.dx + (r.nextDouble() - 0.5) * 220,
        source.dy + (r.nextDouble() - 0.5) * 26,
      );

  final Offset at, from;
  final double size, phase, speed, wait, time, sway;
  final int colour;
  final _Of of;
}

/// The promise, made of sparks: they rise from where the finger held and come
/// together into the flame's three shapes, each in its colour, and into the
/// number of days at its heart; then they live, and a few break away.
class EmberFlame extends StatefulWidget {
  const EmberFlame({
    super.key,
    required this.days,
    required this.centre,
    required this.size,
    required this.from,
  });

  final int days;

  /// Where the flame stands, as a share of the room it is given.
  final Alignment centre;

  /// Its height.
  final double size;

  /// Where the sparks come from, in the same measure as [centre].
  final Alignment from;

  @override
  State<EmberFlame> createState() => _EmberFlameState();
}

class _EmberFlameState extends State<EmberFlame>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker((t) => _time.value = _since(t));
  final ValueNotifier<double> _time = ValueNotifier(0);
  static double _since(Duration t) => t.inMicroseconds / 1e6;
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _ticker.stop();
      _time.value = 9;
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

  List<_Ember>? _embers;
  Object? _for;

  List<_Ember> _made(Size size) {
    final Object now = (size, widget.days, widget.size, widget.centre);
    if (_embers != null && _for == now) return _embers!;
    _for = now;
    final math.Random r = math.Random(11);
    final double u = widget.size / 24;
    final Offset c = widget.centre.alongSize(size);
    final Offset source = widget.from.alongSize(size);
    Offset at(Offset o) => c + Offset(o.dx - 12, o.dy - 12.5) * u;
    final List<Path> shapes = [flamePath(), middlePath(), heartPath()];
    // A point is a point whatever the phone: on a small one there are fewer.
    final double k = (widget.size / 328).clamp(0.72, 1.15);
    final List<_Ember> made = [];
    for (final (int part, List<int> inks) in const [
      [0, 0, 1],
      [2, 2, 3],
      [4, 4, 5],
    ].indexed) {
      // Its edge: sparks of one size at one distance, so that it is a line.
      final ui.PathMetric edge = shapes[part].computeMetrics().first;
      final int round = (edge.length * u / (4.9 * k)).round();
      final List<Offset> line = [
        for (int i = 0; i < round; i++)
          edge.getTangentForOffset(edge.length * i / round)!.position,
      ];
      for (final Offset o in line) {
        made.add(_Ember(r, at(o), 1.9 * k, inks.first, _Of.edge, source));
      }
      // And its fire, as far as the shape inside it: every size, never two
      // one on the other. The heart is left to the number.
      if (part == 2) continue;
      final Path inner = shapes[part + 1];
      final double apart = 5.9 * k / u;
      final Map<(int, int), List<Offset>> near = {};
      bool free(Offset p) {
        final int cx = p.dx ~/ apart, cy = p.dy ~/ apart;
        for (int i = cx - 1; i <= cx + 1; i++) {
          for (int j = cy - 1; j <= cy + 1; j++) {
            for (final Offset o in near[(i, j)] ?? const <Offset>[]) {
              if ((o - p).distanceSquared < apart * apart) return false;
            }
          }
        }
        return true;
      }

      void keep(Offset p) =>
          (near[(p.dx ~/ apart, p.dy ~/ apart)] ??= []).add(p);
      line.forEach(keep);
      final ui.PathMetric inside = inner.computeMetrics().first;
      for (double l = 0; l < inside.length; l += apart * 0.8) {
        keep(inside.getTangentForOffset(l)!.position);
      }
      for (int i = 0; i < 9000; i++) {
        final Offset p = Offset(3 + r.nextDouble() * 18, r.nextDouble() * 24);
        if (!shapes[part].contains(p) || inner.contains(p) || !free(p)) {
          continue;
        }
        keep(p);
        made.add(
          _Ember(
            r,
            at(p),
            (1.2 + r.nextDouble() * 1.6) * k,
            inks[r.nextInt(3)],
            _Of.fire,
            source,
          ),
        );
      }
    }
    // The number, in the middle of the heart and as large as it holds.
    final List<DotFigure> figures = [
      for (final String d in '${widget.days}'.split(''))
        dotFigure(int.parse(d)),
    ];
    final double set = u * (figures.length > 1 ? 8.1 : 10.2);
    final double wide = figures.fold<double>(0, (w, f) => w + f.wide) * set;
    Offset pen =
        at(const Offset(12, 17.1)) - Offset(wide / 2, kDotsTall * set / 2);
    for (final DotFigure f in figures) {
      for (final Offset o in f.dots) {
        made.add(_Ember(r, pen + o * set, 0.0127 * set, 6, _Of.number, source));
      }
      pen += Offset(f.wide * set, 0);
    }
    return _embers = made;
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${widget.days}',
    child: LayoutBuilder(
      builder: (context, box) => CustomPaint(
        size: box.biggest,
        painter: _EmberPainter(
          _made(box.biggest),
          time: _time,
          centre: widget.centre.alongSize(box.biggest),
          size: widget.size,
        ),
      ),
    ),
  );
}

class _EmberPainter extends CustomPainter {
  _EmberPainter(
    this.embers, {
    required this.time,
    required this.centre,
    required this.size,
  }) : super(repaint: time);

  final List<_Ember> embers;
  final ValueNotifier<double> time;
  final Offset centre;
  final double size;

  final _Cloud _cloud = _Cloud();

  /// The ones that break away.
  static final List<(double, double, double, double, double, int)> _loose = () {
    final math.Random r = math.Random(5);
    return [
      for (int i = 0; i < 54; i++)
        (
          r.nextDouble(),
          0.16 + r.nextDouble() * 0.2,
          (r.nextDouble() - 0.5) * 0.62,
          r.nextDouble() * 6.28,
          0.9 + r.nextDouble() * 1.9,
          const [4, 2, 1][r.nextInt(3)],
        ),
    ];
  }();

  @override
  void paint(Canvas canvas, Size box) {
    final double t = time.value;
    _cloud.clear();
    if (t > 1.1) {
      for (final (double f, double v, double x, double w, double r, int ink)
          in _loose) {
        final double k = (t * v + f) % 1;
        // They leave from the flame's head, never across its heart.
        _cloud.add(
          centre.dx + x * size * (0.42 + 0.3 * k) + math.sin(t * 1.7 + w) * 9,
          centre.dy - size * (0.24 + 0.5 * k),
          r * math.sin(k * math.pi) * ((t - 1.1) * 1.2).clamp(0, 1),
          ink,
        );
      }
    }
    for (final _Ember o in embers) {
      final double k = ((t - o.wait) / o.time).clamp(0, 1);
      if (k <= 0) continue;
      final double e = 1 - math.pow(1 - k, 3.2).toDouble();
      final double live = ((t - o.wait - o.time) * 1.4).clamp(0, 1);
      final double f = (t * o.speed + o.phase) % 1;
      // How it lives in its place: where to, and how large.
      final (double dx, double dy, double grown) = switch (o.of) {
        _Of.edge => (
          math.sin(t * 2.3 + o.phase) * 0.35,
          math.cos(t * 1.9 + o.phase) * 0.35,
          0.94 + 0.1 * math.sin(t * 3 + o.phase),
        ),
        _Of.fire => (
          math.sin(t * 2.1 + o.phase) * 0.9,
          3 - f * 6,
          0.42 + 0.72 * math.sin(f * math.pi),
        ),
        _Of.number => (0, 0, 0.97 + 0.06 * math.sin(t * 4 + o.phase)),
      };
      _cloud.add(
        o.from.dx +
            (o.at.dx - o.from.dx) * e +
            math.sin(o.phase + t * 3.2) * (1 - e) * 0.5 * o.sway +
            dx * live,
        o.from.dy + (o.at.dy - o.from.dy) * e + dy * live,
        o.size *
            (1 + (1 - e) * 0.3) *
            (k < 0.12 ? k / 0.12 : 1) *
            (1 - live + live * grown),
        o.colour,
      );
    }
    _cloud.paint(canvas);
  }

  @override
  bool shouldRepaint(_EmberPainter old) =>
      old.embers != embers || old.size != size || old.centre != centre;
}

/// The sparks that rise from a button under the finger: as many, and as
/// high, as [force] says, 0 to 1.
class RisingSparks extends StatefulWidget {
  const RisingSparks({super.key, required this.force, required this.foot});

  final ValueNotifier<double> force;

  /// How far above the bottom edge they start.
  final double foot;

  @override
  State<RisingSparks> createState() => _RisingSparksState();
}

class _Spark {
  _Spark(this.x, this.y, this.vx, this.vy, this.life, this.r, this.ink);
  double x, y, vx, vy, left = 1;
  final double life, r;
  final int ink;
}

class _RisingSparksState extends State<RisingSparks>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_step);
  final List<_Spark> _sparks = [];
  final math.Random _r = math.Random();
  final ValueNotifier<int> _frame = ValueNotifier(0);
  final _Cloud _cloud = _Cloud();
  Duration _last = Duration.zero;
  Size _size = Size.zero;

  @override
  void initState() {
    super.initState();
    widget.force.addListener(_wake);
  }

  void _wake() {
    if (widget.force.value > 0.02 && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _step(Duration now) {
    final double dt = _last == Duration.zero
        ? 0.016
        : ((now - _last).inMicroseconds / 1e6).clamp(0, 0.05);
    _last = now;
    final double k = widget.force.value;
    if (k > 0.02 && !MediaQuery.disableAnimationsOf(context)) {
      final double wide = _size.width - 60;
      for (int i = 0; i < k * 7 && _sparks.length < 640; i++) {
        if (_r.nextDouble() > 0.8) continue;
        _sparks.add(
          _Spark(
            30 + _r.nextDouble() * wide * math.max(0.12, k),
            _size.height - widget.foot - _r.nextDouble() * 26,
            (_r.nextDouble() - 0.5) * 46,
            -(90 + _r.nextDouble() * 330 * (0.4 + k)),
            0.7 + _r.nextDouble() * 0.9,
            1.1 + _r.nextDouble() * _r.nextDouble() * 3,
            const [4, 3, 2, 1][_r.nextInt(4)],
          ),
        );
      }
    }
    _sparks.removeWhere((s) {
      s
        ..left -= dt / s.life
        ..x += s.vx * dt
        ..y += s.vy * dt;
      return s.left <= 0;
    });
    _cloud.clear();
    for (final _Spark s in _sparks) {
      _cloud.add(s.x, s.y, s.r * math.min(1, s.left * 1.6), s.ink);
    }
    _frame.value++;
    if (_sparks.isEmpty && k <= 0.02) _ticker.stop();
  }

  @override
  void dispose() {
    widget.force.removeListener(_wake);
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: LayoutBuilder(
      builder: (context, box) {
        _size = box.biggest;
        return CustomPaint(
          size: box.biggest,
          painter: _SparksPainter(_cloud, _frame),
        );
      },
    ),
  );
}

class _SparksPainter extends CustomPainter {
  _SparksPainter(this.cloud, ValueNotifier<int> frame) : super(repaint: frame);

  final _Cloud cloud;

  @override
  void paint(Canvas canvas, Size size) => cloud.paint(canvas);

  @override
  bool shouldRepaint(_SparksPainter old) => false;
}
