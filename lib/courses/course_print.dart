/// The courses' drawings as prints: flat inks (tool/courses/art/
/// press.py has the inks). Here is the ground a cover's object stands on.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The ground of a printed cover ([colours]: the field, the disc behind the
/// object, the foot), its spine at the side [spine] points wide.
class GroundPainter extends CustomPainter {
  const GroundPainter(this.colours, this.spine);

  final List<Color> colours;
  final double spine;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect all = Offset.zero & size;
    canvas
      ..save()
      ..clipRect(all)
      ..drawRect(all, Paint()..color = colours[0]);
    final double r = math.min(size.width * 0.5, size.height * 0.42);
    // Under the object and the line beside it, wherever the cover is.
    final double foot = math.min(size.height * 0.12, 37);
    canvas
      ..drawCircle(
        Offset(size.width - r * 0.86, size.height - r * 1.02),
        r,
        Paint()..color = colours[1],
      )
      ..drawRect(
        Rect.fromLTRB(0, size.height - foot, size.width, size.height),
        Paint()..color = colours[2],
      );
    if (spine > 0) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, spine, size.height),
        Paint()..color = const Color(0x381B1740),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(GroundPainter old) =>
      old.colours != colours || old.spine != spine;
}
