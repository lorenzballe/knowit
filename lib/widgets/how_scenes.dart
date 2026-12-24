/// The four pictures of "How we write the cards", in the onboarding's own
/// hand: flat shapes with clean edges, one thing each, on full colour. A
/// card being written, a card under a lens, the five of the day coming up
/// with the sun, and the readers a card answers to.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

enum HowScene { written, checked, dealt, readers }

class HowScenePicture extends StatelessWidget {
  const HowScenePicture(this.scene, {super.key, this.height = 208});

  final HowScene scene;
  final double height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 1100),
        curve: Curves.easeOutCubic,
        builder: (context, t, _) => CustomPaint(painter: _HowPainter(scene, t)),
      ),
    ),
  );
}

const Color _ink = Color(0xFF17102B);
const Color _sun = Color(0xFFFFE07A);
const Color _paper = Color(0xFFFFFDF7);

class _HowPainter extends CustomPainter {
  const _HowPainter(this.scene, this.t);

  final HowScene scene;

  /// How far the scene has come together, 0 to 1.
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a board 340 by 208 and set in the middle.
    final double k = math.min(size.width / 340, size.height / 208);
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(k);
    switch (scene) {
      case HowScene.written:
        _written(canvas);
      case HowScene.checked:
        _checked(canvas);
      case HowScene.dealt:
        _dealt(canvas);
      case HowScene.readers:
        _readers(canvas);
    }
    canvas.restore();
  }

  void _halo(Canvas canvas, Offset c, double r) {
    for (final double f in const [1, .76, .54]) {
      canvas.drawCircle(
        c,
        r * f,
        Paint()..color = Colors.white.withValues(alpha: .13),
      );
    }
  }

  /// A card [w] by [h] in the middle, turned by [turn].
  void _card(
    Canvas canvas,
    Offset c,
    double w,
    double h,
    double turn,
    Color colour, [
    void Function(Canvas)? inside,
  ]) {
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..rotate(turn)
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: w, height: h),
          Radius.circular(w * .13),
        ),
        Paint()..color = colour,
      );
    inside?.call(canvas);
    canvas.restore();
  }

  void _bar(Canvas canvas, double x, double y, double w, double h, Color c) {
    if (w <= 0) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, w, h),
        Radius.circular(h / 2),
      ),
      Paint()..color = c,
    );
  }

  void _star(Canvas canvas, Offset c, double r, Color colour) {
    final Path p = Path()..moveTo(c.dx, c.dy - r);
    for (int i = 0; i < 4; i++) {
      final double a = -math.pi / 2 + (i + 1) * math.pi / 2;
      p.quadraticBezierTo(
        c.dx,
        c.dy,
        c.dx + math.cos(a) * r,
        c.dy + math.sin(a) * r,
      );
    }
    canvas.drawPath(p..close(), Paint()..color = colour);
  }

  /// How much of the [i]th of [n] parts is there yet.
  double _part(int i, int n) => ((t * n) - i).clamp(0.0, 1.0);

  void _written(Canvas canvas) {
    _halo(canvas, Offset.zero, 116);
    _card(canvas, const Offset(-26, 4), 118, 158, -.17, const Color(0xFFB79BFF));
    _card(canvas, const Offset(10, 2), 124, 164, .07, _paper, (c) {
      _bar(c, -44, -58, 34, 7, const Color(0xFF6E3AFF));
      _bar(c, -44, -38, 88 * _part(0, 4), 13, _ink);
      _bar(c, -44, -18, 62 * _part(1, 4), 13, _ink);
      for (final (int i, double w) in const [(0, 88.0), (1, 80.0), (2, 50.0)]) {
        _bar(
          c,
          -44,
          14 + i * 16,
          w * _part(2, 4),
          6,
          const Color(0xFFCFC6E6),
        );
      }
    });
    _star(canvas, const Offset(82, -62), 32 * _part(3, 4), _sun);
    _star(canvas, const Offset(112, -22), 14 * _part(3, 4), Colors.white);
    _star(canvas, const Offset(-100, 56), 12 * _part(3, 4), Colors.white);
  }

  void _checked(Canvas canvas) {
    _halo(canvas, Offset.zero, 116);
    _card(canvas, const Offset(-22, 0), 134, 168, -.06, _paper, (c) {
      _bar(c, -48, -62, 70, 12, _ink);
      for (int i = 0; i < 6; i++) {
        _bar(
          c,
          -48,
          -32 + i * 17,
          i == 5 ? 46 : (i.isOdd ? 82 : 94),
          6,
          i == 2 ? const Color(0xFF17B978) : const Color(0xFFC6D9D3),
        );
      }
    });
    // The lens comes in from the right and rests on the page.
    final Offset c = Offset(44 + 60 * (1 - t), 14 - 22 * (1 - t));
    final Paint handle = Paint()
      ..color = _ink
      ..strokeWidth = 17
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(c + const Offset(38, 38), c + const Offset(70, 70), handle)
      ..drawCircle(c, 54, Paint()..color = _ink)
      ..drawCircle(c, 43, Paint()..color = _sun);
    final double tick = _part(1, 2);
    if (tick > 0) {
      final Path p = Path()
        ..moveTo(c.dx - 18, c.dy + 1)
        ..lineTo(c.dx - 5, c.dy + 15)
        ..lineTo(c.dx + 20, c.dy - 14);
      final metric = p.computeMetrics().first;
      canvas.drawPath(
        metric.extractPath(0, metric.length * tick),
        Paint()
          ..color = _ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  void _dealt(Canvas canvas) {
    final Offset sun = Offset(0, -34 + 40 * (1 - t));
    for (final (double r, double a) in const [
      (112.0, .16),
      (88.0, .22),
      (66.0, .34),
    ]) {
      canvas.drawCircle(sun, r, Paint()..color = _sun.withValues(alpha: a));
    }
    canvas.drawCircle(sun, 46, Paint()..color = _sun);
    const List<Color> hues = [
      Color(0xFF2456F5),
      Color(0xFFF0347F),
      Color(0xFF00A67A),
      Color(0xFF6E3AFF),
      _paper,
    ];
    // Outer ones first, the middle one in front.
    for (final (int at, int hue) in const [
      (-2, 0),
      (2, 1),
      (-1, 2),
      (1, 3),
      (0, 4),
    ]) {
      final double a = at * .27 * t;
      const Offset foot = Offset(0, 230);
      final Offset c = foot + Offset(math.sin(a), -math.cos(a)) * 194;
      _card(canvas, c, 78, 106, a, hues[hue], (c) {
        final bool light = hue == 4;
        final Color on = light ? _ink : Colors.white;
        _bar(c, -26, -36, 22, 5, on.withValues(alpha: .6));
        _bar(c, -26, -22, 52, 8, on);
        _bar(c, -26, -9, 36, 8, on);
      });
    }
  }

  void _readers(Canvas canvas) {
    _halo(canvas, const Offset(0, -14), 108);
    _card(canvas, const Offset(0, -18), 104, 136, -.05, _paper, (c) {
      _bar(c, -36, -46, 28, 6, const Color(0xFFF0347F));
      _bar(c, -36, -30, 72, 11, _ink);
      _bar(c, -36, -13, 48, 11, _ink);
      _bar(c, -36, 12, 72, 6, const Color(0xFFE9CDD9));
      _bar(c, -36, 26, 60, 6, const Color(0xFFE9CDD9));
    });
    // The flag a reader planted on it.
    final double up = _part(1, 2);
    final Offset pole = Offset(28, -80 + 24 * (1 - up));
    canvas
      ..drawLine(
        pole,
        pole + const Offset(0, -40),
        Paint()
          ..color = _ink
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round,
      )
      ..drawPath(
        Path()
          ..moveTo(pole.dx + 2, pole.dy - 42)
          ..lineTo(pole.dx + 2 + 52 * up, pole.dy - 28)
          ..lineTo(pole.dx + 2, pole.dy - 14)
          ..close(),
        Paint()..color = _sun,
      );
    // The readers, along the foot.
    const List<Color> hues = [
      Color(0xFFFFB02E),
      Color(0xFF2456F5),
      Color(0xFF00B488),
      Color(0xFF6E3AFF),
      Color(0xFFFF6A3D),
      Color(0xFF1C9CFF),
      Color(0xFFB02BD0),
    ];
    const List<Color> skins = [
      Color(0xFFFFD9BF),
      Color(0xFF8A5238),
      Color(0xFFF1BC94),
      Color(0xFF5E3626),
      Color(0xFFFFE2CC),
      Color(0xFFC98A62),
      Color(0xFFF1BC94),
    ];
    for (int i = 0; i < 7; i++) {
      final double inn = Curves.easeOutBack.transform(_part(i, 7));
      final Offset c = Offset((i - 3) * 48, i.isOdd ? 72 : 64);
      canvas
        ..save()
        ..translate(c.dx, c.dy)
        ..scale(inn)
        ..drawCircle(Offset.zero, 30, Paint()..color = const Color(0xFFD81F68))
        ..clipPath(
          Path()
            ..addOval(Rect.fromCircle(center: Offset.zero, radius: 26)),
        )
        ..drawColor(hues[i], BlendMode.srcOver)
        ..drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-19, 10, 38, 40),
            const Radius.circular(17),
          ),
          Paint()..color = Colors.white,
        )
        ..drawCircle(const Offset(0, -3), 11, Paint()..color = skins[i])
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_HowPainter old) => old.t != t || old.scene != scene;
}
