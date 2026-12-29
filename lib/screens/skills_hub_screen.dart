/// Skills as a way to grow, beside the subjects: what the reader can do,
/// not only what they know (the owner's design, lib/retention/skills_v2.dart).
///
/// One skill's page: the step the reader stands on, the few cards of the
/// day, its reasoning moves, a book chosen for it
/// (`remote/books/skills.json`, editable from the server), a course, and
/// all its cards.
///
/// Levels are the Astute score's own (lib/data/levels.dart), worked out from
/// each skill's score: the same names, the same steps, so a skill's level
/// and the reader's level read alike.
library;

import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart' show mergeSort;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../analytics.dart';
import '../courses/course_progress.dart';
import '../courses/courses.dart';
import '../courses/courses_screen.dart' show openCourse;
import '../courses/course_box.dart' show CourseBox, SubjectObject;
import '../courses/lesson_stops.dart' show CourseObject;
import '../data/books.dart';
import '../data/genre_names.dart';
import '../data/genres.dart' show Genre, genreById;
import '../data/learn_for.dart';
import '../data/levels.dart';
import '../data/pill_bank.dart';
import '../data/skill_levels.dart';
import '../data/skill_scores.dart';
import '../data/skills.dart';
import '../data/themed_shelves.dart' show shelfHash;
import '../data/topics.dart' show inkOn, kTopics;
import '../explore/blocks/core/books_block.dart'
    show BookCover, bookTitleOf, openBookPage, openLibrary;
import '../explore/blocks/core/learn_block.dart' show openMiniCourses;
import '../explore/blocks/core/held.dart';
import '../explore/blocks/core/learn_block.dart' show learnShelf;
import '../explore/blocks/core/learn_for_block.dart'
    show coursesForSkill, pathsForSkill;
import '../explore/blocks/core/paths_block.dart' show courseSeed, CardPath;
import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../paths/path_view.dart' show PathView;
import '../paths/paths.dart';
import '../remote/knobs.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/balanced_text.dart';
import '../widgets/explore/card_tiles.dart';
import '../widgets/explore/first_shelves.dart' show ShelfLink;
import '../widgets/move_words.dart';
import '../widgets/sheet_actions.dart' show SheetPrimary;
import '../widgets/skill_score.dart';
import '../widgets/training.dart' show pickedSkills;
import '../widgets/fit_text.dart' show FitText;
import '../widgets/premium.dart' show requirePlus;
import '../widgets/quick_return.dart' show BackHeaderPage;
import '../widgets/ui.dart' show BackCircle, ScreenView;
import 'card_path_screen.dart';
import 'deck_viewer_screen.dart';
import 'pill_list_screen.dart';

/// A skill as the reader stands in it: its score, the level the score has
/// reached, and how far the next one is.
class SkillStanding {
  SkillStanding(this.skill, this.score)
    : level = levelAt(score.now, answers: score.answers);

  final Skill skill;
  final SkillScore score;
  final int level;

  bool get top => level >= kScoreLevels.length - 1;

  /// Answers still needed before any level is given.
  int get answersLeft => math.max(0, kLevelAnswers - score.answers);

  /// Points to the next level.
  int get pointsLeft =>
      top ? 0 : math.max(0, kScoreLevels[level + 1].from - score.now);

  /// How far through the level, 0 to 1.
  double get progress {
    if (answersLeft > 0) return score.answers / kLevelAnswers;
    if (top) return 1;
    final int from = kScoreLevels[level].from;
    final int to = kScoreLevels[level + 1].from;
    return ((score.now - from) / (to - from)).clamp(0.0, 1.0);
  }

  /// The level's name, or the next one's while none is given yet.
  String name(BuildContext context) =>
      context.l10n.scoreLevel(kScoreLevels[answersLeft > 0 ? 0 : level].id);

  /// What the next level asks, in a line.
  String toNext(BuildContext context) {
    final l = context.l10n;
    if (answersLeft > 0) {
      return l.levelAnswersTo(answersLeft, l.scoreLevel(kScoreLevels[1].id));
    }
    if (top) return l.levelTop;
    return l.levelPointsTo(
      pointsLeft,
      l.scoreLevel(kScoreLevels[level + 1].id),
    );
  }
}

/// Every skill as the reader stands in it: the picked ones first, each part
/// by score.
List<SkillStanding> skillStandings(AppState app) {
  final ScoreBook book = scoreBookOf(app);
  final List<Skill> picked = pickedSkills(app);
  int byScore(SkillStanding a, SkillStanding b) =>
      b.score.now.compareTo(a.score.now);
  final List<SkillStanding> mine = [
    for (final Skill s in picked) SkillStanding(s, book.of(s)),
  ]..sort(byScore);
  final List<SkillStanding> rest = [
    for (final Skill s in Skill.values)
      if (!picked.contains(s)) SkillStanding(s, book.of(s)),
  ]..sort(byScore);
  return [...mine, ...rest];
}

/// A skill's mark on its own, in its colour: nothing drawn behind it.
class SkillDisc extends StatelessWidget {
  const SkillDisc({super.key, required this.skill, required this.size});

  final Skill skill;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: SkillGlyph(skill, skill.mark(context.p.isDark), weight: 1.75),
  );
}

/// A soft lift on paper, none at night: filled, never outlined.
List<BoxShadow> cardShadow(Palette p) => p.isDark
    ? const []
    : [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ];

// ------------------------------------------------------------ one skill

/// One skill's page, in the order a reader needs it (owner, 21 December
/// 2026): what it is and the step they stand on, the one thing to do today,
/// what it trains — each move a tile with a question of its own — a book and
/// a course to go deeper, and all its cards last. Where each part stands,
/// and how much it shows, is the server's to change.
class SkillScreen extends StatefulWidget {
  const SkillScreen({
    super.key,
    required this.app,
    required this.skill,
    this.progress = false,
    this.fromRecord = false,
    this.chapter,
  });

  /// The chapter of its path the page opens on (see [PathView.chapter]).
  final String? chapter;

  /// Whether the library was opened from the record under it, so the way
  /// to the record is the way back.
  final bool fromRecord;

  final AppState app;
  final Skill skill;

  /// Whether the page is the reader's record in the skill (from Your
  /// journey: the score, its month, each move) and not the skill's library
  /// (from everywhere else: today's cards, its cards, books and courses).
  final bool progress;

  /// How thick the mark at the head is drawn, in hundredths of a unit of
  /// its 22-unit grid.
  static const RemoteNumber kMarkLine = RemoteNumber(
    'skills.markLine',
    fallback: 190,
    min: 80,
    max: 260,
  );

