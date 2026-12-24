/// The sun a level is told with, drawn as the onboarding's: a pale disc and
/// flat rings of light round it, one more for every level reached, so the
/// next one is seen to be a wider light. The rings still to come stand
/// round it nearly black.
library;

import 'package:flutter/material.dart';

class LevelSun extends StatelessWidget {
  const LevelSun({
    super.key,
    required this.reached,
    this.newest = 1,
    this.light = 1,
    this.ground = Colors.black,
    this.child,
  });

  /// How many levels past the first stand lit, 0 to [rings].length.
  final int reached;

  /// How far the last of them has come, 0 to 1; it may go a little over.
  final double newest;

  /// How far the light it throws as it lands has gone, 0 to 1.
  final double light;

  /// What the page is, for the rings still to come to sink into.
  final Color ground;

  /// What stands on the disc.
  final Widget? child;

  static const Color disc = Color(0xFFFFE07A);

  /// What is written on the disc.
  static const Color ink = Color(0xFF3A0E2E);

  /// From the disc out.
  static const List<Color> rings = [
    Color(0xFFFFA62B),
    Color(0xFFFF6A3D),
    Color(0xFFF0347F),
    Color(0xFFB02BD0),
    Color(0xFF6E3AFF),
    Color(0xFF2456F5),
  ];

  /// The disc's half width, as a part of the sun's whole width.
  static const double core = .2;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: CustomPaint(
      painter: _SunPainter(reached, newest, light, ground),
      child: child == null
          ? null
          : FractionallySizedBox(
              widthFactor: core * 1.56,
              heightFactor: core * 1.56,
              child: FittedBox(fit: BoxFit.scaleDown, child: child),
            ),
    ),
  );
}

class _SunPainter extends CustomPainter {
  const _SunPainter(this.reached, this.newest, this.light, this.ground);

  final int reached;
  final double newest, light;
  final Color ground;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double w = size.width;
    final int n = LevelSun.rings.length;
    double radius(int ring) =>
        w * (LevelSun.core + (.5 - LevelSun.core) * ring / n);
    for (int i = n; i >= 1; i--) {
      final Color hue = LevelSun.rings[i - 1];
      canvas.drawCircle(
        c,
        radius(i),
        Paint()..color = Color.lerp(hue, ground, i.isEven ? .87 : .84)!,
      );
    }
    // The light thrown as the new ring lands: a ring that widens and goes.
    if (light > 0 && light < 1 && reached > 0) {
      canvas.drawCircle(
        c,
        radius(reached) + w * .5 * light,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * .09 * (1 - light)
          ..color = LevelSun.rings[reached - 1].withValues(
            alpha: .5 * (1 - light),
          ),
      );
    }
    for (int i = reached.clamp(0, n); i >= 1; i--) {
      final double r = i == reached
          ? radius(i - 1) + (radius(i) - radius(i - 1)) * newest
          : radius(i);
      canvas.drawCircle(c, r, Paint()..color = LevelSun.rings[i - 1]);
    }
    canvas.drawCircle(c, radius(0), Paint()..color = LevelSun.disc);
  }

  @override
  bool shouldRepaint(_SunPainter old) =>
      old.ground != ground ||
      old.reached != reached ||
      old.newest != newest ||
      old.light != light;
}
