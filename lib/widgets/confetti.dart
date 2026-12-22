/// Confetti cut from a day's own colours: the subjects of its five, as the
/// mix hands them out (lib/data/topics.dart), thrown once from where the day
/// is celebrated and gone in a couple of seconds. The first day's
/// celebration throws it from the ring of the five as the ring closes
/// (lib/widgets/first_day.dart); the days after, inside the small capsule
/// that tells the day's points as the shelf lands (lib/widgets/
/// points_moment.dart).
///
/// Paper, not glitter: thin strips, small squares and dots, each two-sided,
/// so a strip turning over shows its back a shade darker, as a printed one
/// does. They leave fast, slow in the air, sway a little and fall. Nothing
/// loops and nothing is thrown again.
///
/// The words are kept clear of it: it is drawn behind them, and where words
/// lie under where it falls it is given a floor ([ConfettiPainter.floor]),
/// over which each piece melts away as it comes down, so none ever crosses
/// a word. What it is thrown from can be kept clear too: the first day's
/// ring, with the points written in it, is never fallen back on
/// ([ConfettiPiece.keptOff]).
///
/// For a reader who asked for less motion nothing is thrown: the pieces lie
/// still round what is celebrated, clear of the words, a colourful finish
/// that does not move ([ConfettiBurst.stillRound],
/// [ConfettiBurst.stillAtEnds], [ConfettiPainter.still]).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/pill.dart';
import '../theme.dart';

/// The colour [colour] is drawn in on [p]'s page: itself, unless the page
/// is so close to it that it would not show — Thinking's white on paper —
/// where the page's own ink takes its place. Measured as a contrast ratio,
/// as the line about tomorrow measures it (lib/screens/today_done_view.dart).
Color onPage(Color colour, Palette p) {
  final double a = colour.computeLuminance();
  final double b = p.surface.computeLuminance();
  return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05) < 1.6
      ? p.ink
      : colour;
}

/// The colours of [five]'s subjects on [p]'s page, in the order they were
/// read, one for each card: a subject read twice is there twice.
List<Color> dayColours(Iterable<Pill> five, Palette p) => [
  for (final Pill pill in five) onPage(pill.color, p),
];

/// What a piece of paper is cut as.
enum ConfettiCut { strip, square, dot }

/// One piece, its whole flight fixed as the burst is thrown: where it
/// starts, how it leaves, how the air takes it, and how long it lasts.
@immutable
class ConfettiPiece {
  const ConfettiPiece({
    required this.start,
    required this.velocity,
    required this.drag,
    required this.colour,
    required this.cut,
    required this.size,
    required this.spin,
    required this.turn,
    required this.flip,
    required this.flipPhase,
    required this.sway,
    required this.swayRate,
    required this.swayPhase,
    required this.life,
    this.delay = 0,
    this.gravity = 620,
  });

  /// Where it is thrown from, in the painter's own space.
  final Offset start;

  /// How fast it leaves, in points a second.
  final Offset velocity;

  /// How quickly the air slows it, a second: the higher, the sooner it
  /// stops flying and starts falling.
  final double drag;

  final Color colour;
  final ConfettiCut cut;

  /// Its width and length, in points.
  final Size size;

  /// The angle it starts at, and how fast it turns as it leaves, in radians
  /// a second; the turning slows with the flight.
  final double spin;
  final double turn;

  /// How fast it turns over, as paper does, in radians a second, and where
  /// in that turn it starts.
  final double flip;
  final double flipPhase;

  /// How far it sways from side to side once the throw is spent, how fast,
  /// and where in the sway it starts.
  final double sway;
  final double swayRate;
  final double swayPhase;

  /// How long it is seen, in seconds, from its own start.
  final double life;

  /// How long after the burst it is thrown, in seconds: a burst is a few
  /// hundredths of a second, not one instant.
  final double delay;

  /// How strongly it falls, in points a second squared: less inside a
  /// small capsule, where it drifts rather than drops.
  final double gravity;

