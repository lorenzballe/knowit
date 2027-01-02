/// The courses the phone holds, and how they are kept current without a
/// release.
///
/// They travel the remote document's road (lib/remote/remote.dart). The
/// sources are one JSON file a course in the repository (tool/courses/src/,
/// docs/COURSES.md); `tool/courses/bundle.py` checks them and bundles them
/// into one document, written from the same bytes twice for the app: built
/// in as `lib/data/embedded_courses.dart`, so a phone that has never been
/// online has the courses the build shipped with, and published with the
/// site as `courses/courses.json`, beside a small `courses/version.json`
/// naming it by its hash. A phone asks the note first, at a launch and at
/// most every half minute on coming back, and downloads the document only
/// when the note names one it does not hold; the document is kept in a file
/// (it can be large) and taken up at the next start before anything reads
/// it, and the moment it arrives: [revision] moves, and whatever lists
/// courses redraws.
///
/// A course this build cannot read whole (a subject it does not have, a
/// lesson with no words) is left out, alone; a course with no lesson left is
/// never shown.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Color;
import 'package:http/http.dart' as http;

import '../analytics.dart';
import '../data/card_page_store.dart';
import '../data/embedded_courses.dart';
import 'courses.dart';

/// Where the newest courses are published, beside the bank and the remote
/// document, behind the site's CDN.
const String kCoursesUrl = 'https://astutetheapp.com/courses/courses.json';

/// The published document's hash and nothing else, asked first.
const String kCoursesVersionUrl =
    'https://astutetheapp.com/courses/version.json';

/// The document's layout this build reads. A later one is left for the
/// builds that read it.
const int kCoursesSchema = 1;

/// What a fetch returns: the body on 200, null on anything else.
typedef CoursesFetcher = Future<String?> Function(String url);

/// One document of courses: the courses this build can read, and the hash
/// that names it.
@immutable
class CoursesDoc {
  const CoursesDoc({
    required this.hash,
    required this.courses,
    this.topics = const {},
  });

  final String hash;
  final List<Course> courses;

  /// The lessons of the paths that are written, by their topic's key and by
  /// the lesson's id (lib/paths/whole.dart). They are in a list of their own,
  /// which the builds before the topics pass over.
  final Map<String, Map<String, Lesson>> topics;

  /// No course at all.
  static const CoursesDoc none = CoursesDoc(hash: '', courses: []);

  /// Reads a document. Throws [FormatException] on one that is not a
  /// document of courses this build reads; a course inside it that cannot
  /// be read is left out, alone.
  factory CoursesDoc.parse(String text) {
    final Object? doc = jsonDecode(text);
    if (doc is! Map<String, Object?>) {
      throw const FormatException('a document of courses is an object');
    }
    final Object? hash = doc['hash'];
    final Object? schema = doc['schema'];
    final Object? list = doc['courses'];
    if (hash is! String || hash.isEmpty) {
      throw const FormatException('a document of courses has a hash');
    }
    if (schema is! int || schema > kCoursesSchema) {
      throw FormatException('schema $schema is not one this build reads');
    }
    if (list is! List) {
      throw const FormatException('a document of courses has courses');
    }
    final Set<String> ids = {};
    final List<Course> courses = [];
    for (final Object? raw in list) {
      final Course? c = courseFromJson(raw);
      if (c == null || !ids.add(c.id)) continue;
      courses.add(c);
    }
    return CoursesDoc(
      hash: hash,
      courses: List.unmodifiable(courses),
      topics: {
        if (doc['topics'] case final List<Object?> all)
          for (final Object? t in all)
            if (t is Map && t['id'] is String && t['lessons'] is List)
              t['id'] as String: {
                for (final Object? raw in t['lessons'] as List)
                  if (lessonFromJson(raw) case final Lesson l) l.id: l,
              },
      },
    );
  }
}

String? _text(Object? v) => v is String && v.trim().isNotEmpty ? v : null;

