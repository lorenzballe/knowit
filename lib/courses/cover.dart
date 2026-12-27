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
import 'cover_print.dart';
import 'lesson_stops.dart' show CourseObject;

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
  /// The cover of [course]; [eyebrow], the subject in the reader's
  /// language where there is one.
  factory CoverSpec.of(Course course, {String? eyebrow}) => CoverSpec(
    color: course.color,
    seed: course.id,
    subject: course.subject.name,
    title: course.title,
    eyebrow: eyebrow ?? course.subject.name,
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
      other.title == title &&
      other.eyebrow == eyebrow &&
      other.subject == subject;

  @override
  int get hashCode => Object.hash(color, seed, title, eyebrow, subject);
}

final Map<String, Path> _marks = {};

/// The shape an SVG path's data [d] draws, on its own grid.
Path svgPath(String d) {
  final _PathBuilder b = _PathBuilder();
  writeSvgPathDataToPath(d, b);
  return b.path;
}

/// The subject's mark as a path on its 24-unit grid.
Path? subjectMarkPath(String? subject) => _markOf(subject);

Path? _markOf(String? subject) {
  if (subject == null) return null;
  final String? d = kSubjectIcons[subject];
  if (d == null) return null;
  return _marks[subject] ??= svgPath(d);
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

/// Paints [spec]'s cover over [size]. Square for the lock screen and the
/// small covers, portrait (taller than wide) for a cover on a shelf, which
/// also gets a book's spine down its left edge.
///
/// [bare] is the cover alone, its lights, its pattern, its grain and its
/// spine, for a page that sets the words and the object on it itself.
void paintCover(
  Canvas canvas,
  Size size,
  CoverSpec spec, {
  bool bare = false,
  double? spineWidth,
}) {
  final double s = size.shortestSide;
  final Rect r = Offset.zero & size;
  final math.Random rnd = math.Random(_hash(spec.seed));
  final Color c = spec.color;
  final bool small = s < 90;
  final bool tall = size.height > size.width * 1.15;
  // Which of four patterns, and which of three places for the mark: from
  // the id, so two covers of one subject differ in more than their lights.
  final int pattern = rnd.nextInt(4);
  final int place = rnd.nextInt(3);
  // Yellow-greens (Economics, Sport) go olive when darkened, and muddy
  // brown when turned towards orange; theirs fall towards green and teal
  // instead, and keep their saturation.
  final double hue0 = HSLColor.fromColor(c).hue;
  final bool lime = hue0 >= 45 && hue0 <= 115;
  final double down = lime ? 1 : -1;
  final double deep = lime ? 1.0 : 0.95;

  canvas.save();
  canvas.clipRect(r);

  // The ground: the colour, deep, falling from a lit corner to a dark one.
  final bool fromLeft = rnd.nextBool();
  canvas.drawRect(
    r,
    Paint()
      ..shader = LinearGradient(
        begin: fromLeft ? Alignment.topLeft : Alignment.topRight,
        end: fromLeft ? Alignment.bottomRight : Alignment.bottomLeft,
        colors: [
          _shift(c, hue: lime ? 18 : 0, light: 0.62, sat: deep),
          _shift(c, hue: lime ? 32 : 0, light: 0.42, sat: deep),
          _shift(c, hue: lime ? 46 : -12, light: 0.26, sat: deep),
        ],
        stops: const [0, 0.5, 1],
      ).createShader(r),
  );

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

  final double reach = tall ? size.longestSide * 0.72 : s;
  blob(at(0.0, 0.45, 0.0, 0.4), reach * 0.95, _shift(c, light: 1.0), 0.8);
  blob(
    at(0.55, 1.0, 0.05, 0.55),
    reach * 0.75,
    _shift(c, hue: 28 + 20 * rnd.nextDouble(), light: 1.1, sat: 1.05),
    0.75,
  );
  blob(
    at(0.2, 0.9, 0.6, 1.05),
    reach * 0.7,
    _shift(c, hue: down * (30 + 20 * rnd.nextDouble()), light: 0.8),
    0.7,
  );
  blob(
    at(0.6, 1.1, 0.75, 1.15),
    reach * 0.6,
    // Black over a yellow-green is olive: theirs is a deep green.
    lime ? _shift(c, hue: 50, light: 0.18, sat: 1.0) : Colors.black,
    lime ? 0.6 : 0.45,
  );

  // The pattern: fine, quiet, printed rather than drawn.
  if (!small) {
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.6, s * 0.004)
      ..color = Colors.white.withValues(alpha: 0.075);
    switch (pattern) {
      case 0: // Rings from a point, as a record's grooves.
        final Offset o = at(0.4, 1.0, 0.05, 0.5);
        for (int i = 1; i <= 9; i++) {
          canvas.drawCircle(o, s * 0.09 * i, line);
        }
      case 1: // Fine diagonal rules.
        final double step = s * 0.05;
        final double h = size.height;
        for (double x = -h; x < size.width; x += step) {
          canvas.drawLine(Offset(x, h), Offset(x + h, 0), line);
        }
      case 2: // A grid of dots.
        final double step = s * 0.075;
        final List<Offset> dots = [
          for (double y = step / 2; y < size.height; y += step)
            for (double x = step / 2; x < size.width; x += step) Offset(x, y),
        ];
        canvas.drawPoints(
          ui.PointMode.points,
          dots,
          Paint()
            ..strokeCap = StrokeCap.round
            ..strokeWidth = math.max(1.2, s * 0.012)
            ..color = Colors.white.withValues(alpha: 0.10),
        );
      default: // Arcs rising from the foot, as a sun on a horizon.
        final Offset o = Offset(
          size.width * (0.2 + 0.6 * rnd.nextDouble()),
          size.height * 1.02,
        );
        for (int i = 1; i <= 7; i++) {
          canvas.drawCircle(o, s * 0.13 * i, line);
        }
    }
  }

  // The motif: the subject's mark, large, running off an edge.
  final Path? mark = bare ? null : _markOf(spec.subject);
  if (mark != null) {
    final double k =
        s *
        (small ? 0.028 : (place == 1 ? 0.05 : 0.042)) *
        (0.9 + 0.2 * rnd.nextDouble());
    double dx, dy;
    if (small) {
      dx = size.width / 2 - 12 * k;
      dy = size.height / 2 - 12 * k;
    } else if (place == 0) {
      // Off the top, towards the right.
      dx = size.width * (0.28 + 0.2 * rnd.nextDouble()) - 2 * k;
      dy = -size.height * (0.06 + 0.12 * rnd.nextDouble()) * (tall ? 0.6 : 1);
    } else if (place == 1) {
      // Large, off the left edge, in the middle.
      dx = -size.width * (0.22 + 0.12 * rnd.nextDouble());
      dy = size.height * (tall ? 0.08 : -0.05) + s * 0.1 * rnd.nextDouble();
    } else {
      // Off the right edge, a little high.
      dx = size.width - 15 * k;
      dy = size.height * (tall ? 0.12 : 0.02) + s * 0.08 * rnd.nextDouble();
    }
    final double turn = small ? 0 : (rnd.nextDouble() - 0.5) * 0.4;
    canvas.save();
    canvas.translate(dx + 12 * k, dy + 12 * k);
    canvas.rotate(turn);
    canvas.translate(-12 * k, -12 * k);
    canvas.scale(k);
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = small ? 1.9 : 0.9;
    if (!small) {
      // Its shadow first, a touch below, so it sits on the colour.
      canvas.save();
      canvas.translate(0.25, 0.35);
      canvas.drawPath(
        mark,
        stroke..color = Colors.black.withValues(alpha: 0.16),
      );
      canvas.restore();
    }
    canvas.drawPath(
      mark,
      stroke..color = Colors.white.withValues(alpha: small ? 0.92 : 0.24),
    );
    canvas.restore();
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
          Colors.black.withValues(alpha: small ? 0.12 : 0.5),
        ],
        stops: [0, tall ? 0.4 : 0.45, 1],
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

  // A book's spine: a shadowed fold down the left, a lit crease beside it.
  if (tall || (bare && spineWidth != null)) {
    final double w = spineWidth ?? size.width * 0.06;
    final Rect spine = Rect.fromLTWH(0, 0, w, size.height);
    canvas.drawRect(
      spine,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.black.withValues(alpha: 0.34),
            Colors.black.withValues(alpha: 0.08),
            Colors.white.withValues(alpha: 0.10),
          ],
          stops: const [0, 0.7, 1],
        ).createShader(spine),
    );
    canvas.drawLine(
      Offset(w + 0.5, 0),
      Offset(w + 0.5, size.height),
      Paint()
        ..strokeWidth = 1
        ..color = Colors.black.withValues(alpha: 0.18),
    );
  }

  if (!small && !bare) {
    final double pad = s * 0.075;
    final double left = tall ? size.width * 0.06 + pad * 0.9 : pad;
    final double room = size.width - left - pad;
    // The small A, top left; a cover on a shelf leaves that corner to its
    // label, and its spine says it is ours.
    if (!tall) {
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
    }

    // The title, and the subject over it with a short rule.
    final String? title = spec.title;
    if (title != null) {
      // A long word is set smaller rather than broken in two, down to a
      // floor; one still too wide there breaks where its name allows (a
      // hyphen of its own, or a soft hyphen: "Wirtschafts-nachrichten"),
      // never at an arbitrary letter.
      double big = s * (tall ? 0.17 : 0.118);
      TextStyle styleAt(double size) =>
          AppText.display(size: size, weight: FontWeight.w600);
      double widest(double size, {bool soft = false}) {
        double most = 0;
        for (final String w0 in title.split(' ')) {
          // With [soft], a soft hyphen is a place it breaks, with a hyphen.
          final String w = soft
              ? w0.replaceAll('\u00AD', '-')
              : w0.replaceAll('\u00AD', '');
          for (final String part in w.split(RegExp('(?<=-)'))) {
            final TextPainter m = TextPainter(
              text: TextSpan(text: part, style: styleAt(size)),
              textDirection: TextDirection.ltr,
            )..layout();
            most = math.max(most, m.width);
          }
        }
        return most;
      }

      if (tall) {
        final double floor = big * 0.75;
        while (big > floor && widest(big) > room) {
          big = math.max(floor, big * 0.94);
        }
        // Past the floor only for a part between soft hyphens that is
        // still too wide: smaller, never broken at a letter.
        while (big > s * 0.085 && widest(big, soft: true) > room) {
          big *= 0.95;
        }
      }
      final String set = breakAtSoftHyphens(title, styleAt(big), room);
      final TextPainter t = TextPainter(
        text: TextSpan(
          text: set,
          style:
              AppText.display(
                size: big,
                weight: FontWeight.w600,
                height: 1.04,
                spacing: -s * 0.002,
                color: Colors.white,
              ).copyWith(
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: s * 0.03,
                    offset: Offset(0, s * 0.006),
                  ),
                ],
              ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: tall ? 4 : 3,
        ellipsis: '…',
      )..layout(maxWidth: room);
      final double ty = size.height - pad * (tall ? 1.25 : 1) - t.height;
      t.paint(canvas, Offset(left, ty));
      final String? eyebrow = spec.eyebrow;
      if (eyebrow != null) {
        // Never under 12 points where a reader is meant to read it, unless
        // a long one (an author's whole name) fits only smaller.
        final double least = s * (tall ? 0.062 : 0.04);
        TextPainter eyebrowAt(double size) => TextPainter(
          text: TextSpan(
            text: eyebrow.toUpperCase(),
            style: AppText.label(
              size: size,
              spacing: s * 0.008,
              weight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.82),
            ),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
          ellipsis: '…',
        )..layout(maxWidth: room);
        TextPainter e = eyebrowAt(math.max(small ? 0 : 12, least));
        while (e.didExceedMaxLines && e.text!.style!.fontSize! > least) {
          e = eyebrowAt(math.max(least, e.text!.style!.fontSize! * 0.94));
        }
        final double ey = ty - e.height - s * (tall ? 0.05 : 0.025);
        e.paint(canvas, Offset(left, ey));
        if (tall) {
          canvas.drawLine(
            Offset(left, ey - s * 0.04),
            Offset(left + s * 0.14, ey - s * 0.04),
            Paint()
              ..strokeWidth = math.max(1, s * 0.01)
              ..strokeCap = StrokeCap.round
              ..color = Colors.white.withValues(alpha: 0.7),
          );
        }
      }
    }
  }
  canvas.restore();
}