  /// The head of a skill's pages. 2: its name large, from the left as all
  /// under it is, and its mark large in its own colour beside it, on the
  /// page's ground; 1: the same on the skill's flat colour, with the reader's
  /// level; 0: a small mark over the name, in the middle.
  static const RemoteNumber kPageHead = RemoteNumber(
    'skills.pageHead',
    fallback: 0,
    min: 0,
    max: 2,
  );

  /// How strong the light of the skill's colour is at the head of its
  /// pages, in hundredths; 0, none.
  static const RemoteNumber kLight = RemoteNumber(
    'skills.light',
    fallback: 0,
    min: 0,
    max: 70,
  );

  /// How many of the skill's themes the reader's record names.
  static const RemoteNumber kPageTopics = RemoteNumber(
    'skills.pageTopics',
    fallback: 6,
    min: 0,
    max: 6,
  );

  /// A skill has two pages, what there is, and how it is going; off, one page holds both.
  static const RemoteFlag kTwoPages = RemoteFlag(
    'skills.twoPages',
    fallback: true,
  );

  static Future<void> open(
    BuildContext context,
    AppState app,
    Skill skill, {
    required String from,
    String? chapter,
  }) {
    HapticFeedback.selectionClick();
    Analytics.capture('skill page opened', {'skill': skill.name, 'from': from});
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SkillScreen(
          app: app,
          skill: skill,
          progress: from.startsWith('journey'),
          fromRecord: from == 'skill record',
          chapter: chapter,
        ),
      ),
    );
  }

  /// How many of the skill's cards its page shows in a row, before all of
  /// them; 0 shows no row.
  static const RemoteNumber kPageCards = RemoteNumber(
    'skills.pageCards',
    fallback: 20,
    min: 0,
    max: 40,
  );

  /// How many cards the day's training holds.
  static const RemoteNumber kDayCards = RemoteNumber(
    'skills.dayCards',
    fallback: 5,
    min: 2,
    max: 10,
  );

  /// How many books and courses are shown before See all.
  static const RemoteNumber kPageBooks = RemoteNumber(
    'skills.pageBooks',
    fallback: 8,
    min: 0,
    max: 12,
  );
  static const RemoteNumber kPageCourses = RemoteNumber(
    'skills.pageCourses',
    fallback: 8,
    min: 0,
    max: 12,
  );

  /// How wide the skill's mark is at the head of its page.
  static const RemoteNumber kMarkWide = RemoteNumber(
    'skills.markWide',
    fallback: 54,
    min: 24,
    max: 120,
  );

  /// How large the score is written over its month.
  static const RemoteNumber kScoreSize = RemoteNumber(
    'skills.scoreSize',
    fallback: 88,
    min: 48,
    max: 120,
  );

  /// How tall the month's line is under the score; 0 takes it away.
  static const RemoteNumber kLineTall = RemoteNumber(
    'skills.lineTall',
    fallback: 176,
    min: 0,
    max: 240,
  );

  /// The answers a move needs before it can be called the blind spot.
  static const RemoteNumber kBlindAnswers = RemoteNumber(
    'skills.blindAnswers',
    fallback: 4,
    min: 2,
    max: 20,
  );

  /// Where each part stands on the page, the lowest first; 0 leaves it out.
  /// The path first (lib/paths/): what to do, in order, and what comes next.
  static const RemoteNumber kAtPath = RemoteNumber(
    'skills.atPath',
    fallback: 1,
    min: 0,
    max: 9,
  );
  static const RemoteNumber kAtToday = RemoteNumber(
    'skills.atToday',
    fallback: 0,
    min: 0,
    max: 9,
  );
  static const RemoteNumber kAtMoves = RemoteNumber(
    'skills.atMoves',
    fallback: 2,
    min: 0,
    max: 9,
  );
  static const RemoteNumber kAtBooks = RemoteNumber(
    'skills.atBooks',
    fallback: 3,
    min: 0,
    max: 9,
  );

  /// The courses are steps of the path since it stands on the page
  /// ([kAtPath]): a shelf of them again would say the same thing twice.
  static const RemoteNumber kAtCourses = RemoteNumber(
    'skills.atCourses',
    fallback: 0,
    min: 0,
    max: 9,
  );
  static const RemoteNumber kAtCards = RemoteNumber(
    'skills.atCards',
    fallback: 2,
    min: 0,
    max: 9,
  );

  @override
  State<SkillScreen> createState() => _SkillScreenState();
}

/// One of the skill's moves as its tile shows it.
class _Move {
  const _Move(this.move, this.cards, this.read);

  final Principle move;

  /// Its cards, the unread first, in the day's order.
  final List<Pill> cards;
  final int read;
}

/// The cards that train [skill]: the unread first, those that train it most
/// closely before the rest, in the day's own order.
List<Pill> _skillCards(AppState app, Skill skill) {
  final List<Pill> fresh = learnForCards(
    skill,
    app.today,
    app.seenIds,
    count: 1 << 20,
  );
  final Set<String> unread = {for (final Pill p in fresh) p.id};
  // The nearest to the skill first (learnForCards), whatever move they
  // train: moves first put a heart operation at the head of Persuasion.
  return [
    ...fresh,
    for (final Pill p in PillBank.live)
      if (p.book == null &&
          p.place == null &&
          app.seenIds.contains(p.id) &&
          !unread.contains(p.id) &&
          skill.trains(p))
        p,
  ];
}

/// The day's training of [skill]: the same cards all day, on its own page
/// and on the page of them all, so what is read of them counts up to the
/// end.
List<Pill> _dayCards(AppState app, Skill skill, [List<Pill>? cards]) => held(
  app,
  'skill-day:${skill.name}',
  () => (cards ?? _skillCards(app, skill))
      .where((p) => !app.seenIds.contains(p.id))
      .take(SkillScreen.kDayCards.value)
      .toList(),
);

class _SkillScreenState extends State<SkillScreen> {
  AppState get app => widget.app;
  Skill get skill => widget.skill;

  /// The cards that train the skill, in the order the page opened with: one
  /// read stays in its place, marked.
  late final List<Pill> _cards = _skillCards(app, skill);

  int _readWhen = -1;
  List<_Move> _movesKept = const [];

  @override
  void initState() {
    super.initState();
    CourseProgress.instance.load();
  }

  /// The day's few.
  List<Pill> get _today => _mixed(_dayCards(app, skill, _cards));

  /// [cards] with no two of a colour side by side where there is a choice.
  static List<Pill> _mixed(List<Pill> cards) {
    final List<Pill> left = [...cards];
    final List<Pill> laid = [];
    while (left.isNotEmpty) {
      final int i = laid.isEmpty
          ? 0
          : left.indexWhere((c) => c.color != laid.last.color);
      laid.add(left.removeAt(math.max(0, i)));
    }
    return laid;
  }

