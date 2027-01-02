/// What a page of ours can ask the app for (`Astute.get` and `Astute.say`,
/// docs/cards/kit/astute-bridge.js), so that a whole screen can be made on the
/// server and still be about this reader:
///
///   get('cards', {of, subject, count, from})
///       cards: `of` is `saved`, `liked`, `read` (the newest first), `today`
///       (the day's), `back` (due again) or `new` (not read yet, the best
///       first), of one `subject` or of all. Each is `{id, subject, colour,
///       onColour, question, answer, read, saved, liked, right}`, the answer
///       only of one they have read and `right` only of one they answered.
///   get('subjects')
///       the subjects in the app's order: `{id, name, colour, onColour, mark,
///       mine, read}`, the mark as a path on a grid of 24.
///   get('books', {of, subject, count, from})
///       `of` is `week` (the free ones), `mine` (kept for later), `begun`,
///       `done` or all: `{id, title, author, year, subject, colour, onColour,
///       ideas, read, minutes, part, parts, done, mine, free}`.
///   get('courses', {of, subject})
///       `of` is `begun`, `done` or all: `{id, title, line, subject, colour,
///       onColour, minutes, lessons: [{id, title, minutes, done}], done}`.
///   get('paths', {of})
///       `of` is `subjects`, `skills`, `begun` or all: `{id, name, line,
///       colour, onColour, steps, done, next, chapters: [{id, title, colour,
///       steps: [{id, title, kind, done, waits, locked}], done}]}`.
///   get('people')
///       what founders read: `{id, name, role, books: [their ids]}`.
///   get('record')
///       the reader's own numbers: `{score, week, days: [the score at the end
///       of each of the last days], streak, best, finished: ['2026-12-29'],
///       read, saved, liked, answered, right, held, skills: [{id, name, score,
///       week, mine}]}`.
///   get('picture', {book | course | path | person | card: id})
///       its picture, as an address an <img> can have; null where it has none.
///       A course's `head: true` is the one of its own page, a card's
///       `side: 'back'` the card once answered.
///   say(id, answer), get('others', {id})
///       what everybody else said to one of the page's own questions
///       (`asks`, remote/pages/<id>/page.json), after counting this reader
///       once: `{n, at: [how many at each answer], enough}`.
///
/// `Astute.go(what, id)` opens any of them (remote_action.dart). Nothing here
/// says who the reader is, and nothing leaves the phone but the count of an
/// answer.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AssetImage, Color, ImageProvider;

import '../courses/cover_print.dart' show coursePicture;
import '../courses/course_progress.dart' show CourseProgress;
import '../courses/courses.dart';
import '../data/book_summaries.dart' show SummaryPlace;
import '../data/books.dart';
import '../data/founders.dart';
import '../data/genre_names.dart' show languageOf;
import '../data/pill_bank.dart';
import '../data/skill_scores.dart';
import '../data/skills.dart';
import '../data/subject_icons.dart';
import '../data/topics.dart';
import '../explore/blocks/core/books_block.dart'
    show bookCoverImage, bookRead, freeThisWeek;
import '../explore/blocks/core/founders_block.dart'
    show FounderShelf, FounderWords, foundersOf;
import '../l10n/app_localizations.dart';
import '../l10n/l10n.dart';
import '../models/book_summary.dart' show SummaryRef;
import '../models/pill.dart';
import '../paths/path_steps.dart' show chapterTitleIn, shadeOf, stepTitleIn;
import '../paths/paths.dart';
import '../state/app_state.dart';
import '../sync/daily_says.dart';
import '../widgets/skill_score.dart' show scoreBookOf;
import '../widgets/web/cached_thumb.dart';
import '../widgets/web/card_thumb.dart';
import '../widgets/web/page_messages.dart';
import 'remote_books.dart';
import 'remote_pages.dart';

/// The most things one question is answered with.
const int kPageCards = 60;

/// Answers [ask], from [page] where it is one of the document's.
Future<void> answerPage(
  AppState app,
  AppLocalizations l10n,
  PageAsks ask, {
  RemotePage? page,
}) async {
  final Object? value;
  try {
    value = switch (ask.what) {
      'cards' => _cards(app, ask.of),
      'subjects' => _subjects(app, l10n),
      'books' => _books(app, ask.of),
      'courses' => _courses(ask.of),
      'paths' => _paths(app, l10n, ask.of),
      'people' => _people(app, l10n),
      'record' => _record(app, l10n),
      'picture' => await _picture(ask.of),
      'others' when page != null => await _others(app, page, ask.of),
      _ => null,
    };
  } catch (_) {
    ask.reply?.call(null);
    return;
  }
  ask.reply?.call(value);
}

