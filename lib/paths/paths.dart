/// The paths: one for every subject and one for every skill, from the first
/// thing worth knowing to the last. A path is a few chapters, each about one
/// thing the reader can do at its end ("Never overpay"); a chapter is a few
/// steps, taken one at a time, five questions to see what stayed, and the
/// books to go on with.
///
/// A step is ten cards of a theme (a part of it, as paths_block.dart cuts
/// them), a course of lessons, cards named one by one, or something short to
/// read or to do with the hands (acts.dart). What the reader has read
/// anywhere in the app counts: a path knows how far they are, and what comes
/// next.
///
/// The document writes the paths (`remote/paths.json`, docs/REMOTE.md): the
/// build carries it whole, and a path the server's copy breaks is read from
/// the build's. What a path does not name goes in "Go deeper", after its
/// last chapter, so nothing in the bank is out of reach. It is there for who
/// wants more, and a path is finished without it.
library;

import 'dart:math' as math;
import 'dart:ui' show Color;

import '../courses/course_progress.dart';
import '../courses/courses.dart';
import '../data/books.dart';
import '../data/genres.dart';
import '../data/pill_bank.dart';
import '../data/skill_levels.dart';
import '../data/skills.dart';
import '../data/topics.dart';
import '../explore/blocks/core/continue_block.dart'
    show OpenedPath, parseOpenedPath;
import '../explore/blocks/core/paths_block.dart'
    show CardPath, cardsByGenre, kPathParts, namedOn, partsOf;
import '../models/pill.dart';
import '../remote/knobs.dart';
import '../remote/remote.dart';
import '../remote/remote_screens.dart' show remoteText;
import '../state/app_state.dart';
import 'acts.dart';
import 'story.dart' show storyPictures;
import 'whole.dart';

/// How many steps of a path, from its first, the free plan reads whole
/// (`path.freeSteps`). The others open on their first cards
/// (paths_block.dart, `path.freeCards`).
const RemoteNumber kPathFreeSteps = RemoteNumber(
  'path.freeSteps',
  fallback: 1,
  min: 0,
  max: 40,
);

/// How many of a path's things to read and to do ([ActStep]), from its first,
/// the free plan has whole (`path.freeActs`); the others are Astute+'s.
const RemoteNumber kPathFreeActs = RemoteNumber(
  'path.freeActs',
  fallback: 1,
  min: 0,
  max: 40,
);

/// Whether the free plan takes a path in its order, each step once the one
/// before it is done (`path.inOrder`). Astute+ takes its steps in any.
const RemoteFlag kPathInOrder = RemoteFlag('path.inOrder', fallback: true);

/// How many steps past the one the reader is at are open too, on the free
/// plan taken in order (`path.ahead`).
const RemoteNumber kPathAhead = RemoteNumber(
  'path.ahead',
  fallback: 0,
  min: 0,
  max: 40,
);

/// How many screens of a step that is told are open on the free plan where
/// the step is Astute+'s (`path.freeScreens`); at none, the step itself is
/// behind the plan. What a question asks is always told: it never stops
/// between the two.
const RemoteNumber kPathFreeScreens = RemoteNumber(
  'path.freeScreens',
  fallback: 4,
  min: 0,
  max: 40,
);

/// How much of its shade a chapter's cards wear, in hundredths
/// (`path.shade`): at 0 every card of a path is its subject's own colour.
const RemoteNumber kPathShade = RemoteNumber(
  'path.shade',
  fallback: 100,
  min: 0,
  max: 100,
);

/// How long a card takes, in seconds, for the minutes a path says
/// (`path.cardSeconds`).
const RemoteNumber kPathCardSeconds = RemoteNumber(
  'path.cardSeconds',
  fallback: 35,
  min: 10,
  max: 90,
);

/// How many questions end a chapter (`path.questions`); at none, chapters
/// end on their last step.
const RemoteNumber kPathQuestions = RemoteNumber(
  'path.questions',
  fallback: 5,
  min: 0,
  max: 10,
);

/// How many of them, in a hundred, must be right for the way on to be the
/// button at their end (`path.passPct`); fewer, and it offers others to try,
/// with the way on under it in words alone. At nought the way on is always
/// the button. The words over it stay true whatever this says: most of it
/// stayed, or some of it slipped away.
const RemoteNumber kPathPass = RemoteNumber(
  'path.passPct',
  fallback: 60,
  min: 0,
  max: 100,
);

/// The id of the chapter after the last one.
const String kDeeper = 'deeper';

/// One thing to do in a path.
sealed class PathStep {
  const PathStep(this.id);

  /// Its name, the same in every path that has it: what the reader did of it
  /// in one counts in the others.
  final String id;

  int get minutes;
}

/// Ten cards of a theme, or the cards the document names one by one.
class CardsStep extends PathStep {
  CardsStep(this.path) : title = null, super('${path.genre.id}/${path.part}');