  /// Where it is [t] seconds after the burst. The air slows the throw
  /// exponentially and gravity pulls against it, so a piece leaves fast,
  /// hangs, and falls at the speed the air allows it; the sway grows as
  /// the throw is spent, as a piece of paper starts to rock once it falls.
  Offset at(double t) {
    final double s = math.max(0, t - delay);
    final double k = drag;
    final double spent = 1 - math.exp(-k * s);
    final double fall = gravity / k;
    final double x = start.dx + velocity.dx / k * spent;
    final double y = start.dy + fall * s + (velocity.dy - fall) / k * spent;
    return Offset(x + sway * spent * math.sin(swayRate * s + swayPhase), y);
  }

  /// Its angle at [t].
  double angleAt(double t) {
    final double s = math.max(0, t - delay);
    return spin + turn * (1 - math.exp(-1.6 * s)) / 1.6;
  }

  /// How much of its face shows at [t], -1 to 1: a strip turning over is
  /// thin, then its back.
  double faceAt(double t) {
    final double s = math.max(0, t - delay);
    return math.cos(flip * s + flipPhase);
  }

  /// How strongly it is drawn at [t]: in at once as it is thrown, whole for
  /// most of its life, and gone by its end.
  double opacityAt(double t) {
    final double s = t - delay;
    if (s <= 0) return 0;
    if (s >= life) return 0;
    final double rise = math.min(1, s / 0.05);
    final double fade = s < life * 0.7 ? 1 : (life - s) / (life * 0.3);
    return (rise * fade).clamp(0.0, 1.0);
  }

  /// How large it is at [t]: a little small as it leaves the hand.
  double scaleAt(double t) {
    final double s = math.max(0, t - delay);
    return 0.55 + 0.45 * math.min(1, s / 0.14);
  }

  /// This piece, kept off the disc of [radius] round [centre] once it has
  /// left it: where its flight would bring it back onto the disc, its life
  /// ends there, so it has faded away by the time it gets there (a piece
  /// fades over the end of its life) and nothing thrown from the disc ever
  /// falls back on it. Followed a sixtieth of a second at a time, once, as
  /// the burst is thrown.
  ConfettiPiece keptOff(Offset centre, double radius) {
    bool left = false;
    for (double s = 0; s < life; s += 1 / 60) {
      if ((at(delay + s) - centre).distance >= radius) {
        left = true;
      } else if (left) {
        return ConfettiPiece(
          start: start,
          velocity: velocity,
          drag: drag,
          colour: colour,
          cut: cut,
          size: size,
          spin: spin,
          turn: turn,
          flip: flip,
          flipPhase: flipPhase,
          sway: sway,
          swayRate: swayRate,
          swayPhase: swayPhase,
          life: s,
          delay: delay,
          gravity: gravity,
        );
      }
    }
    return this;
  }
}

/// A burst of [ConfettiPiece]s, thrown once.
abstract final class ConfettiBurst {
  /// [count] pieces let fall over the whole of [size] from above its top
  /// edge, the first at [from] seconds and the last a second and a half
  /// after: each falls at its own pace all the way out of sight below.
  static List<ConfettiPiece> rain({
    required Size size,
    required List<Color> colours,
    required int seed,
    required int count,
    double from = 0,
  }) {
    final math.Random r = math.Random(seed);
    return [
      for (int i = 0; i < count; i++)
        () {
          const double gravity = 620;
          final double drag = 2.0 + r.nextDouble() * 1.4;
          // Long enough to leave the screen whole: it falls at the speed
          // the air allows it, and only then has it gone.
          final double life = (size.height + 80) / (gravity / drag) + 1.2;
          return _piece(
            r,
            i,
            start: Offset(size.width * r.nextDouble(), -30),
            velocity: Offset((r.nextDouble() - 0.5) * 90, 60),
            colours: colours,
            life: life,
            delay: from + 1.5 * math.pow(r.nextDouble(), 1.3),
            drag: drag,
            gravity: gravity,
            scale: 0.9 + r.nextDouble() * 0.5,
          );
        }(),
    ];
  }

