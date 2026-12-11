/// A course's cover, like an audiobook's: the subject's colour with depth
/// (a mesh of soft lights and shadows in hues around it, a fine grain), the
/// subject's mark drawn large across it as the motif, the course's title set
/// in Fraunces, and the small Astute A in a corner. Each course is placed
/// differently, from its id, so no two covers of a subject are the same.
///
/// Painted on a canvas, so the same cover is the lock screen's artwork as a
/// PNG (lib/courses/voice_background.dart) and every cover in the app.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:path_parsing/path_parsing.dart';

import '../data/subject_icons.dart' show kSubjectIcons;
import '../theme.dart';
import 'courses.dart';

/// What a cover shows.
@immutable
class CoverSpec {
  const CoverSpec({
    required this.color,
    required this.seed,
    this.subject,
    this.title,
    this.eyebrow,
  });

  /// The cover of [course].
  factory CoverSpec.of(Course course) => CoverSpec(
    color: course.color,
    seed: course.id,
    subject: course.subject.name,
    title: course.title,
    eyebrow: course.subject.name,
  );

  /// A cover for something heard outside a course.
  static const CoverSpec astute = CoverSpec(
    color: Color(0xFF6E6AF7),
    seed: 'astute',
    title: 'Astute',
  );

  final Color color;
  final String seed;
  final String? subject;
  final String? title;
  final String? eyebrow;

  @override
  bool operator ==(Object other) =>
      other is CoverSpec &&
      other.color == color &&
      other.seed == seed &&
      other.title == title;

  @override
  int get hashCode => Object.hash(color, seed, title);
}

final Map<String, Path> _marks = {};

/// The subject's mark as a path on its 24-unit grid.
Path? _markOf(String? subject) {
  if (subject == null) return null;
  final String? d = kSubjectIcons[subject];
  if (d == null) return null;
  return _marks[subject] ??= () {
    final _PathBuilder b = _PathBuilder();
    writeSvgPathDataToPath(d, b);
    return b.path;
  }();
}

class _PathBuilder extends PathProxy {
  final Path path = Path();
  @override
  void close() => path.close();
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
  void lineTo(double x, double y) => path.lineTo(x, y);
  @override
  void moveTo(double x, double y) => path.moveTo(x, y);
}

int _hash(String s) {
  int h = 0x811c9dc5;
  for (final int c in s.codeUnits) {
    h = ((h ^ c) * 0x01000193) & 0x7fffffff;
  }
  return h;
}

Color _shift(Color c, {double hue = 0, double light = 1, double sat = 1}) {
  final HSLColor h = HSLColor.fromColor(c);
  return h
      .withHue((h.hue + hue) % 360)
      .withLightness((h.lightness * light).clamp(0.0, 1.0))
      .withSaturation((h.saturation * sat).clamp(0.0, 1.0))
      .toColor();
}

