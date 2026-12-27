/// The one book every course comes in, on Explore's shelf and on the page of
/// all of them: a cover printed with its own picture, light and shade and
/// all, or in its colour with one object, and its name large.
/// A spine and the edge of its pages set it apart from the cards, which are
/// boxes; no number of cards on it, as a course is more than its cards
/// (owner, 24 December 2026).
///
/// Courses with a goal (lib/goals/), a theme in ten cards (paths_block.dart)
/// and lessons to listen to (courses.dart) are one thing to a reader, so
/// they look like one thing (owner, 23 December 2026).
library;

import 'package:flutter/material.dart';

import '../remote/knobs.dart';
import '../theme.dart';
import '../widgets/scaled_text.dart';
import 'courses.dart' show Course, courseById;
import 'cover.dart' show CoverSpec, paintCover, subjectMarkPath;
import 'cover_print.dart';

/// How tall a course stands on Explore's shelf, in points (`goals.tall`).
const RemoteNumber kCourseTall = RemoteNumber(
  'goals.tall',
  fallback: 238,
  min: 150,
  max: 320,
);

/// How wide it is, in hundredths of its height (`goals.wide`).
const RemoteNumber kCourseWide = RemoteNumber(
  'goals.wide',
  fallback: 67,
  min: 60,
  max: 140,
);

/// How much of its height its object takes, in hundredths (`goals.object`).
const RemoteNumber kCourseObject = RemoteNumber(
  'goals.object',
  fallback: 54,
  min: 25,
  max: 60,
);

/// How wide the spine is, in points; 0 takes the book away, spine and
/// pages, and leaves the plain box (`goals.spine`).
const RemoteNumber kCourseSpine = RemoteNumber(
  'goals.spine',
  fallback: 11,
  min: 0,
  max: 24,
);

/// How thick the line of a course's drawing is, in tenths of a point of its
/// 27-point grid (`goals.line`).
const RemoteNumber kCourseLine = RemoteNumber(
  'goals.line',
  fallback: 12,
  min: 8,
  max: 30,
);

/// The cover of a course: its own picture, or the one its colour, its
/// lights, its printed pattern and its grain make (lib/courses/cover.dart),
/// with the spine and the fold at its side. What is on it is white.
class CourseCloth extends StatelessWidget {
  const CourseCloth({
    super.key,
    required this.color,
    required this.seed,
    required this.child,
    this.spine,
    this.page = false,
  });

  final Color color;

  /// The course's id: its lights and its pattern are placed from it.
  final String seed;
  final Widget child;

  /// How wide the spine is; null, [kCourseSpine].
  final double? spine;

  /// The top of the course's own page, which has a picture of its own shape.
  final bool page;

  @override
  Widget build(BuildContext context) {
    final double wide = kCourseSpine.value <= 0
        ? 0
        : spine ?? kCourseSpine.value.toDouble();
    if (courseById(seed) case Course(:final String front, :final head)) {
      return ColoredBox(
        color: color,
        child: Stack(
          fit: StackFit.expand,
          children: [
            page && head != null
                ? CoverPrint(
                    head,
                    shape: kHeadShape,
                    alignment: Alignment.bottomRight,
                  )
                : CoverPrint(front),
            if (wide > 0) CustomPaint(painter: _FoldPainter(wide)),
            Padding(
              padding: EdgeInsets.only(left: wide),
              child: child,
            ),
          ],
        ),
      );
    }
    return CustomPaint(
      painter: courseFlat(seed)
          ? _FlatPainter(color, wide)
          : _CoverPainter(color, seed, wide),
      child: Padding(
        padding: EdgeInsets.only(left: wide),
        child: child,
      ),
    );
  }
}

/// Whether the course [seed] is one flat colour, as a poster.
bool courseFlat(String seed) => courseById(seed)?.flat ?? false;

/// The spine of a printed cover: its shade, and the light the fold catches.
class _FoldPainter extends CustomPainter {
  const _FoldPainter(this.spine);

  final double spine;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect fold = Rect.fromLTWH(0, 0, spine, size.height);
    canvas
      ..drawRect(
        fold,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0x57000000), Color(0x14000000), Color(0x1AFFFFFF)],
            stops: [0, 0.7, 1],
          ).createShader(fold),
      )
      ..drawRect(
        Rect.fromLTWH(spine, 0, 1, size.height),
        Paint()..color = const Color(0x2E000000),
      );
  }

  @override
  bool shouldRepaint(_FoldPainter old) => old.spine != spine;
}

/// One colour, and the spine's shade at its side.
class _FlatPainter extends CustomPainter {
  const _FlatPainter(this.color, this.spine);

  final Color color;
  final double spine;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = color);
    if (spine > 0) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, spine, size.height),
        Paint()..color = const Color(0x2E000000),
      );
    }
  }

  @override
  bool shouldRepaint(_FlatPainter old) =>
      old.color != color || old.spine != spine;
}

class _CoverPainter extends CustomPainter {
  const _CoverPainter(this.color, this.seed, this.spine);

  final Color color;
  final String seed;
  final double spine;

  @override
  void paint(Canvas canvas, Size size) => paintCover(
    canvas,
    size,
    CoverSpec(color: color, seed: seed),
    bare: true,
    spineWidth: spine,
  );

  @override
  bool shouldRepaint(_CoverPainter old) =>
      old.color != color || old.seed != seed || old.spine != spine;
}

