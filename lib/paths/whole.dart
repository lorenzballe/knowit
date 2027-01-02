/// The whole path of a subject, as the document has it (`remote/topics.json`,
/// tool/remote/parts/topics.py): its topics, each a piece of the world its
/// road goes through, the lessons of each, and the long landscape they stand
/// on.
///
/// A lesson is named here and written in the courses' document
/// (course_catalog.dart, `topics`). One that is not written yet opens all the
/// same while [kPathDrafts] says so, on its picture and its name.
///
/// Owner, 1 January 2027: one road for every subject, its foundations in the
/// most sensible order, and each of its topics "a piece of the world".
library;

import 'dart:math' as math;
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../courses/course_progress.dart';
import '../courses/courses.dart';
import '../data/topics.dart' show kThinkingWhite;
import '../remote/knobs.dart';
import '../remote/remote.dart';
import '../remote/remote_screens.dart' show remoteText;
import '../screens/mix_screen.dart' show MixSubject;

/// Whether a subject's path is its topics and their lessons (`path.topics`,
/// 1); at 0, the chapters of `remote/paths.json`, as before.
const RemoteNumber kPathTopics = RemoteNumber(
  'path.topics',
  fallback: 1,
  min: 0,
  max: 1,
);

/// The tests of the paths as they were: the chapters, whatever the document
/// says ([kPathTopics]); null, as it says.
@visibleForTesting
bool? pathTopicsForced;

bool get pathTopicsOn => pathTopicsForced ?? kPathTopics.value == 1;

/// Whether a lesson that is not written yet opens (`path.drafts`, 1), on its
/// picture and its name; at 0 it says it is coming.
const RemoteNumber kPathDrafts = RemoteNumber(
  'path.drafts',
  fallback: 1,
  min: 0,
  max: 1,
);

/// How many of a path's written lessons, from its first, the free plan has
/// whole (`path.freeLessons`); the others are Astute+'s.
const RemoteNumber kPathFreeLessons = RemoteNumber(
  'path.freeLessons',
  fallback: 1,
  min: 0,
  max: 60,
);

/// The colours of a topic's piece of the world: where it is lit, its middle,
/// its deep, its dark, and the glow its lessons are marked with.
typedef TopicLight = ({Color lit, Color mid, Color deep, Color dark, Color glow});

/// The long landscape of a path, on a grid [kWholeGrid] wide and [tall] high,
/// from the sun at its top to the first topic at its foot.
class PathWhole {
  const PathWhole({
    required this.tall,
    required this.pictures,
    required this.tones,
    required this.foot,
    required this.from,
    required this.left,
    required this.right,
  });

  final double tall;

  /// Its pieces from the top, [kWholePiece] of the grid each, the last what is
  /// left; and the colour each is told by until it comes.
  final List<String> pictures;
  final List<Color> tones;

  /// What the page goes on with under it.
  final Color foot;

  /// The road's two edges, every [kWholeEvery] of the grid from [from] down.
  final double from;
  final List<double> left;
  final List<double> right;

  /// The road's left edge at its furthest between [top] and [foot], and its
  /// right one; null where there is no road.
  double? leftOf(double top, double foot) => _edge(left, top, foot, math.min);
  double? rightOf(double top, double foot) => _edge(right, top, foot, math.max);

  double? _edge(
    List<double> edge,
    double top,
    double foot,
    double Function(double a, double b) furthest,
  ) {
    final int first = ((top - from) / kWholeEvery).floor();
    final int last = ((foot - from) / kWholeEvery).ceil();
    double? out;
    for (int i = math.max(0, first); i <= last && i < edge.length; i++) {
      out = out == null ? edge[i] : furthest(out, edge[i]);
    }
    return out;
  }

  static PathWhole? read(Object? raw) {
    if (raw is! Map) return null;
    final Object? tall = raw['tall'], from = raw['from'];
    final List<String> pictures = [
      if (raw['pictures'] case final List<Object?> all)
        for (final Object? p in all)
          if (p is String && _piece.hasMatch(p)) p,
    ];
    final List<Color> tones = [
      if (raw['tones'] case final List<Object?> all)
        for (final Object? c in all) ?_colour(c),
    ];
    final Color? foot = _colour(raw['foot']);
    List<double> edge(Object? said) => [
      if (said is List)
        for (final Object? v in said)
          if (v is num) v.toDouble(),
    ];
    final List<double> left = edge(raw['left']), right = edge(raw['right']);
    if (tall is! num ||
        from is! num ||
        foot == null ||
        pictures.length != (tall / kWholePiece).ceil() ||
        tones.length != pictures.length ||
        left.length != right.length ||
        left.length < 10) {
      return null;
    }
    return PathWhole(
      tall: tall.toDouble(),
      pictures: pictures,
      tones: tones,
      foot: foot,
      from: from.toDouble(),
      left: left,
      right: right,
    );
  }
}

/// How wide the landscapes' grid is, how tall a piece of one, and how far
/// apart the road's edges are said (tool/paths/whole.py).
const double kWholeGrid = 800;
const double kWholePiece = 1000;
const double kWholeEvery = 40;

final RegExp _piece = RegExp(r'^paths/whole/[a-z_]+-[0-9]+-[0-9a-f]{8}\.webp$');
final RegExp _hex = RegExp(r'^#[0-9a-fA-F]{6}$');