  CardsStep.named(String id, this.title, this.path) : super('thinking.$id/1');

  final CardPath path;

  /// The words over cards named one by one, by language; null for a theme,
  /// which has its own name.
  final Object? title;

  List<Pill> get cards => path.cards;

  @override
  int get minutes => _minutes(cards.length);
}

/// A course of lessons.
class LessonsStep extends PathStep {
  LessonsStep(this.course) : super('course:${course.id}');

  final Course course;

  @override
  int get minutes => course.minutes;
}

/// Something short to read, or to do with the hands: written whole in the
/// document (`remote/steps.json`).
class ActStep extends PathStep {
  ActStep(this.act) : super('step:${act.id}');

  /// What it is, in English: its kind, and how long it takes, are the same
  /// in every language.
  final PathAct act;

  /// The same as [language] has it.
  PathAct inLanguage(String language) => actById(act.id, language) ?? act;

  @override
  int get minutes => act.minutes;
}

/// A lesson of a topic, read on a page of its own.
class ReadStep extends PathStep {
  ReadStep(this.topic, this.at)
    : super('lesson:${topic.key}/${topic.lessons[at].id}');

  final PathTopic topic;

  /// Its place among the topic's, from 0.
  final int at;

  bool get isWritten => topic.written(at) != null;

  @override
  int get minutes => topic.minutesOf(at);
}

/// The questions a chapter ends on: its own, written for it, or asked from
/// [cards].
class CheckStep extends PathStep {
  const CheckStep(super.id, this.cards, {this.own = 0});

  final List<Pill> cards;

  /// How many of its own the document has for it (`asks` of
  /// `remote/steps.json`, [asksOf]); at none, it asks from the cards.
  final int own;

  /// How many there are to take from.
  int get many => own > 0 ? own : cards.length;

  /// The chapter it ends, by which the document keeps its questions: the same
  /// in every path that has it.
  String get chapter => id.substring(id.lastIndexOf('/') + 1);

  @override
  int get minutes => _minutes(math.min(many, kPathQuestions.value));
}

int _minutes(int cards) =>
    math.max(1, (cards * kPathCardSeconds.value / 60).round());

/// A course that goes with a chapter, for who likes: it is no step of it, and
/// holds nothing back. It leaves the chapter's line after its [after]th step.
typedef PathAside = ({Course course, int after});

class PathChapter {
  const PathChapter({
    required this.id,
    required this.title,
    required this.steps,
    this.books = const [],
    this.beside = const [],
    this.shade,
    this.sign,
    this.topic,
  });

  final String id;

  /// What it is on a path of topics: its lessons, and its place on the
  /// landscape; null on a chapter of `remote/paths.json`.
  final PathTopic? topic;

  /// Its words, by language; null on [kDeeper], which has the app's own.
  final Object? title;
  final List<PathStep> steps;
  final List<CardBook> books;
  final List<PathAside> beside;

  /// Its own sign, under the site's folder of pictures
  /// (`signs/economics-prices-1a2b3c4d.webp`); null, its path's (sign.dart).
  final String? sign;

  /// The shade of its subject's colour its cards wear (`shade`); null where
  /// they wear the colour itself: the first chapter, and a skill's path,
  /// whose cards are of many subjects, each in its own.
  final Color? shade;

  bool get isDeeper => id == kDeeper;

  int get minutes => steps.fold(0, (sum, s) => sum + s.minutes);
}

class LearnPath {
  const LearnPath({
    required this.id,
    required this.name,
    this.skill,
    this.line,
    this.art,
    this.tone,
    this.sign,
    required this.chapters,
    this.deeper,
    this.whole,
  });

  /// The long landscape its topics stand on; null on a path of chapters.
  final PathWhole? whole;

  /// "economics", or "skill.money".
  final String id;

  /// The subject's or the skill's own key: "economics", "money".
  final String name;
  final Skill? skill;

  /// What the reader can do at its end, by language; a skill has its own
  /// words for it (`skillLine`).
  final Object? line;

  /// Its picture, a road going up to its own sun, under the site's folder of
  /// pictures (`paths/economics-1a2b3c4d.webp`); null, it is told in words
  /// (path_road.dart).
  final String? art;

  /// Its sign, a thing of its own, lit from above (sign.dart); null, it is
  /// told by its picture.
  final String? sign;

  /// The colours of that picture, from its sky to its foot, which stand in
  /// its place until it is there; null, the path's own colour does.
  final List<Color>? tone;
  final List<PathChapter> chapters;

  /// The chapter after the last one: more of the same themes, harder, and
  /// what no chapter names. Null when there is nothing more.
  final PathChapter? deeper;

  /// The steps of its chapters, in order: what finishing it takes.
  Iterable<PathStep> get steps sync* {
    for (final PathChapter c in chapters) {
      yield* c.steps;
    }
  }

  Iterable<PathChapter> get everyChapter => [...chapters, ?deeper];