/// One course as the bundler publishes it, or null when it cannot be shown:
/// no id, a subject the app does not have, or not one lesson with words.
Course? courseFromJson(Object? raw) {
  if (raw is! Map) return null;
  final String? id = _text(raw['id']);
  final String? title = _text(raw['title']);
  final Object? subjectKey = raw['subject'];
  final subject = subjectKey is String ? mixSubjectOf(subjectKey) : null;
  if (id == null || title == null || subject == null) return null;
  final List<CoursePart> parts = [];
  final Object? rawParts = raw['parts'];
  if (rawParts is List) {
    for (final Object? p in rawParts) {
      if (p is! Map) continue;
      final List<Lesson> lessons = [];
      final Object? rawLessons = p['lessons'];
      if (rawLessons is List) {
        for (final Object? l in rawLessons) {
          final Lesson? lesson = lessonFromJson(l);
          if (lesson != null) lessons.add(lesson);
        }
      }
      if (lessons.isEmpty) continue;
      parts.add(
        CoursePart(_text(p['title']) ?? '', List.unmodifiable(lessons)),
      );
    }
  }
  if (parts.isEmpty) return null;
  final Object? themes = raw['themes'];
  return Course(
    id: id,
    subject: subject,
    title: title,
    line: _text(raw['line']) ?? '',
    parts: List.unmodifiable(parts),
    themes: themes is List
        ? List.unmodifiable(themes.whereType<String>())
        : const [],
    end: _text(raw['end']),
    front: _text(raw['front']),
    head: _text(raw['head']),
    cover: _text(raw['cover']),
    flat: raw['flat'] == true,
    colour: _colour(raw['color']),
  );
}

/// `#RRGGBB`, or null.
Color? _colour(Object? v) {
  if (v is! String || !RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(v)) return null;
  return Color(0xFF000000 | int.parse(v.substring(1), radix: 16));
}

/// What stands between a lesson's paragraphs, or null for a kind this build
/// does not know, or one that cannot be drawn: passed over, alone.
LessonStop? _stopFromJson(Object? raw) {
  if (raw is! Map) return null;
  final Object? after = raw['after'];
  if (after is! int) return null;
  final String? line = _text(raw['line']);
  switch (raw['kind']) {
    case 'ask':
      return _askFromJson(raw);
    case 'guess':
      final String? question = _text(raw['q']);
      final String? why = _text(raw['why']);
      final Object? min = raw['min'], max = raw['max'];
      final Object? answer = raw['answer'], step = raw['step'] ?? 1;
      if (question == null || why == null) return null;
      if (min is! int || max is! int || answer is! int || step is! int) {
        return null;
      }
      if (min >= max || answer < min || answer > max || step < 1) return null;
      return LessonGuess(
        after: after,
        question: question,
        min: min,
        max: max,
        step: step,
        answer: answer,
        unit: _text(raw['unit']) ?? '{n}',
        why: why,
      );
    case 'art':
      final String? art = _text(raw['art']);
      if (art == null) return null;
      final Object? shape = raw['shape'];
      return LessonDrawing(
        after: after,
        art: art,
        shape: shape is num && shape >= 0.4 && shape <= 4
            ? shape.toDouble()
            : 1,
        line: line,
      );
    case 'figure':
      final String? big = _text(raw['big']);
      if (big == null || line == null) return null;
      return LessonFigure(after: after, big: big, line: line);
    case 'quote':
      final String? text = _text(raw['text']);
      if (text == null) return null;
      return LessonQuote(after: after, text: text, by: _text(raw['by']));
    case 'card':
      final String? card = _text(raw['card']);
      return card == null ? null : LessonCard(after: after, card: card);
  }
  return null;
}

/// A lesson's question, or null when it cannot be asked.
LessonAsk? _askFromJson(Object? raw) {
  if (raw is! Map) return null;
  final String? question = _text(raw['q']);
  final String? why = _text(raw['why']);
  final Object? after = raw['after'];
  final Object? answer = raw['answer'];
  final Object? said = raw['options'];
  final List<String> options = said is List
      ? said.whereType<String>().toList()
      : const [];
  if (question == null || why == null || after is! int || answer is! int) {
    return null;
  }
  if (options.length < 2 || answer < 0 || answer >= options.length) return null;
  return LessonAsk(
    after: after,
    question: question,
    options: List.unmodifiable(options),
    answer: answer,
    why: why,
  );
}

/// One lesson, or null when it has no id, no title or no words.
Lesson? lessonFromJson(Object? raw) {
  if (raw is! Map) return null;
  final String? id = _text(raw['id']);
  final String? title = _text(raw['title']);
  final Object? rawParas = raw['paragraphs'];
  final List<String> paragraphs = rawParas is List
      ? [
          for (final Object? p in rawParas)
            if (_text(p) != null) p as String,
        ]
      : const [];
  if (id == null || title == null || paragraphs.isEmpty) return null;
  final LessonKind kind = switch (raw['kind']) {
    'listen' => LessonKind.listen,
    'watch' => LessonKind.watch,
    _ => LessonKind.read,
  };
  final Object? minutes = raw['minutes'];
  final Object? rawSources = raw['sources'];
  final Object? heads = raw['heads'];
  final LessonAsk? ask = _askFromJson(raw['ask']);
  final Object? stops = raw['stops'];
  return Lesson(
    heads: heads is Map
        ? {
            for (final MapEntry<Object?, Object?> h in heads.entries)
              if (int.tryParse('${h.key}') != null && _text(h.value) != null)
                int.parse('${h.key}'): h.value as String,
          }
        : const {},
    ask: ask,
    stops: List.unmodifiable([
      ?ask,
      if (stops is List)
        for (final Object? s in stops) ?_stopFromJson(s),
    ]),
    rule: _text(raw['rule']),
    art: _text(raw['art']),
    hook: _text(raw['hook']),
    id: id,
    title: title,
    kind: kind,
    minutes: minutes is int && minutes > 0 ? minutes : 3,
    paragraphs: List.unmodifiable(paragraphs),
    sources: rawSources is List
        ? List.unmodifiable([
            for (final Object? s in rawSources)
              if (s is Map && _text(s['title']) != null)
                LessonSource(s['title'] as String, _text(s['url'])),
          ])
        : const [],
  );
}