Color? _colour(Object? raw) => raw is String && _hex.hasMatch(raw)
    ? Color(0xFF000000 | int.parse(raw.substring(1), radix: 16))
    : null;

/// A lesson as a topic names it.
typedef TopicLesson = ({String id, Object title, int minutes, String? art});

/// A topic: a handful of lessons on one thing, and where it is on the road.
class PathTopic {
  PathTopic({
    required this.subject,
    required this.id,
    required this.title,
    required this.x,
    required this.y,
    required this.light,
    required this.lessons,
    required this.whole,
    required this.free,
  });

  /// The subject's own key.
  final String subject;
  final String id;

  /// Its name, by language.
  final Object title;

  /// Where its stop is, on the landscape's grid.
  final double x, y;
  final TopicLight light;
  final List<TopicLesson> lessons;
  final PathWhole whole;

  /// How many of its lessons, from its first, everybody has.
  final int free;

  /// Its name among the courses, and a lesson's among those the reader has
  /// done: a title can be the same in two subjects.
  late final String key = '${subject.replaceAll('_', '-')}-$id';
  String lessonKey(int at) => '$key-${lessons[at].id}';

  /// What is written down when lesson [at] is read: one gone through before
  /// it had its words is to be read once it has them.
  String readKey(int at) =>
      written(at) == null ? '${lessonKey(at)}~' : lessonKey(at);

  bool isDone(int at) => CourseProgress.instance.isDone(readKey(at));

  /// The words of lesson [at], where it has been written.
  Lesson? written(int at) => CourseCatalog.doc.topics[key]?[lessons[at].id];

  /// Whether lesson [at] has anything to open on.
  bool opens(int at) => written(at) != null || kPathDrafts.value == 1;

  int minutesOf(int at) => written(at)?.minutes ?? lessons[at].minutes;

  String titleOf(int at, String language) =>
      remoteText(lessons[at].title, language, max: 120) ?? '';

  /// It, as a course the lessons' page reads, its names in [language].
  Course courseIn(String language) => Course(
    id: key,
    subject: _subjectOf(subject),
    title: remoteText(title, language, max: 120) ?? '',
    line: '',
    topic: this,
    parts: [
      CoursePart('', [
        for (int i = 0; i < lessons.length; i++)
          switch (written(i)) {
            final Lesson w => w.named(
              lessonKey(i),
              titleOf(i, language),
              art: w.art ?? lessons[i].art,
            ),
            null => Lesson(
              id: lessonKey(i),
              title: titleOf(i, language),
              kind: LessonKind.read,
              minutes: lessons[i].minutes,
              paragraphs: const [],
              art: lessons[i].art,
            ),
          },
      ]),
    ],
  );
}

MixSubject _subjectOf(String key) =>
    mixSubjectOf(key) ??
    // The one nobody chooses, and the wheel has no place for.
    MixSubject(key, 'Thinking', kThinkingWhite);

/// What the document says of [subject]'s whole path: its landscape and its
/// topics, the first first; null where it has none this build can walk.
({PathWhole whole, List<PathTopic> topics})? wholeIn(
  RemoteConfig config,
  String subject,
) {
  final Object? all = config.part('topics')['subjects'];
  final Object? raw = all is Map ? all[subject] : null;
  if (raw is! Map || raw['topics'] is! List) return null;
  final PathWhole? whole = PathWhole.read(raw['whole']);
  if (whole == null) return null;
  final List<PathTopic> topics = [];
  int free = kPathFreeLessons.value;
  for (final Object? t in raw['topics'] as List) {
    if (t is! Map) continue;
    final Object? id = t['id'], title = t['title'], at = t['at'];
    final TopicLight? light = _light(t['light']);
    final List<TopicLesson> lessons = [
      if (t['lessons'] case final List<Object?> said)
        for (final Object? l in said)
          if (l is Map && l['id'] is String && l['title'] is Map)
            (
              id: l['id'] as String,
              title: l['title'] as Object,
              minutes: l['minutes'] is int ? l['minutes'] as int : 6,
              art: l['art'] is String ? l['art'] as String : null,
            ),
    ];
    if (id is! String || title is! Map || light == null || lessons.isEmpty) {
      continue;
    }
    if (at is! List || at.length != 2 || at[0] is! num || at[1] is! num) {
      continue;
    }
    topics.add(
      PathTopic(
        subject: subject,
        id: id,
        title: title,
        x: (at[0] as num).toDouble(),
        y: (at[1] as num).toDouble(),
        light: light,
        lessons: lessons,
        whole: whole,
        free: math.min(free, lessons.length),
      ),
    );
    free = math.max(0, free - lessons.length);
  }
  return topics.length < 2 ? null : (whole: whole, topics: topics);
}

TopicLight? _light(Object? raw) {
  if (raw is! Map) return null;
  final Color? lit = _colour(raw['lit']), mid = _colour(raw['mid']);
  final Color? deep = _colour(raw['deep']), dark = _colour(raw['dark']);
  final Color? glow = _colour(raw['glow']);
  return lit == null ||
          mid == null ||
          deep == null ||
          dark == null ||
          glow == null
      ? null
      : (lit: lit, mid: mid, deep: deep, dark: dark, glow: glow);
}
