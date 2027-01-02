/// What usually stops a reader, as four small scenes at their cards' end, in
/// the hand of the reasons' own (ReasonPainter, lib/screens/
/// personalize_screen.dart): flat shapes, clean edges, a lighter ring behind,
/// each part coming in after the one before. Short on time, a clock with its
/// two minutes lit; where to start, a signpost that points everywhere; I
/// start and then I stop, a match alight, one going out and one burnt;
/// forgetting, a book whose pages fly away.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../state/personal_answers.dart' show Brake;
import 'start_flame.dart'
    show flamePath, heartPath, kFlame, kFlameHeart, kFlameMiddle, middlePath;

class BrakePainter extends CustomPainter {
  BrakePainter(this.brake, this.shown, {this.open = false})
    : super(repaint: shown);

  final Brake brake;
  final Animation<double> shown;

  /// Whether the card goes on under the drawing: what stood on its foot then
  /// fades into the card's colour rather than end in the middle of it.
  final bool open;

  /// One flat colour each, the reasons' own four (ReasonPainter.grounds).
  static const Map<Brake, Color> grounds = {
    Brake.time: Color(0xFF079A6B),
    Brake.where: Color(0xFF2563FF),
    Brake.stop: Color(0xFF7A3DFF),
    Brake.forget: Color(0xFFFF2E6E),
  };

  /// What is written on each.
  static const Map<Brake, Color> inks = {
    Brake.time: Color(0xFFFFFFFF),
    Brake.where: Color(0xFFFFFFFF),
    Brake.stop: Color(0xFFFFFFFF),
    Brake.forget: Color(0xFFFFFFFF),
  };

  static const int _cream = 0xFFFFF1C9;
  static const int _yellow = 0xFFFFC93C;
  static const int _orange = 0xFFFF7A2E;
  static const int _pink = 0xFFFF5D8F;

  @override
  void paint(Canvas canvas, Size size) {
    final double h = size.height, w = size.width, t = shown.value;
    double part(int i, int n) => Curves.easeOutCubic.transform(
      ((t * (1 + 0.12 * n)) - 0.12 * i).clamp(0.0, 1.0),
    );
    final double u = h / 130;
    final Offset c = Offset(w * 0.795, h * 0.5);
    switch (brake) {
      case Brake.time:
        _clock(canvas, c + Offset(4 * u, 10 * u), u, part);
      case Brake.where:
        _signpost(canvas, size, c, u, part);
      case Brake.stop:
        _matches(canvas, c, u, part);
      case Brake.forget:
        _book(canvas, c, u, part);
    }
  }

  static Paint _fill(int c) => Paint()..color = Color(c);

  /// A match's stick, lost in the card's colour at its foot where the card
  /// goes on.
  Paint _wood(int colour, double foot, double u) => Paint()
    ..shader = ui.Gradient.linear(
      Offset(0, foot - 34 * u),
      Offset(0, foot - 4 * u),
      [Color(colour), open ? grounds[Brake.stop]! : Color(colour)],
    );

  void _clock(
    Canvas canvas,
    Offset c,
    double u,
    double Function(int i, int n) part,
  ) {
    final double in_ = part(0, 3);
    canvas
      ..drawCircle(c, 84 * u * in_, _fill(0xFF12AE7B))
      ..drawCircle(c, 68 * u * in_, _fill(0xFF35C894));
    final double r = 53 * u * (0.7 + 0.3 * in_);
    canvas
      ..drawCircle(c, r, _fill(0xFF06281D))
      ..drawCircle(c, r - 6 * u, _fill(0xFFFFF7E2));
    // The two minutes, lit from the top of the hour.
    final double swept = part(1, 3);
    final double lit = r - 6 * u;
    const double two = 2 * math.pi * 2 / 60 * 1.9;
    canvas.drawPath(
      Path()
        ..moveTo(c.dx, c.dy)
        ..arcTo(
          Rect.fromCircle(center: c, radius: lit),
          -math.pi / 2,
          two * swept,
          false,
        )
        ..close(),
      _fill(0xFFFF4B1F),
    );
    // Its hours.
    for (int i = 0; i < 12; i++) {
      final double a = i * math.pi / 6;
      final Offset d = Offset(math.sin(a), -math.cos(a));
      final bool main = i % 3 == 0;
      canvas.drawLine(
        c + d * (lit - 4 * u),
        c + d * (lit - (main ? 11 : 8) * u),
        Paint()
          ..color = const Color(0xFF06281D)
          ..strokeWidth = (main ? 3.4 : 2) * u,
      );
    }
    void hand(double turns, double long, double wide) {
      final double a = turns * 2 * math.pi;
      final Offset d = Offset(math.sin(a), -math.cos(a));
      canvas.drawLine(
        c - d * (5 * u),
        c + d * long,
        Paint()
          ..color = const Color(0xFF06281D)
          ..strokeWidth = wide
          ..strokeCap = StrokeCap.round,
      );
    }

    hand(0.79, 23 * u, 5.2 * u);
    hand(two / (2 * math.pi) * swept, 36 * u, 4 * u);
    canvas
      ..drawCircle(c, 5.4 * u, _fill(0xFF06281D))
      ..drawCircle(c, 2 * u, _fill(0xFFFF4B1F));
  }