  /// Whether the free plan has [step] whole: the first steps of cards of the
  /// path, [kPathFreeSteps] of them, and the first things to read and to do,
  /// [kPathFreeActs]. A course says for itself what is open.
  bool isFree(PathStep step) => switch (step) {
    LessonsStep() => true,
    CardsStep() => _among<CardsStep>(step, kPathFreeSteps.value),
    ActStep() => _among<ActStep>(step, kPathFreeActs.value),
    // What is not written is not sold.
    ReadStep() =>
      !step.isWritten || _among<ReadStep>(step, kPathFreeLessons.value),
    CheckStep() => false,
  };

  /// Whether [step] is one of the first [many] of its sort on the path.
  bool _among<T extends PathStep>(PathStep step, int many) =>
      steps.whereType<T>().take(many).any((s) => s.id == step.id);
}

/// A path's words in [language], or null.
String? pathWords(Object? words, String language) =>
    remoteText(words, language, max: 120);

/// The path of the subject keyed [topicKey], or null without one.
LearnPath? subjectPath(String topicKey) => _paths('subjects', topicKey);

/// The path of [skill], or null without one.
LearnPath? skillPath(Skill skill) => _paths('skills', skill.name);

/// The path with [id] ("economics", "skill.money"), or null.
LearnPath? pathById(String id) => id.startsWith('skill.')
    ? _paths('skills', id.substring(6))
    : _paths('subjects', id);

/// The words people type that lead to a path, a chapter, a theme or a course
/// of one, besides their names: by language, under what each leads to
/// ("skill.persuade", "skill.money/mo-invest", "psychology.memory",
/// "course:body-sleep"). The document's `find`, or the build's.
Map<String, Map<String, List<String>>> pathFinders() {
  final RemoteConfig config = Remote.config;
  if (_finders
      case (
        final RemoteConfig from,
        final Map<String, Map<String, List<String>>> made,
      )
      when identical(from, config)) {
    return made;
  }
  Map<String, Map<String, List<String>>> made = const {};
  for (final RemoteConfig c in {config, Remote.embedded}) {
    if (c.part('paths')['find'] case final Map<Object?, Object?> all) {
      made = {
        for (final MapEntry(key: target, value: by) in all.entries)
          if (target is String && by is Map)
            target: {
              for (final MapEntry(key: language, value: words) in by.entries)
                if (language is String && words is List)
                  language: [...words.whereType<String>()],
            },
      };
      break;
    }
  }
  _finders = (config, made);
  return made;
}

(RemoteConfig, Map<String, Map<String, List<String>>>)? _finders;

/// The small words of a search, by language: what people wrap a thing in
/// when they ask for help with it ("learn", "better", "più"), which says what
/// they want done, not what about. The document's `small`, or the build's.
Map<String, List<String>> pathSmallWords() {
  final RemoteConfig config = Remote.config;
  if (_small
      case (final RemoteConfig from, final Map<String, List<String>> made)
      when identical(from, config)) {
    return made;
  }
  Map<String, List<String>> made = const {};
  for (final RemoteConfig c in {config, Remote.embedded}) {
    if (c.part('paths')['small'] case final Map<Object?, Object?> all) {
      made = {
        for (final MapEntry(key: language, value: words) in all.entries)
          if (language is String && words is List)
            language: [...words.whereType<String>()],
      };
      break;
    }
  }
  _small = (config, made);
  return made;
}

(RemoteConfig, Map<String, List<String>>)? _small;

/// Every path, the subjects' first, each in the order the app lists them.
List<LearnPath> everySubjectPath() => [
  for (final String key in kTopics.keys) ?subjectPath(key),
];
List<LearnPath> everySkillPath() => [
  for (final Skill s in Skill.values) ?skillPath(s),
];

// ── Reading the document ───────────────────────────────────────────────

/// The paths made so far, for the bank, the courses and the document they
/// were made from: a path holds its cards, and sorting themes on every
/// frame would be felt.
final Map<String, LearnPath?> _made = {};
List<Pill>? _madeOf;
Object? _madeFrom;
int? _madeAt;
int? _madeAsking;
bool? _madeTopics;

LearnPath? _paths(String group, String name) {
  final List<Pill> bank = PillBank.live;
  final RemoteConfig config = Remote.config;
  final int courses = CourseCatalog.revision.value;
  if (!identical(bank, _madeOf) ||
      !identical(config, _madeFrom) ||
      courses != _madeAt ||
      pathTopicsOn != _madeTopics ||
      kPathQuestions.value != _madeAsking) {
    _made.clear();
    _partsMade.clear();
    _booksMade = null;
    _madeOf = bank;
    _madeFrom = config;
    _madeAt = courses;
    _madeAsking = kPathQuestions.value;
    _madeTopics = pathTopicsOn;
  }
  return _made.putIfAbsent('$group/$name', () {
    if (group == 'subjects' && pathTopicsOn) {
      if (_topics(config, name) case final LearnPath path) return path;
    }
    for (final RemoteConfig c in {config, Remote.embedded}) {
      final Object? all = c.part('paths')[group];
      final LearnPath? path = all is Map
          ? _read(
              group == 'skills' ? Skill.of(name) : null,
              name,
              all[name],
              _pictureIn(Remote.embedded, group, name),
            )
          : null;
      if (path != null) return path;
    }
    return null;
  });
}