String _hex(Color c) =>
    '#${(c.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0')}';

/// A subject's key, and its colour with the ink that goes on it.
Map<String, Object?> _look(String? key) => switch (kTopics[key]) {
  final TopicStyle style => {
    'subject': key,
    'colour': _hex(style.color),
    'onColour': _hex(style.ink),
  },
  null => const {},
};

/// [all] as much as was asked for: `count` of them, 20 unless it says, from
/// the `from`th on.
Iterable<T> _page<T>(Iterable<T> all, Map<Object?, Object?> of, [int? many]) {
  int whole(Object? n, int none) => n is num && n.isFinite ? n.round() : none;
  return all
      .skip(whole(of['from'], 0).clamp(0, 100000))
      .take(whole(of['count'], many ?? 20).clamp(1, kPageCards));
}

List<Map<String, Object?>> _cards(AppState app, Map<Object?, Object?> of) {
  final Object? subject = of['subject'];
  Iterable<Pill> named(Iterable<String> ids) => ids.map(PillBank.byId).nonNulls;
  Iterable<Pill> all = switch (of['of']) {
    'saved' => named(app.savedIds),
    'liked' => named(app.likedIds),
    'today' => app.todaysDeck,
    'back' => app.dueReviews,
    'new' => _best(PillBank.live.where((p) => !app.seenIds.contains(p.id))),
    _ => named(app.seenIds.toList().reversed),
  };
  if (subject is String) {
    all = all.where((p) => topicKeyForName(p.topic) == subject);
  }
  return [
    for (final Pill p in _page(all, of))
      if (topicKeyForName(p.topic) case final String key)
        {
          'id': p.id,
          ..._look(key),
          'question': p.question,
          if (app.seenIds.contains(p.id)) 'answer': p.answer,
          'read': app.seenIds.contains(p.id),
          'saved': app.savedIds.contains(p.id),
          'liked': app.likedIds.contains(p.id),
          if (p.isGraded)
            if (app.answers[p.id] case final given?)
              'right': p.challenge.accepts(given.response),
        },
  ];
}

/// [cards] with the ones the owner chose first, each lot as the bank has it.
List<Pill> _best(Iterable<Pill> cards) {
  final Map<int, List<Pill>> by = {};
  for (final Pill p in cards) {
    (by[p.pick] ??= []).add(p);
  }
  final List<int> order = by.keys.toList()..sort((a, b) => b.compareTo(a));
  return [for (final int pick in order) ...by[pick]!];
}

List<Map<String, Object?>> _subjects(AppState app, AppLocalizations l10n) {
  final Map<String, int> read = {};
  for (final String id in app.seenIds) {
    if (PillBank.byId(id)?.topic case final String name) {
      if (topicKeyForName(name) case final String key) {
        read[key] = (read[key] ?? 0) + 1;
      }
    }
  }
  return [
    for (final String key in kTopicOrder)
      if (kTopics[key] case final TopicStyle style)
        {
          'id': key,
          'name': l10n.subjectName(key),
          'colour': _hex(style.color),
          'onColour': _hex(style.ink),
          'mark': kSubjectIcons[style.name] ?? '',
          'mine': app.pickedTopics.contains(key),
          'read': read[key] ?? 0,
        },
  ];
}