  List<_Move> get _moves {
    if (_readWhen == app.seenIds.length) return _movesKept;
    _readWhen = app.seenIds.length;
    final int day = app.today.difference(DateTime(2026)).inDays;
    return _movesKept = [
      for (final Principle m in skill.moves.where((m) => m.isReal).take(4))
        if (_moveOf(m, day) case final _Move move when move.cards.length > 2)
          move,
    ];
  }

  _Move _moveOf(Principle m, int day) {
    final List<Pill> all = [
      for (final Pill c in PillBank.live)
        if (c.principle == m && c.book == null && c.place == null) c,
    ];
    final Map<String, int> rank = {
      for (final Pill c in all) c.id: shelfHash('$day:${c.id}'),
    };
    all.sort((a, b) => rank[a.id]!.compareTo(rank[b.id]!));
    final List<Pill> unread = [
      for (final Pill c in all)
        if (!app.seenIds.contains(c.id)) c,
    ];
    // The tile asks the first one: a question short enough to be read whole.
    final int short = unread.indexWhere((c) => c.question.length <= 90);
    if (short > 0) unread.insert(0, unread.removeAt(short));
    return _Move(m, [
      ...unread,
      for (final Pill c in all)
        if (app.seenIds.contains(c.id)) c,
    ], all.length - unread.length);
  }

  void _push(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  void _train(List<Pill> deck, int at) {
    Analytics.capture('skill trained', {'skill': skill.name});
    _push(
      DeckViewerScreen(
        app: app,
        deck: deck,
        title: context.l10n.skillName(skill.name),
        initialIndex: at,
        countsAsRead: true,
        source: 'skill',
      ),
    );
  }

  /// The way to the reader's record, Your journey's own, and so Astute+'s:
  /// on the free plan it is locked and opens the plans.
  Widget _toRecord(BuildContext context, SkillStanding s) {
    final p = context.p;
    final l = context.l10n;
    final bool locked = !app.isPlus && !widget.fromRecord;
    final bool begun = s.score.answers > 0;
    Widget? line = begun
        ? CustomPaint(
            size: const Size(84, 44),
            painter: _MonthPainter(
              days: s.score.days,
              day: null,
              drawn: 1,
              tone: skill.mark(p.isDark),
              ink: p.ink,
              page: p.surface,
              rtl: Directionality.of(context) == TextDirection.rtl,
              small: true,
            ),
          )
        : null;
    if (line != null && locked) {
      line = ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: line,
      );
    }
    void open() => SkillScreen.open(context, app, skill, from: 'journey skill');
    return _PageDoor(
      key: const ValueKey('skill-record'),
      title: l.yourJourney,
      line: begun && !locked
          ? '${scoreNumber(context, s.score.now)} · ${s.name(context)}'
          : '${l.skillMoves} · ${l.journeyTopics}',
      art: line,
      locked: locked,
      onTap: () => widget.fromRecord
          ? Navigator.of(context).pop()
          : requirePlus(context, app, open, source: 'journey'),
    );
  }

