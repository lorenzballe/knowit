/// The challenges' pictures: small posters. The ground is one flat colour of
/// the app's own, as every card's is, and the picture is cut out of two
/// tones, cream and black, in shapes as large as the room allows. No
/// gradient, no third colour, no detail that a phone would show as dust
/// (owner, 23 December 2026: "ogni carta assolutamente in tinta unita").
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../remote/knobs.dart';
import '../../theme.dart';
import 'challenge_marks.dart';

/// 1: the challenges in the app's full colours with these pictures; 0: the
/// line drawings on muted grounds, as before (`challenges.vivid`).
const RemoteNumber kVividChallenges = RemoteNumber(
  'challenges.vivid',
  fallback: 1,
  min: 0,
  max: 1,
);

/// A game's ground: one of the subjects' colours, flat.
Color gameGroundOf(ChallengeMark mark) => switch (mark) {
  ChallengeMark.sixty => const Color(0xFFFF7A1A),
  ChallengeMark.bigger => const Color(0xFF2B5BFF),
  ChallengeMark.range => const Color(0xFF00D45A),
  ChallengeMark.order => const Color(0xFFFF2E78),
  ChallengeMark.crossword => const Color(0xFF7A3DFF),
  ChallengeMark.year => const Color(0xFFFFB300),
  ChallengeMark.chain => const Color(0xFFFF3B30),
  ChallengeMark.closer => const Color(0xFF00D5E0),
  _ => const Color(0xFF1C1C20),
};

/// Whether [mark] has a picture here.
bool hasScene(ChallengeMark mark) => switch (mark) {
  ChallengeMark.sixty ||
  ChallengeMark.bigger ||
  ChallengeMark.range ||
  ChallengeMark.order ||
  ChallengeMark.crossword ||
  ChallengeMark.year ||
  ChallengeMark.chain ||
  ChallengeMark.closer => true,
  _ => false,
};

/// Draws [mark]'s picture in a square of 100 fitted to the room it has. [t],
/// 0 to 1, is how far it has come in.
class GameScenePainter extends CustomPainter {
  const GameScenePainter(this.mark, {this.t = 1});

  final ChallengeMark mark;
  final double t;

  static const Color _cream = Color(0xFFFFF6E6);
  static const Color _black = Color(0xFF14110F);