/// The path of the subject [name] as its topics, a chapter each, its lessons
/// the steps and its questions after them where it has some; null where the
/// document has no topics for it. What it promises and its picture on Explore
/// are those of `remote/paths.json`.
LearnPath? _topics(RemoteConfig config, String name) {
  for (final RemoteConfig c in {config, Remote.embedded}) {
    final ({List<PathTopic> topics, PathWhole whole})? found = wholeIn(c, name);
    if (found == null) continue;
    final Object? all = c.part('paths')['subjects'];
    final Object? said = all is Map ? all[name] : null;
    final _Picture? picture =
        _pictureOf(said) ?? _pictureIn(Remote.embedded, 'subjects', name);
    return LearnPath(
      id: name,
      name: name,
      line: said is Map ? said['line'] : null,
      art: picture?.art,
      tone: picture?.tone,
      sign: said is Map ? signRef(said['sign']) : null,
      whole: found.whole,
      chapters: [
        for (final PathTopic t in found.topics)
          PathChapter(
            id: t.id,
            title: t.title,
            topic: t,
            steps: [
              for (int i = 0; i < t.lessons.length; i++) ReadStep(t, i),
              ?_check('$name/${t.id}', const []),
            ],
          ),
      ],
    );
  }
  return null;
}

/// A path's picture and its colours.
typedef _Picture = ({String art, List<Color>? tone});

/// The picture the document's [path] names, or null.
_Picture? _pictureOf(Object? path) {
  if (path is! Map) return null;
  final String? art = pathArtRef(path['art']);
  return art == null ? null : (art: art, tone: pathTone(path['tone']));
}

/// The picture [config] gives a path, or null.
_Picture? _pictureIn(RemoteConfig config, String group, String name) {
  final Object? all = config.part('paths')[group];
  return _pictureOf(all is Map ? all[name] : null);
}

/// The pictures the build ships with: every path's, its signs, and those of
/// the steps that are told (story.dart).
Iterable<String> pathArtCarried() sync* {
  for (final String group in const ['subjects', 'skills']) {
    final Object? all = Remote.embedded.part('paths')[group];
    if (all is! Map) continue;
    for (final Object? path in all.values) {
      if (path is! Map) continue;
      yield* [?pathArtRef(path['art']), ?signRef(path['sign'])];
      if (path['chapters'] case final List<Object?> chapters) {
        for (final Object? c in chapters) {
          if (c is Map) yield* [?signRef(c['sign'])];
        }
      }
    }
  }
  yield* storyPictures(Remote.embedded.part('steps'));
}

/// A sign as the document names it, or null for anything else.
String? signRef(Object? raw) =>
    raw is String && _sign.hasMatch(raw) ? raw : null;

final RegExp _sign = RegExp(r'^signs/[a-z0-9-]+\.webp$');

/// A picture of a path as the document names it, or null for anything else.
String? pathArtRef(Object? raw) =>
    raw is String && _art.hasMatch(raw) ? raw : null;

final RegExp _art = RegExp(r'^paths/[a-z0-9-]+\.webp$');

/// How many colours a picture is told by (tool/paths/pictures.py).
const int kPathTones = 6;

/// A picture's colours as the document writes them (`["#241006", …]`, from
/// its top to its foot), or null for anything else.
List<Color>? pathTone(Object? raw) {
  if (raw is! List || raw.length != kPathTones) return null;
  final List<Color> out = [];
  for (final Object? c in raw) {
    final Color? colour = _colourOf(c);
    if (colour == null) return null;
    out.add(colour);
  }
  return out;
}

/// A colour as the document writes one (`"#241006"`), or null.
Color? _colourOf(Object? raw) => raw is String && _colour.hasMatch(raw)
    ? Color(0xFF000000 | int.parse(raw.substring(1), radix: 16))
    : null;

final RegExp _colour = RegExp(r'^#[0-9a-fA-F]{6}$');

