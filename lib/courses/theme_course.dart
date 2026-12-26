/// Which long course goes on from a mini-course (a ten-card theme,
/// theme, where there is one. A mini-course read through says "Continue
/// with the course"; a theme without a real course says nothing.
library;

import 'package:flutter/material.dart';

import 'lesson_stops.dart' show CourseObject;
import '../data/topics.dart' show legibleOn;
import '../l10n/l10n.dart';
import '../theme.dart';
import 'course_box.dart' show CourseMini;
import 'courses.dart';
import 'courses_screen.dart';

/// The course that goes on from theme [genreId] (a genre id), or null: the
/// first course that names it among its `themes` (tool/courses/src/), so a
/// course published later links its mini-course with no build.
Course? courseForTheme(String genreId) {
  for (final Course c in kCourses) {
    if (c.themes.contains(genreId)) return c;
  }
  return null;
}

/// "Continue with the course": a glass row with the course's cover, its
/// name and how long it is, opening it.
class ContinueWithCourse extends StatelessWidget {
  const ContinueWithCourse({super.key, required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final int lessons = course.lessons.length;
    return Semantics(
      button: true,
      child: GestureDetector(
        key: ValueKey('continue-course-${course.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => openCourse(context, course),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: course.color.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              CourseMini(
                color: course.color,
                seed: course.id,
                object: CourseObject(course: course),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.learnContinueCourse.toUpperCase(),
                      style: AppText.label(
                        size: 12,
                        weight: FontWeight.w700,
                        spacing: 1.1,
                        color: legibleOn(course.color, context.p.surface),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      course.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.display(size: 17, color: p.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.l10n.learnCourseDuration(lessons, course.minutes),
                      style: AppText.body(size: 12.5, color: p.inkMuted),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_rounded, color: p.inkMuted, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