/// A cover standing on a shelf: portrait, rounded, with a soft shadow under
/// it and, in its top left corner, a small label that says what it is
/// ("Mini-course · 10 cards", "Course"), so the two read apart at a glance.
class ShelfCover extends StatelessWidget {
  const ShelfCover({
    super.key,
    required this.spec,
    required this.width,
    this.label,
    this.labelIcon,
    this.aspect = 1.42,
    this.semanticLabel,
  });

  final CoverSpec spec;
  final double width;
  final String? label;
  final IconData? labelIcon;

  /// Height over width.
  final double aspect;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final double height = width * aspect;
    final double radius = width * 0.07;
    final BorderRadius br = BorderRadius.only(
      topLeft: Radius.circular(radius * 0.45),
      bottomLeft: Radius.circular(radius * 0.45),
      topRight: Radius.circular(radius),
      bottomRight: Radius.circular(radius),
    );
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final String? text = label;
    return Semantics(
      image: true,
      label: semanticLabel,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: br,
          boxShadow: [
            // A close, dark contact shadow and a wide, soft one in the
            // cover's own colour, as a book standing on a lit shelf.
            BoxShadow(
              color: Colors.black.withValues(alpha: dark ? 0.5 : 0.22),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
            BoxShadow(
              color: Color.lerp(
                spec.color,
                Colors.black,
                dark ? 0.55 : 0.3,
              )!.withValues(alpha: dark ? 0.55 : 0.2),
              blurRadius: 22,
              spreadRadius: -6,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: br,
          child: Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(
                child: CustomPaint(
                  size: Size(width, height),
                  painter: _CoverPainter(spec),
                ),
              ),
              if (text != null)
                Positioned(
                  left: width * 0.06 + 7,
                  top: 8,
                  right: 6,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: _CornerLabel(text: text, icon: labelIcon),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The small label in a shelf cover's corner: dark glass, white type. A
/// label in two parts ("Mini-course · 10 cards") sets the second under the
/// first, lighter, so it fits a narrow cover in every language.
class _CornerLabel extends StatelessWidget {
  const _CornerLabel({required this.text, this.icon});
  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final int cut = text.indexOf(' · ');
    final String head = cut < 0 ? text : text.substring(0, cut);
    final String? tail = cut < 0 ? null : text.substring(cut + 3);
    Text line(String t, {required bool strong}) => Text(
      t,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textScaler: TextScaler.noScaling,
      style: AppText.label(
        size: 12,
        weight: strong ? FontWeight.w800 : FontWeight.w600,
        spacing: 0.1,
        height: 1.15,
        color: Colors.white.withValues(alpha: strong ? 1 : 0.8),
      ),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(7, 4.5, 8, 4.5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(icon, size: 12, color: Colors.white),
            ),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                line(head, strong: true),
                if (tail != null) line(tail, strong: false),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// How much of a square cover a flat course's drawing takes.
const double kSquareObject = 0.7;

/// A course's cover as a widget: [size] wide, square, with a hairline edge.
/// A printed one is the foot of its book's, where what is drawn stands; a
/// flat one has its colour and its own drawing, as its book does.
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
    final Course? course = courseById(spec.seed);
    return SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: br,
        child: RepaintBoundary(
          child: course?.front != null
              ? ColoredBox(
                  color: course!.color,
                  child: CoverPrint(course.front!),
                )
              : course != null && course.flat
              ? ColoredBox(
                  color: course.color,
                  child: Center(
                    child: SizedBox.square(
                      dimension: size * kSquareObject,
                      child: ExcludeSemantics(
                        child: CourseObject(course: course),
                      ),
                    ),
                  ),
                )
              : CustomPaint(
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

/// [text] as it is set in [room] at [style]: a word too wide for a line of
/// its own breaks at its soft hyphens (U+00AD), each break shown with a
/// hyphen, as late as the line allows; every other soft hyphen is dropped.
String breakAtSoftHyphens(String text, TextStyle style, double room) {
  if (!text.contains('\u00AD')) return text;
  double width(String t) => (TextPainter(
    text: TextSpan(text: t, style: style),
    textDirection: TextDirection.ltr,
  )..layout()).width;
  final List<String> words = [];
  for (final String word in text.split(' ')) {
    final String whole = word.replaceAll('\u00AD', '');
    if (!word.contains('\u00AD') || width(whole) <= room) {
      words.add(whole);
      continue;
    }
    final List<String> parts = word.split('\u00AD');
    final List<String> lines = [];
    String line = parts.first;
    for (final String part in parts.skip(1)) {
      if (width('$line$part-') <= room ||
          (parts.last == part && width('$line$part') <= room)) {
        line += part;
      } else {
        lines.add('$line-');
        line = part;
      }
    }
    lines.add(line);
    words.add(lines.join('\n'));
  }
  return words.join(' ');
}
