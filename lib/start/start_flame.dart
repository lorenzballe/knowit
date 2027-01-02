/// The streak's flame as the start draws it, and the same flame made of
/// sparks for the moment the goal is promised.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// The flame's outline, on the 24-unit grid its parts are all drawn on.
Path flamePath() => Path()
  ..moveTo(12, 0.5)
  ..cubicTo(13.2, 5.5, 20.5, 8.5, 20.5, 15)
  ..cubicTo(20.5, 20, 16.6, 23.5, 12, 23.5)
  ..cubicTo(7.4, 23.5, 3.5, 20, 3.5, 15)
  ..cubicTo(3.5, 11, 5.8, 8.6, 7, 7)
  ..cubicTo(7.6, 9.2, 8.7, 10.6, 9.8, 11)
  ..cubicTo(9.3, 7.2, 10.4, 3.4, 12, 0.5)
  ..close();

/// The flame, one shape made of light: a body from gold to deep red, a bright
/// heart low in it, and a thread of light down its left edge. [width] takes
/// its halo in, which is a good part of it: the flame itself is a shade over
/// half as wide.
class StartFlame extends StatelessWidget {
  const StartFlame({super.key, required this.width, this.halo = 1});

  final double width;

  /// How strong the glow round it is; 0 for a flame too small for one.
  final double halo;

  static const double ratio = 32 / 34;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: width * ratio,
    child: CustomPaint(painter: _FlamePainter(halo)),
  );
}

class _FlamePainter extends CustomPainter {
  const _FlamePainter(this.halo);

  final double halo;

  @override
  void paint(Canvas canvas, Size size) {
    final double u = size.width / 34;
    final Path shape = flamePath();
    canvas
      ..save()
      ..scale(u)
      ..translate(5, 4);
    if (halo > 0) {
      canvas.drawPath(
        shape,
        Paint()
          ..color = Color.fromRGBO(255, 90, 31, 0.5 * halo)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.1),
      );
    }
    final Rect box = shape.getBounds();
    Offset at(Rect r, double x, double y) =>
        Offset(r.left + r.width * x, r.top + r.height * y);
    canvas.drawPath(
      shape,
      Paint()
        ..shader = ui.Gradient.linear(
          at(box, 0.3, 0),
          at(box, 0.62, 1),
          const [
            Color(0xFFFFC246),
            Color(0xFFFF7A1F),
            Color(0xFFF4381F),
            Color(0xFFC4123A),
          ],
          const [0, 0.36, 0.78, 1],
        ),
    );
    canvas
      ..save()
      ..clipPath(shape);
    // The heart: the same flame, smaller and lower, fading at its edge.
    canvas
      ..save()
      ..translate(3.2, 7.3)
      ..scale(0.735);
    final double r = 0.62 * box.longestSide;
    canvas.drawPath(
      shape,
      Paint()
        ..shader = ui.Gradient.radial(
          at(box, 0.5, 0.82),
          r,
          const [
            Color(0xFFFFF6CF),
            Color(0xFFFFD957),
            Color(0xD9FF9A2B),
            Color(0x00FF7A1F),
          ],
          const [0, 0.3, 0.66, 1],
        )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.42),
    );
    canvas.restore();
    canvas.drawPath(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..shader = ui.Gradient.linear(
          at(box, 0, 0),
          at(box, 0.7, 0.8),
          const [Color(0xF2FFFFFF), Color(0x2EFFFFFF), Color(0x00FFFFFF)],
          const [0, 0.5, 1],
        )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.42),
    );
    canvas
      ..restore()
      ..restore();
  }

  @override
  bool shouldRepaint(_FlamePainter old) => old.halo != halo;
}

/// The sparks' pictures: one soft dot in each of the fire's colours, side by
/// side in one image, made once.
abstract final class _Sparks {
  static const List<Color> colours = [
    Color(0xFFFF2E4C),
    Color(0xFFFF4B2A),
    Color(0xFFFF7A1A),
    Color(0xFFFFA62B),
    Color(0xFFFFC21F),
    Color(0xFFFFD84A),
    Color(0xFFFFF0B0),
  ];
  static const double side = 32;
  static ui.Image? _image;

