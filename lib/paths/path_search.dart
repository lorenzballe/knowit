/// What the reader types in the search, looked for on the paths: a path, a
/// chapter or a step by its name, in the reader's language and in English.
///
/// What it finds is a way through the thing asked for, before the cards that
/// mention it. The cards are in English only, so in the app's other
/// languages it is also the first thing a search in the reader's own words
/// ever found.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../courses/course_box.dart' show CourseMini;
import '../courses/courses.dart';
import '../courses/lesson_stops.dart' show CourseObject;
import '../data/genre_names.dart';
import '../data/topics.dart';
import '../explore/blocks/screens/ask_search.dart'
    show askStem, kAskStopWords, plainLetters;
import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../remote/knobs.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'path_rows.dart' show openPathPage, subjectsWanted;
import 'path_steps.dart';
import 'paths.dart';

/// How many of the paths' answers stand over the books and the cards a
/// search finds (`search.paths`); at none, it finds only those.
const RemoteNumber kSearchPaths = RemoteNumber(
  'search.paths',
  fallback: 3,
  min: 0,
  max: 8,
);

/// What a search found on [path]: a [step], a [chapter], or, with neither,
/// the whole of it.
class PathFound {
  const PathFound(this.path, {this.chapter, this.step});

  final LearnPath path;
  final PathChapter? chapter;
  final PathStep? step;

  String get id => switch ((step, chapter)) {
    (final PathStep s, _) => s.id,
    (_, final PathChapter c) => '${path.id}/${c.id}',
    _ => path.id,
  };

  /// The cards of what was found, in the path's own order: a step's, or
  /// those of the steps of the chapter, or of all the chapters. What
  /// "Go deeper" holds after them is not the answer to a search.
  Iterable<Pill> get cards => [
    for (final PathStep s in switch ((step, chapter)) {
      (final PathStep s, _) => [s],
      (_, final PathChapter c) => c.steps,
      _ => [for (final PathChapter c in path.chapters) ...c.steps],
    })
      if (s is CardsStep) ...s.cards,
  ];
}

/// What [asked] finds on the paths, the closest first, [kSearchPaths] of
/// them: among those as close, a whole path before a step, a step before a
/// chapter, and the reader's own before the others. Where nothing answers
/// all that was typed, what answers one word of it ("negotiate a salary").
List<PathFound> pathsFound(String asked, AppState app, AppLocalizations l) {
  final int most = kSearchPaths.value;
  final _Asked? what = _Asked.of(asked);
  if (most == 0 || what == null) return const [];
  final List<PathFound> whole = _foundFor(what, app, l);
  if (whole.isNotEmpty || what.little || what.words.length < 2) {
    return whole.take(most).toList();
  }
  final Set<String> taken = {};
  return [
    for (final String word in what.words)
      if (_foundFor(_Asked._(word, [word], false, what.accented), app, l) case [
        final PathFound first,
        ...,
      ])
        if (taken.add(first.id)) first,
  ].take(most).toList();
}