  /// [count] pieces thrown outward from a ring of [radius] round [centre],
  /// each from where it sits on the ring and along its own radius, a
  /// little upward, as if the ring had closed with a snap — from all of it
  /// but the wedge [spare] wide under it, where the words begin, so they
  /// rise and spread over the ring rather than falling straight into
  /// them. [colours] are dealt in turn, so every colour of the day has its
  /// share. With [clear], the disc of that radius round [centre] (the ring
  /// and what is written in it) is kept clear of what comes back down: a
  /// piece that would fall back on it fades away above it
  /// ([ConfettiPiece.keptOff]).
  static List<ConfettiPiece> fromRing({
    required Offset centre,
    required double radius,
    required List<Color> colours,
    required int seed,
    int count = 96,
    double spare = 0,
    double lift = 120,
    double? clear,
    bool soft = false,
  }) {
    final math.Random r = math.Random(seed);
    // Round from one side of the spared wedge, over the top, to the other.
    final double from = math.pi / 2 + spare / 2;
    final double sweep = 2 * math.pi - spare;
    return [
      for (int i = 0; i < count; i++)
        () {
          // Evenly round, then a little off, so the burst has no spokes;
          // some thrown hard and some softly, so it opens as a cloud rather
          // than a hoop.
          final double around =
              from + sweep * (i + 0.5) / count + (r.nextDouble() - 0.5) * 0.3;
          // Soft: thrown gently and evenly, slowed sooner, falling slower
          // and a little smaller, so it settles as a few drifting pieces
          // and fades rather than opening as a cloud.
          final double v = soft
              ? 150 + 260 * r.nextDouble()
              : 190 + 560 * math.pow(r.nextDouble(), 0.8).toDouble();
          final Offset out = Offset(math.cos(around), math.sin(around));
          final ConfettiPiece piece = _piece(
            r,
            i,
            start: centre + out * radius,
            velocity: out * v + Offset(0, -lift),
            colours: colours,
            life: soft
                ? 1.9 + r.nextDouble() * 0.6
                : 1.7 + r.nextDouble() * 0.7,
            delay: r.nextDouble() * (soft ? 0.12 : 0.06),
            drag: soft ? 3.4 + r.nextDouble() * 0.8 : null,
            gravity: soft ? 380 : 620,
            scale: soft ? 0.85 : 1,
            sways: soft ? 0.7 : 1,
          );
          return clear == null ? piece : piece.keptOff(centre, clear);
        }(),
    ];
  }

  /// [count] pieces thrown inside [box], a wide, short capsule, from the two
  /// edges of [clear] in its middle, where its words are, out to its two
  /// ends: never behind the words. Slowed hard by the air and drifting
  /// rather than dropping, they stay in it as they turn over and fade.
  static List<ConfettiPiece> withinBox({
    required Rect box,
    required Rect clear,
    required List<Color> colours,
    required int seed,
    int count = 48,
  }) {
    final math.Random r = math.Random(seed);
    return [
      for (int i = 0; i < count; i++)
        () {
          // Half to each end, from just outside the words, fanned out to
          // the end's top and bottom as much as along it, so each end opens
          // as a small burst of its own rather than a stream.
          final bool left = i.isEven;
          final double around =
              (left ? math.pi : 0) + (r.nextDouble() - 0.5) * 1.5;
          // As hard as the end has room for: where the words leave little
          // of it (a small phone, a long language) the throw is softer, so
          // the burst still opens inside it rather than out past it. Thrown
          // at v points a second, a piece goes about v / 3.8 before the air
          // has stopped it.
          final double room = math.max(
            0.0,
            left ? clear.left - box.left : box.right - clear.right,
          );
          final double v = 3.8 * room * (0.3 + 0.95 * r.nextDouble());
          return _piece(
            r,
            i,
            start: Offset(
              left ? clear.left - 4 : clear.right + 4,
              box.center.dy + box.height * 0.3 * (r.nextDouble() - 0.5),
            ),
            velocity: Offset(math.cos(around), math.sin(around)) * v,
            colours: colours,
            life: 1 + r.nextDouble() * 0.55,
            delay: r.nextDouble() * 0.08,
            drag: 3.2 + r.nextDouble() * 1.2,
            gravity: 90,
            scale: 0.8,
            // Barely rocking: a piece never drifts back behind the words.
            sways: 0.2,
          );
        }(),
    ];
  }