  static ui.Image get image {
    if (_image case final ui.Image made) return made;
    final ui.PictureRecorder rec = ui.PictureRecorder();
    final Canvas canvas = Canvas(rec);
    for (int i = 0; i < colours.length; i++) {
      final Offset c = Offset(side * i + side / 2, side / 2);
      canvas.drawRect(
        Rect.fromLTWH(side * i, 0, side, side),
        Paint()
          ..shader = ui.Gradient.radial(
            c,
            side / 2,
            [
              Colors.white,
              colours[i],
              colours[i].withValues(alpha: 0.53),
              colours[i].withValues(alpha: 0),
            ],
            const [0, 0.18, 0.42, 1],
          ),
      );
    }
    final ui.Picture picture = rec.endRecording();
    final ui.Image made = picture.toImageSync(
      (side * colours.length).round(),
      side.round(),
    );
    picture.dispose();
    return _image = made;
  }
}

/// A great many soft dots of fire drawn in one go.
class _Cloud {
  _Cloud(int most)
    : _at = Float32List(most * 4),
      _from = Float32List(most * 4),
      _ink = Int32List(most);

  final Float32List _at;
  final Float32List _from;
  final Int32List _ink;
  int _n = 0;

  void clear() => _n = 0;

  void add(double x, double y, double r, int colour, double alpha) {
    if (alpha <= 0.004 || _n >= _ink.length) return;
    final int i = _n * 4;
    final double scale = r * 2 / _Sparks.side;
    _at[i] = scale;
    _at[i + 1] = 0;
    _at[i + 2] = x - r;
    _at[i + 3] = y - r;
    _from[i] = _Sparks.side * colour;
    _from[i + 1] = 0;
    _from[i + 2] = _Sparks.side * (colour + 1);
    _from[i + 3] = _Sparks.side;
    _ink[_n] = ((alpha.clamp(0, 1) * 255).round() << 24) | 0x00FFFFFF;
    _n++;
  }

  void paint(Canvas canvas) {
    if (_n == 0) return;
    canvas.drawRawAtlas(
      _Sparks.image,
      Float32List.sublistView(_at, 0, _n * 4),
      Float32List.sublistView(_from, 0, _n * 4),
      Int32List.sublistView(_ink, 0, _n),
      BlendMode.modulate,
      null,
      Paint()..blendMode = BlendMode.plus,
    );
  }
}

class _Ember {
  _Ember(math.Random r, this.x, this.y, this.colour, Offset source)
    : size = 1.6 + r.nextDouble() * r.nextDouble() * 5.2,
      phase = r.nextDouble() * 6.28,
      speed = 0.25 + r.nextDouble() * 0.55,
      wait = r.nextDouble() * 0.55,
      time = 0.75 + r.nextDouble() * 0.8,
      sway = (r.nextDouble() - 0.5) * 190,
      fromX = source.dx + (r.nextDouble() - 0.5) * 220,
      fromY = source.dy + (r.nextDouble() - 0.5) * 26;

  final double x, y, size, phase, speed, wait, time, sway, fromX, fromY;
  final int colour;
}

/// The flame made of sparks: they rise from where the finger held and come
/// together into it, then live: each breathes up and is lit again, and a few
/// break away.
class EmberFlame extends StatefulWidget {
  const EmberFlame({
    super.key,
    required this.centre,
    required this.size,
    required this.from,
    this.count = 1700,
  });

  /// Where the flame stands, as a share of the room it is given.
  final Alignment centre;

  /// Its height.
  final double size;

  /// Where the sparks come from, in the same measure as [centre].
  final Alignment from;
  final int count;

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
  Size? _for;

