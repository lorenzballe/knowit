/// The picture a subject's new title rises with, in the language of the
/// app's own opening (lib/widgets/launch_intro.dart), its icon and its
/// posts: a hand of the subject's own cards opens, all of its colour, the
/// plain ones in turn with the hard ones (dark, ringed), each with the
/// subject's mark and nothing written on it, and a slow wave keeps going
/// through them. A dark card turns up in front and a point of light draws
/// the mark on it; as the last stroke closes the emblem is struck and the
/// subject's colour floods the card (owner, 22 December 2026). Where the
/// document asks for the reader's own cards (`title.cards`), it then turns
/// over into the last one read.
///
/// Drawn from the seconds since it began, so any frame can be taken, in two
/// layers, the fan and the front card, for the reader's cards to come out
/// between them.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:path_parsing/path_parsing.dart';

import '../data/subject_icons.dart';

/// The moments of it, in seconds.
abstract final class EmblemTime {
  /// The front card turns up out of the open fan.
  static const double turns = 0.95;

  /// The mark starts to be drawn on it.
  static const double draws = 1.45;

  /// Its last stroke closes: the strike, the paper, the words.
  static const double strikes = 2.7;

  /// The front card turns over into the reader's own.
  static const double flips = 3.15;
  static const double flipTakes = 0.62;
}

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

final Map<String, List<ui.PathMetric>> _marks = {};

/// The strokes of [subject]'s mark, on its 24-unit grid.
List<ui.PathMetric> _markOf(String subject) => _marks.putIfAbsent(subject, () {
  final String? data = kSubjectIcons[subject];
  if (data == null) return const [];
  final _Proxy proxy = _Proxy();
  writeSvgPathDataToPath(data, proxy);
  return proxy.path.computeMetrics().toList();
});

class TitleEmblem extends CustomPainter {
  TitleEmblem({
    required this.front,
    required this.card,
    this.turnsOver = true,
    required this.t,
    required this.subject,
    required this.colour,
    required this.ink,
    required this.centre,
    required this.radius,
  });

  /// The front card's layer, or the fan's.
  final bool front;

  /// The front card's size.
  final Size card;

  /// Whether it turns over: there is a card of the reader's behind it.
  final bool turnsOver;

  /// Seconds since it began.
  final double t;

  /// The subject's name, as kSubjectIcons has it.
  final String subject;
  final Color colour;

  /// What is written on the subject's colour.
  final Color ink;
  final Offset centre;

  /// How far the fan reaches from its pivot, [centre].
  final double radius;

