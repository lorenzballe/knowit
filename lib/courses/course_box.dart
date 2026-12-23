/// The one box every course comes in, on Explore's shelf and on the page of
/// all of them: its colour flat, its name large, one object, and one line
/// saying how long it is, how far the reader got, or that it is done.
///
/// Courses with a goal (lib/goals/), a theme in ten cards (paths_block.dart)
/// and lessons to listen to (courses.dart) are one thing to a reader, so
/// they look like one thing (owner, 23 December 2026).
library;

import 'package:flutter/material.dart';

import '../remote/knobs.dart';
import '../theme.dart';
import '../widgets/fit_text.dart';
import 'cover.dart' show subjectMarkPath;

/// How tall a course stands on Explore's shelf, in points (`goals.tall`).
const RemoteNumber kCourseTall = RemoteNumber(
  'goals.tall',
  fallback: 204,
  min: 150,
  max: 320,
);

/// How wide it is, in hundredths of its height (`goals.wide`).
const RemoteNumber kCourseWide = RemoteNumber(
  'goals.wide',
  fallback: 86,
  min: 60,
  max: 140,
);

/// How much of its height its object takes, in hundredths (`goals.object`).
const RemoteNumber kCourseObject = RemoteNumber(
  'goals.object',
  fallback: 46,
  min: 25,
  max: 60,
);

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
    required this.ink,
    required this.object,
    required this.shape,
    required this.foot,
    required this.onTap,
    this.done = false,
    this.lead = false,
    this.label,
  });

  final String title;
  final Color color;
  final Color ink;

  /// The object in its corner, and its width to its height.
  final Widget object;
  final double shape;

  /// How long it is, or how far the reader is.
  final String foot;
  final VoidCallback onTap;

  /// Finished: a tick in place of [foot].
  final bool done;

  /// The large one at the head of the page.
  final bool lead;

  /// What a screen reader is told, where it is more than the name.
  final String? label;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label ?? '$title, $foot',
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(lead ? 28 : 24),
        child: ColoredBox(
          color: color,
          child: LayoutBuilder(
            builder: (context, box) {
              final double pad = lead ? 22 : 18;
              final double tall = box.maxHeight * kCourseObject.value / 100;
              return Stack(
                children: [
                  PositionedDirectional(
                    end: lead ? 14 : 10,
                    bottom: lead ? 2 : 0,
                    height: tall,
                    width: (tall * shape).clamp(
                      0,
                      box.maxWidth * (lead ? 0.6 : 0.5),
                    ),
                    child: object,
                  ),
                  Positioned(
                    left: pad,
                    right: pad,
                    top: pad - 2,
                    height: box.maxHeight - tall - pad,
                    child: FitText(
                      title,
                      maxLines: lead ? 2 : 3,
                      minSize: 14,
                      wholeWords: true,
                      style: AppText.display(
                        size: lead ? 36 : 23,
                        weight: FontWeight.w600,
                        height: 1.05,
                        spacing: lead ? -1 : -0.5,
                        color: ink,
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: pad,
                    bottom: pad - 2,
                    child: done
                        ? Icon(Icons.check_circle_rounded, size: 26, color: ink)
                        : Text(
                            foot,
                            style: AppText.body(
                              size: 14,
                              weight: FontWeight.w700,
                              color: ink,
                            ),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}

/// A subject's mark as an object: heavy, whole, in one ink.
class SubjectObject extends StatelessWidget {
  const SubjectObject({super.key, required this.subject, required this.ink});

  /// The subject's name, as kSubjectIcons has it.
  final String subject;
  final Color ink;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.infinite, painter: _MarkPainter(subject, ink));
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.subject, this.ink);

  final String subject;
  final Color ink;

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
          ..strokeWidth = 2.7
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.subject != subject || old.ink != ink;
}
