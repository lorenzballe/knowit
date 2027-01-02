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
import '../courses/courses_screen.dart' show openCourse;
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

/// How many books a search by a title or a writer shows (`search.books`).
const RemoteNumber kSearchBooks = RemoteNumber(
  'search.books',
  fallback: 3,
  min: 0,
  max: 20,
);

/// How many of the courses and books of a page of Explore stand under its
/// row, when the search asks for the page by its name (`search.held`); at
/// none, the row alone.
const RemoteNumber kSearchHeld = RemoteNumber(
  'search.held',
  fallback: 80,
  min: 0,
  max: 200,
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
  final _Asked? what = _Asked.of(asked, languageOf(l));
  if (most == 0 || what == null) return const [];
  final List<PathFound> whole = _foundFor(what, app, l);
  if (whole.isNotEmpty || what.little || what.words.length < 2) {
    return whole.take(most).toList();
  }
  // Nothing but small words ("read more, faster"): the longest that finds
  // something says the most.
  final List<String> words = what.vague
      ? ([...what.words]..sort((a, b) => b.length.compareTo(a.length)))
      : what.words;
  final Set<String> taken = {};
  return [
    for (final String word in words)
      if (_foundFor(what.only(word), app, l) case [final PathFound first, ...])
        if (taken.add(first.id)) first,
  ].take(what.vague ? 1 : most).toList();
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
    if (best != 0) {
      for (final String words in [
        ...?finders[target]?[language],
        if (language != 'en') ...?finders[target]?['en'],
      ]) {
        final int? fit = _fitTyped(words, what);
        if (fit != null) best = math.min(best ?? 4, fit);
      }
    }
    if (best == null &&
        !what.little &&
        promises.any((w) => w != null && _fit(w, what) != null)) {
      best = 4;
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
          ActStep() => [step.inLanguage(language).title, step.act.title],
          ReadStep(:final topic, :final at) => [
            topic.titleOf(at, language),
            topic.titleOf(at, 'en'),
          ],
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
  // The courses stand by the paths, not on them.
  for (final PathFound course in coursesFound()) {
    final PathStep step = course.step!;
    if (step is LessonsStep) {
      look(course, 1, [step.course.title], target: step.id);
    }
  }
  // What only begins as something typed whole does is in the way of what it
  // names: "legge" is the law, and no reading of anything.
  if (hits.any((h) => h.fit < 2)) hits.removeWhere((h) => h.fit == 4);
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

/// Every course, as the search shows one: with its subject, in the subjects'
/// order. A course is free of the path, unless the document makes a step of it.
List<PathFound> coursesFound() => [
  for (final LearnPath path in everySubjectPath())
    for (final Course c in coursesOf(path.name))
      PathFound(path, step: LessonsStep(c)),
];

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

/// Whether [asked] names what is called one of [names]: a word of it is, in
/// any form, a word of theirs ("history books", of Books & courses); with
/// [itself], only when it says nothing else.
bool asksFor(
  String asked,
  Iterable<String> names,
  AppLocalizations l, {
  bool itself = false,
}) {
  final _Asked? what = _Asked.of(asked, languageOf(l));
  if (what == null) return false;
  return names.any((name) {
    if (_fit(name, what) == 0) return true;
    return !itself &&
        !what.little &&
        what.words.any((w) => _Name.of(name).words.any((t) => _same(t, w)));
  });
}

/// How close [name] is to what was asked: 0 when it is just that; 1 when it
/// is, small words aside, or begins with that word; 2 when every word asked
/// is somewhere in it; 4 when one is only begun ("mem", on the way to
/// "memory"); null when one is not there. A word is met where one begins, so
/// "art" finds no heart; one of two letters only as the initials it may be
/// ("AI", "TV").
int? _fit(String name, _Asked asked) {
  final _Name at = _Name.of(name);
  if (at.plain == asked.said) return 0;
  if (at.bare && asked.saysNoMoreThan(at)) {
    return asked.said == asked.about ? 0 : 1;
  }
  final String first = asked.words.first;
  if (asked.little) {
    return at.initials.contains(first)
        ? 2
        : at.words.firstOrNull == first && at.plain.startsWith(asked.said)
        ? 1
        : null;
  }
  // With no space between the words, what was typed may hold the name
  // ("記憶力", of 記憶).
  if (_unspaced.hasMatch(at.plain) &&
      at.plain.length > 1 &&
      asked.said.contains(at.plain)) {
    return 2;
  }
  bool begun = false;
  for (final String word in asked.words) {
    if (_unspaced.hasMatch(word)) {
      // One character is in many words that have nothing to do with it: "本"
      // is a book, and no part of 本当.
      final bool there = word.length > 1
          ? at.plain.contains(word)
          : _hangul.hasMatch(word)
          ? at.words.any((t) => t.startsWith(word))
          : asked.piecesOf(at.plain).contains(word);
      if (!there) return null;
    } else if (!at.words.any((t) => _same(t, word))) {
      if (!at.words.any((t) => t.startsWith(word))) return null;
      begun = true;
    }
  }
  if (begun) return 4;
  final String? head = at.telling.firstOrNull;
  return head != null &&
          (_unspaced.hasMatch(first)
              ? at.plain.startsWith(first)
              : _same(head, first))
      ? 1
      : 2;
}

/// How close what people type for a thing ([words], of the document) is to
/// what was asked, as [_fit] says it: 0 when a phrase is that one, 1 when
/// the word is, 3 when it is another form of it or part of a phrase. The
/// beginning of a word counts from four letters on, and only while it is all
/// there is: these words are many, and "auto elettriche" is about no
/// "autostima".
int? _fitTyped(String words, _Asked asked) {
  final _Name at = _Name.of(words);
  final bool phrase = at.telling.length > 1;
  if (at.plain == asked.said) return phrase ? 0 : 1;
  if (asked.saysNoMoreThan(at)) {
    return phrase || at.about == asked.about ? 1 : 3;
  }
  return switch (_fit(words, asked)) {
    0 || 1 || 2 => 3,
    4 when !asked.part && asked.words.every((w) => w.length > 3) => 4,
    _ => null,
  };
}

/// Whether [a] and [b] are forms of one word. The stem keeps six letters at
/// the most, which is too few of a long word: "selbst" begins
/// "selbstbewusst", and is another thing.
bool _same(String a, String b) {
  // The stem of "courses" is "cours", and "course" its own.
  if (a == b || '${a}s' == b || a == '${b}s') return true;
  // One and many in Italian: "libro" and "libri", "storia" and "storie";
  // not "corsa" and "corso", which are two words.
  if (a.length == b.length &&
      a.length > 4 &&
      const {
        'oi',
        'io',
        'ei',
        'ie',
        'ae',
        'ea',
      }.contains(a[a.length - 1] + b[b.length - 1])) {
    return a.substring(0, a.length - 1) == b.substring(0, b.length - 1);
  }
  if (askStem(a) != askStem(b)) return false;
  int alike = 0;
  while (alike < a.length && alike < b.length && a[alike] == b[alike]) {
    alike++;
  }
  return alike * 2 >= math.max(a.length, b.length);
}

final RegExp _word = RegExp(r'[\p{L}\p{N}]+', unicode: true);

/// Kana, Chinese characters and Hangul: written with no space between the
/// words, or with what goes with them attached.
final RegExp _unspaced = RegExp('[\u3040-\u30ff\u3400-\u9fff\uac00-\ud7af]');
final RegExp _hangul = RegExp('[\uac00-\ud7af]');
final RegExp _character = RegExp('[\u3400-\u9fff]');

/// A name as it is compared: in small letters and no accents, cut into
/// words, and those of its words that are initials.
class _Name {
  _Name(String name)
    : plain = _plain(name),
      words = [
        for (final RegExpMatch m in _word.allMatches(_plain(name))) m.group(0)!,
      ],
      telling = _telling(_plain(name)),
      initials = {
        for (final RegExpMatch m in _word.allMatches(name))
          if (m.group(0) case final String w
              when w.length > 1 && w == w.toUpperCase() && w != w.toLowerCase())
            _plain(w),
      };

  /// [name] as it is compared, worked out once.
  static _Name of(String name) => _met.putIfAbsent(name, () => _Name(name));

  /// The names met so far.
  static final Map<String, _Name> _met = {};

  final String plain;
  final List<String> words;

  /// Its words, less those that say nothing: "The internet" is "internet".
  final List<String> telling;
  final Set<String> initials;

  /// Those words alone.
  late final String about = telling.join(' ');

  /// Whether they stand with an article at the most: "The internet", and not
  /// "Why a song gets to you", which is more than a song.
  late final bool bare =
      words.length - telling.length <=
      (words.firstOrNull == telling.firstOrNull ? 0 : 1);
}

/// The words of [plain] that say something of what it is about.
List<String> _telling(String plain) => [
  for (final RegExpMatch m in _word.allMatches(plain))
    if (m.group(0) case final String w
        when _unspaced.hasMatch(w) ||
            (w.length > 2 && !kAskStopWords.contains(w)))
      w,
];

/// The small words of [language] and English's, as they are compared.
Set<String> _smallWords(String language) {
  final Map<String, List<String>> all = pathSmallWords();
  if (!identical(all, _smallFrom)) {
    _smallFrom = all;
    _smallBy.clear();
  }
  return _smallBy.putIfAbsent(
    language,
    () => {
      for (final String l in {language, 'en'})
        for (final String word in all[l] ?? const []) _plain(word),
    },
  );
}

Map<String, List<String>>? _smallFrom;
final Map<String, Set<String>> _smallBy = {};

String _plain(String text) => plainLetters(
  // Turkish's İ in small letters is an i with its dot beside it.
  text.toLowerCase().replaceAll('\u0307', '').replaceAll('\u00ad', '').trim(),
);

/// What was typed, as it is compared.
class _Asked {
  _Asked._(
    this.said,
    this.words, {
    required this.small,
    required this.accented,
    List<String>? telling,
    this.little = false,
    this.vague = false,
    this.part = false,
  }) : telling = telling ?? words,
       about = words.join(' ');

  /// Null when there is nothing in [text] to look for: less than a word.
  static _Asked? of(String text, String language) {
    final String said = _plain(text);
    final Set<String> small = _smallWords(language);
    final bool accented = text.trim().runes.any((r) => r > 0x7f);
    final List<String> telling = _telling(said);
    if (telling.isEmpty) {
      final List<String> all = _Name.of(text).words;
      return said.length < 2 || all.isEmpty
          ? null
          : _Asked._(said, all, small: small, accented: accented, little: true);
    }
    // "sleep better" is about sleep; "learn", alone, about learning.
    final List<String> about = [
      for (final String w in telling)
        if (!small.contains(w)) ..._cut(w, small),
    ];
    final List<String> only = [
      if (about.isEmpty)
        for (final String w in telling) ..._smallIn(w, small),
    ];
    return _Asked._(
      said,
      about.isNotEmpty
          ? about
          : only.isNotEmpty
          ? only
          : telling,
      telling: telling,
      small: small,
      accented: accented,
      vague: about.isEmpty,
    );
  }

  /// [word] without the [small] ones written into it, where a script sets no
  /// space between them ("睡眠を改善する方法" is about 睡眠); in Hangul, which
  /// has spaces, without the one it ends in ("협상하기").
  static List<String> _cut(String word, Set<String> small) {
    if (!_unspaced.hasMatch(word)) return [word];
    if (_hangul.hasMatch(word)) {
      for (final String w in small) {
        if (w.length > 1 && word.length > w.length && word.endsWith(w)) {
          return [word.substring(0, word.length - w.length)];
        }
      }
      return [word];
    }
    final List<String> within = _within(word, small);
    if (within.isEmpty) return [word];
    return [
      for (final String piece in word.split(RegExp(within.join('|'))))
        // One of the kana is no word; one character may be ("脳").
        if (piece.length > 1 || _character.hasMatch(piece)) piece,
    ];
  }

  /// The [small] words a [word] of nothing else is made of ("学习方法"), or
  /// the word itself.
  static List<String> _smallIn(String word, Set<String> small) {
    if (!_unspaced.hasMatch(word) || _hangul.hasMatch(word)) return [word];
    final List<String> within = _within(word, small);
    if (within.isEmpty) return [word];
    return [
      for (final RegExpMatch m in RegExp(within.join('|')).allMatches(word))
        if (m.group(0) case final String w when w.length > 1) w,
    ];
  }

  /// The [small] words that are in [word], the longest first.
  static List<String> _within(String word, Set<String> small) => [
    for (final String w in small)
      if (_unspaced.hasMatch(w) && word.contains(w)) w,
  ]..sort((a, b) => b.length.compareTo(a.length));

  /// One [word] of it, looked for by itself.
  _Asked only(String word) =>
      _Asked._(word, [word], small: small, accented: accented, part: true);

  /// Whether, small words aside, it says what [name] does and no more: every
  /// word of the name was asked, and every word asked that tells something is
  /// in the name.
  bool saysNoMoreThan(_Name name) {
    if (name.telling.isEmpty || little) return false;
    if (!vague && name.about == about) return true;
    // Of small words alone, one is not what was asked: "imparare più in
    // fretta" is "imparare in fretta", and no "imparare".
    if (vague && name.telling.length < math.min(2, telling.length)) {
      return false;
    }
    return name.telling.every((t) => telling.any((w) => _same(t, w))) &&
        (vague || words.every((w) => name.telling.any((t) => _same(t, w))));
  }

  /// The words of [plain], cut as what was asked is where a script sets no
  /// space between them.
  List<String> piecesOf(String plain) => [
    for (final String w in _telling(plain)) ..._cut(w, small),
  ];

  /// All of it, in small letters and no accents.
  final String said;

  /// Its words, less those that say nothing ("how to memorise") and the
  /// small ones, unless they are all it says.
  final List<String> words;

  /// The same with the small ones.
  final List<String> telling;

  /// Its [words] alone: "get better at chess" is about "chess".
  final String about;

  /// The small words it was read with.
  final Set<String> small;

  /// Whether they are all it says.
  final bool vague;

  /// Whether it is one word of several, looked for by itself.
  final bool part;

  /// Whether little words are all there is. They may be initials, or a word
  /// of the reader's language that is a little one in another's ("para" is
  /// money in Turkish): a name is met only by beginning with them.
  final bool little;

  /// Whether it was typed with letters English has not.
  final bool accented;
}

/// What a search found that is no card: a [picture] of it, its name, a line
/// of what it is, and the way in.
class FoundRow extends StatelessWidget {
  const FoundRow({
    super.key,
    required this.picture,
    required this.title,
    required this.line,
    required this.onTap,
  });

  final Widget picture;
  final String title, line;
  final VoidCallback onTap;

  /// How wide a [picture] is.
  static const double wide = 52;

  /// A mark on its colour, as tall as a course's cover beside it.
  static Widget tile({required Color colour, required Widget mark}) =>
      Container(
        width: wide,
        height: wide * 1.28,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: colour, borderRadius: rounded(12)),
        child: mark,
      );

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Pad(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            children: [
              picture,
              const Gap.across(14),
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
                    if (line.isNotEmpty) ...[
                      const Gap(2),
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
                  ],
                ),
              ),
              const Gap.across(8),
              Icon(Icons.chevron_right_rounded, color: p.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// One of the answers, as a book's is set among them: the path's colour with
/// its mark (a course has its cover), what was found, and whose it is. A
/// step opens at once; a chapter and a path open the path's page.
class PathFoundRow extends StatelessWidget {
  const PathFoundRow({super.key, required this.app, required this.found});

  final AppState app;
  final PathFound found;

  @override
  Widget build(BuildContext context) {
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
    return FoundRow(
      key: ValueKey('search-path-${found.id}'),
      picture: switch (step) {
        LessonsStep(:final Course course) => CourseMini(
          color: course.color,
          seed: course.id,
          object: CourseObject(course: course),
          width: FoundRow.wide,
        ),
        _ => FoundRow.tile(
          colour: look.colour,
          mark: PathMark(path: path, size: 24, ink: look.ink),
        ),
      },
      title: title,
      line: line,
      onTap: () => step is LessonsStep
          ? openCourse(context, step.course)
          : step != null
          ? openStep(context, app, path, step, from: 'search')
          : openPathPage(
              context,
              app,
              path,
              from: 'search',
              chapter: chapter?.id,
            ),
    );
  }
}