LearnPath? _read(Skill? skill, String name, Object? raw, _Picture? carried) {
  if (raw is! Map || raw['chapters'] is! List) return null;
  final String id = skill == null ? name : 'skill.$name';
  final Set<String> taken = {};
  final Set<String> shelved = {};
  final Set<String> named = namedOn(raw);
  final List<PathChapter> chapters = [];
  for (final Object? c in raw['chapters'] as List) {
    if (c is! Map || c['id'] is! String || c['steps'] is! List) continue;
    // What it is walked by on the builds that know how to tell a step
    // (`walk`); the others, and this one where it can take none of it, go by
    // its `steps`.
    List<PathStep> read(Object? list) => [
      if (list is List)
        for (final Object? s in list)
          if (_step(skill == null ? name : null, s, named)
              case final PathStep step when !taken.contains(step.id))
            step,
    ];
    final List<PathStep> walk = read(c['walk']);
    final Set<String> mine = {};
    final List<PathStep> steps = [
      for (final PathStep s in walk.isEmpty ? read(c['steps']) : walk)
        if (mine.add(s.id)) s,
    ];
    if (steps.isEmpty) continue;
    taken.addAll(mine);
    chapters.add(
      PathChapter(
        id: c['id'] as String,
        title: c['title'],
        steps: [...steps, ?_check('$id/${c['id']}', steps)],
        shade: skill == null ? _colourOf(c['shade']) : null,
        sign: signRef(c['sign']),
        beside: [
          if (c['beside'] case final List<Object?> beside)
            for (final Object? b in beside) ?_aside(b, steps.length),
        ],
        books: [
          if (c['books'] case final List<Object?> books)
            for (final Object? b in books)
              if (_book(b) case final CardBook book when shelved.add(book.id))
                book,
        ],
      ),
    );
  }
  if (chapters.isEmpty) return null;
  final _Picture? picture = _pictureOf(raw) ?? carried;
  return LearnPath(
    id: id,
    name: name,
    skill: skill,
    line: raw['line'],
    art: picture?.art,
    tone: picture?.tone,
    sign: signRef(raw['sign']) ?? _signIn(Remote.embedded, skill, name),
    chapters: chapters,
    deeper: _deeper(skill, name, chapters, taken, shelved, named),
  );
}

/// The sign [config] gives a path, or null.
String? _signIn(RemoteConfig config, Skill? skill, String name) {
  final Object? all = config.part(
    'paths',
  )[skill == null ? 'subjects' : 'skills'];
  final Object? path = all is Map ? all[name] : null;
  return path is Map ? signRef(path['sign']) : null;
}

/// A course beside a chapter of [steps] steps, as the document writes it:
/// `{"course": "economics-price-tricks", "after": 3}`.
PathAside? _aside(Object? raw, int steps) {
  if (raw is! Map || raw['course'] is! String) return null;
  final Course? course = courseById(raw['course'] as String);
  final Object? after = raw['after'];
  return course == null
      ? null
      : (course: course, after: after is int ? after.clamp(1, steps) : steps);
}

/// A step as the document writes it: `pricing_tricks`, `pricing_tricks/2`,
/// `economics.pricing_tricks`, `course:<id>`, `step:<name>`, or cards named
/// one by one.
/// [named] are the cards the path's steps name one by one: its themes leave
/// them for the end, or a reader would meet them twice.
PathStep? _step(String? topicKey, Object? raw, Set<String> named) {
  if (raw is Map) {
    final Object? id = raw['id'], cards = raw['cards'];
    if (id is! String || cards is! List) return null;
    final Set<Object?> ids = cards.toSet();
    final List<Pill> found = [
      for (final Pill p in PillBank.live)
        if (ids.contains(p.id)) p,
    ]..sort((a, b) => cards.indexOf(a.id).compareTo(cards.indexOf(b.id)));
    if (found.length < 3) return null;
    final String title = remoteText(raw['title'], 'en', max: 120) ?? id;
    return CardsStep.named(
      id,
      raw['title'],
      CardPath(
        genre: Genre('thinking.$id', title, const []),
        topicKey: topicKeyForName(found.first.topic) ?? 'thinking',
        cards: found,
      ),
    );
  }
  if (raw is! String) return null;
  if (raw.startsWith('course:')) {
    final Course? course = courseById(raw.substring(7));
    return course == null ? null : LessonsStep(course);
  }
  if (raw.startsWith('step:')) {
    final PathAct? act = actById(raw.substring(5), 'en');
    return act == null ? null : ActStep(act);
  }
  final List<String> at = raw.split('/');
  final String id = at[0].contains('.') || topicKey == null
      ? at[0]
      : '$topicKey.${at[0]}';
  final Genre? genre = genreById(id);
  final int part = at.length > 1 ? int.tryParse(at[1]) ?? 0 : 1;
  if (genre == null) return null;
  final List<CardPath> parts = _parts(genre, named);
  return part >= 1 && part <= parts.length ? CardsStep(parts[part - 1]) : null;
}