/// Paints [spec]'s cover over [size].
void paintCover(Canvas canvas, Size size, CoverSpec spec) {
  final double s = size.shortestSide;
  final Rect r = Offset.zero & size;
  final math.Random rnd = math.Random(_hash(spec.seed));
  final Color c = spec.color;
  final bool small = s < 90;

  canvas.save();
  canvas.clipRect(r);

  // The ground: the colour, deep.
  canvas.drawRect(r, Paint()..color = _shift(c, light: 0.42, sat: 0.95));

  // The mesh: three soft lights in hues either side of the colour, placed
  // from the course's id, and one shadow.
  void blob(Offset at, double radius, Color color, double alpha) {
    canvas.drawCircle(
      at,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: at, radius: radius)),
    );
  }

  Offset at(double x0, double x1, double y0, double y1) => Offset(
    size.width * (x0 + (x1 - x0) * rnd.nextDouble()),
    size.height * (y0 + (y1 - y0) * rnd.nextDouble()),
  );

  blob(at(0.0, 0.45, 0.0, 0.4), s * 0.95, _shift(c, light: 1.0), 0.8);
  blob(
    at(0.55, 1.0, 0.05, 0.55),
    s * 0.75,
    _shift(c, hue: 28 + 20 * rnd.nextDouble(), light: 1.1, sat: 1.05),
    0.75,
  );
  blob(
    at(0.2, 0.9, 0.6, 1.05),
    s * 0.7,
    _shift(c, hue: -(30 + 20 * rnd.nextDouble()), light: 0.8),
    0.7,
  );
  blob(at(0.6, 1.1, 0.75, 1.15), s * 0.6, Colors.black, 0.45);

  // The motif: the subject's mark, large, running off an edge.
  final Path? mark = _markOf(spec.subject);
  if (mark != null) {
    final double k =
        s * (small ? 0.028 : 0.042) * (0.9 + 0.2 * rnd.nextDouble());
    final double dx = small
        ? size.width / 2 - 12 * k
        : size.width * (0.28 + 0.2 * rnd.nextDouble()) - 2 * k;
    final double dy = small
        ? size.height / 2 - 12 * k
        : -size.height * (0.06 + 0.12 * rnd.nextDouble());
    final double turn = small ? 0 : (rnd.nextDouble() - 0.5) * 0.35;
    canvas.save();
    canvas.translate(dx + 12 * k, dy + 12 * k);
    canvas.rotate(turn);
    canvas.translate(-12 * k, -12 * k);
    canvas.scale(k);
    canvas.drawPath(
      mark,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = small ? 1.9 : 0.9
        ..color = Colors.white.withValues(alpha: small ? 0.92 : 0.2),
    );
    canvas.restore();
  }

  // A thin ring, as on a record sleeve, for the larger covers.
  if (!small) {
    final Offset o = at(0.55, 0.95, 0.1, 0.45);
    canvas.drawCircle(
      o,
      s * (0.32 + 0.12 * rnd.nextDouble()),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.004
        ..color = Colors.white.withValues(alpha: 0.12),
    );
  }

  // The words sit on a darker foot.
  canvas.drawRect(
    r,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.08),
          Colors.transparent,
          Colors.black.withValues(alpha: small ? 0.12 : 0.42),
        ],
        stops: const [0, 0.45, 1],
      ).createShader(r),
  );

  // Grain: fine, light and dark, so the colour reads as printed.
  final int n = (size.width * size.height / 26).round().clamp(0, 40000);
  final math.Random g = math.Random(7);
  final List<Offset> light = [], dark = [];
  for (int i = 0; i < n; i++) {
    final Offset p = Offset(
      g.nextDouble() * size.width,
      g.nextDouble() * size.height,
    );
    (i.isEven ? light : dark).add(p);
  }
  final double dot = math.max(1, s / 320);
  canvas.drawPoints(
    ui.PointMode.points,
    light,
    Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..strokeWidth = dot,
  );
  canvas.drawPoints(
    ui.PointMode.points,
    dark,
    Paint()
      ..color = Colors.black.withValues(alpha: 0.09)
      ..strokeWidth = dot,
  );

  if (!small) {
    final double pad = s * 0.075;
    // The small A, top left.
    final TextPainter a = TextPainter(
      text: TextSpan(
        text: 'A',
        style: AppText.display(
          size: s * 0.085,
          weight: FontWeight.w600,
          height: 1,
          color: Colors.white.withValues(alpha: 0.92),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    a.paint(canvas, Offset(pad, pad * 0.9));

    // The title, and the subject over it.
    final String? title = spec.title;
    if (title != null) {
      final TextPainter t = TextPainter(
        text: TextSpan(
          text: title,
          style: AppText.display(
            size: s * 0.118,
            weight: FontWeight.w600,
            height: 1.02,
            spacing: -s * 0.002,
            color: Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 3,
        ellipsis: '…',
      )..layout(maxWidth: size.width - pad * 2);
      final double ty = size.height - pad - t.height;
      t.paint(canvas, Offset(pad, ty));
      final String? eyebrow = spec.eyebrow;
      if (eyebrow != null) {
        final TextPainter e = TextPainter(
          text: TextSpan(
            text: eyebrow.toUpperCase(),
            style: AppText.label(
              size: s * 0.04,
              spacing: s * 0.008,
              weight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.78),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: size.width - pad * 2);
        e.paint(canvas, Offset(pad, ty - e.height - s * 0.025));
      }
    }
  }
  canvas.restore();
}

/// A course's cover as a widget: [size] wide, square, with a hairline edge.
class CourseCover extends StatelessWidget {
  const CourseCover({
    super.key,
    required this.spec,
    required this.size,
    this.radius,
  });
  final CoverSpec spec;
  final double size;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final BorderRadius br = BorderRadius.circular(radius ?? size * 0.12);
    return Container(
      width: size,
      height: size,
      foregroundDecoration: BoxDecoration(
        borderRadius: br,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
          width: 0.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: br,
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.square(size),
            painter: _CoverPainter(spec),
          ),
        ),
      ),
    );
  }
}

class _CoverPainter extends CustomPainter {
  _CoverPainter(this.spec);
  final CoverSpec spec;

  @override
  void paint(Canvas canvas, Size size) => paintCover(canvas, size, spec);

  @override
  bool shouldRepaint(_CoverPainter old) => old.spec != spec;
}