  /// [count] pieces lying still round a circle of [radius] about [centre],
  /// a little way off it, and never in the wedge under it where the words
  /// begin: the finish a reader who asked for less motion is shown, drawn
  /// where they lie ([ConfettiPainter.still]).
  static List<ConfettiPiece> stillRound({
    required Offset centre,
    required double radius,
    required List<Color> colours,
    required int seed,
    int count = 30,
    double reach = 46,
  }) {
    final math.Random r = math.Random(seed);
    // From a little under level with its middle on the left, over the top,
    // to the same on the right: the wedge under the circle, where the words
    // begin, is left clear.
    const double from = math.pi * 0.8;
    const double sweep = math.pi * 1.4;
    return [
      for (int i = 0; i < count; i++)
        () {
          final double around =
              from + sweep * (i + 0.15 + 0.7 * r.nextDouble()) / count;
          final double off = 14 + reach * math.pow(r.nextDouble(), 1.4);
          return _piece(
            r,
            i,
            start:
                centre +
                Offset(math.cos(around), math.sin(around)) * (radius + off),
            velocity: Offset.zero,
            colours: colours,
            life: 1,
            delay: 0,
          );
        }(),
    ];
  }

  /// [count] pieces lying still inside [box], at its two ends, clear of
  /// [clear] in its middle, where its words are: the same finish for the
  /// capsule the days after the first are told in.
  static List<ConfettiPiece> stillAtEnds({
    required Rect box,
    required Rect clear,
    required List<Color> colours,
    required int seed,
    int count = 16,
  }) {
    final math.Random r = math.Random(seed);
    final double left = math.max(0, clear.left - box.left - 12);
    final double right = math.max(0, box.right - clear.right - 12);
    return [
      for (int i = 0; i < count; i++)
        () {
          final bool atLeft = i.isEven;
          final double room = atLeft ? left : right;
          final double x = atLeft
              ? box.left + 12 + room * r.nextDouble()
              : clear.right + room * r.nextDouble();
          final double y =
              box.top + box.height * (0.22 + 0.56 * r.nextDouble());
          return _piece(
            r,
            i,
            start: Offset(x, y),
            velocity: Offset.zero,
            colours: colours,
            life: 1,
            delay: 0,
            scale: 0.85,
          );
        }(),
    ];
  }

  static ConfettiPiece _piece(
    math.Random r,
    int i, {
    required Offset start,
    required Offset velocity,
    required List<Color> colours,
    required double life,
    required double delay,
    double? drag,
    double gravity = 620,
    double scale = 1,
    double sways = 1,
  }) {
    // Strips most of all, then squares, then dots: paper cut, not sequins.
    final double roll = r.nextDouble();
    final ConfettiCut cut = roll < 0.58
        ? ConfettiCut.strip
        : roll < 0.8
        ? ConfettiCut.square
        : ConfettiCut.dot;
    final Size size =
        switch (cut) {
          ConfettiCut.strip => Size(
            5 + r.nextDouble() * 1.6,
            11 + r.nextDouble() * 5,
          ),
          ConfettiCut.square => Size.square(6.6 + r.nextDouble() * 2),
          ConfettiCut.dot => Size.square(5.4 + r.nextDouble() * 1.8),
        } *
        scale;
    final double side = r.nextBool() ? 1 : -1;
    return ConfettiPiece(
      start: start,
      velocity: velocity,
      drag: drag ?? 2.7 + r.nextDouble() * 1.1,
      colour: colours.isEmpty ? Colors.white : colours[i % colours.length],
      cut: cut,
      size: size,
      spin: r.nextDouble() * math.pi * 2,
      turn: side * (3 + r.nextDouble() * 7),
      flip: 7 + r.nextDouble() * 9,
      flipPhase: r.nextDouble() * math.pi * 2,
      sway: (5 + r.nextDouble() * 11) * sways,
      swayRate: 3 + r.nextDouble() * 4,
      swayPhase: r.nextDouble() * math.pi * 2,
      life: life,
      delay: delay,
      gravity: gravity,
    );
  }
}