List<Map<String, Object?>> _books(AppState app, Map<Object?, Object?> of) {
  final Object? subject = of['subject'];
  int read(CardBook b) =>
      b.cards.where((p) => app.seenIds.contains(p.id)).length;
  bool begun(CardBook b) =>
      read(b) > 0 || (app.summaries.placeOf(b.id)?.underway ?? false);
  bool done(CardBook b) => bookRead(app, b) || app.summaries.finished(b.id);
  final List<CardBook> every = booksOf(PillBank.live, today: app.today);
  final Iterable<CardBook> all = switch (of['of']) {
    'week' => every.where((b) => freeThisWeek(app, b)),
    'mine' => [
      for (final String id in app.bookListIds)
        ...every.where((b) => b.id == id),
    ],
    'begun' => every.where((b) => begun(b) && !done(b)),
    'done' => every.where(done),
    _ => every,
  };
  return [
    for (final CardBook b in _page(
      subject is String
          ? all.where((b) => topicKeyForName(b.first.topic) == subject)
          : all,
      of,
      kPageCards,
    ))
      () {
        final SummaryRef? summary = PillBank.summaryOf(b.id);
        final SummaryPlace? place = app.summaries.placeOf(b.id);
        return {
          'id': b.id,
          'title': b.book.title,
          'author': b.book.author,
          'year': b.book.year,
          ..._look(topicKeyForName(b.first.topic)),
          'ideas': b.cards.length,
          'read': read(b),
          'minutes': summary?.minutes ?? bookMinutes(b),
          // A summary's parts, and how many of them are behind the reader.
          if (summary != null) 'parts': summary.parts,
          if (summary != null)
            'part': done(b) ? summary.parts : place?.read.length ?? 0,
          'done': done(b),
          'mine': app.onBookList(b.id),
          'free': freeThisWeek(app, b),
        };
      }(),
  ];
}

List<Map<String, Object?>> _courses(Map<Object?, Object?> of) {
  final Set<String> read = CourseProgress.instance.done.toSet();
  int done(Course c) => c.lessons.where((l) => read.contains(l.id)).length;
  final Object? which = of['of'], subject = of['subject'];
  return [
    for (final Course c in _page(
      kCourses.where(
        (c) =>
            (subject is! String || c.subject.key == subject) &&
            switch (which) {
              'begun' => done(c) > 0 && done(c) < c.lessons.length,
              'done' => done(c) == c.lessons.length,
              _ => true,
            },
      ),
      of,
      kPageCards,
    ))
      {
        'id': c.id,
        'title': c.title,
        'line': c.line,
        ..._look(c.subject.key),
        'colour': _hex(c.color),
        'minutes': c.minutes,
        'lessons': [
          for (final Lesson l in c.lessons)
            {
              'id': l.id,
              'title': l.title,
              'minutes': l.minutes,
              'done': read.contains(l.id),
            },
        ],
        'done': done(c),
      },
  ];
}

List<Map<String, Object?>> _paths(
  AppState app,
  AppLocalizations l10n,
  Map<Object?, Object?> of,
) {
  final PathReader reader = PathReader(app);
  final Object? which = of['of'], id = of['id'];
  return [
    for (final LearnPath path in [
      if (which != 'skills') ...everySubjectPath(),
      if (which != 'subjects') ...everySkillPath(),
    ])
      if ((which != 'begun' || reader.isBegun(path)) &&
          (id == null || path.id == id))
        {
          'id': path.id,
          'name': path.skill == null
              ? l10n.subjectName(path.name)
              : l10n.skillName(path.name),
          'line': path.skill == null
              ? pathWords(path.line, languageOf(l10n))
              : l10n.skillLine(path.name),
          if (path.skill case final Skill skill) ...{
            'colour': _hex(skill.colour),
            'onColour': _hex(inkOn(skill.colour)),
          } else
            ..._look(path.name),
          'steps': path.steps.length,
          'done': path.steps.where(reader.isDone).length,
          'next': reader.next(path)?.id,
          'chapters': [
            for (final PathChapter c in path.everyChapter)
              {
                'id': c.id,
                'title': chapterTitleIn(l10n, c),
                if (shadeOf(path, c) case final Color shade)
                  'colour': _hex(shade),
                'steps': [
                  for (final PathStep s in c.steps)
                    {
                      'id': s.id,
                      'title': stepTitleIn(l10n, s),
                      'kind': switch (s) {
                        CardsStep() => 'cards',
                        LessonsStep() => 'course',
                        ActStep(:final act) => act.kind,
                        ReadStep() => 'lesson',
                        CheckStep() => 'questions',
                      },
                      'done': reader.isDone(s),
                      'waits': reader.isWaiting(path, s),
                      'locked': reader.isLocked(path, s),
                    },
                ],
                'done': reader.doneIn(c),
              },
          ],
        },
  ];
}

