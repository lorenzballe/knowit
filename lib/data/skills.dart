import 'dart:math' as math;

import 'package:flutter/material.dart';

/// What a reader may want to learn, asked on the profile, the way a reading
/// app asks it. Each skill serves an area of life ([area], lib/data/goals.dart):
/// the areas picked lean the cards picked for the reader and the coach. Kept
/// on the phone and told to the reader's profile in analytics too, for the
/// people who write the cards to know what to write next.
///
/// Each has its colour, a deeper one to draw its mark on paper, and its two
/// hues: a badge of them carries its mark, so a skill reads as a badge on the
/// page's own ground, never as a tile of one colour like a subject's.
enum Skill {
  critical(Color(0xFF2B5CFF), Color(0xFF2B5CFF), [
    Color(0xFF3A5BFF),
    Color(0xFF7A4DFF),
  ]),
  decisions(Color(0xFFFF7A1A), Color(0xFFE06A00), [
    Color(0xFFFF8A00),
    Color(0xFFFF4D4D),
  ]),
  // Money in Economics' yellow, the subject it comes from (owner, 11
  // December 2026); the numbers take the green it had.
  money(Color(0xFFFFE600), Color(0xFFC79200), [
    Color(0xFFFFD000),
    Color(0xFFFF9F0A),
  ]),
  numbers(Color(0xFF00D451), Color(0xFF14A04A), [
    Color(0xFF00C853),
    Color(0xFF00A88F),
  ]),
  talk(Color(0xFF00D9D9), Color(0xFF00A99C), [
    Color(0xFF00C2E0),
    Color(0xFF2F7BFF),
  ]),
  persuade(Color(0xFFFF3D7F), Color(0xFFE0336F), [
    Color(0xFFFF4F9A),
    Color(0xFFB14DFF),
  ]),
  people(Color(0xFF9B5CFF), Color(0xFF6E3AFF), [
    Color(0xFF8E5CFF),
    Color(0xFFFF5CB8),
  ]),
  fakes(Color(0xFFFF3B30), Color(0xFFD8341A), [
    Color(0xFFFF3B30),
    Color(0xFFB0002A),
  ]),
  science(Color(0xFF00E5A0), Color(0xFF0E9A70), [
    Color(0xFF00D9A3),
    Color(0xFF00A3FF),
  ]),
  focus(Color(0xFFFFB000), Color(0xFFC77A00), [
    Color(0xFFFFD500),
    Color(0xFFFF9F0A),
  ]),
  lead(Color(0xFFC13AFF), Color(0xFF9B1FD6), [
    Color(0xFFC13AFF),
    Color(0xFF5B4DFF),
  ]),
  culture(Color(0xFF00A6FF), Color(0xFF0077CC), [
    Color(0xFF00B2FF),
    Color(0xFF00E0C6),
  ]);

  const Skill(this.colour, this.onPaper, this.hues);

  /// The two hues of the skill's badge, from its top left to its bottom
  /// right.
  final List<Color> hues;

  /// The ink of the mark on the badge: white, or near-black where the hues
  /// are too light for white to read.
  Color get onHues {
    final double light =
        (hues[0].computeLuminance() + hues[1].computeLuminance()) / 2;
    return light > 0.5 ? const Color(0xFF15130F) : Colors.white;
  }

  /// The tile's colour when picked, and the mark's in the dark.
  final Color colour;

  /// The mark's colour on paper, where the bright one would not read.
  final Color onPaper;

  /// The mark's colour on a page of [dark] or not.
  Color mark(bool dark) => dark ? colour : onPaper;

  /// The area of life (lib/data/goals.dart) the skill serves, by key, or
  /// null for one that is no area (general knowledge): picking a skill
  /// picks its area, so the cards picked for the reader and the coach lean
  /// towards it.
  String? get area => switch (this) {
    critical || decisions => 'decide',
    money => 'money',
    numbers || fakes || science => 'news',
    talk || persuade || people => 'people',
    focus => 'health',
    lead => 'business',
    culture => null,
  };

  /// The skill with this key, or null for one this build does not know.
  static Skill? of(String key) {
    for (final Skill s in values) {
      if (s.name == key) return s;
    }
    return null;
  }
}