/// The questions of a chapter: its own, where the document has some for it;
/// else its steps' cards that have a right answer, and, where they are fewer
/// than asked, others of the same themes.
CheckStep? _check(String id, List<PathStep> steps) {
  final int ask = kPathQuestions.value;
  if (ask == 0) return null;
  final int own = asksOf(id.substring(id.lastIndexOf('/') + 1), 'en').length;
  if (own >= math.min(3, ask)) return CheckStep(id, const [], own: own);
  final List<Pill> cards = [], more = [];
  for (final PathStep s in steps) {
    if (s is! CardsStep) continue;
    cards.addAll(s.cards.where((p) => p.isGraded));
    if (s.title != null) continue;
    more.addAll(
      (cardsByGenre(PillBank.live)[s.path.genre.id] ?? const []).where(
        (p) => p.isGraded && !s.cards.contains(p),
      ),
    );
  }
  if (cards.length < ask) cards.addAll(more);
  return cards.length < math.min(3, ask) ? null : CheckStep(id, cards);
}

/// What comes after the last chapter: the further parts of the path's
/// themes, one round after the other, each harder; then, for a subject, the
/// themes, the courses and the books no chapter names.
PathChapter? _deeper(
  Skill? skill,
  String name,
  List<PathChapter> chapters,
  Set<String> taken,
  Set<String> shelved,
  Set<String> named,
) {
  final List<Genre> themes = [
    for (final PathChapter c in chapters)
      for (final PathStep s in c.steps)
        if (s is CardsStep && s.title == null) s.path.genre,
    if (skill == null) ...?kGenres[name],
    if (skill != null)
      for (final String id in skill.genres) ?genreById(id),
  ];
  final Set<String> seen = {};
  themes.retainWhere((g) => seen.add(g.id));
  final List<PathStep> steps = [
    for (int part = 0; part < kPathParts; part++)
      for (final Genre g in themes)
        if (_parts(g, named) case final List<CardPath> parts
            when part < parts.length)
          if (taken.add('${g.id}/${part + 1}')) CardsStep(parts[part]),
  ];
  final List<CardBook> books = [
    if (skill == null)
      for (final CardBook b in _books())
        if (b.first.topic == kTopics[name]?.name && shelved.add(b.id)) b,
  ];
  if (steps.isEmpty && books.isEmpty) return null;
  return PathChapter(id: kDeeper, title: null, steps: steps, books: books);
}

// What the paths are made of, sorted once for all of them.
final Map<String, List<CardPath>> _partsMade = {};
List<CardBook>? _booksMade;

/// The tens of [genre] on a path whose own steps name [named].
List<CardPath> _parts(Genre genre, Set<String> named) {
  final Set<String> last = {
    for (final Pill p in cardsByGenre(PillBank.live)[genre.id] ?? const [])
      if (named.contains(p.id)) p.id,
  };
  return _partsMade['${genre.id} ${last.join(' ')}'] ??= partsOf(
    genre,
    genre.id.split('.').first,
    PillBank.live,
    last: last,
  );
}

/// Every book, in the order of their names: the week's turn is the shelves'.
List<CardBook> _books() =>
    _booksMade ??= booksOf(PillBank.live, today: DateTime(2026));

CardBook? _book(Object? id) {
  for (final CardBook b in _books()) {
    if (b.id == id) return b;
  }
  return null;
}

// ── How far the reader is ──────────────────────────────────────────────

/// How the reader did on a chapter's questions: [right] of [of].
typedef PathScore = ({int right, int of});

/// The paths as one reader has walked them.
class PathReader {
  PathReader(this.app);

  final AppState app;

  /// How many of [step]'s cards or lessons are behind the reader.
  int read(PathStep step) => switch (step) {
    CardsStep(:final cards) =>
      cards.where((p) => app.seenIds.contains(p.id)).length,
    LessonsStep(:final course) => CourseProgress.instance.doneIn([
      for (final Lesson l in course.lessons) l.id,
    ]),
    // Nothing is kept halfway through one.
    ActStep(:final act) =>
      app.pathMarks.containsKey('done:${step.id}') ? act.count : 0,
    ReadStep(:final topic, :final at) => topic.isDone(at) ? 1 : 0,
    CheckStep() => score(step)?.right ?? 0,
  };

  int of(PathStep step) => switch (step) {
    CardsStep(:final cards) => cards.length,
    LessonsStep(:final course) => course.lessons.length,
    ActStep(:final act) => act.count,
    ReadStep() => 1,
    CheckStep(:final int many) => math.min(many, kPathQuestions.value),
  };

  /// A step read to its end stays done, though the bank changes its cards
  /// after ([settle]).
  bool isDone(PathStep step) => switch (step) {
    CheckStep() => score(step) != null,
    _ => app.pathMarks.containsKey('done:${step.id}') || read(step) == of(step),
  };

  /// The mark of [kind] on [check]. A chapter with questions of its own asks
  /// the same ones on every path it stands on: answered on one, answered on
  /// all.
  String? _markOf(String kind, CheckStep check) =>
      (check.own > 0 ? app.pathMarks['$kind:${check.chapter}'] : null) ??
      app.pathMarks['$kind:${check.id}'];