  List<_Ember> _made(Size size) {
    if (_embers != null && _for == size) return _embers!;
    _for = size;
    final math.Random r = math.Random(11);
    final Path shape = flamePath();
    final ui.PathMetric edge = shape.computeMetrics().first;
    final double u = widget.size / 24;
    final Offset c = widget.centre.alongSize(size);
    final Offset source = widget.from.alongSize(size);
    // Three flames one in the other, hotter towards the heart.
    const List<(double, double, double, List<int>)> layers = [
      (0, 0, 1, [0, 1, 2]),
      (2.4, 4.7, 0.8, [2, 3]),
      (4.8, 9.4, 0.6, [4, 5, 6]),
    ];
    final List<_Ember> made = [];
    for (int i = 0; i < widget.count; i++) {
      final int z = i % 10;
      final int k = z < 5
          ? 0
          : z < 8
          ? 1
          : 2;
      final (double a, double b, double q, List<int> inks) = layers[k];
      double x, y;
      if (r.nextDouble() < (k == 0 ? 0.66 : 0.5)) {
        final Offset o = edge
            .getTangentForOffset(r.nextDouble() * edge.length)!
            .position;
        x = o.dx + (r.nextDouble() - 0.5) * 0.5;
        y = o.dy + (r.nextDouble() - 0.5) * 0.5;
      } else {
        do {
          x = 3 + r.nextDouble() * 18;
          y = r.nextDouble() * 24;
        } while (!shape.contains(Offset(x, y)));
      }
      made.add(
        _Ember(
          r,
          c.dx + (a + x * q - 12) * u,
          c.dy + (b + y * q - 12.5) * u,
          inks[r.nextInt(inks.length)],
          source,
        ),
      );
    }
    return _embers = made;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => CustomPaint(
      size: box.biggest,
      painter: _EmberPainter(
        _made(box.biggest),
        time: _time,
        centre: widget.centre.alongSize(box.biggest),
        size: widget.size,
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

  late final _Cloud _cloud = _Cloud(embers.length + _loose.length);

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
          1.4 + r.nextDouble() * 3.4,
          const [4, 2, 0][r.nextInt(3)],
        ),
    ];
  }();

  @override
  void paint(Canvas canvas, Size box) {
    final double t = time.value;
    _cloud.clear();
    for (final _Ember o in embers) {
      final double k = ((t - o.wait) / o.time).clamp(0, 1);
      if (k <= 0) continue;
      final double e = 1 - math.pow(1 - k, 3.2).toDouble();
      final double live = ((t - o.wait - o.time) * 1.4).clamp(0, 1);
      final double f = (t * o.speed + o.phase) % 1;
      final double x =
          o.fromX +
          (o.x - o.fromX) * e +
          math.sin(o.phase + t * 3.2) * (1 - e) * 0.5 * o.sway +
          math.sin(t * 2.1 + o.phase) * 1.1 * live;
      final double y = o.fromY + (o.y - o.fromY) * e - f * 9 * live;
      final double a =
          (k < 0.12 ? k / 0.12 : 1) *
          (1 - live + live * (0.34 + 0.66 * math.sin(f * math.pi)));
      _cloud.add(x, y, o.size * (1 + (1 - e) * 0.7), o.colour, a);
    }
    if (t > 1.1) {
      for (final (double f, double v, double x, double w, double r, int ink)
          in _loose) {
        final double k = (t * v + f) % 1;
        _cloud.add(
          centre.dx + x * size * (0.5 + 0.5 * k) + math.sin(t * 1.7 + w) * 9,
          centre.dy + size * 0.2 - k * size * 1.02,
          r,
          ink,
          math.sin(k * math.pi) * 0.85 * ((t - 1.1) * 1.2).clamp(0, 1),
        );
      }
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
  final _Cloud _cloud = _Cloud(700);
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
            1.5 + _r.nextDouble() * 4.5,
            const [4, 5, 2, 1][_r.nextInt(4)],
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
      _cloud.add(s.x, s.y, s.r, s.ink, math.min(1, s.left * 1.5));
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
