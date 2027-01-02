/// The streak's flame as the start draws it, and the same flame made of
/// sparks for the moment the goal is promised.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme.dart';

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

/// The sparks' colours, three of each part of the flame, from its edge to
/// its heart, and the white ones that are in the air.
const List<Color> _inks = [
  Color(0xFFD9221F),
  Color(0xFFF5332B),
  Color(0xFFFF5526),
  Color(0xFFFF6E1C),
  Color(0xFFFF8526),
  Color(0xFFFFA22E),
  Color(0xFFFFBE2C),
  Color(0xFFFFD23F),
  Color(0xFFFFE680),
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

class _Ember {
  _Ember(
    math.Random r,
    this.at,
    this.size,
    this.colour,
    Offset? source,
  ) : phase = r.nextDouble() * 6.28,
       speed = 0.3 + r.nextDouble() * 0.5,
       wait = r.nextDouble() * 0.42,
       time = 0.62 + r.nextDouble() * 0.5,
       sway = (r.nextDouble() - 0.5) * 190,
       from = source == null
           ? at
           : Offset(
               source.dx + (r.nextDouble() - 0.5) * 220,
               source.dy + (r.nextDouble() - 0.5) * 26,
             );

  final Offset at, from;
  final double size, phase, speed, wait, time, sway;
  final int colour;
}

/// The flame made of sparks: full of them, every one a clean disc, alive,
/// yellow at its heart, then orange, then red, and no line anywhere, neither
/// round it nor between its colours; the number of days in its heart is set
/// as any number is (owner, 2 January 2027: "the fire all of particles, all
/// full, the number the normal one", and "without sharp borders").
///
/// With [from] the sparks rise from where a finger held and come together;
/// without, it is already there.
class EmberFlame extends StatefulWidget {
  const EmberFlame({
    super.key,
    required this.days,
    required this.centre,
    required this.size,
    this.from,
  });

  final int days;

  /// Where the flame stands, as a share of the room it is given.
  final Alignment centre;

  /// Its height.
  final double size;

  /// Where the sparks come from, in the same measure as [centre].
  final Alignment? from;

  @override
  State<EmberFlame> createState() => _EmberFlameState();
}

class _EmberFlameState extends State<EmberFlame>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker((t) => _time.value = _since(t));
  final ValueNotifier<double> _time = ValueNotifier(0);
  static double _since(Duration t) => t.inMicroseconds / 1e6;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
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

  /// Points along [path], close enough to measure from.
  static List<Offset> _round(Path path) {
    final ui.PathMetric m = path.computeMetrics().first;
    return [
      for (double l = 0; l < m.length; l += 0.45)
        m.getTangentForOffset(l)!.position,
    ];
  }

  List<_Ember> _made(Size size) {
    final Object now = (size, widget.size, widget.centre, widget.from);
    if (_embers != null && _for == now) return _embers!;
    _for = now;
    final math.Random r = math.Random(11);
    final double u = widget.size / 24;
    final Offset c = widget.centre.alongSize(size);
    final Offset? source = widget.from?.alongSize(size);
    Offset at(Offset o) => c + Offset(o.dx - 12, o.dy - 12.5) * u;
    // A point is a point whatever the phone: on a small one there are fewer.
    final double k = (widget.size / 300).clamp(0.78, 1.2);
    final double apart = 4.1 * k / u;
    final List<(Path, List<Offset>)> shapes = [
      for (final Path p in [flamePath(), middlePath(), heartPath()])
        (p, _round(p)),
    ];
    // How far inside a shape a point is, and below zero how far outside.
    double deep((Path, List<Offset>) shape, Offset p) {
      double near = double.infinity;
      for (final Offset o in shape.$2) {
        near = math.min(near, (o - p).distanceSquared);
      }
      return math.sqrt(near) * (shape.$1.contains(p) ? 1 : -1);
    }

    final List<_Ember> made = [];
    // Laid like the cells of a comb, each a little out of its place and of a
    // size of its own, so that it is full and never a pattern. Nothing has a
    // border: the flame's own edge frays into smaller sparks, a few of them
    // already out of it, and where one colour meets the next the two mix.
    int row = 0;
    for (double y = -2; y < 27; y += apart * 0.866, row++) {
      for (double x = row.isOdd ? apart / 2 : 0; x < 26; x += apart) {
        final Offset p =
            Offset(x, y) +
            Offset(r.nextDouble() - 0.5, r.nextDouble() - 0.5) * (apart * 0.7);
        final double out = deep(shapes[0], p);
        if (out < -1.5) continue;
        final double edge = ((out + 1.5) / 2.3).clamp(0, 1);
        if (r.nextDouble() > edge * edge) continue;
        final double toHeart = deep(shapes[2], p) / 1.5;
        final double toMiddle = deep(shapes[1], p) / 1.5;
        double mixed(double v) => v + (r.nextDouble() - 0.5) * 1.7;
        final int part = mixed(toHeart) > 0
            ? 2
            : mixed(toMiddle) > 0
            ? 1
            : 0;
        made.add(
          _Ember(
            r,
            at(p),
            (1.35 + r.nextDouble() * 1.15) * k * (0.55 + 0.45 * edge),
            part * 3 + r.nextInt(3),
            source,
          ),
        );
      }
    }
    return _embers = made;
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${widget.days}',
    excludeSemantics: true,
    child: LayoutBuilder(
      builder: (context, box) {
        final double u = widget.size / 24;
        final double set = u * (widget.days > 9 ? 7 : 7.8);
        final Offset heart =
            widget.centre.alongSize(box.biggest) + Offset(0, 4.7 * u);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _time,
                builder: (context, child) => Opacity(
                  opacity: widget.from == null
                      ? 1
                      : ((_time.value - 0.75) / 0.6).clamp(0, 1),
                  child: child,
                ),
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _UnderPainter(
                      widget.centre.alongSize(box.biggest),
                      widget.size,
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _EmberPainter(
                    _made(box.biggest),
                    time: _time,
                    centre: widget.centre.alongSize(box.biggest),
                    size: widget.size,
                    gathers: widget.from != null,
                  ),
                ),
              ),
            ),
            Positioned(
              left: heart.dx - 6 * u,
              width: 12 * u,
              top: heart.dy - set / 2,
              child: AnimatedBuilder(
                animation: _time,
                builder: (context, child) {
                  // Once the heart is there to hold it.
                  final double k = widget.from == null
                      ? 1
                      : Curves.easeOutCubic.transform(
                          ((_time.value - 1.05) / 0.42).clamp(0, 1),
                        );
                  return Opacity(
                    opacity: k,
                    child: Transform.scale(scale: 0.8 + 0.2 * k, child: child),
                  );
                },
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
                        color: const Color(0xFF2B0906),
                      ).copyWith(
                        fontFeatures: const [
                          ui.FontFeature.liningFigures(),
                          ui.FontFeature.tabularFigures(),
                        ],
                      ),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _EmberPainter extends CustomPainter {
  _EmberPainter(
    this.embers, {
    required this.time,
    required this.centre,
    required this.size,
    required this.gathers,
  }) : super(repaint: time);

  final List<_Ember> embers;
  final ValueNotifier<double> time;
  final Offset centre;
  final double size;
  final bool gathers;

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
          const [7, 4, 2][r.nextInt(3)],
        ),
    ];
  }();

  @override
  void paint(Canvas canvas, Size box) {
    final double t = time.value;
    _cloud.clear();
    if (t > 1.1 || !gathers) {
      final double on = gathers ? ((t - 1.1) * 1.2).clamp(0, 1) : 1;
      for (final (double f, double v, double x, double w, double r, int ink)
          in _loose) {
        final double k = (t * v + f) % 1;
        // They leave from the flame's head, never across its heart.
        _cloud.add(
          centre.dx + x * size * (0.42 + 0.3 * k) + math.sin(t * 1.7 + w) * 9,
          centre.dy - size * (0.24 + 0.5 * k),
          r * math.sin(k * math.pi) * on,
          ink,
        );
      }
    }
    for (final _Ember o in embers) {
      final double k = gathers ? ((t - o.wait) / o.time).clamp(0, 1) : 1;
      if (k <= 0) continue;
      final double e = 1 - math.pow(1 - k, 3.2).toDouble();
      final double live = gathers
          ? ((t - o.wait - o.time) * 1.4).clamp(0, 1)
          : 1;
      final double f = (t * o.speed + o.phase) % 1;
      // How it lives in its place: it climbs a little, and is lit again.
      final double dx = math.sin(t * 2.1 + o.phase) * 0.8;
      final double dy = 1.6 - f * 3.2;
      final double grown = 0.74 + 0.36 * math.sin(f * math.pi);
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

/// What is between one spark and the next: the fire's own light, out of
/// focus, so that the flame is full and ends nowhere.
class _UnderPainter extends CustomPainter {
  const _UnderPainter(this.centre, this.size);

  final Offset centre;
  final double size;

  @override
  void paint(Canvas canvas, Size box) {
    final double u = size / 24;
    canvas
      ..save()
      ..translate(centre.dx - 12 * u, centre.dy - 12.5 * u)
      ..scale(u);
    for (final (Path shape, int colour, double soft) in [
      (flamePath(), 0xB88E130D, 1.5),
      (middlePath(), 0xCCCF4A0A, 1.3),
      (heartPath(), 0xFFF5A51C, 1.0),
    ]) {
      canvas.drawPath(
        shape,
        Paint()
          ..color = Color(colour)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, soft),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_UnderPainter old) =>
      old.centre != centre || old.size != size;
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
            const [7, 5, 3, 1][_r.nextInt(4)],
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