  /// How the reader did on [step], the last time: a chapter's questions, or
  /// something to do that has right answers. Null before they took it, and on
  /// what has none.
  PathScore? score(PathStep step) {
    final String? mark = step is CheckStep
        ? _markOf('check', step)
        : app.pathMarks[step.id];
    final List<String>? said = mark?.split('/');
    if (said == null || said.length != 2) return null;
    final int? right = int.tryParse(said[0]), of = int.tryParse(said[1]);
    return right == null || of == null ? null : (right: right, of: of);
  }

  /// How far [step] is, of 1.
  double share(PathStep step) => isDone(step)
      ? 1
      : step is CheckStep
      ? 0
      : read(step) / of(step);

  int doneIn(PathChapter chapter) => chapter.steps.where(isDone).length;

  /// How far [chapter] is, of 1.
  double shareOf(PathChapter chapter) => chapter.steps.isEmpty
      ? 0
      : chapter.steps.fold<double>(0, (sum, s) => sum + share(s)) /
            chapter.steps.length;

  bool isWhole(PathChapter chapter) =>
      chapter.steps.every((s) => isDone(s) || cameLater(chapter, s));

  /// Whether [step] was put in [chapter] after the reader had walked it to
  /// its questions: it is there for them, and holds nothing back. One they
  /// went past to answer first ([answered]) is still to take.
  bool cameLater(PathChapter chapter, PathStep step) =>
      step is ActStep &&
      !isDone(step) &&
      chapter.steps.any(
        (s) =>
            s is CheckStep &&
            isDone(s) &&
            !(_markOf('past', s)?.split(' ').contains(step.id) ?? false),
      );

  /// Whether the path is walked to its end, [LearnPath.deeper] aside.
  bool isFinished(LearnPath path) => path.chapters.every(isWhole);

  /// Whether the reader has begun it: anything of it taken up from the path,
  /// or a step done.
  bool isBegun(LearnPath path) =>
      app.pathMarks.containsKey('follow:${path.id}') || path.steps.any(isDone);

  /// Whether the free plan stops at [step]: its first cards are open, and
  /// the rest is Astute+'s.
  bool isLocked(LearnPath path, PathStep step) {
    if (app.isPlus || isDone(step)) return false;
    if (step is CheckStep) {
      return !path.chapters
          .firstWhere((c) => c.steps.contains(step))
          .steps
          .every((s) => s is CheckStep || path.isFree(s) || isDone(s));
    }
    return !path.isFree(step);
  }

  /// Whether this reader takes a path in its order, a step at a time.
  bool get inOrder => !app.isPlus && kPathInOrder.on(app.remoteHere);

  /// Whether [step] waits for its turn: on the free plan a step opens once
  /// the ones before it are done. What the reader has done stays open, and
  /// so does what they had begun.
  bool isWaiting(LearnPath path, PathStep step) {
    // A topic's lessons are the plan's to open, each on its own.
    if (step is ReadStep || path.whole != null) return false;
    if (!inOrder || isDone(step) || _begun(step)) return false;
    int before = 0;
    for (final PathChapter c in path.everyChapter) {
      for (final PathStep s in c.steps) {
        if (s.id == step.id) return false;
        if (isDone(s) || cameLater(c, s)) continue;
        if (++before > kPathAhead.value) return true;
      }
    }
    return false;
  }

  /// Whether all of [chapter] waits for its turn: a chapter of books alone
  /// is always open.
  bool isShut(LearnPath path, PathChapter chapter) =>
      chapter.steps.isNotEmpty &&
      chapter.steps.every((s) => isWaiting(path, s));

  /// Whether the reader opened [step] themselves and read some of it: cards
  /// that came up in a day of theirs begin nothing.
  bool _begun(PathStep step) => switch (step) {
    CardsStep() =>
      read(step) > 0 &&
          app.pathsOpened.any(
            (raw) => switch (parseOpenedPath(raw)) {
              final OpenedPath o => '${o.genre}/${o.part}' == step.id,
              null => false,
            },
          ),
    LessonsStep() => read(step) > 0,
    ActStep() || ReadStep() || CheckStep() => false,
  };

  /// What to do next: the step begun last and left halfway, or the first
  /// not done; past the last chapter, the first of [LearnPath.deeper]. Null
  /// when nothing is left. Where the path is taken in order, a step begun
  /// out of its turn is not where it goes on: past its first cards it is
  /// Astute+'s, and the way led to the offer with a free step still to do.
  PathStep? next(LearnPath path) {
    for (final String raw in app.pathsOpened) {
      final OpenedPath? opened = parseOpenedPath(raw);
      if (opened == null) continue;
      final String id = '${opened.genre}/${opened.part}';
      for (final PathStep s in path.steps) {
        if (s.id == id &&
            !isDone(s) &&
            read(s) > 0 &&
            !(inOrder && isLocked(path, s))) {
          return s;
        }
      }
    }
    for (final PathChapter c in path.chapters) {
      for (final PathStep s in c.steps) {
        if (!isDone(s) && !cameLater(c, s)) return s;
      }
    }
    for (final PathStep s in path.deeper?.steps ?? const <PathStep>[]) {
      if (!isDone(s)) return s;
    }
    return null;
  }

