/// A panel of one full colour with the onboarding's flat rings of light at
/// its corner: what a chapter of Your journey, and a step of how a card is
/// made, stand on.
library;

import 'package:flutter/material.dart';

import 'dress.dart' show Pad, rounded;

class ColourPanel extends StatelessWidget {
  const ColourPanel({
    super.key,
    required this.colour,
    required this.child,
    this.light = const Alignment(1, -1),
    this.reach = 1,
    this.radius = 26,
    this.padding = const EdgeInsets.all(20),
  });

  final Color colour;
  final Widget child;

  /// Where the rings are centred, and how wide the widest is, as a part of
  /// the panel's width.
  final Alignment light;
  final double reach;
  final double radius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: rounded(radius),
    child: CustomPaint(
      painter: _RingsPainter(colour, light, reach),
      child: Pad(padding: padding, child: child),
    ),
  );
}

class _RingsPainter extends CustomPainter {
  const _RingsPainter(this.colour, this.light, this.reach);

  final Color colour;
  final Alignment light;
  final double reach;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = colour);
    final Offset c = light.withinRect(Offset.zero & size);
    final Paint ring = Paint()..color = Colors.white.withValues(alpha: .075);
    for (final double r in const [1, .72, .44]) {
      canvas.drawCircle(c, size.width * reach * r, ring);
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) =>
      old.colour != colour || old.light != light || old.reach != reach;
}