/// A skill's mark: drawn at 22 by 22 in one weight of fine line, rounded at
/// the ends, as an engraver's sign rather than a sticker: no shading, no
/// sparkle, nothing thicker than the rest. The colour is said by what holds
/// it (the edge of its row, its badge), so the mark itself stays plain.
class SkillGlyph extends CustomPainter {
  const SkillGlyph(this.skill, this.colour, {this.weight = 1.35});

  final Skill skill;
  final Color colour;

  /// The line's weight on the 22-unit grid.
  final double weight;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 22);
    final Paint line = Paint()
      ..color = colour
      ..style = PaintingStyle.stroke
      ..strokeWidth = weight
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Paint fill = Paint()..color = colour;
    void poly(List<Offset> points, {bool close = false}) {
      final Path path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final Offset o in points.skip(1)) {
        path.lineTo(o.dx, o.dy);
      }
      if (close) path.close();
      canvas.drawPath(path, line);
    }

    switch (skill) {
      case Skill.critical:
        // A reading glass: the lens, a glint on its glass, the handle.
        canvas.drawCircle(const Offset(9.5, 9.5), 6.2, line);
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(9.5, 9.5), radius: 3.6),
          math.pi * 1.05,
          math.pi * 0.5,
          false,
          line,
        );
        canvas.drawLine(const Offset(14, 14), const Offset(19.2, 19.2), line);
      case Skill.decisions:
        // A road that forks, as a signpost draws it: each way ends in its
        // arrowhead.
        poly(const [Offset(11, 20), Offset(11, 12.5), Offset(5, 5)]);
        canvas.drawLine(const Offset(11, 12.5), const Offset(17, 5), line);
        poly(const [Offset(4.6, 9), Offset(4.6, 4.6), Offset(9, 4.6)]);
        poly(const [Offset(13, 4.6), Offset(17.4, 4.6), Offset(17.4, 9)]);
      case Skill.money:
        // A banknote.
        canvas.drawRRect(
          RRect.fromLTRBR(2.5, 6, 19.5, 16, const Radius.circular(1.8)),
          line,
        );
        // An engraved note: a frame inside its edge, the seal in the middle.
        canvas.drawCircle(const Offset(11, 11), 2.3, line);
        final Paint hair = Paint()
          ..color = colour.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.min(0.8, weight);
        canvas.drawRRect(
          RRect.fromLTRBR(4.6, 8.1, 17.4, 13.9, const Radius.circular(0.8)),
          hair,
        );
      case Skill.numbers:
        // A bell curve over its baseline, broad and low as a real spread
        // is, its tails easing into the line rather than standing on it,
        // and the mean marked by a fine tick under the line.
        canvas.drawLine(const Offset(1.5, 17), const Offset(20.5, 17), line);
        canvas.drawPath(
          Path()
            ..moveTo(1.5, 15.2)
            ..cubicTo(6, 15, 7.4, 6, 11, 6)
            ..cubicTo(14.6, 6, 16, 15, 20.5, 15.2),
          line,
        );
        canvas.drawLine(const Offset(11, 17), const Offset(11, 19.5), line);
      case Skill.talk:
        // A speech bubble, two lines in it.
        canvas.drawPath(
          Path()
            ..moveTo(6, 15.5)
            ..lineTo(5.5, 19.5)
            ..lineTo(10, 15.5)
            ..lineTo(16.5, 15.5)
            ..arcToPoint(
              const Offset(19.5, 12.5),
              radius: const Radius.circular(3),
              clockwise: false,
            )
            ..lineTo(19.5, 6)
            ..arcToPoint(
              const Offset(16.5, 3),
              radius: const Radius.circular(3),
              clockwise: false,
            )
            ..lineTo(5.5, 3)
            ..arcToPoint(
              const Offset(2.5, 6),
              radius: const Radius.circular(3),
              clockwise: false,
            )
            ..lineTo(2.5, 12.5)
            ..arcToPoint(
              const Offset(5.5, 15.5),
              radius: const Radius.circular(3),
              clockwise: false,
            )
            ..close(),
          line,
        );
        // Inside, a pair of quotation marks, as a page prints speech.
        for (final double x in [8.2, 13]) {
          canvas.drawCircle(Offset(x, 8.2), 1.35, fill);
          canvas.drawPath(
            Path()
              ..moveTo(x + 1.3, 8.4)
              ..quadraticBezierTo(x + 1.2, 11.2, x - 1.2, 12.2),
            line,
          );
        }
      case Skill.persuade:
        // A horn, and the sound going out of it.
        poly(const [
          Offset(3, 9),
          Offset(12.5, 4.5),
          Offset(12.5, 17.5),
          Offset(3, 13),
        ], close: true);
        canvas.drawLine(const Offset(5.5, 13.8), const Offset(6.8, 18.5), line);
        for (final double r in [3.5, 6.5]) {
          canvas.drawArc(
            Rect.fromCircle(center: const Offset(12.5, 11), radius: r),
            -0.62,
            1.24,
            false,
            line,
          );
        }
      case Skill.people:
        // Two people, one behind the other.
        canvas.drawCircle(const Offset(8.5, 7.5), 3.2, line);
        canvas.drawArc(
          const Rect.fromLTRB(2.5, 13.5, 14.5, 25.5),
          math.pi,
          math.pi,
          false,
          line,
        );
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(15, 7.5), radius: 2.7),
          -2.1,
          4.0,
          false,
          line,
        );
        canvas.drawArc(
          const Rect.fromLTRB(13.5, 13.5, 22.5, 25.5),
          -math.pi / 2,
          math.pi / 2,
          false,
          line,
        );
      case Skill.fakes:
        // A page, struck through.
        poly(const [
          Offset(5, 2.5),
          Offset(13, 2.5),
          Offset(17, 6.5),
          Offset(17, 19.5),
          Offset(5, 19.5),
        ], close: true);
        poly(const [Offset(13, 2.5), Offset(13, 6.5), Offset(17, 6.5)]);
        canvas.drawLine(const Offset(8, 10), const Offset(14, 10), line);
        canvas.drawLine(const Offset(8, 13.5), const Offset(12, 13.5), line);
        canvas.drawLine(const Offset(2.5, 20.5), const Offset(19.5, 1.5), line);
      case Skill.science:
        // An atom: the flask is the Science subject's own mark, and a card
        // of Science carrying both would show the same thing twice.
        for (final double turn in [0, math.pi / 3, -math.pi / 3]) {
          canvas.save();
          canvas.translate(11, 11);
          canvas.rotate(turn);
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: 18, height: 6.6),
            line,
          );
          canvas.restore();
        }
        canvas.drawCircle(const Offset(11, 11), 1.5, fill);
      case Skill.focus:
        // A target.
        canvas.drawCircle(const Offset(11, 11), 8.3, line);
        canvas.drawCircle(const Offset(11, 11), 4.6, line);
        canvas.drawCircle(const Offset(11, 11), 1.4, fill);
        // The sight's four ticks, outside the ring.
        for (final (Offset a, Offset b) in const [
          (Offset(11, 0.6), Offset(11, 2.2)),
          (Offset(11, 19.8), Offset(11, 21.4)),
          (Offset(0.6, 11), Offset(2.2, 11)),
          (Offset(19.8, 11), Offset(21.4, 11)),
        ]) {
          canvas.drawLine(a, b, line);
        }
      case Skill.lead:
        // A pennant on its pole.
        canvas.drawLine(const Offset(5, 20), const Offset(5, 2.5), line);
        poly(const [
          Offset(5, 3.5),
          Offset(18, 3.5),
          Offset(14.5, 7.5),
          Offset(18, 11.5),
          Offset(5, 11.5),
        ]);
      case Skill.culture:
        // A book, open.
        for (final double side in [-1, 1]) {
          canvas.drawPath(
            Path()
              ..moveTo(11, 6)
              ..quadraticBezierTo(11 + side * 4.5, 3.6, 11 + side * 8.5, 4.6)
              ..lineTo(11 + side * 8.5, 16.8)
              ..quadraticBezierTo(11 + side * 4.5, 15.8, 11, 18.2),
            line,
          );
        }
        canvas.drawLine(const Offset(11, 6), const Offset(11, 18.2), line);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(SkillGlyph old) =>
      old.skill != skill || old.colour != colour;
}