/// Draws [pieces] [t] seconds after their burst; nothing once every one is
/// gone. [still] draws each where it lies, at its own angle and turn, whole
/// and unmoving whatever [t] is: the finish for a reader who asked for less
/// motion ([ConfettiBurst.stillRound], [ConfettiBurst.stillAtEnds]).
class ConfettiPainter extends CustomPainter {
  ConfettiPainter({
    required this.pieces,
    required this.t,
    this.still = false,
    this.floor,
    this.melt = 44,
  });

  final List<ConfettiPiece> pieces;
  final double t;
  final bool still;

  /// How far down, in the painter's own space, the words begin: no piece
  /// is drawn at or under it, and over the [melt] points above it each
  /// melts away as it comes down. Null where nothing is under it.
  final double? floor;
  final double melt;

  /// How long the burst lasts: the longest life in it, from its delay.
  static double lengthOf(List<ConfettiPiece> pieces) =>
      pieces.fold(0, (longest, q) => math.max(longest, q.delay + q.life));

  /// Where [q] is drawn now, and how strongly: 0 where it is not drawn at
  /// all — not yet thrown, gone, or at the floor.
  ({Offset at, double opacity}) shown(ConfettiPiece q) {
    final Offset at = still ? q.start : q.at(t);
    double opacity = still ? 1 : q.opacityAt(t);
    final double? under = floor;
    if (under != null) {
      opacity *= ((under - at.dy) / melt).clamp(0.0, 1.0);
    }
    return (at: at, opacity: opacity);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..isAntiAlias = true;
    for (final ConfettiPiece q in pieces) {
      final (:Offset at, :double opacity) = shown(q);
      if (opacity <= 0) continue;
      final double face = still ? math.cos(q.flipPhase) : q.faceAt(t);
      // Its back, a shade darker, as printed paper's is.
      final Color colour = face >= 0
          ? q.colour
          : Color.lerp(q.colour, const Color(0xFF000000), 0.22)!;
      paint.color = colour.withValues(alpha: colour.a * opacity);
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(still ? q.spin : q.angleAt(t));
      final double scale = still ? 1 : q.scaleAt(t);
      // Never quite edge on: a sliver still reads as paper.
      final double thin = math.max(0.18, face.abs());
      canvas.scale(scale, scale * thin);
      final Rect r = Rect.fromCenter(
        center: Offset.zero,
        width: q.size.width,
        height: q.size.height,
      );
      switch (q.cut) {
        case ConfettiCut.dot:
          canvas.drawOval(r, paint);
        case ConfettiCut.strip:
          canvas.drawRRect(
            RRect.fromRectAndRadius(r, const Radius.circular(1.2)),
            paint,
          );
        case ConfettiCut.square:
          canvas.drawRRect(
            RRect.fromRectAndRadius(r, const Radius.circular(1.4)),
            paint,
          );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ConfettiPainter old) =>
      old.t != t ||
      old.still != still ||
      old.floor != floor ||
      old.melt != melt ||
      !identical(old.pieces, pieces);
}