/// The courses in use, and how they are kept current.
class CourseCatalog {
  const CourseCatalog._();

  /// Where the document downloaded is kept between runs.
  static const String _kStored = 'courses.json';

  /// The courses the app shipped with, read once: what a phone that was
  /// never online has.
  static final CoursesDoc embedded = _embedded();

  static CoursesDoc _embedded() {
    try {
      return CoursesDoc.parse(kEmbeddedCourses);
    } on FormatException {
      return CoursesDoc.none;
    }
  }

  /// The courses a test starts from in place of [embedded]: never the ones
  /// the build happens to ship with, which change without a release. Null
  /// in the app.
  @visibleForTesting
  static CoursesDoc? baseline;

  static CoursesDoc? _current;

  /// The document in use.
  static CoursesDoc get doc => _current ??= baseline ?? embedded;

  /// Every course in use.
  static List<Course> get courses => doc.courses;

  /// Moves on whenever other courses are taken up.
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  /// Where the downloaded document is kept. Tests replace it.
  static PageStore store = courseStoreOnThisPhone();

  /// How a document is fetched. Tests replace it; the default goes over
  /// HTTP.
  static CoursesFetcher fetch = _fetchOverHttp;

  /// Makes [doc] the document in use, and says so when it is another.
  static void adopt(CoursesDoc doc) {
    final bool changed = doc.hash != CourseCatalog.doc.hash;
    _current = doc;
    if (changed) revision.value += 1;
  }

  /// Back to the courses the test started from. Tests only.
  @visibleForTesting
  static void reset() {
    _current = baseline ?? embedded;
    _lastAsked = null;
    _asking = null;
    fetch = (url) async => null;
    store = MemoryPageStore();
  }

  /// Takes up the document the last run downloaded, when there is one and
  /// this build reads it. Never throws.
  static Future<void> restore() async {
    try {
      final String? kept = await store.read(_kStored);
      if (kept == null) return;
      adopt(CoursesDoc.parse(kept));
    } catch (error) {
      debugPrint('Astute: the courses kept were not read: $error');
    }
  }

  /// The least time between two asks.
  static const Duration kAskEvery = Duration(seconds: 30);

  static DateTime? _lastAsked;
  static Future<bool>? _asking;

  /// Asks for the newest courses (the note first) and, when they are
  /// another document, keeps them and takes them up. Returns whether it
  /// did. Never throws.
  static Future<bool> refresh({bool force = false}) {
    final DateTime? last = _lastAsked;
    if (!force && last != null && DateTime.now().difference(last) < kAskEvery) {
      return Future<bool>.value(false);
    }
    return _asking ??= _refresh().whenComplete(() {
      _asking = null;
      _lastAsked = DateTime.now();
    });
  }

  static Future<bool> _refresh() async {
    try {
      String? latest;
      try {
        final String? note = await fetch(kCoursesVersionUrl);
        final Object? parsed = note == null ? null : jsonDecode(note);
        if (parsed is Map && parsed['hash'] is String) {
          latest = parsed['hash'] as String;
        }
      } catch (_) {}
      if (latest != null && latest == doc.hash) return false;
      final String? body = await fetch(kCoursesUrl);
      if (body == null) return false;
      final CoursesDoc got = CoursesDoc.parse(body);
      // A document whose hash is not the one the note named is a cache on
      // the way not yet caught up: taken next time.
      if (got.hash == doc.hash || (latest != null && got.hash != latest)) {
        return false;
      }
      await store.write(_kStored, body);
      adopt(got);
      Analytics.capture('courses refreshed', {
        'hash': got.hash,
        'courses': got.courses.length,
      });
      return true;
    } catch (error) {
      debugPrint('Astute: the courses did not refresh: $error');
      return false;
    }
  }

  static Future<String?> _fetchOverHttp(String url) async {
    final http.Response response = await http
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) return null;
    return utf8.decode(response.bodyBytes);
  }
}