  /// The chapter [step] is in.
  PathChapter chapterOf(LearnPath path, PathStep step) =>
      path.everyChapter.firstWhere((c) => c.steps.any((s) => s.id == step.id));

  /// The chapter the reader is in: the next step's, or the last.
  PathChapter chapterNow(LearnPath path) {
    final PathStep? step = next(path);
    return step == null ? path.chapters.last : chapterOf(path, step);
  }

  /// When the reader last took [path] up, in seconds since the epoch; 0 if
  /// they never did.
  int followedAt(LearnPath path) =>
      int.tryParse(app.pathMarks['follow:${path.id}'] ?? '') ?? 0;

  /// Writes down that [step] was done, and how it went where it has right
  /// answers.
  void finish(ActStep step, {PathScore? score}) => app.markPaths({
    'done:${step.id}': '1',
    if (score != null) step.id: '${score.right}/${score.of}',
  });

  /// Writes down how the questions of [check] went, one after the other; and,
  /// the first time, the steps of the chapter the reader went past to get to
  /// them, as one with Astute+ can.
  void answered(CheckStep check, List<bool> right) {
    final int cut = math.max(0, check.id.lastIndexOf('/'));
    final String past = [
      if (score(check) == null)
        for (final PathChapter c
            in pathById(check.id.substring(0, cut))?.chapters ??
                const <PathChapter>[])
          if (c.id == check.chapter)
            for (final PathStep s in c.steps)
              if (s is ActStep && !isDone(s)) s.id,
    ].join(' ');
    app.markPaths({
      for (final (String kind, String said) in [
        ('check', '${right.where((r) => r).length}/${right.length}'),
        if (past.isNotEmpty) ('past', past),
      ]) ...{
        '$kind:${check.id}': said,
        if (check.own > 0) '$kind:${check.chapter}': said,
      },
    });
  }

  /// Writes down the steps of [path] read to their end.
  void settle(LearnPath path) => app.markPaths({
    for (final PathChapter c in path.everyChapter)
      for (final PathStep s in c.steps)
        if (s is! CheckStep &&
            s is! ActStep &&
            !app.pathMarks.containsKey('done:${s.id}') &&
            read(s) == of(s))
          'done:${s.id}': '1',
  });

  /// The reader takes [path] up, now.
  void follow(LearnPath path) => app.followPath(path.id);

  /// The questions of [check], for the [turn]th time the reader takes them:
  /// from every part of the chapter, others each time.
  List<Pill> questions(CheckStep check, {int turn = 0}) {
    final int count = of(check);
    final List<Pill> all = [...check.cards]
      ..shuffle(math.Random(Object.hashAll(check.id.codeUnits) + turn));
    // One a theme, round and round, so no step is left out.
    final Map<String, List<Pill>> byTheme = {};
    for (final Pill p in all) {
      byTheme.putIfAbsent(p.genre, () => []).add(p);
    }
    final List<Pill> out = [];
    for (int round = 0; out.length < count; round++) {
      final int before = out.length;
      for (final List<Pill> cards in byTheme.values) {
        if (round < cards.length && out.length < count) out.add(cards[round]);
      }
      if (out.length == before) break;
    }
    return out;
  }
}

/// The paths a reader follows, first the ones taken up, the latest first;
/// then the ones they said they want, a skill and a subject in turn; [limit]
/// of them, none finished. Two of them can come to the same step next — a
/// skill's path is made of the subjects' chapters — and then the later one
/// waits, or the page would say the same thing twice.
List<LearnPath> yourPaths(
  AppState app,
  List<String> subjects, {
  int limit = 3,
}) {
  final PathReader reader = PathReader(app);
  final List<LearnPath> taken = [
    for (final LearnPath p in [...everySubjectPath(), ...everySkillPath()])
      if (reader.followedAt(p) > 0) p,
  ]..sort((a, b) => reader.followedAt(b).compareTo(reader.followedAt(a)));
  final List<LearnPath> skills = [
    for (final String key in app.skills)
      if (Skill.of(key) case final Skill s) ?skillPath(s),
  ];
  final List<LearnPath> themes = [
    for (final String key in subjects) ?subjectPath(key),
  ];
  final Set<String> seen = {}, steps = {};
  return [
    for (final LearnPath p in [
      ...taken,
      for (int i = 0; i < math.max(skills.length, themes.length); i++) ...[
        if (i < skills.length) skills[i],
        if (i < themes.length) themes[i],
      ],
    ])
      if (seen.add(p.id) && !reader.isFinished(p))
        if (reader.next(p) case final PathStep s when steps.add(s.id)) p,
  ].take(limit).toList();
}
