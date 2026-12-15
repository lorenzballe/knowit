/// Which long course goes on from a mini-course (a ten-card theme,
/// lib/explore/blocks/core/paths_block.dart): the course that names the
/// theme, where there is one. A mini-course read through says "Continue
/// with the course"; a theme without a real course says nothing.
library;

import 'package:flutter/material.dart';

import '../data/genre_names.dart';
import '../data/topics.dart';
import '../explore/blocks/core/paths_block.dart' show CardPath;
import '../l10n/l10n.dart';
import '../theme.dart';
import 'cover.dart';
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
            color: course.color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: course.color.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              ShelfCover(
                spec: CoverSpec.of(
                  course,
                  eyebrow: context.l10n.subjectName(course.subject.key),
                ),
                width: 44,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.learnContinueCourse.toUpperCase(),
                      style: AppText.label(
                        size: 10.5,
                        weight: FontWeight.w700,
                        spacing: 1.1,
                        color: course.color,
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

/// What a mini-course's cover shows: its subject's colour and mark, its
/// theme, placed from its theme and level, so two of a subject differ.
CoverSpec miniCourseCover(BuildContext context, CardPath path) {
  final l = context.l10n;
  final TopicStyle style = kTopics[path.topicKey]!;
  return CoverSpec(
    color: style.color,
    seed: 'mini/${path.genre.id}/${path.part}',
    subject: style.name,
    title: l.themeOf(path.genre),
    eyebrow: l.subjectOf(style.name),
  );
}
