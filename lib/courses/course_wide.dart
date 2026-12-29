/// A course as it stands in a row or on the page of all of them: wide, the
/// picture of its own page behind its name. Two to a row they were covers a
/// hand could not tell from the books'; one to a row, each is a thing of its
/// own and its name has the room to be read.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../paths/path_steps.dart' show PathBars;
import '../remote/knobs.dart';
import '../theme.dart';
import '../widgets/fit_text.dart';
import 'course_box.dart';
import 'course_progress.dart';
import 'courses.dart';
import 'cover_print.dart';
import 'lesson_stops.dart' show CourseObject;

/// Whether courses stand wide (`courses.wide`); off, they are the covers
/// they were, two to a row on their page.
const RemoteFlag kCoursesWide = RemoteFlag('courses.wide', fallback: true);

/// How tall a wide course is, in hundredths of its width
/// (`courses.wideTall`).
const RemoteNumber kCourseWideTall = RemoteNumber(
  'courses.wideTall',
  fallback: 57,
  min: 44,
  max: 90,
);

/// How wide one stands in a row, in points (`courses.wideRow`): the next
/// one shows beside it.
const RemoteNumber kCourseWideRow = RemoteNumber(
  'courses.wideRow',
  fallback: 304,
  min: 220,
  max: 360,
);

/// How far down its picture is taken from, in hundredths of what is left
/// out (`courses.wideFrom`): 0 the top, 100 the foot.
const RemoteNumber kCourseWideFrom = RemoteNumber(
  'courses.wideFrom',
  fallback: 74,
  min: 0,
  max: 100,
);

class CourseWide extends StatelessWidget {
  const CourseWide({
    super.key,
    required this.course,
    required this.onTap,
    this.subject = true,
  });

  final Course course;
  final VoidCallback onTap;

  /// Whether it says its subject: not on that subject's own page.
  final bool subject;

  /// As tall as [width] asks, and as larger words need.
  static double heightFor(BuildContext context, double width) {
    final TextScaler t = MediaQuery.textScalerOf(context);
    final double title = width * _title;
    double words(double title, double small) =>
        title * 1.1 * 3 + small * 1.3 * 2;
    return width * kCourseWideTall.value / 100 +
        math.max(0, words(t.scale(title), t.scale(13.5)) - words(title, 13.5));
  }

  static const double _title = 0.075;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final List<Lesson> all = course.lessons;
    final int done = CourseProgress.instance.doneIn(all.map((x) => x.id));
    final String line = done == 0
        ? l.learnCourseDuration(all.length, course.minutes)
        : done == all.length
        ? l.areaStepDone
        : l.sjLessons(done, all.length);
    final String subject = l.subjectOf(course.subject.name);
    final String? ref = course.head ?? course.front;
    return Semantics(
      button: true,
      label: [course.title, subject, line].join('. '),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: LayoutBuilder(
            builder: (context, box) {
              final double pad = box.maxWidth * 0.058;
              final TextStyle small = AppText.body(
                size: 13.5,
                weight: FontWeight.w600,
                height: 1.3,
                color: const Color(0xE0FFFFFF),
              );
              return Stack(
                fit: StackFit.expand,
                children: [
                  if (ref != null)
                    ColoredBox(
                      color: Color.lerp(course.color, Colors.black, 0.35)!,
                      child: CoverPrint(
                        ref,
                        shape: course.head == null ? kFrontShape : kHeadShape,
                        alignment: Alignment(0, kCourseWideFrom.value / 50 - 1),
                      ),
                    )
                  else
                    CourseCloth(
                      color: course.color,
                      seed: course.id,
                      child: Align(
                        alignment: const Alignment(0.86, 0.5),
                        child: SizedBox.square(
                          dimension: box.maxHeight * 0.62,
                          child: CourseObject(course: course),
                        ),
                      ),
                    ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        stops: [0, 0.5, 0.86],
                        colors: [
                          Color(0x70000000),
                          Color(0x36000000),
                          Color(0x00000000),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(pad, pad - 3, pad, pad - 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (this.subject) ...[
                          Text(
                            subject,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: small,
                          ),
                          const SizedBox(height: 5),
                        ],
                        Expanded(
                          child: SizedBox(
                            width: box.maxWidth * 0.58,
                            child: FitText(
                              course.title,
                              maxLines: 3,
                              minSize: 16,
                              ellipsis: true,
                              wholeWords: true,
                              style: AppText.display(
                                size: box.maxWidth * _title,
                                weight: FontWeight.w600,
                                height: 1.1,
                                spacing: -0.7,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        Text(
                          line,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: small,
                        ),
                        if (done > 0 && done < all.length) ...[
                          const SizedBox(height: 9),
                          SizedBox(
                            width: box.maxWidth * 0.5,
                            child: PathBars(
                              shares: [
                                for (final Lesson x in all)
                                  CourseProgress.instance.isDone(x.id) ? 1 : 0,
                              ],
                              colour: Colors.white,
                              track: const Color(0x4DFFFFFF),
                              height: 3.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