  double _at(double from, double take, [Curve curve = Curves.easeOutCubic]) =>
      curve.transform(((t - from) / take).clamp(0.0, 1.0));

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(centre.dx, centre.dy);
    if (front) {
      _card(canvas);
    } else {
      _glow(canvas);
      _sparks(canvas);
      _strike(canvas);
      _fan(canvas);
    }
    canvas.restore();
  }

  /// The light behind it: comes up as the fan opens, blooms at the strike
  /// and settles.
  void _glow(Canvas canvas) {
    final double up = _at(0.2, 1.4, Curves.easeInOut);
    final double hit = _at(EmblemTime.strikes, 0.12);
    final double off = _at(EmblemTime.strikes + 0.12, 1.4);
    final double a = 0.22 * up + 0.42 * hit * (1 - off);
    if (a <= 0) return;
    final double r = radius * 1.35;
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            colour.withValues(alpha: a),
            colour.withValues(alpha: a * 0.42),
            colour.withValues(alpha: 0),
          ],
          stops: const [0, 0.42, 1],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );
  }

  /// The fan: opens from one pack, every one with its
  /// mark showing; then it never quite rests.
  void _fan(Canvas canvas) {
    const int n = 15;
    const double half = 1.46;
    final Size leaf = Size(radius * 0.42, radius * 0.64);
    final double hit = ((t - EmblemTime.strikes) / 0.9).clamp(0.0, 1.0);
    final double kick = math.sin(hit * math.pi) * (1 - hit);
    final double seen = _at(0, 0.18);
    // From the two ends in to the middle: each card shows its outer edge,
    // its mark in that corner.
    for (int o = 0; o < n; o++) {
      final int i = o.isEven ? o ~/ 2 : n - 1 - o ~/ 2;
      final double side = (i - (n - 1) / 2) / ((n - 1) / 2);
      final double open = _at(0.18 + 0.026 * i, 0.95, Curves.easeOutBack);
      final double wave = math.sin(t * 1.9 - i * 0.45) * _at(0.9, 0.8);
      final double angle = side * half * open + wave * 0.012;
      final double far =
          radius *
          (0.30 + 0.70 * math.min(open, 1.03) + 0.018 * wave - 0.018) *
          (1 + 0.05 * kick);
      final bool hard = i.isOdd;
      canvas.save();
      canvas.rotate(angle);
      canvas.translate(0, -far + leaf.height / 2);
      final Rect box = Rect.fromCenter(
        center: Offset.zero,
        width: leaf.width,
        height: leaf.height,
      );
      final RRect shape = RRect.fromRectAndRadius(
        box,
        Radius.circular(radius * 0.055),
      );
      // Only enough shade to lift each card off the one under it.
      canvas.drawRRect(
        shape.shift(Offset(-radius * 0.008, radius * 0.006)),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.42 * seen)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.016),
      );
      canvas.drawRRect(
        shape,
        Paint()
          ..color = (hard ? const Color(0xFF0B0B0D) : colour).withValues(
            alpha: seen,
          ),
      );
      if (hard) {
        final double ring = radius * 0.013;
        canvas.drawRRect(
          shape.deflate(ring / 2),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = ring
            ..color = colour.withValues(alpha: seen),
        );
      }
      final List<ui.PathMetric> strokes = _markOf(subject);
      if (strokes.isNotEmpty) {
        final double k = radius * 0.088 / 24;
        canvas.translate(
          i < n ~/ 2
              ? box.left + radius * 0.032
              : box.right - radius * (0.032 + 0.088),
          box.top + radius * 0.045,
        );
        canvas.scale(k);
        final Path mark = Path();
        for (final ui.PathMetric m in strokes) {
          mark.addPath(m.extractPath(0, m.length), Offset.zero);
        }
        canvas.drawPath(
          mark,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.3
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..color = (hard ? colour : ink).withValues(alpha: seen),
        );
      }
      canvas.restore();
    }
  }

  /// The card in front: turns up out of the fan, dark, and the mark is
  /// drawn on it in light; at the strike the subject's colour floods it from
  /// the middle and the mark is left in ink.
  void _card(Canvas canvas) {
    final double up = _at(EmblemTime.turns, 0.75, Curves.easeOutBack);
    if (t < EmblemTime.turns) return;
    final double over = turnsOver
        ? ((t - EmblemTime.flips) / EmblemTime.flipTakes).clamp(0.0, 1.0)
        : 0;
    // Past the half of its turn it is the reader's card that shows.
    if (over >= 0.5) return;
    final double away = Curves.easeInCubic.transform(over * 2) * math.pi / 2;
    final double hit = ((t - EmblemTime.strikes) / 0.6).clamp(0.0, 1.0);
    final double give = math.sin(hit * math.pi) * (1 - hit) * 0.12;
    final double spin =
        (1 - _at(EmblemTime.turns, 0.75, Curves.easeOutCubic)) * math.pi / 2;
    canvas.save();
    canvas.translate(0, radius * 0.22 * (1 - up));
    final double nod = math.sin(t * 1.3) * 0.05 * _at(EmblemTime.turns, 1.5);
    canvas.transform(
      (Matrix4.identity()
            ..setEntry(3, 2, 0.0016)
            ..rotateY(spin + nod - away)
            ..rotateX(nod * 0.6))
          .storage,
    );
    canvas.scale((0.78 + 0.22 * up) * (1 + give));
    final Rect box = Rect.fromCenter(
      center: Offset.zero,
      width: card.width,
      height: card.height,
    );
    final RRect shape = RRect.fromRectAndRadius(
      box,
      Radius.circular(card.width * 0.12),
    );
    canvas.drawRRect(
      shape.shift(Offset(0, radius * 0.04)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.6)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.08),
    );
    canvas.save();
    canvas.clipRRect(shape);
    canvas.drawRect(
      box,
      Paint()
        ..shader = ui.Gradient.linear(box.topCenter, box.bottomCenter, [
          Color.lerp(const Color(0xFF2A2A2E), colour, 0.20)!,
          Color.lerp(const Color(0xFF161618), colour, 0.06)!,
        ]),
    );
    final double flood = _at(EmblemTime.strikes - 0.04, 0.5);
    if (flood > 0) {
      canvas.drawCircle(
        Offset.zero,
        box.longestSide * 0.62 * flood,
        Paint()..color = colour,
      );
    }
    _mark(canvas, flood);
    canvas.restore();
    canvas.restore();
  }

  /// A point of light, white at the heart.
  void _light(Canvas canvas, Offset at, double a) {
    final double r = radius * 0.09;
    canvas.drawCircle(
      at,
      r,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: a),
            Color.lerp(colour, Colors.white, 0.4)!.withValues(alpha: 0.65 * a),
            colour.withValues(alpha: 0),
          ],
          stops: const [0, 0.26, 1],
        ).createShader(Rect.fromCircle(center: at, radius: r)),
    );
  }

  /// The subject's mark, drawn by a point of light; [flood] of the way to
  /// ink as the card takes its colour.
  void _mark(Canvas canvas, double flood) {
    final List<ui.PathMetric> strokes = _markOf(subject);
    if (strokes.isEmpty || t < EmblemTime.draws) return;
    final double k = card.width * 0.6 / 24;
    final double drawn = _at(
      EmblemTime.draws,
      EmblemTime.strikes - EmblemTime.draws,
      Curves.easeInOutCubic,
    );
    double left = strokes.fold(0.0, (a, m) => a + m.length) * drawn;
    final Path path = Path();
    Offset? head;
    for (final ui.PathMetric m in strokes) {
      if (left <= 0) break;
      final double take = math.min(left, m.length);
      path.addPath(m.extractPath(0, take), Offset.zero);
      head = m.getTangentForOffset(take)?.position ?? head;
      left -= take;
    }
    canvas.save();
    canvas.scale(k);
    canvas.translate(-12, -12);
    Paint line(double width, Color c) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width
      ..color = c;
    if (flood < 1) {
      canvas.drawPath(
        path,
        line(2.4, colour.withValues(alpha: 0.85 * (1 - flood)))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6),
      );
    }
    canvas.drawPath(
      path,
      line(1.6, Color.lerp(Color.lerp(colour, Colors.white, 0.5), ink, flood)!),
    );
    canvas.restore();
    if (head != null && drawn > 0 && drawn < 1) {
      _light(canvas, (head - const Offset(12, 12)) * k, 1);
    }
  }

  /// A ring of light thrown off at the strike.
  void _strike(Canvas canvas) {
    for (final (double late, double reach, double a) in const [
      (0.0, 1.25, 0.8),
    ]) {
      final double go = _at(EmblemTime.strikes + late, 0.95);
      if (go <= 0 || go >= 1) continue;
      canvas.drawCircle(
        Offset.zero,
        radius * (0.7 + reach * go),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = radius * 0.08 * (1 - go) + 1
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.025)
          ..color = Color.lerp(
            Colors.white,
            colour,
            go,
          )!.withValues(alpha: a * (1 - go)),
      );
    }
  }

  /// The small stars left around it, each breathing at its own pace.
  void _sparks(Canvas canvas) {
    final double up = _at(EmblemTime.strikes, 0.8);
    if (up <= 0) return;
    final math.Random r = math.Random(11);
    for (int i = 0; i < 26; i++) {
      // Over the fan, not down on the words.
      final double angle =
          -math.pi * (-0.08 + 1.16 * ((i * 0.618 + 0.1 * r.nextDouble()) % 1));
      final double far = radius * (1.05 + 0.28 * r.nextDouble());
      final double s = radius * (0.010 + 0.022 * math.pow(r.nextDouble(), 2.2));
      final double pace = 1.4 + r.nextDouble() * 1.6;
      final double breath =
          0.35 + 0.65 * math.pow(math.sin(t * pace + i * 1.7), 2);
      final Color own = Color.lerp(colour, Colors.white, (i % 3) * 0.3)!;
      final Offset at = Offset.fromDirection(angle, far * (0.6 + 0.4 * up));
      final Path star = Path()
        ..moveTo(at.dx, at.dy - s * 2.2)
        ..quadraticBezierTo(at.dx, at.dy, at.dx + s * 2.2, at.dy)
        ..quadraticBezierTo(at.dx, at.dy, at.dx, at.dy + s * 2.2)
        ..quadraticBezierTo(at.dx, at.dy, at.dx - s * 2.2, at.dy)
        ..quadraticBezierTo(at.dx, at.dy, at.dx, at.dy - s * 2.2);
      canvas.drawPath(
        star,
        Paint()..color = own.withValues(alpha: up * breath),
      );
    }
  }

  @override
  bool shouldRepaint(TitleEmblem old) =>
      old.t != t ||
      old.card != card ||
      old.radius != radius ||
      old.centre != centre ||
      old.colour != colour;
}
