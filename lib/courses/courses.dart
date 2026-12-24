/// Courses: long paths on the main themes of each subject, lesson by lesson,
/// each lesson read, heard or watched, in parts.
///
/// No course is written here. Each is a JSON file in the repository
/// (`tool/courses/src/<id>.json`, docs/COURSES.md), bundled by
/// tool/courses/bundle.py and published with the site: the phone holds the
/// newest the site has (CourseCatalog, course_catalog.dart), and a course
/// written after a build reaches it without one. The voice reads a lesson
/// from the server's own copy of the same document (functions/src/voice.ts).
///
/// A course with no lesson is never shown, and with no course at all every
/// way in to the courses keeps out of sight: the mini-courses and the books
/// stand on their own.
library;

import 'package:flutter/material.dart';

import '../screens/mix_screen.dart' show MixSubject, kMixSubjects;
import 'course_catalog.dart';

export 'course_catalog.dart' show CourseCatalog, CoursesDoc;

/// How a lesson is taken.
enum LessonKind { read, listen, watch }

/// Where what a lesson says can be checked: a title, and a link when
/// there is one.
@immutable
class LessonSource {
  const LessonSource(this.title, [this.url]);
  final String title;
  final String? url;
}

/// The question a lesson asks half way.
@immutable
class LessonAsk {
  const LessonAsk({
    required this.after,
    required this.question,
    required this.options,
    required this.answer,
    required this.why,
  });

  /// How many paragraphs stand before it.
  final int after;
  final String question;
  final List<String> options;

  /// The right one, from 0.
  final int answer;
  final String why;
}

/// One lesson.
@immutable
class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.kind,
    required this.minutes,
    required this.paragraphs,
    this.sources = const [],
    this.heads = const {},
    this.ask,
    this.rule,
    this.art,
  });

  final String id;
  final String title;
  final LessonKind kind;
  final int minutes;
  final List<String> paragraphs;
  final List<LessonSource> sources;

  /// The headings, by the paragraph each stands over, from 0. Not read
  /// aloud.
  final Map<int, String> heads;
  final LessonAsk? ask;

  /// What it leaves, in a line.
  final String? rule;

  /// Its scene, an SVG.
  final String? art;

  /// Everything the voice reads.
  String get script => [title, ...paragraphs].join('\n\n');
}

/// One part of a course: a handful of lessons under a name.
@immutable
class CoursePart {
  const CoursePart(this.title, this.lessons);
  final String title;
  final List<Lesson> lessons;
}

/// One course.
@immutable
class Course {
  const Course({
    required this.id,
    required this.subject,
    required this.title,
    required this.line,
    required this.parts,
    this.themes = const [],
    this.end,
  });

  final String id;
  final MixSubject subject;
  final String title;
  final String line;
  final List<CoursePart> parts;

  /// The mini-courses' themes (genre ids) this course goes on from: a
  /// mini-course on one of them ends on "Continue with the course".
  final List<String> themes;

  /// What the reader can do once it is read.
  final String? end;

  List<Lesson> get lessons => [for (final p in parts) ...p.lessons];
  int get minutes => lessons.fold(0, (s, l) => s + l.minutes);
  Color get color => subject.color;
}

/// Every course, subject by subject, in the subjects' own order: the
/// newest the phone holds (CourseCatalog). Empty until one is published.
List<Course> get kCourses => CourseCatalog.courses;

/// The courses of subject [key].
List<Course> coursesOf(String key) => [
  for (final c in kCourses)
    if (c.subject.key == key) c,
];

/// The courses a shelf of every subject shows: the first of each subject,
/// in the subjects' order, then the others, [most] at the most.
List<Course> shelfCourses({int most = 20}) {
  final Set<String> seen = {};
  final List<Course> first = [], later = [];
  for (final Course c in kCourses) {
    (seen.add(c.subject.key) ? first : later).add(c);
  }
  return [...first, ...later].take(most).toList();
}

/// Whether there is any course at all: with none, no way in to the courses
/// is shown.
bool get hasCourses => kCourses.isNotEmpty;

/// [subject]'s [MixSubject], or null for one the app does not have.
MixSubject? mixSubjectOf(String subject) {
  for (final MixSubject s in kMixSubjects) {
    if (s.key == subject) return s;
  }
  return null;
}