List<PathFound> _foundFor(_Asked what, AppState app, AppLocalizations l) {
  final String language = languageOf(l);
  // A word typed with its accents is the reader's own: "aşk" is no "ask".
  final bool english = language == 'en' || !what.accented;
  final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
  final List<({int fit, int kind, String title, PathFound found})> hits = [];

  final Map<String, Map<String, List<String>>> finders = pathFinders();
  void look(
    PathFound found,
    int kind,
    List<String?> names, {
    required String target,
    List<String?> promises = const [],
  }) {
    int? best;
    // The name the reader sees, then the English one.
    for (final String? name in english ? names : names.take(1)) {
      final int? fit = name == null ? null : _fit(name, what);
      if (fit != null && (best == null || fit < best)) best = fit;
    }
    // What people type for it, in their language or in English; then what it
    // promises.
    if (best == null || best > 1) {
      for (final String name in [
        ...?finders[target]?[language],
        if (language != 'en') ...?finders[target]?['en'],
      ]) {
        final int? fit = _fit(name, what, loose: false);
        if (fit == null) continue;
        best = math.min(best ?? 3, fit == 0 ? 1 : 3);
      }
    }
    if (best == null &&
        !what.little &&
        promises.any((w) => w != null && _fit(w, what) != null)) {
      best = 3;
    }
    if (best == null) return;
    hits.add((
      fit: best,
      kind: kind,
      title: _plain(names.firstWhere((n) => n != null) ?? ''),
      found: found,
    ));
  }

  for (final LearnPath path in _ownFirst(app)) {
    look(
      PathFound(path),
      0,
      path.skill == null
          ? [l.subjectOf(kTopics[path.name]!.name), kTopics[path.name]!.name]
          : [l.skillName(path.name), en.skillName(path.name)],
      target: path.id,
      promises: path.skill == null
          ? [pathWords(path.line, language), pathWords(path.line, 'en')]
          : [l.skillLine(path.name), en.skillLine(path.name)],
    );
    for (final PathChapter chapter in path.everyChapter) {
      if (!chapter.isDeeper) {
        look(PathFound(path, chapter: chapter), 2, [
          pathWords(chapter.title, language),
          pathWords(chapter.title, 'en'),
        ], target: '${path.id}/${chapter.id}');
      }
      for (final PathStep step in chapter.steps) {
        final List<String?> names = switch (step) {
          CardsStep(:final Object title) => [
            pathWords(title, language),
            pathWords(title, 'en'),
          ],
          // After the last chapter, only what no chapter names: the further
          // parts of a theme have its name again.
          CardsStep(:final path) when !chapter.isDeeper || path.part == 1 => [
            l.themeOf(path.genre),
            path.genre.label,
          ],
          LessonsStep(:final course) => [course.title],
          _ => const [],
        };
        if (names.isNotEmpty) {
          look(
            PathFound(path, chapter: chapter, step: step),
            1,
            names,
            target: step is CardsStep ? step.path.genre.id : step.id,
          );
        }
      }
    }
  }
  // Dart's sort keeps no order among equals: the order they were met in is
  // the reader's own paths first.
  final List<int> order = List.generate(hits.length, (i) => i)
    ..sort((a, b) {
      final int byFit = hits[a].fit.compareTo(hits[b].fit);
      if (byFit != 0) return byFit;
      final int byKind = hits[a].kind.compareTo(hits[b].kind);
      return byKind != 0 ? byKind : a.compareTo(b);
    });
  // A step two paths share, and a chapter the subject's path and the
  // skill's both have, are said once.
  final Set<String> taken = {};
  return [
    for (final int i in order)
      if (taken.add('${hits[i].kind} ${hits[i].title}')) hits[i].found,
  ];
}

/// Every path: those the reader took up, the latest first, those they asked
/// for, then the subjects' and the skills'.
List<LearnPath> _ownFirst(AppState app) {
  final PathReader reader = PathReader(app);
  final List<LearnPath> all = [...everySubjectPath(), ...everySkillPath()];
  final Set<String> own = {
    ...app.skills.map((k) => 'skill.$k'),
    ...subjectsWanted(app),
  };
  final List<LearnPath> taken = [
    for (final LearnPath p in all)
      if (reader.followedAt(p) > 0) p,
  ]..sort((a, b) => reader.followedAt(b).compareTo(reader.followedAt(a)));
  return <LearnPath>{
    ...taken,
    ...all.where((p) => own.contains(p.id)),
    ...all,
  }.toList();
}

/// How close [name] is to what was asked: 0 when it is just that, 1 when it
/// begins with it, 2 when every word asked is somewhere in it; null when one
/// is not. A word is met where one begins, so "art" finds no heart; one of
/// two letters only as the initials it may be ("AI", "TV"). In the words
/// people type for a thing ([loose] false) the beginning of one is met from
/// four letters on: they are many, and three begin a few of any.
int? _fit(String name, _Asked asked, {bool loose = true}) {
  final _Name at = _names.putIfAbsent(name, () => _Name(name));
  if (at.plain == asked.said) return 0;
  final String first = asked.words.first;
  if (asked.little) {
    return at.initials.contains(first)
        ? 2
        : loose &&
              at.words.firstOrNull == first &&
              at.plain.startsWith(asked.said)
        ? 1
        : null;
  }
  bool met(String token, String word) =>
      askStem(token) == askStem(word) ||
      ((loose || word.length > 3) && token.startsWith(word));
  for (final String word in asked.words) {
    final bool there = _unspaced.hasMatch(word)
        ? at.plain.contains(word)
        : at.words.any((t) => met(t, word));
    if (!there) return null;
  }
  return at.plain.startsWith(asked.said) ||
          (at.words.isNotEmpty && met(at.words.first, first))
      ? 1
      : 2;
}

final RegExp _word = RegExp(r'[\p{L}\p{N}]+', unicode: true);

/// Kana, Chinese characters and Hangul: written with no space between the
/// words, or with what goes with them attached.
final RegExp _unspaced = RegExp('[\u3040-\u30ff\u3400-\u9fff\uac00-\ud7af]');

/// A name as it is compared: in small letters and no accents, cut into
/// words, and those of its words that are initials.
class _Name {
  _Name(String name)
    : plain = _plain(name),
      words = [
        for (final RegExpMatch m in _word.allMatches(_plain(name))) m.group(0)!,
      ],
      initials = {
        for (final RegExpMatch m in _word.allMatches(name))
          if (m.group(0) case final String w
              when w.length > 1 && w == w.toUpperCase() && w != w.toLowerCase())
            _plain(w),
      };