/// The shadow under what is printed on [seed]'s cover: none on a flat one,
/// or on a picture, which is dark where its name stands.
List<Shadow>? coverShadow(String seed, double size) =>
    courseFlat(seed) || courseById(seed)?.front != null
    ? null
    : [
        Shadow(
          color: Colors.black.withValues(alpha: 0.35),
          blurRadius: size * 0.18,
          offset: Offset(0, size * 0.04),
        ),
      ];

/// The pages' paper, seen past the cover: a deeper one on a light page,
/// where the pale one could not be seen.
Color coursePaper(BuildContext context) =>
    context.p.isDark ? const Color(0xFFF3EFE4) : const Color(0xFFE6DCC2);

/// A course's size on a shelf, at the reader's text size.
Size courseBoxSize(BuildContext context) {
  final double tall =
      kCourseTall.value * MediaQuery.textScalerOf(context).scale(10) / 10;
  return Size(tall * kCourseWide.value / 100, tall);
}

class CourseBox extends StatelessWidget {
  const CourseBox({
    super.key,
    required this.title,
    required this.color,
    required this.seed,
    required this.object,
    required this.shape,
    required this.onTap,
    this.progress,
    this.done = false,
    this.label,
  });

  final String title;
  final Color color;

  /// The course's id, which its cover is made from.
  final String seed;

  /// The object on its cover, and its width to its height.
  final Widget object;
  final double shape;

  /// How far the reader is, 0 to 1; null on a course not begun, whose cover
  /// says nothing about it.
  final double? progress;
  final VoidCallback onTap;

  /// Finished: a tick at the foot.
  final bool done;

  /// What a screen reader is told, where it is more than the name.
  final String? label;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label ?? title,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: kCourseSpine.value <= 0
          ? ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: CourseCloth(color: color, seed: seed, child: _cover()),
            )
          : Stack(
              children: [
                PositionedDirectional(
                  start: 7,
                  end: 0,
                  top: 6,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: coursePaper(context),
                      borderRadius: const BorderRadiusDirectional.only(
                        topEnd: Radius.circular(13),
                        bottomEnd: Radius.circular(13),
                        bottomStart: Radius.circular(8),
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: 0,
                  end: 5,
                  top: 0,
                  bottom: 7,
                  child: ClipRRect(
                    borderRadius: const BorderRadiusDirectional.horizontal(
                      start: Radius.circular(7),
                      end: Radius.circular(14),
                    ),
                    child: CourseCloth(
                      color: color,
                      seed: seed,
                      child: _cover(),
                    ),
                  ),
                ),
              ],
            ),
    ),
  );

  Widget _cover() => LayoutBuilder(
    builder: (context, box) {
      const double pad = 15;
      final double tall = box.maxHeight * kCourseObject.value / 100;
      final double foot = progress != null && !done ? 22 : 0;
      return Stack(
        children: [
          PositionedDirectional(
            end: 11,
            bottom: 11 + foot,
            height: tall - foot,
            width: ((tall - foot) * shape).clamp(0, box.maxWidth - 22),
            child: object,
          ),
          Positioned(
            left: pad,
            right: pad - 5,
            top: pad,
            height: box.maxHeight - tall - pad - 16,
            child: ScaledText(
              text: title,
              min: 12,
              max: 24,
              alignment: Alignment.topLeft,
              styleFor: (size) => AppText.display(
                size: size,
                weight: FontWeight.w600,
                height: 1.05,
                spacing: -size / 40,
                color: Colors.white,
              ).copyWith(shadows: coverShadow(seed, size)),
            ),
          ),
          if (done)
            // Its tick stands on a disc of the cover's colour, clear of a
            // drawing that reaches this corner.
            PositionedDirectional(
              start: pad - 6,
              bottom: pad - 6,
              child: Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: const Icon(
                  Icons.check_circle_rounded,
                  size: 28,
                  color: Colors.white,
                ),
              ),
            )
          else if (progress case final double far?)
            PositionedDirectional(
              start: pad,
              end: pad,
              bottom: pad,
              height: 5,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: ColoredBox(
                  color: Colors.white.withValues(alpha: 0.2),
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: far.clamp(0.04, 1),
                    child: ColoredBox(color: Colors.white),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// The same book, small: beside a course's name in a row.
class CourseMini extends StatelessWidget {
  const CourseMini({
    super.key,
    required this.color,
    required this.seed,
    required this.object,
    this.width = 46,
  });

  final Color color;
  final String seed;
  final Widget object;
  final double width;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: width,
      height: width * 1.28,
      child: ClipRRect(
        borderRadius: const BorderRadiusDirectional.horizontal(
          start: Radius.circular(4),
          end: Radius.circular(8),
        ),
        child: CourseCloth(
          color: color,
          seed: seed,
          spine: 5,
          child: Center(
            child: SizedBox.square(dimension: width * 0.68, child: object),
          ),
        ),
      ),
    ),
  );
}

/// A subject's mark as an object: a fine line, whole, in one ink.
class SubjectObject extends StatelessWidget {
  const SubjectObject({super.key, required this.subject, required this.ink});

  /// The subject's name, as kSubjectIcons has it.
  final String subject;
  final Color ink;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.infinite,
    painter: _MarkPainter(subject, ink, kCourseLine.value / 10),
  );
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.subject, this.ink, this.line);

  final String subject;
  final Color ink;
  final double line;

  @override
  void paint(Canvas canvas, Size size) {
    final Path? mark = subjectMarkPath(subject);
    if (mark == null) return;
    final double k = size.shortestSide / 27;
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..rotate(-0.14)
      ..scale(k)
      ..translate(-12, -12)
      ..drawPath(
        mark,
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = line
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.subject != subject || old.ink != ink || old.line != line;
}
