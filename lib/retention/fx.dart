// Design only: the shared effects of the retention screens. Light, rings,
// medals, particles, landscapes: the things that make a moment feel made.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

Color mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;

/// A soft light: a radial glow of [color] centred at [at].
class Glow extends StatelessWidget {
  final Alignment at;
  final Color color;
  final double radius;
  final double alpha;
  const Glow(this.at, this.color, {super.key, this.radius = 0.9, this.alpha = 0.35});

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: at,
            radius: radius,
            colors: [color.withValues(alpha: alpha), color.withValues(alpha: 0)],
          ),
        ),
      ),
    ),
  );
}

/// An Apple-Fitness-quality ring: a faint track, a sweep that deepens along
/// its length, a rounded head with a soft shadow where it ends.
class FitRing extends CustomPainter {
  final double value;
  final List<Color> colors;
  final double width;
  final Color track;
  FitRing(this.value, this.colors, this.width, this.track);

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = (Offset.zero & size).deflate(width / 2);
    final Offset c = r.center;
    final double rad = r.width / 2;
    canvas.drawCircle(
      c,
      rad,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = track,
    );
    final double sweep = math.pi * 2 * value.clamp(0.001, 1);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-math.pi / 2);
    canvas.translate(-c.dx, -c.dy);
    final Paint arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: colors,
        stops: [for (int i = 0; i < colors.length; i++) i / (colors.length - 1) * value],
        endAngle: math.pi * 2,
      ).createShader(r);
    canvas.drawArc(r, 0, sweep, false, arc);
    canvas.drawCircle(Offset(c.dx + rad, c.dy), width / 2, Paint()..color = colors.first);
    // The head: a disc with a shadow cast forward.
    final Offset head = c + Offset(math.cos(sweep), math.sin(sweep)) * rad;
    canvas.drawCircle(
      head + Offset(math.cos(sweep + math.pi / 2), math.sin(sweep + math.pi / 2)) * 2,
      width / 2,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawCircle(head, width / 2, Paint()..color = colors.last);
    canvas.restore();
  }

  @override
  bool shouldRepaint(FitRing old) => old.value != value;
}

Widget fitRing(double size, double value, List<Color> colors, double width,
    Color track, {Widget? child}) => SizedBox(
  width: size,
  height: size,
  child: CustomPaint(
    painter: FitRing(value, colors, width, track),
    child: child == null ? null : Center(child: child),
  ),
);

/// Confetti in several colours and shapes, caught mid-burst round [centre].
class Confetti extends CustomPainter {
  final List<Color> colors;
  final int seed;
  final double spread;
  Confetti(this.colors, {this.seed = 7, this.spread = 1});