  void _signpost(
    Canvas canvas,
    Size size,
    Offset c,
    double u,
    double Function(int i, int n) part,
  ) {
    final double in_ = part(0, 4);
    final Offset sun = c + Offset(0, -6 * u);
    canvas
      ..drawCircle(sun, 78 * u * in_, _fill(0xFF4C83FF))
      ..drawCircle(sun, 57 * u * in_, _fill(0xFF7CA6FF));
    // The ground it stands on, a hill over another.
    final double foot = size.height;
    Paint hill(int colour, double top) => !open
        ? _fill(colour)
        : (Paint()
            ..shader = ui.Gradient.linear(
              Offset(0, foot - top * u),
              Offset(0, foot + 12 * u),
              [Color(colour), grounds[Brake.where]!],
            ));
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx + 46 * u, foot + 18 * u),
        width: 190 * u,
        height: 78 * u * in_,
      ),
      hill(0xFF1A4BD6, 21),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx - 30 * u, foot + 26 * u),
        width: 200 * u,
        height: 76 * u * in_,
      ),
      hill(0xFF153DB3, 12),
    );
    // The post.
    final double up = part(1, 4);
    final double top = c.dy - 52 * u;
    final double base = foot - 4 * u;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          c.dx - 3.6 * u,
          base - (base - top) * up,
          c.dx + 3.6 * u,
          base,
        ),
        Radius.circular(3 * u),
      ),
      _fill(0xFF0A1B52),
    );
    // Three ways at once, and no two the same.
    void board(double y, double long, int way, int colour, int i, double lean) {
      final double k = part(i, 4);
      if (k <= 0) return;
      canvas
        ..save()
        ..translate(c.dx, c.dy + y * u)
        ..rotate(lean)
        ..scale(way * k, k);
      final double l = long * u, b = 9.5 * u;
      canvas.drawPath(
        Path()
          ..moveTo(-16 * u, -b)
          ..lineTo(l - 11 * u, -b)
          ..lineTo(l, 0)
          ..lineTo(l - 11 * u, b)
          ..lineTo(-16 * u, b)
          ..close(),
        _fill(colour),
      );
      canvas.restore();
    }

    board(-37, 56, 1, _yellow, 2, -0.05);
    board(-13, 54, -1, _pink, 3, 0.07);
    board(11, 50, 1, _cream, 4, 0.06);
  }

  void _matches(
    Canvas canvas,
    Offset c,
    double u,
    double Function(int i, int n) part,
  ) {
    final double in_ = part(0, 4);
    final Offset light = c + Offset(-34 * u, -22 * u);
    canvas
      ..drawCircle(light, 70 * u * in_, _fill(0xFF8E59FF))
      ..drawCircle(light, 46 * u * in_, _fill(0xFFA47BFF));
    void stick(double x, double top, int wood, int head, int i) {
      final double k = part(i, 4);
      final double foot = c.dy + 76 * u;
      final double y = foot - (foot - (c.dy + top * u)) * k;
      canvas
        ..drawRect(
          Rect.fromLTRB(c.dx + (x - 3.3) * u, y, c.dx + (x + 3.3) * u, foot),
          _wood(wood, foot, u),
        )
        ..drawOval(
          Rect.fromCenter(
            center: Offset(c.dx + x * u, y),
            width: 11 * u,
            height: 15 * u,
          ),
          _fill(head),
        );
    }

    // Alight.
    stick(-34, 4, _cream, 0xFF8C1526, 1);
    final double burns = part(2, 4);
    if (burns > 0) {
      final double k = 2.5 * u * burns;
      canvas
        ..save()
        ..translate(c.dx - 34 * u - 12 * k, c.dy + 8 * u - 21.6 * k)
        ..scale(k);
      for (final (Path path, Color colour) in [
        (flamePath(), kFlame),
        (middlePath(), kFlameMiddle),
        (heartPath(), kFlameHeart),
      ]) {
        canvas.drawPath(path, Paint()..color = colour);
      }
      canvas.restore();
    }
    // Just gone out: its smoke goes up in one line.
    stick(4, 2, _cream, 0xFF1A0E4A, 2);
    final double smoke = part(3, 4);
    if (smoke > 0) {
      final Path way = Path()..moveTo(c.dx + 4 * u, c.dy - 8 * u);
      way
        ..cubicTo(
          c.dx - 8 * u,
          c.dy - 20 * u,
          c.dx + 17 * u,
          c.dy - 28 * u,
          c.dx + 5 * u,
          c.dy - 42 * u,
        )
        ..cubicTo(
          c.dx - 1 * u,
          c.dy - 49 * u,
          c.dx + 10 * u,
          c.dy - 54 * u,
          c.dx + 6 * u,
          c.dy - 62 * u,
        );
      for (final m in way.computeMetrics()) {
        canvas.drawPath(
          m.extractPath(0, m.length * smoke),
          Paint()
            ..color = const Color(0xFFE6DCFF)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4.2 * u
            ..strokeCap = StrokeCap.round,
        );
      }
    }
    // Burnt, and bent by it.
    final double last = part(4, 4);
    if (last > 0) {
      final double foot = c.dy + 76 * u;
      final double x = c.dx + 41 * u;
      final Paint line = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.6 * u;
      canvas.drawLine(
        Offset(x, foot),
        Offset(x, foot - 34 * u * last),
        line..shader = _wood(_cream, foot, u).shader,
      );
      final Path bent = Path()
        ..moveTo(x, foot - 33 * u)
        ..cubicTo(
          x,
          foot - 50 * u,
          x - 2 * u,
          foot - 62 * u,
          x + 10 * u,
          foot - 74 * u,
        );
      for (final m in bent.computeMetrics()) {
        canvas.drawPath(
          m.extractPath(0, m.length * last),
          Paint()
            ..color = const Color(0xFF1A0E4A)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 6.6 * u
            ..strokeCap = StrokeCap.round,
        );
      }
    }
  }

  void _book(
    Canvas canvas,
    Offset c,
    double u,
    double Function(int i, int n) part,
  ) {
    final double in_ = part(0, 4);
    final Offset air = c + Offset(2 * u, -14 * u);
    canvas
      ..drawCircle(air, 76 * u * in_, _fill(0xFFFF5388))
      ..drawCircle(air, 53 * u * in_, _fill(0xFFFF7EA7));
    // The book, open at the foot of the card.
    final double up = part(1, 4);
    final double y = c.dy + 30 * u + 44 * u * (1 - up);
    Path half(double side, double out, double drop) => Path()
      ..moveTo(c.dx, y)
      ..cubicTo(
        c.dx + side * 12 * u,
        y - 13 * u,
        c.dx + side * 32 * u,
        y - 12 * u,
        c.dx + side * out * u,
        y - 5 * u,
      )
      ..lineTo(c.dx + side * out * u, y + drop * u)
      ..cubicTo(
        c.dx + side * 32 * u,
        y + (drop - 7) * u,
        c.dx + side * 12 * u,
        y + (drop - 8) * u,
        c.dx,
        y + (drop + 5) * u,
      )
      ..close();
    for (final double side in const [-1, 1]) {
      canvas
        ..save()
        ..translate(0, 6 * u)
        ..drawPath(half(side, 61, 32), _fill(0xFF7A0B36))
        ..restore()
        ..drawPath(half(side, 55, 29), _fill(side < 0 ? 0xFFFFF7E2 : _cream));
      // Its lines, fewer and fewer: what was on them is in the air.
      for (int i = 0; i < 3; i++) {
        final double from = 13.0 + i * 1.5;
        final double to = side < 0 ? 46 - i * 7 : 30 - i * 9;
        if (to <= from) continue;
        canvas.drawLine(
          Offset(c.dx + side * from * u, y + (1 + i * 7) * u),
          Offset(c.dx + side * to * u, y + (0 + i * 7) * u),
          Paint()
            ..color = const Color(0xFFF29AB6)
            ..strokeWidth = 2.6 * u
            ..strokeCap = StrokeCap.round,
        );
      }
    }
    // The pages that left it, as birds, the nearest the largest.
    for (final (int i, (double, double, double, double, int) b) in const [
      (20.0, 2.0, 15.0, -0.10, _yellow),
      (-12.0, -18.0, 12.0, 0.16, 0xFFFFF7E2),
      (37.0, -30.0, 10.5, -0.22, 0xFFFFF7E2),
      (6.0, -44.0, 8.5, 0.06, _orange),
      (-36.0, -42.0, 7.0, 0.20, _cream),
    ].indexed) {
      final double k = part(1 + i ~/ 2, 4);
      if (k <= 0) continue;
      final double s = b.$3 * u;
      canvas
        ..save()
        ..translate(
          c.dx + b.$1 * u * k + 8 * u * (1 - k),
          c.dy + b.$2 * u + 46 * u * (1 - k),
        )
        ..rotate(b.$4)
        ..scale(0.3 + 0.7 * k);
      for (final double side in const [-1, 1]) {
        canvas.drawPath(
          Path()
            ..moveTo(0, s * 0.34)
            ..quadraticBezierTo(side * s * 0.5, -s * 0.62, side * s, -s * 0.2)
            ..quadraticBezierTo(side * s * 0.62, -s * 0.12, 0, s * 0.62)
            ..close(),
          _fill(b.$5),
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant BrakePainter old) => old.brake != brake;
}
