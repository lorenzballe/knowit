/// The banner of a special theme (lib/explore/explore_event.dart): a panel
/// of the event's colour across the page, a little art of its own drawn
/// into it, and its words. Placed by the event at the top of Explore for
/// its days, or by the document like any section.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme.dart';
import '../../../widgets/explore/parts.dart' show Kicker;
import '../../../widgets/explore/section_look.dart' show colourOf;
import '../../explore_block.dart';
import 'layout.dart';

/// The art an event's banner may carry, drawn by the app itself.
const Set<String> kEventArts = {'snow', 'stars', 'lights', 'none'};

/// The colour a banner is drawn in when the event names none: the deep
/// green of a winter evening, which reads under white words on paper and
/// at night alike.
const Color _defaultAccent = Color(0xFF1E5B3A);

class EventBlock extends ExploreBlock with SectionLayout {
  const EventBlock();

  @override
  String get name => 'event';

  /// A greeting, not a shelf to count.
  @override
  bool get isShelf => false;

  @override
  double get gap => 16;

  /// The page of a subject is about the subject.
  @override
  bool get onSubjectPages => false;

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final String? title = section.title(host.language);
    if (title == null) return null;
    return EventBanner(
      key: ValueKey('event-banner-${section.id}'),
      kicker: section.text('kicker', host.language),
      title: title,
      line: section.subtitle(host.language),
      accent: colourOf(section.json['accent']) ?? _defaultAccent,
      art: section.get<String>('art') ?? 'none',
    );
  }
}

/// The banner itself: filled, rounded, never outlined.
class EventBanner extends StatelessWidget {
  const EventBanner({
    super.key,
    required this.title,
    required this.accent,
    this.kicker,
    this.line,
    this.art = 'none',
  });

  final String title;
  final String? kicker;
  final String? line;
  final Color accent;
  final String art;