  @override
  void paint(Canvas canvas, Size size) {
    final math.Random rnd = math.Random(seed);
    final Offset o = Offset(size.width / 2, size.height * 0.3);
    for (int i = 0; i < 46; i++) {
      final double a = rnd.nextDouble() * math.pi * 2;
      final double r = (110 + rnd.nextDouble() * 120) * spread;
      final Offset at = o + Offset(math.cos(a) * r * 1.05, math.sin(a) * r * 0.75);
      if (at.dy > size.height * 0.52) continue;
      final Paint p = Paint()
        ..color = colors[i % colors.length].withValues(alpha: 0.55 + rnd.nextDouble() * 0.45);
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(rnd.nextDouble() * math.pi);
      switch (i % 4) {
        case 0:
          canvas.drawRRect(
            RRect.fromRectAndRadius(const Rect.fromLTWH(-7, -2.5, 14, 5), const Radius.circular(2)),
            p,
          );
        case 1:
          canvas.drawCircle(Offset.zero, 3 + rnd.nextDouble() * 2.5, p);
        case 2:
          final Path t = Path()
            ..moveTo(0, -5)
            ..lineTo(5, 4)
            ..lineTo(-5, 4)
            ..close();
          canvas.drawPath(t, p);
        default:
          final Path s = Path()
            ..moveTo(-6, 0)
            ..quadraticBezierTo(-3, -5, 0, 0)
            ..quadraticBezierTo(3, 5, 6, 0);
          canvas.drawPath(
            s,
            p
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.4
              ..strokeCap = StrokeCap.round,
          );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(Confetti old) => false;
}

/// Light rays fanning from a point: the stage light of a celebration.
class Rays extends CustomPainter {
  final Color color;
  final Offset centre;
  Rays(this.color, this.centre);

  @override
  void paint(Canvas canvas, Size size) {
    final Offset o = Offset(size.width * centre.dx, size.height * centre.dy);
    final double len = size.longestSide;
    for (int i = 0; i < 14; i++) {
      final double a = i * math.pi * 2 / 14;
      final Path ray = Path()
        ..moveTo(o.dx, o.dy)
        ..lineTo(o.dx + math.cos(a - 0.07) * len, o.dy + math.sin(a - 0.07) * len)
        ..lineTo(o.dx + math.cos(a + 0.07) * len, o.dy + math.sin(a + 0.07) * len)
        ..close();
      canvas.drawPath(
        ray,
        Paint()
          ..shader = RadialGradient(
            colors: [color.withValues(alpha: 0.16), color.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: o, radius: len * 0.55)),
      );
    }
  }

  @override
  bool shouldRepaint(Rays old) => false;
}

/// Rolling hills in layers of one hue: the land a path crosses.
class Hills extends CustomPainter {
  final Color hue;
  final Color ground;
  Hills(this.hue, this.ground);

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width, h = size.height;
    final List<(double, double, double)> layers = [
      (0.52, 0.10, 0.10),
      (0.66, 0.16, 0.18),
      (0.80, 0.22, 0.28),
    ];
    for (int i = 0; i < layers.length; i++) {
      final (top, amp, t) = layers[i];
      final Path p = Path()..moveTo(0, h);
      p.lineTo(0, h * top);
      for (double x = 0; x <= w; x += 8) {
        final double y = h * top -
            math.sin(x / w * math.pi * (1.4 + i * 0.5) + i) * h * amp * 0.35;
        p.lineTo(x, y);
      }
      p.lineTo(w, h);
      p.close();
      canvas.drawPath(p, Paint()..color = mix(ground, hue, t));
    }
  }

  @override
  bool shouldRepaint(Hills old) => false;
}

/// Small stars or dust motes scattered in a band.
class Motes extends CustomPainter {
  final Color color;
  final int count;
  final int seed;
  Motes(this.color, {this.count = 40, this.seed = 3});

  @override
  void paint(Canvas canvas, Size size) {
    final math.Random r = math.Random(seed);
    for (int i = 0; i < count; i++) {
      canvas.drawCircle(
        Offset(r.nextDouble() * size.width, r.nextDouble() * size.height * 0.6),
        0.6 + r.nextDouble() * 1.6,
        Paint()..color = color.withValues(alpha: 0.15 + r.nextDouble() * 0.5),
      );
    }
  }

  @override
  bool shouldRepaint(Motes old) => false;
}

/// A medal: a bevelled metallic rim, a disc in the subject's gradient, the
/// tier's mark, two ribbon tails behind.
class Medal extends StatelessWidget {
  final double size;
  final List<Color> hues;
  final IconData icon;
  final String? number;
  const Medal({super.key, required this.size, required this.hues, required this.icon, this.number});

  @override
  Widget build(BuildContext context) {
    final double s = size;
    Widget tail(double angle, double dx) => Positioned(
      left: s / 2 + dx - s * 0.13,
      top: s * 0.62,
      child: Transform.rotate(
        angle: angle,
        child: ClipPath(
          clipper: _Notch(),
          child: Container(
            width: s * 0.26,
            height: s * 0.5,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [mix(hues.last, Colors.black, 0.25), mix(hues.last, Colors.black, 0.45)],
              ),
            ),
          ),
        ),
      ),
    );
    return SizedBox(
      width: s,
      height: s * 1.15,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          tail(0.32, -s * 0.16),
          tail(-0.32, s * 0.16),
          Container(
            width: s,
            height: s,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const SweepGradient(
                colors: [
                  Color(0xFFFFF6D8),
                  Color(0xFFE9B949),
                  Color(0xFFFFF1C2),
                  Color(0xFFB8862B),
                  Color(0xFFFFF6D8),
                ],
              ),
              boxShadow: [
                BoxShadow(color: hues.first.withValues(alpha: 0.55), blurRadius: 50, spreadRadius: 4),
                BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 18, offset: const Offset(0, 10)),
              ],
            ),
            padding: EdgeInsets.all(s * 0.075),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [mix(hues.first, Colors.white, 0.15), hues.last],
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // A highlight across the top, like light on enamel.
                  Positioned(
                    top: s * 0.06,
                    child: Container(
                      width: s * 0.55,
                      height: s * 0.22,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(s),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.white.withValues(alpha: 0.35), Colors.white.withValues(alpha: 0)],
                        ),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: s * 0.3, color: Colors.white),
                      if (number != null)
                        Text(
                          number!,
                          style: AppText.display(size: s * 0.2, height: 1, color: Colors.white),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Notch extends CustomClipper<Path> {
  @override
  Path getClip(Size s) => Path()
    ..lineTo(s.width, 0)
    ..lineTo(s.width, s.height)
    ..lineTo(s.width / 2, s.height * 0.82)
    ..lineTo(0, s.height)
    ..close();

  @override
  bool shouldReclip(_Notch old) => false;
}

/// A frosted pill: the glass the app's chrome is made of, without a border.
class GlassPill extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? tint;
  const GlassPill({super.key, required this.child, this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 8), this.tint});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: tint ?? (p.isDark ? Colors.white.withValues(alpha: 0.10) : Colors.white.withValues(alpha: 0.75)),
        borderRadius: BorderRadius.circular(40),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: p.isDark ? 0.3 : 0.08), blurRadius: 18, offset: const Offset(0, 6)),
        ],
      ),
      child: child,
    );
  }
}
