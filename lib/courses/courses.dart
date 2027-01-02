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

import '../paths/whole.dart' show PathTopic;
import '../screens/mix_screen.dart' show MixSubject, kMixSubjects;
import 'course_catalog.dart';
import 'course_progress.dart';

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

/// Something that stands between a lesson's paragraphs
/// (lib/courses/lesson_stops.dart draws them).
@immutable
sealed class LessonStop {
  const LessonStop(this.after);

  /// How many paragraphs stand before it.
  final int after;
}

/// A question, two to four answers and why.
class LessonAsk extends LessonStop {
  const LessonAsk({
    required int after,
    required this.question,
    required this.options,
    required this.answer,
    required this.why,
  }) : super(after);

  final String question;
  final List<String> options;

  /// The right one, from 0.
  final int answer;
  final String why;
}

/// A whole number to guess on a line from [min] to [max].
class LessonGuess extends LessonStop {
  const LessonGuess({
    required int after,
    required this.question,
    required this.min,
    required this.max,
    required this.step,
    required this.answer,
    required this.unit,
    required this.why,
  }) : super(after);

  final String question;
  final int min, max, step, answer;

  /// How the number is written, `{n}` standing for it: `€{n}`, `{n}%`.
  final String unit;
  final String why;
}

/// A drawing or a picture, with a line under it where it needs one.
class LessonDrawing extends LessonStop {
  const LessonDrawing({
    required int after,
    required this.art,
    required this.shape,
    this.line,
  }) : super(after);

  /// As [Lesson.art].
  final String art;

  /// Its width to its height.
  final double shape;
  final String? line;
}

/// A figure as large as the page, and what it is.
class LessonFigure extends LessonStop {
  const LessonFigure({
    required int after,
    required this.big,
    required this.line,
  }) : super(after);

  final String big, line;
}

/// Somebody's own words.
class LessonQuote extends LessonStop {
  const LessonQuote({required int after, required this.text, this.by})
    : super(after);

  final String text;
  final String? by;
}

/// A card of the app, by its id.
class LessonCard extends LessonStop {
  const LessonCard({required int after, required this.card}) : super(after);

  final String card;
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
    this.stops = const [],
    this.rule,
    this.art,
    this.hook,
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

  /// Everything between its paragraphs, [ask] first, each after as many as
  /// it says.
  final List<LessonStop> stops;

  /// What it leaves, in a line.
  final String? rule;

  /// Its scene: an SVG as text, or the path of a picture published with the
  /// cards.
  final String? art;

  /// The line that makes a reader want it, under its name at the foot of
  /// the lesson before.
  final String? hook;

  /// Whether it only asks about the lessons before it: nothing to hear.
  bool get check =>
      paragraphs.length < 2 && stops.whereType<LessonAsk>().length > 1;

  /// Whether it has its words: a topic of a path names its lessons before
  /// they are written (lib/paths/whole.dart).
  bool get isWritten => paragraphs.isNotEmpty;

  /// Everything the voice reads.
  String get script => [title, ...paragraphs].join('\n\n');

  /// The same words under another [id] and [title].
  Lesson named(String id, String title, {String? art}) => Lesson(
    id: id,
    title: title,
    kind: kind,
    minutes: minutes,
    paragraphs: paragraphs,
    sources: sources,
    heads: heads,
    ask: ask,
    stops: stops,
    rule: rule,
    art: art ?? this.art,
    hook: hook,
  );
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
    this.front,
    this.head,
    this.cover,
    this.flat = false,
    this.colour,
    this.topic,
  });

  /// The topic of a path it is the lessons of; null, a course of its own, on
  /// the courses' shelves.
  final PathTopic? topic;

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

  /// The picture its cover is printed with, the whole of it
  /// (lib/courses/cover_print.dart); null, a cover drawn by the app, with
  /// [cover] on it.
  final String? front;

  /// The picture at the top of its own page; null, [front].
  final String? head;

  /// The drawing on a cover the app draws, as [Lesson.art]; null, its
  /// subject's mark.
  final String? cover;

  /// A cover of its one colour, flat, as a poster; else the cloth, with its
  /// lights and its pattern.
  final bool flat;

  /// Its own colour; null, its subject's.
  final Color? colour;

  List<Lesson> get lessons => [for (final p in parts) ...p.lessons];
  int get minutes => lessons.fold(0, (s, l) => s + l.minutes);
  Color get color => colour ?? subject.color;
}

/// Every course, subject by subject, in the subjects' own order: the
/// newest the phone holds (CourseCatalog). Empty until one is published.
List<Course> get kCourses => CourseCatalog.courses;

/// The course [id], or null.
Course? courseById(String id) {
  for (final Course c in kCourses) {
    if (c.id == id) return c;
  }
  return null;
}

/// The courses of subject [key].
List<Course> coursesOf(String key) => [
  for (final c in kCourses)
    if (c.subject.key == key) c,
];

/// The courses a shelf of every subject shows: one of each subject, then a
/// second of each, so two of a subject stand apart while there are others;
/// the subjects of [mine] first. As [turn] moves on another subject leads,
/// and a subject with many leads with another of them, so in time each has
/// its place. [most] at the most; null, every one there is.
List<Course> shelfCourses({
  int? most = 20,
  Set<String> mine = const {},
  int turn = 0,
}) {
  final Map<String, List<Course>> by = {};
  for (final Course c in kCourses) {
    (by[c.subject.key] ??= []).add(c);
  }
  List<List<Course>> turned(bool own) {
    final List<List<Course>> all = [
      for (final MapEntry<String, List<Course>> s in by.entries)
        if (mine.contains(s.key) == own) s.value,
    ];
    final int at = all.isEmpty ? 0 : turn % all.length;
    return [...all.skip(at), ...all.take(at)];
  }

  final List<List<Course>> subjects = [...turned(true), ...turned(false)];
  final int longest = subjects.fold(0, (n, s) => s.length > n ? s.length : n);
  final List<Course> out = [
    for (int i = 0; i < longest; i++)
      for (final List<Course> own in subjects)
        if (i < own.length) own[(i + turn) % own.length],
  ];
  return most == null ? out : out.take(most).toList();
}

/// What to go on to in [course]'s subject, once it is finished: the next of
/// its courses the reader has not finished, those after it first; null when
/// there is none.
Course? courseAfter(Course course) {
  final List<Course> own = coursesOf(course.subject.key);
  final int at = own.indexWhere((c) => c.id == course.id);
  for (int i = 1; i < own.length; i++) {
    final Course c = own[(at + i) % own.length];
    final int done = CourseProgress.instance.doneIn(c.lessons.map((l) => l.id));
    if (c.id != course.id && done < c.lessons.length) return c;
  }
  return null;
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