  final String plain;
  final List<String> words;
  final Set<String> initials;
}

/// The names met so far.
final Map<String, _Name> _names = {};

String _plain(String text) => plainLetters(
  // Turkish's İ in small letters is an i with its dot beside it.
  text.toLowerCase().replaceAll('\u0307', '').replaceAll('\u00ad', '').trim(),
);

/// What was typed, as it is compared.
class _Asked {
  const _Asked._(this.said, this.words, this.little, this.accented);

  /// Null when there is nothing in [text] to look for: less than a word.
  static _Asked? of(String text) {
    final String said = _plain(text);
    final List<String> all = [
      for (final RegExpMatch m in _word.allMatches(said)) m.group(0)!,
    ];
    final List<String> telling = [
      for (final String w in all)
        if (_unspaced.hasMatch(w) ||
            (w.length > 2 && !kAskStopWords.contains(w)))
          w,
    ];
    final bool accented = text.trim().runes.any((r) => r > 0x7f);
    if (telling.isNotEmpty) {
      // "sleep better" is about sleep; "learn", alone, about learning.
      final List<String> about = [
        for (final String w in telling)
          if (!_vague.contains(w)) w,
      ];
      return _Asked._(said, about.isEmpty ? telling : about, false, accented);
    }
    return said.length < 2 || all.isEmpty
        ? null
        : _Asked._(said, all, true, accented);
  }

  /// What people wrap a thing in when they ask for help with it, with no
  /// accents: it tells what they want done, not what about.
  static const Set<String> _vague = {
    'better',
    'best',
    'good',
    'learn',
    'learning',
    'improve',
    'become',
    'stop',
    'start',
    'make',
    'help',
    'tips',
    'know',
    'understand',
    'read',
    'meglio',
    'migliore',
    'migliorare',
    'imparare',
    'smettere',
    'capire',
    'besser',
    'lernen',
    'verbessern',
    'verstehen',
    'mejor',
    'mejorar',
    'aprender',
    'entender',
    'mieux',
    'ameliorer',
    'apprendre',
    'comprendre',
    'melhor',
    'melhorar',
    'beter',
    'leren',
    'begrijpen',
    'lepiej',
    'uczyc',
    'лучше',
    'научиться',
    'понять',
    'daha',
    'ogrenmek',
  };

  /// All of it, in small letters and no accents.
  final String said;

  /// Its words, less the little ones ("how to memorise").
  final List<String> words;

  /// Whether little words are all there is. They may be initials, or a word
  /// of the reader's language that is a little one in another's ("para" is
  /// money in Turkish): a name is met only by beginning with them.
  final bool little;

  /// Whether it was typed with letters English has not.
  final bool accented;
}

/// One of the answers, as a book's is set among them: the path's colour with
/// its mark (a course has its cover), what was found, and whose it is. A
/// step opens at once; a chapter and a path open the path's page.
class PathFoundRow extends StatelessWidget {
  const PathFoundRow({super.key, required this.app, required this.found});

  final AppState app;
  final PathFound found;

  static const double _wide = 52;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    final LearnPath path = found.path;
    final PathStep? step = found.step;
    final PathChapter? chapter = found.chapter;
    final PathLook look = lookOf(context, path);
    final String name = pathName(context, path);
    final (String title, String line) = step != null
        ? (
            stepTitle(context, step),
            '$name · ${stepLine(context, PathReader(app), path, step)}',
          )
        : chapter != null
        ? (
            chapterTitle(context, chapter),
            '$name · ${l.pathStepsCount(chapter.steps.length)}'
                ' · ${l.minutesLabel(chapter.minutes)}',
          )
        : (name, pathPromise(context, path));
    return Semantics(
      button: true,
      child: GestureDetector(
        key: ValueKey('search-path-${found.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => step != null
            ? openStep(context, app, path, step, from: 'search')
            : openPathPage(
                context,
                app,
                path,
                from: 'search',
                chapter: chapter?.id,
              ),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            children: [
              if (step case LessonsStep(:final Course course))
                CourseMini(
                  color: course.color,
                  seed: course.id,
                  object: CourseObject(course: course),
                  width: _wide,
                )
              else
                Container(
                  width: _wide,
                  height: _wide * 1.28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: look.colour,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: PathMark(path: path, size: 24, ink: look.ink),
                ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppText.body(
                        size: 16,
                        weight: FontWeight.w600,
                        height: 1.25,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      line,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(
                        size: 13.5,
                        height: 1.35,
                        color: p.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right_rounded, color: p.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}