  double _part(double from, double to) =>
      Curves.easeOutCubic.transform(((t - from) / (to - from)).clamp(0, 1));

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final double s = size.shortestSide;
    canvas.save();
    canvas.translate((size.width - s) / 2, (size.height - s) / 2);
    canvas.scale(s / 100);
    switch (mark) {
      case ChallengeMark.sixty:
        _sixty(canvas);
      case ChallengeMark.bigger:
        _bigger(canvas);
      case ChallengeMark.range:
        _range(canvas);
      case ChallengeMark.order:
        _order(canvas);
      case ChallengeMark.crossword:
        _crossword(canvas);
      case ChallengeMark.year:
        _year(canvas);
      case ChallengeMark.chain:
        _chain(canvas);
      case ChallengeMark.closer:
        _closer(canvas);
      default:
        break;
    }
    canvas.restore();
  }

  static Paint _of(Color c) => Paint()..color = c;

  static void _box(
    Canvas canvas,
    double x,
    double y,
    double w,
    double h,
    double r,
    Color c,
  ) => canvas.drawRRect(
    RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
    _of(c),
  );

  /// A letter or a figure in the app's display face, its middle at ([x], [y]).
  static void _glyph(
    Canvas canvas,
    String g,
    double x,
    double y,
    Color c, [
    double size = 21,
  ]) {
    final TextPainter p = TextPainter(
      text: TextSpan(
        text: g,
        style: AppText.display(
          size: size,
          weight: FontWeight.w700,
          height: 1,
          color: c,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    p.paint(canvas, Offset(x - p.width / 2, y - p.height / 2));
    p.dispose();
  }

  /// A clock's face, and the time gone cut out of it.
  void _sixty(Canvas canvas) {
    const Offset c = Offset(50, 56);
    _box(canvas, 40, 0, 20, 12, 4, _black);
    canvas.drawCircle(c, 43, _of(_cream));
    final double gone = 2 * math.pi * .36 * _part(0, 1);
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: 33),
      -math.pi / 2,
      gone,
      true,
      _of(_black),
    );
  }

  /// The one and the other, on one line.
  void _bigger(Canvas canvas) {
    final double k = _part(0, 1);
    final double large = 24 + 12 * k;
    canvas.drawCircle(Offset(64, 98 - large), large, _of(_cream));
    final double small = 18 - 6 * k;
    canvas.drawCircle(Offset(13, 98 - small), small, _of(_black));
  }

  /// A ruler, the stretch bet on, and the pin where the answer is.
  void _range(Canvas canvas) {
    final double k = _part(0, 1);
    _box(canvas, 0, 62, 100, 34, 7, _cream);
    final double half = 44 - 20 * k;
    canvas.drawRect(Rect.fromLTRB(50 - half, 62, 50 + half, 96), _of(_black));
    for (int i = 0; i < 7; i++) {
      final double x = 14 + i * 12.0;
      final bool lit = (x - 50).abs() < half;
      _box(
        canvas,
        x - 1.6,
        62,
        3.2,
        i.isOdd ? 17 : 11,
        0,
        lit ? _cream : _black,
      );
    }
    canvas.save();
    canvas.translate(50, 56 - 10 * (1 - k));
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..cubicTo(-7, -14, -20, -20, -20, -35)
        ..arcToPoint(const Offset(20, -35), radius: const Radius.circular(20))
        ..cubicTo(20, -20, 7, -14, 0, 0)
        ..close(),
      _of(_cream),
    );
    canvas.drawCircle(const Offset(0, -35), 8.5, _of(_black));
    canvas.restore();
  }

  /// Three cards, each a step over the last.
  void _order(Canvas canvas) {
    void card(int i, Color c, Color on) {
      final double k = _part(.16 * i, .16 * i + .6);
      final double y = 48 - i * 22.0 + 16 * (1 - k);
      _box(canvas, i * 34.5, y, 31, 48, 8, c);
      _glyph(canvas, '${i + 1}', i * 34.5 + 15.5, y + 24, on, 31);
    }

    card(0, _cream, _black);
    card(1, _cream, _black);
    card(2, _black, _cream);
  }

  /// Two words that share a letter.
  void _crossword(Canvas canvas) {
    void tile(int x, int y, double at, String letter) {
      final double k = _part(at, at + .5);
      if (k <= 0) return;
      final bool shared = x == 1 && y == 1;
      canvas.save();
      canvas.translate(16.5 + x * 33.5, 16.5 + y * 33.5);
      canvas.scale(k);
      _box(canvas, -15.5, -15.5, 31, 31, 7, shared ? _black : _cream);
      _glyph(canvas, letter, 0, 0, shared ? _cream : _black, 24);
      canvas.restore();
    }

    tile(0, 1, 0, 'A');
    tile(1, 1, .12, 'S');
    tile(2, 1, .24, 'K');
    tile(1, 0, .36, 'U');
    tile(1, 2, .48, 'E');
  }

  /// A year on a calendar's sheet, its last figure still to find.
  void _year(Canvas canvas) {
    _box(canvas, 2, 10, 96, 86, 13, _cream);
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        const Rect.fromLTWH(2, 10, 96, 25),
        topLeft: const Radius.circular(13),
        topRight: const Radius.circular(13),
      ),
      _of(_black),
    );
    _box(canvas, 24, 2, 9, 21, 4.5, _cream);
    _box(canvas, 67, 2, 9, 21, 4.5, _cream);
    _glyph(canvas, '196', 40, 66, _black, 35);
    final double k = _part(.2, 1);
    _glyph(canvas, '?', 80, 66 - 12 * (1 - k), _black.withValues(alpha: k), 35);
  }

  /// Night, then day: two cards, one before the other.
  void _chain(Canvas canvas) {
    final double k = _part(0, 1);
    void card(double x, double y, double turn, Color c, void Function() art) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(turn * k);
      _box(canvas, -27, -39, 54, 78, 11, c);
      art();
      canvas.restore();
    }

    card(32, 44, -.14, _black, () {
      canvas.drawPath(
        Path.combine(
          PathOperation.difference,
          Path()..addOval(
            Rect.fromCircle(center: const Offset(-5, -4), radius: 16),
          ),
          Path()..addOval(
            Rect.fromCircle(center: const Offset(3, -10), radius: 15),
          ),
        ),
        _of(_cream),
      );
    });
    card(69, 56, .1, _cream, () {
      for (int i = 0; i < 8; i++) {
        canvas.save();
        canvas.rotate(i * math.pi / 4);
        _box(canvas, -2.6, -22.5, 5.2, 8, 2.6, _black);
        canvas.restore();
      }
      canvas.drawCircle(Offset.zero, 11, _of(_black));
    });
  }

  /// A target, ring on ring.
  void _closer(Canvas canvas) {
    const Offset c = Offset(50, 50);
    for (final (int i, double r) in const [47.0, 35.5, 24.0, 12.0].indexed) {
      canvas.drawCircle(
        c,
        r * _part(.12 * i, .12 * i + .6),
        _of(i.isEven ? _black : _cream),
      );
    }
  }

  @override
  bool shouldRepaint(GameScenePainter old) => old.mark != mark || old.t != t;
}