  /// The way to the skill's cards, books and courses, two of its books
  /// standing for them.
  Widget _toLibrary(BuildContext context) {
    final l = context.l10n;
    final List<CardBook> books = booksForSkill(
      skill,
      booksOf(PillBank.live, today: app.today),
    ).take(2).toList();
    return _PageDoor(
      key: const ValueKey('skill-library'),
      title: l.skillCards,
      line: '${l.learnBooksTitle} · ${l.learnCoursesTitle}',
      art: books.length < 2
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                BookCover(book: books[0], width: 36),
                const SizedBox(width: 6),
                BookCover(book: books[1], width: 36),
              ],
            ),
      onTap: () => SkillScreen.open(context, app, skill, from: 'skill record'),
    );
  }

  /// The name of a shelf, set as Explore sets its own (SectionFrame).
  Widget _shelfHead(BuildContext context, String name, {Widget? end}) => Row(
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(
            name,
            style: AppText.body(
              size: 19,
              weight: FontWeight.w700,
              height: 1.15,
              spacing: -0.45,
              color: context.p.ink,
            ),
          ),
        ),
      ),
      ?end,
    ],
  );

  // ── The parts ─────────────────────────────────────────────────────────

  /// The skill's path: its chapters, where the reader is, the next step.
  List<Widget> _pathPart(BuildContext context) {
    final LearnPath? path = skillPath(skill);
    if (path == null || path.chapters.isEmpty) return const [];
    return [
      PathView(
        app: app,
        path: path,
        promise: false,
        side: 0,
        chapter: widget.chapter,
      ),
    ];
  }

  List<Widget> _todayPart(BuildContext context) {
    final List<Pill> deck = _today;
    if (deck.isEmpty) return const [];
    final int next = deck.indexWhere((p) => !app.seenIds.contains(p.id));
    // The day's are done: the next ones, for who wants to go on.
    final List<Pill> more = next >= 0
        ? const []
        : _cards
              .where((p) => !app.seenIds.contains(p.id))
              .take(SkillScreen.kDayCards.value)
              .toList();
    final VoidCallback? go = next >= 0
        ? () => _train(deck, next)
        : more.isEmpty
        ? null
        : () => _train(more, 0);
    final l = context.l10n;
    final int read = deck.where((p) => app.seenIds.contains(p.id)).length;
    if (go == null) return const [];
    return [
      SheetPrimary(
        key: const ValueKey('skill-train'),
        label: next < 0
            ? l.skillTodayMore
            : read > 0
            ? l.pathContinue
            : l.skillTrain,
        onTap: go,
      ),
    ];
  }

  /// The themes the skill is made of, each with its cards and the answers
  /// given on them, right and in all: the ones answered most first.
  List<(Genre, List<Pill>, int, int)> get _topics {
    final Map<String, List<Pill>> by = {};
    for (final Pill c in _cards) {
      if (skill.isCore(c)) (by[c.genre] ??= []).add(c);
    }
    final Map<String, (int, int)> told = {};
    for (final Judgement j in app.judgements) {
      final String? id = j.pillId;
      final Pill? c = id == null ? null : PillBank.byId(id);
      if (c == null || !c.isGraded || !by.containsKey(c.genre)) continue;
      final (int right, int all) = told[c.genre] ?? (0, 0);
      told[c.genre] = (right + (j.correct ? 1 : 0), all + 1);
    }
    final List<(Genre, List<Pill>, int, int)> out = [
      for (final e in by.entries)
        if (genreById(e.key) case final Genre g when e.value.length >= 3)
          (g, e.value, told[e.key]?.$1 ?? 0, told[e.key]?.$2 ?? 0),
    ];
    mergeSort(
      out,
      compare: (a, b) =>
          a.$4 != b.$4 ? b.$4.compareTo(a.$4) : b.$2.length - a.$2.length,
    );
    return out.take(SkillScreen.kPageTopics.value).toList();
  }

  /// The themes on the reader's record: how each is going, and its cards a
  /// tap away.
  List<Widget> _topicsPart(BuildContext context) {
    final l = context.l10n;
    final p = context.p;
    final topics = _topics;
    if (topics.isEmpty) return const [];
    return [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _shelfHead(context, l.journeyTopics),
          const SizedBox(height: 8),
          for (final (int i, (Genre g, List<Pill> cards, int right, int all))
              in topics.indexed) ...[
            if (i > 0)
              SizedBox(
                height: 1,
                child: ColoredBox(color: p.ink.withValues(alpha: 0.08)),
              ),
            Semantics(
              button: true,
              child: GestureDetector(
                key: ValueKey('skill-topic-${g.id}'),
                behavior: HitTestBehavior.opaque,
                onTap: () => _push(
                  PillListScreen(
                    app: app,
                    title: l.themeOf(g),
                    line: l.skillName(skill.name),
                    pills: cards,
                    source: 'skill cards',
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.themeOf(g),
                          style: AppText.body(
                            size: 16,
                            weight: FontWeight.w600,
                            height: 1.2,
                            color: p.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (all > 0)
                        Text(
                          l.answersRightOf(right, all),
                          style: AppText.body(size: 14, color: p.inkMuted),
                        ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: p.inkMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    ];
  }

  List<Widget> _movesPart(BuildContext context) {
    final l = context.l10n;
    final List<_Move> moves = _moves;
    if (moves.isEmpty) return const [];
    return [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _shelfHead(context, l.skillMoves),
          const SizedBox(height: 8),
          _MovesPanel(
            moves: moves,
            skill: skill,
            tallies: _tallies(moves),
            onTap: (m) => _push(
              PillListScreen(
                app: app,
                title: moveName(l, m.move),
                line: moveLine(l, m.move),
                pills: m.cards,
                source: 'move cards',
              ),
            ),
          ),
        ],
      ),
    ];
  }

  /// The answers given on each move's cards, right or not, in the order
  /// they were given.
  Map<Principle, List<bool>> _tallies(List<_Move> moves) {
    final Map<Principle, List<bool>> all = {
      for (final _Move m in moves) m.move: [],
    };
    for (final Judgement j in app.judgements) {
      final String? id = j.pillId;
      final Pill? c = id == null ? null : PillBank.byId(id);
      if (c == null || !c.isGraded) continue;
      all[c.principle]?.add(j.correct);
    }
    return all;
  }

  /// The books and the courses that train it, their covers side by side.
  List<Widget> _deeperPart(BuildContext context) {
    final l = context.l10n;
    final List<CardBook> books = SkillScreen.kAtBooks.value <= 0
        ? const []
        : booksForSkill(
            skill,
            booksOf(PillBank.live, today: app.today),
          ).take(SkillScreen.kPageBooks.value).toList();
    final List<Object> learn = SkillScreen.kAtCourses.value <= 0
        ? const []
        : learnShelf(
            pathsForSkill(skill, today: app.today, read: app.seenIds),
            coursesForSkill(skill),
          ).take(SkillScreen.kPageCourses.value).toList();
    final List<Widget> shelf = [
      for (final CardBook b in books)
        _Deeper(
          key: ValueKey('skill-book-${b.id}'),
          cover: BookCover(
            book: b,
            width: _Deeper.width,
            listenMark: BookCover.canListen(app, b),
          ),
          title: bookTitleOf(b.id),
          line: b.book.author,
          onTap: () => openBookPage(context, app, b, from: 'skill'),
        ),
    ];
    final List<Widget> courses = [
      for (final Object o in learn)
        if (o is Course)
          _Deeper(
            key: ValueKey('skill-course-${o.id}'),
            cover: _courseCover(
              o.title,
              o.color,
              o.id,
              CourseObject(course: o),
            ),
            line: l.learnCourseDuration(o.lessons.length, o.minutes),
            onTap: () => openCourse(context, o),
          )
        else if (o is CardPath)
          _Deeper(
            key: ValueKey('skill-path-${o.genre.id}'),
            cover: _courseCover(
              l.themeOf(o.genre),
              kTopics[o.topicKey]!.color,
              courseSeed(o),
              SubjectObject(
                subject: kTopics[o.topicKey]!.name,
                ink: Colors.white,
              ),
            ),
            line: l.learnMiniDuration,
            onTap: () => CardPathScreen.open(context, app, o, from: 'skill'),
          ),
    ];
    return [
      if (shelf.isNotEmpty) ...[
        _shelfHead(
          context,
          l.learnBooksTitle,
          end: ShelfLink(
            key: const ValueKey('skill-books-all'),
            label: l.learnSeeAll,
            onTap: () => openLibrary(context, app, skill: skill),
          ),
        ),
        const SizedBox(height: 14),
        _Bleed(_shelf(shelf)),
      ],
      if (shelf.isNotEmpty && courses.isNotEmpty) const SizedBox(height: 32),
      if (courses.isNotEmpty) ...[
        _shelfHead(
          context,
          l.learnCoursesTitle,
          end: ShelfLink(
            key: const ValueKey('skill-courses-all'),
            label: l.learnSeeAll,
            onTap: () => openMiniCourses(context, app),
          ),
        ),
        const SizedBox(height: 14),
        _Bleed(_shelf(courses)),
      ],
    ];
  }

  /// A course as it is everywhere: its book (lib/courses/course_box.dart).
  Widget _courseCover(String title, Color color, String seed, Widget object) =>
      SizedBox(
        width: _Deeper.width,
        height: _Deeper.width * 1.38,
        child: CourseBox(
          title: title,
          color: color,
          seed: seed,
          shape: 1,
          object: object,
          onTap: () {},
        ),
      );

  Widget _shelf(List<Widget> all) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (int i, Widget one) in all.indexed) ...[
          if (i > 0) const SizedBox(width: 14),
          SizedBox(width: _Deeper.width, child: one),
        ],
      ],
    ),
  );

  List<Widget> _cardsPart(BuildContext context) {
    final l = context.l10n;
    if (_cards.isEmpty || SkillScreen.kPageCards.value <= 0) return const [];
    final List<Pill> near = [
      for (final Pill c in _cards)
        if (skill.isCore(c)) c,
    ];
    final List<Pill> from = near.length < 4 ? _cards : near;
    return [
      _shelfHead(
        context,
        l.skillCards,
        end: ShelfLink(
          key: const ValueKey('skill-cards-all'),
          label: l.learnSeeAll,
          onTap: () => _push(
            PillListScreen(
              app: app,
              title: l.skillName(skill.name),
              line: l.skillLine(skill.name),
              pills: _cards,
              source: 'skill cards',
            ),
          ),
        ),
      ),
      const SizedBox(height: 14),
      _Bleed(
        TileRow(
          key: const ValueKey('skill-cards'),
          size: TileSize.m,
          // Drawn from three times as many, so one subject does not fill it.
          pills: _mixed(from.take(SkillScreen.kPageCards.value * 3).toList())
              .take(SkillScreen.kPageCards.value)
              .toList(),
          isRead: (c) => app.seenIds.contains(c.id),
          onOpen: (shelf, c) {
            noteOpened(app, c, 'skill');
            openDeckViewer(
              context,
              app,
              shelf,
              l.skillName(skill.name),
              initialIndex: shelf.indexOf(c),
              countsAsRead: true,
              source: 'skill',
            );
          },
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    return ScreenView(
      name: 'skill',
      child: Scaffold(
        backgroundColor: p.surface,
        body: ListenableBuilder(
          listenable: app,
          builder: (context, _) {
            final SkillStanding s = SkillStanding(
              skill,
              scoreBookOf(app).of(skill),
            );
            final bool two = SkillScreen.kTwoPages.on(app.remoteHere);
            final bool head = SkillScreen.kPageHead.value > 0;
            final bool library = !two || !widget.progress;
            final bool record = !two || widget.progress;
            final List<(int, List<Widget> Function(BuildContext))> parts = [
              if (library) (SkillScreen.kAtPath.value, _pathPart),
              if (library) (SkillScreen.kAtToday.value, _todayPart),
              if (record) (SkillScreen.kAtMoves.value, _movesPart),
              if (record) (SkillScreen.kAtMoves.value, _topicsPart),
              if (library)
                (
                  math.max(
                    SkillScreen.kAtBooks.value,
                    SkillScreen.kAtCourses.value,
                  ),
                  _deeperPart,
                ),
              if (library) (SkillScreen.kAtCards.value, _cardsPart),
            ].where((e) => e.$1 > 0).toList();
            mergeSort(parts, compare: (a, b) => a.$1.compareTo(b.$1));
            return _pinned(
              context,
              edgeAtRest: false,
              (context, top) => Stack(
                fit: StackFit.expand,
                children: [
                  // The skill's colour comes down from the top of the screen, edge
                  // to edge, and is gone behind the first shelf.
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: top + 250,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0, 0.25, 0.5, 0.75, 1],
                            colors: [
                              for (final double a in const [
                                1,
                                0.76,
                                0.42,
                                0.14,
                                0,
                              ])
                                skill.colour.withValues(
                                  alpha:
                                      a *
                                      SkillScreen.kLight.value /
                                      100 *
                                      (p.isDark ? 1 : 0.5),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  ListView(
                    padding: EdgeInsets.fromLTRB(0, 0, 0, safe.bottom + 40),
                    children: _inset([
                      if (head)
                        _Bleed(
                          _SkillHead(standing: s, top: top, stands: !record),
                        )
                      else ...[
                        // Level with the way back at rest, and gone with the
                        // page as it moves: only the way back stays (owner,
                        // 24 December 2026).
                        SizedBox(
                          height: top + 8,
                          child: Padding(
                            padding: EdgeInsets.only(
                              top: top - BackHeaderPage.height,
                              bottom: 8,
                            ),
                            child: OverflowBox(
                              maxHeight: double.infinity,
                              child: _SkillMark(skill: skill),
                            ),
                          ),
                        ),
                        _SkillName(skill: skill),
                      ],
                      SizedBox(height: head ? 28 : 24),
                      if (record) ...[
                        if (library) const SizedBox(height: 24),
                        _Bleed(_ScorePanel(standing: s, score: s.score)),
                      ],
                      for (final (_, part) in parts)
                        if (part(context) case final List<Widget> shown
                            when shown.isNotEmpty) ...[
                          SizedBox(
                            height: library
                                ? identical(part, parts.first.$2)
                                      ? 0
                                      : 32
                                : 36,
                          ),
                          ...shown,
                        ],
                      if (library && two) ...[
                        const SizedBox(height: 32),
                        _toRecord(context, s),
                      ],
                      if (record && two) ...[
                        const SizedBox(height: 28),
                        _toLibrary(context),
                      ],
                    ]),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// The page under a way back that stays where it is: in the page itself the
/// phone's own glass button slid down over the title (owner, 22 December
/// 2026).
Widget _pinned(
  BuildContext context,
  Widget Function(BuildContext context, double top) page, {
  Widget? title,
  bool edgeAtRest = true,
}) => BackHeaderPage(
  edgeAtRest: edgeAtRest,
  header: Row(
    children: [
      BackCircle(
        floating: true,
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      if (title != null) ...[const SizedBox(width: 14), Expanded(child: title)],
    ],
  ),
  builder: page,
);

/// A skill's colour, a little lighter where the light falls: one hue, never
/// two.
LinearGradient skillLight(Skill skill) => LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color.lerp(skill.colour, Colors.white, 0.16)!, skill.colour],
);

/// The ink that reads on a skill's own flat colour.
Color skillInk(Skill skill) => skill.colour.computeLuminance() > 0.32
    ? const Color(0xFF15130F)
    : Colors.white;

/// The mark of a skill at the head of its two pages, level with the way
/// back; its name stands under it ([_SkillName]).
class _SkillMark extends StatelessWidget {
  const _SkillMark({required this.skill});

  final Skill skill;

  @override
  Widget build(BuildContext context) => Center(
    child: CustomPaint(
      size: Size.square(SkillScreen.kMarkWide.value.toDouble()),
      painter: SkillGlyph(
        skill,
        // On its own colour it is drawn in the page's ink.
        SkillScreen.kLight.value > 0
            ? context.p.ink
            : skill.mark(context.p.isDark),
        weight: SkillScreen.kMarkLine.value / 100,
      ),
    ),
  );
}

/// A skill's card, opened into the head of its page: one flat colour from
/// the top of the screen, the name as large as it goes, the mark beside it,
/// and, where [stands], the reader's level in it.
class _SkillHead extends StatelessWidget {
  const _SkillHead({
    required this.standing,
    required this.top,
    required this.stands,
  });

  final SkillStanding standing;

  /// Where the page begins under the way back.
  final double top;
  final bool stands;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Skill skill = standing.skill;
    final Palette p = context.p;
    final bool flat = SkillScreen.kPageHead.value == 1;
    final Color ground = flat ? skill.hues.first : p.surface;
    final Color ink = flat ? inkOn(ground) : p.ink;
    final Color mark = flat ? ink : skill.mark(p.isDark);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Pulled down past its top, the page is still the colour.
        if (flat)
          Positioned(
            left: 0,
            right: 0,
            top: -800,
            height: 801,
            child: ColoredBox(color: ground),
          ),
        Container(
          key: const ValueKey('skill-head'),
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(20, top + 14, 20, flat ? 24 : 0),
          decoration: BoxDecoration(
            color: ground,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(34),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: FitText(
                        l.skillName(skill.name),
                        maxLines: 3,
                        minSize: 24,
                        wholeWords: true,
                        style: AppText.display(
                          size: 42,
                          weight: FontWeight.w600,
                          height: 1.02,
                          spacing: -1.4,
                          color: ink,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  ExcludeSemantics(
                    child: CustomPaint(
                      size: const Size.square(76),
                      painter: SkillGlyph(skill, mark, weight: 1.8),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              BalancedText(
                l.skillLine(skill.name),
                style: AppText.body(
                  size: 16,
                  weight: FontWeight.w500,
                  height: 1.35,
                  color: ink.withValues(alpha: flat ? 0.78 : 0.62),
                ),
              ),
              if (stands && flat) ...[
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        standing.name(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          size: 15,
                          weight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                    ),
                    if (standing.score.answers > 0)
                      Text(
                        scoreNumber(context, standing.score.now),
                        style: AppText.display(
                          size: 22,
                          weight: FontWeight.w600,
                          height: 1,
                          spacing: -0.3,
                          color: ink,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                SkillClimb(
                  standing: standing,
                  tone: ink,
                  rest: ink.withValues(alpha: 0.2),
                  tall: 24,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SkillName extends StatelessWidget {
  const _SkillName({required this.skill});

  final Skill skill;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: FitText(
      context.l10n.skillName(skill.name),
      maxLines: 2,
      minSize: 20,
      textAlign: TextAlign.center,
      style: AppText.display(
        size: 37,
        weight: FontWeight.w600,
        height: 1.06,
        spacing: -1.2,
        color: context.p.ink,
      ),
    ),
  );
}

/// The way from one of a skill's two pages to the other: its name, a line of
/// what is there, a picture of it, and an arrow, or the lock where it is
/// Astute+'s.
class _PageDoor extends StatelessWidget {
  const _PageDoor({
    super.key,
    required this.title,
    required this.line,
    required this.art,
    required this.onTap,
    this.locked = false,
  });

  final String title;
  final String line;

  /// What stands at its end; null leaves the words the whole width.
  final Widget? art;
  final VoidCallback onTap;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 92),
          padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 16, 16),
          decoration: BoxDecoration(
            color: p.ink.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(26),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppText.display(
                        size: 21,
                        weight: FontWeight.w600,
                        height: 1.15,
                        spacing: -0.5,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      line,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(
                        size: 14,
                        height: 1.3,
                        color: p.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (art case final Widget art) ...[
                const SizedBox(width: 14),
                ExcludeSemantics(child: IgnorePointer(child: art)),
              ],
              const SizedBox(width: 14),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: p.inverse,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  locked ? Icons.lock_rounded : Icons.arrow_forward_rounded,
                  size: locked ? 17 : 20,
                  color: p.onInverse,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Where the reader stands in the skill: the score, large, its month under it
/// from edge to edge (a finger along it reads any day), and the levels in one
/// line, the one underway filled as far as the reader is through it.
class _ScorePanel extends StatefulWidget {
  const _ScorePanel({required this.standing, required this.score});

  final SkillStanding standing;
  final SkillScore score;

  @override
  State<_ScorePanel> createState() => _ScorePanelState();
}

class _ScorePanelState extends State<_ScorePanel> {
  /// The day under the finger; null when none is.
  int? _day;

  void _read(double along, double wide) {
    if (Directionality.of(context) == TextDirection.rtl) along = wide - along;
    final int last = widget.score.days.length - 1;
    final int day = (along / (wide - _MonthPainter.kEnd) * last).round().clamp(
      0,
      last,
    );
    if (day == _day) return;
    HapticFeedback.selectionClick();
    setState(() => _day = day);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final l = context.l10n;
    final SkillStanding standing = widget.standing;
    final SkillScore score = widget.score;
    final double tall = SkillScreen.kLineTall.value.toDouble();
    final bool begun = score.answers > 0;
    final Color tone = standing.skill.mark(p.isDark);
    final int? day = _day;
    return Column(
      key: const ValueKey('skill-steps'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              scoreNumber(context, day == null ? score.now : score.days[day]),
              style: AppText.display(
                size: SkillScreen.kScoreSize.value.toDouble(),
                weight: FontWeight.w500,
                height: 1,
                spacing: -3,
                color: p.ink,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            !begun
                ? l.scoreStart
                : day == null
                ? l.scoreWeek(signedNumber(context, score.week))
                : l.whyDaysAgo(score.days.length - 1 - day),
            textAlign: TextAlign.center,
            style: AppText.body(
              size: 15,
              weight: FontWeight.w600,
              color: begun && day == null ? tone : p.inkMuted,
            ),
          ),
        ),
        if (begun && tall > 0) ...[
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, box) => GestureDetector(
              key: const ValueKey('skill-month'),
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: (d) =>
                  _read(d.localPosition.dx, box.maxWidth),
              onHorizontalDragUpdate: (d) =>
                  _read(d.localPosition.dx, box.maxWidth),
              onHorizontalDragEnd: (_) => setState(() => _day = null),
              onHorizontalDragCancel: () => setState(() => _day = null),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 1100),
                curve: Curves.easeInOutCubic,
                builder: (context, drawn, _) => CustomPaint(
                  size: Size(box.maxWidth, tall),
                  painter: _MonthPainter(
                    days: score.days,
                    day: day,
                    drawn: drawn,
                    tone: tone,
                    ink: p.ink,
                    page: p.surface,
                    rtl: Directionality.of(context) == TextDirection.rtl,
                  ),
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    standing.name(context),
                    style: AppText.display(
                      size: 20,
                      weight: FontWeight.w600,
                      height: 1.15,
                      spacing: -0.4,
                      color: p.ink,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      standing.toNext(context),
                      textAlign: TextAlign.end,
                      style: AppText.body(
                        size: 14,
                        height: 1.3,
                        color: p.inkMuted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _LevelLine(standing: standing, tone: tone),
            ],
          ),
        ),
      ],
    );
  }
}

/// The levels side by side in one line.
class _LevelLine extends StatelessWidget {
  const _LevelLine({required this.standing, required this.tone});

  final SkillStanding standing;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    final int at = standing.answersLeft > 0 ? 0 : standing.level;
    return ExcludeSemantics(
      child: Row(
        children: [
          for (int i = 0; i < kScoreLevels.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: SizedBox(
                  height: 6,
                  child: ColoredBox(
                    color: context.p.ink.withValues(alpha: 0.12),
                    child: FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: i < at
                          ? 1
                          : i == at
                          ? standing.progress
                          : 0,
                      child: ColoredBox(color: tone),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The month of a score as one soft line from the edge of the screen to
/// today, its colour falling away under it.
class _MonthPainter extends CustomPainter {
  _MonthPainter({
    required this.days,
    required this.day,
    required this.drawn,
    required this.tone,
    required this.ink,
    required this.page,
    required this.rtl,
    this.small = false,
  });

  final List<int> days;
  final int? day;

  /// A picture of it, on the way to the page that has it whole.
  final bool small;

  /// How much of it is drawn, 0 to 1.
  final double drawn;
  final Color tone;
  final Color ink;
  final Color page;
  final bool rtl;

  /// What is left after today, for its point to stand clear of the edge.
  static const double kEnd = 28;

  @override
  void paint(Canvas canvas, Size size) {
    if (rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final int last = days.length - 1;
    // One day's jump is eased into the days beside it; today stays exact.
    final List<double> v = [
      for (int i = 0; i <= last; i++)
        i == 0 || i == last
            ? days[i].toDouble()
            : (days[i - 1] + 2 * days[i] + days[i + 1]) / 4,
    ];
    final double least = v.reduce(math.min), most = v.reduce(math.max);
    // A quiet month reads quiet: a couple of points are not a climb.
    final double span = math.max(24, most - least);
    final double top = small ? 6 : 14;
    final double foot = size.height * 0.80;
    final double after = small ? 6 : kEnd;
    final double step = (size.width - after) / last;
    Offset at(int i) =>
        Offset(step * i, foot - (foot - top) * (v[i] - least) / span);

    // Through every day, never past one: no hill the score did not climb.
    final List<double> rise = [
      for (int i = 0; i < last; i++) at(i + 1).dy - at(i).dy,
    ];
    final List<double> lean = [
      for (int i = 0; i <= last; i++)
        i == 0
            ? rise.first
            : i == last
            ? rise.last
            : rise[i - 1] * rise[i] <= 0
            ? 0
            : 2 * rise[i - 1] * rise[i] / (rise[i - 1] + rise[i]),
    ];
    final Path line = Path()..moveTo(at(0).dx, at(0).dy);
    for (int i = 0; i < last; i++) {
      final Offset a = at(i), b = at(i + 1);
      line.cubicTo(
        a.dx + step / 3,
        a.dy + lean[i] / 3,
        b.dx - step / 3,
        b.dy - lean[i + 1] / 3,
        b.dx,
        b.dy,
      );
    }
    final Rect all = Offset.zero & size;
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(0, -20, (size.width + 20) * drawn, size.height),
    );
    if (!small) {
      // Its colour goes on past today and is gone by the edge.
      canvas.saveLayer(all, Paint());
      canvas.drawPath(
        Path.from(line)
          ..lineTo(size.width, at(last).dy)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close(),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [tone.withValues(alpha: 0.32), tone.withValues(alpha: 0)],
          ).createShader(all),
      );
      canvas.drawRect(
        all,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = LinearGradient(
            colors: const [
              Color(0x33FFFFFF),
              Color(0xFFFFFFFF),
              Color(0xFFFFFFFF),
              Color(0x00FFFFFF),
            ],
            stops: [0, 0.5, 1 - 3 * after / size.width, 1],
          ).createShader(all),
      );
      canvas.restore();
    }
    canvas.drawPath(
      line,
      Paint()
        ..shader = LinearGradient(
          colors: [tone.withValues(alpha: 0.35), tone],
          stops: const [0, 0.55],
        ).createShader(all)
        ..style = PaintingStyle.stroke
        ..strokeWidth = small ? 2.5 : 3.5
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();

    final Offset here = at(day ?? last);
    if (day != null) {
      canvas.drawLine(
        Offset(here.dx, 0),
        Offset(here.dx, size.height),
        Paint()
          ..color = ink.withValues(alpha: 0.22)
          ..strokeWidth = 1,
      );
    }
    final double shown = day != null
        ? 1
        : ((drawn - 0.85) / 0.15).clamp(0.0, 1.0);
    if (!small) {
      canvas.drawCircle(here, 10 * shown, Paint()..color = page);
    }
    canvas.drawCircle(here, (small ? 4 : 6.5) * shown, Paint()..color = tone);
  }

  @override
  bool shouldRepaint(_MonthPainter old) =>
      old.days != days ||
      old.day != day ||
      old.drawn != drawn ||
      old.tone != tone ||
      old.ink != ink ||
      old.page != page;
}

/// The skill's levels as steps that rise, the ones climbed filled and the
/// one underway filled as far as the reader is through it.
class SkillClimb extends StatelessWidget {
  const SkillClimb({
    super.key,
    required this.standing,
    required this.tone,
    required this.rest,
    required this.tall,
    this.gap = 5,
  });

  final SkillStanding standing;
  final Color tone;
  final Color rest;

  /// The last step's height; the first is a fifth of it.
  final double tall;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final int steps = kScoreLevels.length;
    final int at = standing.answersLeft > 0 ? 0 : standing.level;
    return ExcludeSemantics(
      child: SizedBox(
        height: tall,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (int i = 0; i < steps; i++) ...[
              if (i > 0) SizedBox(width: gap),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(math.min(7, tall * 0.18)),
                  child: SizedBox(
                    height: tall * (0.2 + 0.8 * i / math.max(1, steps - 1)),
                    child: ColoredBox(color: i <= at ? tone : rest),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The moves the skill trains, read from the reader's answers: how many were
/// right on each, and which one lets them down the most.
class _MovesPanel extends StatelessWidget {
  const _MovesPanel({
    required this.moves,
    required this.skill,
    required this.tallies,
    required this.onTap,
  });

  final List<_Move> moves;
  final Skill skill;
  final Map<Principle, List<bool>> tallies;
  final void Function(_Move) onTap;

  /// The move answered worst, once there are answers enough to say it.
  Principle? get _blind {
    Principle? worst;
    double least = 0.6;
    for (final _Move m in moves) {
      final List<bool> given = tallies[m.move]!;
      final int n = given.length, right = given.where((a) => a).length;
      if (n >= SkillScreen.kBlindAnswers.value && right / n < least) {
        least = right / n;
        worst = m.move;
      }
    }
    return worst;
  }

  @override
  Widget build(BuildContext context) {
    final Principle? blind = _blind;
    return Column(
      children: [for (final _Move m in moves) _row(context, m, blind)],
    );
  }

  Widget _row(BuildContext context, _Move m, Principle? blind) {
    final p = context.p;
    final l = context.l10n;
    final List<bool> given = tallies[m.move]!;
    final int n = given.length, right = given.where((a) => a).length;
    final Color tone = skill.mark(p.isDark);
    return Semantics(
      button: true,
      child: GestureDetector(
        key: ValueKey('skill-move-${m.move.name}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => onTap(m),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      moveName(l, m.move),
                      style: AppText.display(
                        size: 18,
                        weight: FontWeight.w600,
                        height: 1.15,
                        spacing: -0.4,
                        color: p.ink,
                      ),
                    ),
                  ),
                  if (n > 0) ...[
                    const SizedBox(width: 12),
                    Text(
                      l.answersRightOf(right, n),
                      style: AppText.body(
                        size: 14,
                        weight: FontWeight.w600,
                        color: p.ink,
                      ),
                    ),
                  ],
                ],
              ),
              if (m.move == blind) ...[
                const SizedBox(height: 3),
                Text(
                  l.readBlind,
                  style: AppText.body(
                    size: 14,
                    weight: FontWeight.w700,
                    color: tone,
                  ),
                ),
              ],
              const SizedBox(height: 11),
              // How much of it is answered right, at a glance.
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: SizedBox(
                  height: 5,
                  child: ColoredBox(
                    color: p.ink.withValues(alpha: 0.1),
                    child: FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: n == 0 ? 0 : right / n,
                      child: ColoredBox(color: m.move == blind ? tone : p.ink),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A book or a course to go deeper with: its cover, and under it what it is.
class _Deeper extends StatelessWidget {
  const _Deeper({
    super.key,
    required this.cover,
    this.title,
    required this.line,
    required this.onTap,
  });

  final Widget cover;

  /// Null where the cover says it itself, as a course's does.
  final String? title;

  static const double width = 128;
  final String line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(child: IgnorePointer(child: cover)),
            const SizedBox(height: 10),
            if (title case final String title)
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(
                  size: 15,
                  weight: FontWeight.w700,
                  height: 1.2,
                  color: p.ink,
                ),
              ),
            const SizedBox(height: 3),
            Text(
              line,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(size: 13, color: p.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}

/// A row that runs to the edges of the screen, on a page whose words keep to
/// its gutter.
class _Bleed extends StatelessWidget {
  const _Bleed(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

List<Widget> _inset(List<Widget> all) => [
  for (final Widget w in all)
    w is _Bleed
        ? w
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: w,
          ),
];

// ------------------------------------------------------------ every skill

/// A ground lit in the skill's colour, faint enough to read words on.
BoxDecoration skillGround(
  BuildContext context,
  Skill skill, {
  double radius = 24,
}) {
  final p = context.p;
  final Color tone = skill.mark(p.isDark);
  return BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.alphaBlend(
          tone.withValues(alpha: p.isDark ? 0.30 : 0.22),
          p.surface,
        ),
        Color.alphaBlend(
          tone.withValues(alpha: p.isDark ? 0.10 : 0.08),
          p.surface,
        ),
      ],
    ),
  );
}

/// A skill in Explore's row, quiet: its mark drawn large, its name, the
/// level reached and the score. The colour is kept for the mark, on a deep shade of it ([deep]) or on the page's own panel, so a dozen side
/// by side read as one set and not as a dozen posters.
class SkillPlate extends StatelessWidget {
  const SkillPlate({
    super.key,
    required this.standing,
    required this.deep,
    required this.onTap,
  });

  final SkillStanding standing;
  final bool deep;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final Skill skill = standing.skill;
    final Color ink = deep ? Colors.white : p.ink;
    final Color tone = skill.mark(deep || p.isDark);
    Color shade(double by) => Color.lerp(const Color(0xFF0B0B0D), tone, by)!;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: deep ? null : p.surfaceRaised,
            gradient: deep
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [shade(0.34), shade(0.17)],
                  )
                : null,
            borderRadius: BorderRadius.circular(26),
          ),
          child: LayoutBuilder(
            builder: (context, _) => Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 14, 17),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomPaint(
                    size: const Size.square(50),
                    painter: SkillGlyph(skill, tone, weight: 1.3),
                  ),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.bottomStart,
                      child: FitText(
                        context.l10n.skillName(skill.name),
                        maxLines: 2,
                        minSize: 14,
                        wholeWords: true,
                        style: AppText.display(
                          size: 21,
                          weight: FontWeight.w600,
                          height: 1.08,
                          spacing: -0.5,
                          color: ink,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    standing.score.answers > 0
                        ? '${standing.name(context)}  '
                              '${scoreNumber(context, standing.score.now)}'
                        : standing.name(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(
                      size: 13.5,
                      weight: FontWeight.w500,
                      color: ink.withValues(alpha: 0.66),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A skill as a card of its own flat colour: its mark, its name and, where
/// there is room, what it is for. Explore's row and the page of them all.
class SkillTile extends StatelessWidget {
  const SkillTile({
    super.key,
    required this.skill,
    required this.onTap,
    this.lined = true,
    this.standing,
  });

  final Skill skill;
  final VoidCallback onTap;
  final bool lined;

  /// Where the reader stands in it, as steps at the tile's foot.
  final SkillStanding? standing;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // In Explore's row, one flat colour, as every card is.
    final Color flat = skill.hues.first;
    final Color ink = lined ? skillInk(skill) : inkOn(flat);
    final Widget name = FitText(
      l.skillName(skill.name),
      maxLines: 3,
      minSize: 13,
      wholeWords: true,
      style: AppText.display(
        size: 20,
        weight: FontWeight.w600,
        height: 1.12,
        spacing: -0.4,
        color: ink,
      ),
    );
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: lined ? null : flat,
            gradient: lined ? skillLight(skill) : null,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomPaint(
                    size: const Size.square(30),
                    painter: SkillGlyph(skill, ink, weight: 1.6),
                  ),
                  // The score, once an answer has made one.
                  if (standing case final SkillStanding s
                      when s.score.answers > 0)
                    Text(
                      scoreNumber(context, s.score.now),
                      style: AppText.display(
                        size: 22,
                        weight: FontWeight.w600,
                        height: 1,
                        spacing: -0.3,
                        color: ink,
                      ),
                    ),
                ],
              ),
              if (lined)
                Padding(
                  padding: const EdgeInsets.only(top: 34),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      name,
                      const SizedBox(height: 6),
                      Text(
                        l.skillLine(skill.name),
                        style: AppText.body(
                          size: 13,
                          weight: FontWeight.w500,
                          height: 1.35,
                          color: ink.withValues(alpha: 0.76),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Flexible(
                  child: Align(
                    alignment: AlignmentDirectional.bottomStart,
                    child: name,
                  ),
                ),
              if (standing case final SkillStanding standing) ...[
                const SizedBox(height: 4),
                Text(
                  standing.name(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(
                    size: 13,
                    weight: FontWeight.w600,
                    color: ink.withValues(alpha: 0.72),
                  ),
                ),
                const SizedBox(height: 12),
                SkillClimb(
                  standing: standing,
                  tone: ink,
                  rest: ink.withValues(alpha: 0.18),
                  tall: 16,
                  gap: 3,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