  @override
  Widget build(BuildContext context) {
    final bool night = Theme.of(context).brightness == Brightness.dark;
    // At night the panel sinks a little into the page; on paper it stands
    // at its own colour. White words read on both.
    final Color top = night ? Color.lerp(accent, Colors.black, 0.18)! : accent;
    final Color bottom = Color.lerp(accent, Colors.black, night ? 0.45 : 0.3)!;
    return Padding(
      // A breath under it before the first shelf, whatever its gap.
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [top, bottom],
            ),
          ),
          child: CustomPaint(
            painter: EventArtPainter(art),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (kicker case final String k) ...[
                    Kicker(k, color: Colors.white.withValues(alpha: 0.72)),
                    const SizedBox(height: 10),
                  ],
                  Padding(
                    // The art keeps to the right; the words leave it room.
                    padding: const EdgeInsets.only(right: 48),
                    child: Text(
                      title,
                      style: AppText.display(
                        size: 27,
                        weight: FontWeight.w600,
                        height: 1.1,
                        spacing: -0.6,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  if (line case final String l) ...[
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.only(right: 40),
                      child: Text(
                        l,
                        style: AppText.body(
                          size: 14,
                          height: 1.35,
                          color: Colors.white.withValues(alpha: 0.82),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The art of a banner: snow, stars or a string of lights, in fills only,
/// the same every time it is drawn (no clock, no chance), so a screenshot
/// and a test see what a reader sees.
class EventArtPainter extends CustomPainter {
  const EventArtPainter(this.art);

  final String art;

  @override
  void paint(Canvas canvas, Size size) {
    switch (art) {
      case 'snow':
        _snow(canvas, size);
      case 'stars':
        _stars(canvas, size);
      case 'lights':
        _lights(canvas, size);
    }
  }

  /// The same sequence of numbers in 0…1 every time.
  static Iterable<double> _seq(int n, int seed) sync* {
    var h = seed;
    for (int i = 0; i < n; i++) {
      h = (h * 1103515245 + 12345) & 0x7fffffff;
      yield h / 0x7fffffff;
    }
  }

  void _snow(Canvas canvas, Size size) {
    final List<double> r = _seq(150, 7).toList();
    for (int i = 0; i < 50; i++) {
      // Thicker to the right, where the words are not.
      final double x = size.width * (0.25 + 0.75 * math.sqrt(r[i * 3]));
      final double y = size.height * r[i * 3 + 1];
      final double d = 1.2 + 3.2 * r[i * 3 + 2];
      final Paint paint = Paint()
        ..color = Colors.white.withValues(alpha: 0.12 + 0.3 * r[i * 3 + 2])
        ..maskFilter = d > 3
            ? const MaskFilter.blur(BlurStyle.normal, 1.2)
            : null;
      canvas.drawCircle(Offset(x, y), d, paint);
    }
    // A drift along the foot.
    final Path drift = Path()..moveTo(size.width * 0.45, size.height);
    drift.quadraticBezierTo(
      size.width * 0.75,
      size.height - 26,
      size.width,
      size.height - 14,
    );
    drift
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      drift,
      Paint()..color = Colors.white.withValues(alpha: 0.1),
    );
  }

  void _stars(Canvas canvas, Size size) {
    final List<double> r = _seq(60, 11).toList();
    for (int i = 0; i < 14; i++) {
      final double x = size.width * (0.5 + 0.48 * r[i * 3]);
      final double y = size.height * (0.08 + 0.84 * r[i * 3 + 1]);
      final double s = 3 + 7 * r[i * 3 + 2];
      _sparkle(
        canvas,
        Offset(x, y),
        s,
        Colors.white.withValues(alpha: 0.25 + 0.45 * r[i * 3 + 2]),
      );
    }
  }

  static void _sparkle(Canvas canvas, Offset c, double s, Color colour) {
    final double w = s * 0.28;
    final Path p = Path()
      ..moveTo(c.dx, c.dy - s)
      ..quadraticBezierTo(c.dx + w * 0.4, c.dy - w * 0.4, c.dx + s, c.dy)
      ..quadraticBezierTo(c.dx + w * 0.4, c.dy + w * 0.4, c.dx, c.dy + s)
      ..quadraticBezierTo(c.dx - w * 0.4, c.dy + w * 0.4, c.dx - s, c.dy)
      ..quadraticBezierTo(c.dx - w * 0.4, c.dy - w * 0.4, c.dx, c.dy - s)
      ..close();
    canvas.drawPath(p, Paint()..color = colour);
  }

  void _lights(Canvas canvas, Size size) {
    const List<Color> bulbs = [
      Color(0xFFFFD27A),
      Color(0xFFFF8A80),
      Color(0xFFB9F6CA),
      Color(0xFFFFFFFF),
    ];
    // Bulbs hung along a slack curve across the top, each with its glow.
    const int n = 11;
    for (int i = 0; i < n; i++) {
      final double t = i / (n - 1);
      final double x = size.width * (0.04 + 0.92 * t);
      final double y = 14 + 22 * math.sin(math.pi * t) + (i.isEven ? 0 : 5);
      final Color c = bulbs[i % bulbs.length];
      canvas.drawCircle(
        Offset(x, y),
        11,
        Paint()
          ..color = c.withValues(alpha: 0.28)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: 7, height: 10),
        Paint()..color = c,
      );
    }
  }

  @override
  bool shouldRepaint(EventArtPainter old) => old.art != art;
}

/// The top of the page washed in an event's [tint], fading into the page
/// within a screen's height: behind the shelves, under nothing a reader
/// touches.
class EventWash extends StatelessWidget {
  const EventWash({super.key, required this.tint});

  final Color tint;

  @override
  Widget build(BuildContext context) {
    final bool night = Theme.of(context).brightness == Brightness.dark;
    return IgnorePointer(
      child: DecoratedBox(
        key: const ValueKey('event-wash'),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              tint.withValues(alpha: night ? 0.22 : 0.12),
              tint.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}