List<Map<String, Object?>> _people(AppState app, AppLocalizations l10n) => [
  for (final FounderShelf s in foundersOf(PillBank.live, today: app.today))
    {
      'id': s.founder.id,
      'name': s.founder.name,
      'role': l10n.roleOf(s.founder),
      'books': [for (final (_, CardBook b) in s.books) b.id],
    },
];

Map<String, Object?> _record(AppState app, AppLocalizations l10n) {
  final ScoreBook scores = scoreBookOf(app);
  return {
    'score': scores.overall.now,
    'week': scores.overall.week,
    'days': scores.overall.days,
    'streak': app.streak,
    'best': app.bestStreak,
    'finished': app.completedDates,
    'read': app.seenIds.length,
    'saved': app.savedIds.length,
    'liked': app.likedIds.length,
    'answered': app.puzzlesAnswered,
    'right': app.puzzlesRight,
    'held': app.heldCards,
    'skills': [
      for (final Skill s in Skill.values)
        {
          'id': s.name,
          'name': l10n.skillName(s.name),
          'colour': _hex(s.colour),
          'score': scores.of(s).now,
          'week': scores.of(s).week,
          'mine': app.skills.contains(s.name),
        },
    ],
  };
}

/// The picture of what [of] names, as the address of an `<img>`: a page of
/// ours reaches no network, so it is handed the bytes themselves.
Future<String?> _picture(Map<Object?, Object?> of) async {
  String? named(String what) => switch (of[what]) {
    final String id when id.isNotEmpty => id,
    _ => null,
  };
  Uint8List? kept;
  ImageProvider? image;
  if (named('book') case final String id) {
    kept = await RemoteBooks.coverBytes(id);
    for (final Pill p in PillBank.live) {
      if (p.book?.id != id) continue;
      image = bookCoverImage(p.book!);
      break;
    }
  } else if (named('course') case final String id) {
    final Course? c = courseById(id);
    final String? ref = of['head'] == true ? c?.head ?? c?.front : c?.front;
    if (ref != null) image = coursePicture(ref);
  } else if (named('path') case final String id) {
    if (pathById(id)?.art case final String ref) image = coursePicture(ref);
  } else if (named('card') case final String id) {
    final Pill? p = PillBank.byId(id);
    final String? ref = p == null
        ? null
        : CardThumb.refOf(
            p,
            of['side'] == 'back' ? CardSide.back : CardSide.front,
            own: true,
          );
    if (ref != null) {
      image = CardThumb.image(CardThumb.urlOf(CardThumb.shelfOf(ref)));
    }
  } else if (named('person') case final String id) {
    for (final Founder f in founders) {
      if (f.id != id || f.photo == null) continue;
      final Uri? url = f.photoUrl;
      image = url == null ? AssetImage(f.photoAsset) : CardThumb.image(url);
    }
  }
  final Uint8List? bytes =
      kept ??
      switch (image) {
        CachedThumb(:final Uri url) => await CachedThumb.bytesOf(url),
        AssetImage(:final String assetName) => Uint8List.sublistView(
          await rootBundle.load(assetName),
        ),
        _ => null,
      };
  if (bytes == null || bytes.length < 12) return null;
  final String type = switch (bytes) {
    [0x89, 0x50, ...] => 'png',
    [0xff, 0xd8, ...] => 'jpeg',
    _ => 'webp',
  };
  return 'data:image/$type;base64,${base64Encode(bytes)}';
}

/// The name one of a page's questions is counted under, as a question with a
/// few answers: the server's, letter for letter (functions/src/says.ts).
String pageAskName(String page, String ask) => 'page-$page-$ask';

Future<Map<String, Object?>?> _others(
  AppState app,
  RemotePage page,
  Map<Object?, Object?> of,
) async {
  final Object? id = of['id'], answer = of['answer'];
  final int? many = page.asks[id];
  if (many == null || !kDailyOthers.on(app.remoteHere)) return null;
  final String name = pageAskName(page.id, id! as String);
  if (answer is num && answer >= 0 && answer < many) {
    await DailySays.say('poll', name, answer.round());
  } else {
    await DailySays.want('poll', name);
  }
  final SayCounts? said = DailySays.others(DailySays.keyOf('poll', name));
  if (said == null) return null;
  return {
    'n': said.n,
    'at': [for (int i = 0; i < many; i++) said.at[i] ?? 0],
    'enough': said.n >= kDailyOthersMin.value,
  };
}
