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

import 'package:flutter/foundation.dart' show mergeSort;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../analytics.dart';
import '../courses/course_progress.dart';
import '../courses/courses.dart';
import '../courses/courses_screen.dart' show openCourse;
import '../courses/cover.dart' show CoverSpec, ShelfCover;
import '../courses/theme_course.dart' show miniCourseCover;
import '../data/books.dart';
import '../data/learn_for.dart';
import '../data/levels.dart';
import '../data/pill_bank.dart';
import '../data/skill_levels.dart';
import '../data/skill_scores.dart';
import '../data/skills.dart';
import '../data/themed_shelves.dart' show shelfHash;
import '../explore/blocks/core/books_block.dart'
    show BookCover, bookTitleOf, openBookPage;
import '../explore/blocks/core/held.dart';
import '../explore/blocks/core/learn_block.dart' show learnShelf;
import '../explore/blocks/core/learn_for_block.dart'
    show coursesForSkill, pathsForSkill;
import '../explore/blocks/core/paths_block.dart' show CardPath;
import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../remote/knobs.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/explore/card_tiles.dart';
import '../widgets/explore/first_shelves.dart' show ShelfLink;
import '../widgets/move_words.dart';
import '../widgets/skill_score.dart';
import '../widgets/training.dart' show pickedSkills;
import '../widgets/fit_text.dart' show FitText;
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
  const SkillScreen({super.key, required this.app, required this.skill});

  final AppState app;
  final Skill skill;

  static Future<void> open(
    BuildContext context,
    AppState app,
    Skill skill, {
    required String from,
  }) {
    HapticFeedback.selectionClick();
    Analytics.capture('skill page opened', {'skill': skill.name, 'from': from});
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SkillScreen(app: app, skill: skill),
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

  /// How wide the skill's mark is drawn at the head of its page.
  static const RemoteNumber kMarkWide = RemoteNumber(
    'skills.markWide',
    fallback: 156,
    min: 60,
    max: 280,
  );

  /// How tall the month's line is under the score; 0 takes it away.
  static const RemoteNumber kLineTall = RemoteNumber(
    'skills.lineTall',
    fallback: 150,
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
  static const RemoteNumber kAtToday = RemoteNumber(
    'skills.atToday',
    fallback: 1,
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
  static const RemoteNumber kAtCourses = RemoteNumber(
    'skills.atCourses',
    fallback: 4,
    min: 0,
    max: 9,
  );
  static const RemoteNumber kAtCards = RemoteNumber(
    'skills.atCards',
    fallback: 5,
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
  // First the ones on the very moves the page names.
  bool move(Pill p) => p.principle.isReal && skill.moves.contains(p.principle);
  return [
    ...fresh.where(move),
    ...fresh.where((p) => !move(p)),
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

  /// The day's few, no two of a colour side by side where there is a choice.
  List<Pill> get _today {
    final List<Pill> left = [..._dayCards(app, skill, _cards)];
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

  Widget _head(BuildContext context, String name, {Widget? end}) => Row(
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(
            name,
            style: AppText.body(
              size: 20,
              weight: FontWeight.w700,
              spacing: -0.4,
              color: context.p.ink,
            ),
          ),
        ),
      ),
      ?end,
    ],
  );

  // ── The parts ─────────────────────────────────────────────────────────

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
    return [
      _TodayCard(
        skill: skill,
        read: deck.where((p) => app.seenIds.contains(p.id)).length,
        of: deck.length,
        question: next < 0 ? null : deck[next].question,
        onGo: next >= 0
            ? () => _train(deck, next)
            : more.isEmpty
            ? null
            : () => _train(more, 0),
      ),
    ];
  }

  List<Widget> _movesPart(BuildContext context) {
    final l = context.l10n;
    final List<_Move> moves = _moves;
    if (moves.isEmpty) return const [];
    return [
      _head(context, l.skillMoves),
      const SizedBox(height: 14),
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
          cover: BookCover(book: b, width: _Deeper.width),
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
            cover: ShelfCover(spec: CoverSpec.of(o), width: _Deeper.width),
            line: l.learnCourseDuration(o.lessons.length, o.minutes),
            onTap: () => openCourse(context, o),
          )
        else if (o is CardPath)
          _Deeper(
            key: ValueKey('skill-path-${o.genre.id}'),
            cover: ShelfCover(
              spec: miniCourseCover(context, o),
              width: _Deeper.width,
            ),
            line: l.learnMiniDuration,
            onTap: () => CardPathScreen.open(context, app, o, from: 'skill'),
          ),
    ];
    return [
      if (shelf.isNotEmpty) ...[
        _head(context, l.learnBooksTitle),
        const SizedBox(height: 14),
        _Bleed(_shelf(shelf)),
      ],
      if (shelf.isNotEmpty && courses.isNotEmpty) const SizedBox(height: 40),
      if (courses.isNotEmpty) ...[
        _head(context, l.learnCoursesTitle),
        const SizedBox(height: 14),
        _Bleed(_shelf(courses)),
      ],
    ];
  }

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
    return [
      _head(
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
          // Not the day's own again: those are on the card at the top.
          pills: _cards
              .where((p) => !_today.contains(p))
              .take(SkillScreen.kPageCards.value)
              .toList(),
          isRead: (c) => app.seenIds.contains(c.id),
          onOpen: (shelf, c) => openDeckViewer(
            context,
            app,
            shelf,
            l.skillName(skill.name),
            initialIndex: shelf.indexOf(c),
            countsAsRead: true,
            source: 'skill',
          ),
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
            final List<(int, List<Widget> Function(BuildContext))> parts = [
              (SkillScreen.kAtToday.value, _todayPart),
              (SkillScreen.kAtMoves.value, _movesPart),
              (
                math.max(
                  SkillScreen.kAtBooks.value,
                  SkillScreen.kAtCourses.value,
                ),
                _deeperPart,
              ),
              (SkillScreen.kAtCards.value, _cardsPart),
            ].where((e) => e.$1 > 0).toList();
            mergeSort(parts, compare: (a, b) => a.$1.compareTo(b.$1));
            return _pinned(
              context,
              (context, top) => ListView(
                padding: EdgeInsets.fromLTRB(0, top + 18, 0, safe.bottom + 40),
                children: _inset([
                  _SkillHead(standing: s),
                  const SizedBox(height: 26),
                  _ScorePanel(standing: s, score: scoreBookOf(app).of(skill)),
                  for (final (_, part) in parts)
                    if (part(context) case final List<Widget> shown
                        when shown.isNotEmpty) ...[
                      SizedBox(
                        height: identical(part, parts.first.$2) ? 30 : 44,
                      ),
                      ...shown,
                    ],
                ]),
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
  Widget Function(BuildContext context, double top) page,
) => BackHeaderPage(
  header: Align(
    alignment: AlignmentDirectional.centerStart,
    child: BackCircle(
      floating: true,
      onPressed: () => Navigator.of(context).maybePop(),
    ),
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

/// What the skill is: its mark and its name, what it is for, and the steps
/// the reader climbs in it.
class _SkillHead extends StatelessWidget {
  const _SkillHead({required this.standing});

  final SkillStanding standing;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final l = context.l10n;
    final Skill skill = standing.skill;
    final double mark = SkillScreen.kMarkWide.value.toDouble();
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // The mark as the page's picture, in a fine line.
        PositionedDirectional(
          top: -58,
          end: -mark * 0.06,
          child: ExcludeSemantics(
            child: CustomPaint(
              size: Size.square(mark),
              painter: SkillGlyph(skill, skill.mark(p.isDark), weight: 0.55),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: math.max(0, mark - 58 + 6)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: FitText(
                  l.skillName(skill.name),
                  maxLines: 2,
                  minSize: 26,
                  wholeWords: true,
                  style: AppText.display(
                    size: 42,
                    weight: FontWeight.w600,
                    height: 1.02,
                    spacing: -1.4,
                    color: p.ink,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l.skillLine(skill.name),
                style: AppText.body(size: 17, height: 1.35, color: p.inkMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Where the reader stands in the skill: the score their answers made, set
/// on the page itself, and its month drawn against the levels it crosses.
class _ScorePanel extends StatelessWidget {
  const _ScorePanel({required this.standing, required this.score});

  final SkillStanding standing;
  final SkillScore score;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final l = context.l10n;
    final double tall = SkillScreen.kLineTall.value.toDouble();
    return Column(
      key: const ValueKey('skill-steps'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              scoreNumber(context, score.now),
              style: AppText.display(
                size: 92,
                weight: FontWeight.w500,
                height: 0.95,
                spacing: -2,
                color: p.ink,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (score.answers > 0)
                      Text(
                        l.scoreWeek(signedNumber(context, score.week)),
                        style: AppText.body(
                          size: 15,
                          weight: FontWeight.w600,
                          color: p.ink,
                        ),
                      ),
                    const SizedBox(height: 2),
                    Text(
                      score.answers == 0
                          ? l.scoreStart
                          : standing.toNext(context),
                      style: AppText.body(
                        size: 15,
                        height: 1.3,
                        color: p.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (tall > 0) ...[
          const SizedBox(height: 26),
          SizedBox(
            height: tall,
            child: CustomPaint(
              painter: _LadderPainter(
                days: score.days,
                begun: score.answers > 0,
                level: standing.answersLeft > 0 ? 0 : standing.level,
                names: [
                  for (final ScoreLevel v in kScoreLevels) l.scoreLevel(v.id),
                ],
                tone: standing.skill.mark(p.isDark),
                ink: p.ink,
                muted: p.inkMuted,
                scaler: MediaQuery.textScalerOf(context),
                rtl: Directionality.of(context) == TextDirection.rtl,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// The month of a score drawn against the levels: each level is a line at
/// its own height with its name at the end, so the drawing itself says what
/// was crossed and what comes next.
class _LadderPainter extends CustomPainter {
  _LadderPainter({
    required this.days,
    required this.begun,
    required this.level,
    required this.names,
    required this.tone,
    required this.ink,
    required this.muted,
    required this.scaler,
    required this.rtl,
  });

  final List<int> days;
  final bool begun;
  final int level;
  final List<String> names;
  final Color tone;
  final Color ink;
  final Color muted;
  final TextScaler scaler;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final int least = days.reduce(math.min), most = days.reduce(math.max);
    int from = 0;
    for (int i = 0; i < kScoreLevels.length; i++) {
      if (kScoreLevels[i].from <= least) from = i;
    }
    int to = kScoreLevels.indexWhere((v) => v.from > most);
    if (to < 0) to = kScoreLevels.length - 1;
    // Never fewer than three levels: where one is, and what is ahead.
    to = math.min(kScoreLevels.length - 1, math.max(to, from + 2));
    final double low = kScoreLevels[from].from.toDouble();
    final double high = math.max(most, kScoreLevels[to].from).toDouble();

    final List<TextPainter> words = [
      for (int i = from; i <= to; i++)
        TextPainter(
          text: TextSpan(
            text: names[i],
            style: AppText.body(
              size: 12.5,
              weight: i == level ? FontWeight.w700 : FontWeight.w500,
              color: i == level ? ink : muted,
            ),
          ),
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
          textScaler: scaler,
          maxLines: 1,
          ellipsis: '…',
        )..layout(maxWidth: size.width * 0.4),
    ];
    final double word = words.map((w) => w.width).reduce(math.max);
    final double tall = words.first.height;
    final double top = tall / 2, foot = size.height - tall / 2;
    final double wide = size.width - word - 12;
    double y(num v) => foot - (foot - top) * (v - low) / (high - low);
    double x(double along) => rtl ? size.width - along : along;

    // The level reached first, then what is ahead and where it began: one
    // too close to a level already drawn is left out, line and name.
    final List<double> drawn = [];
    for (final int i in <int>{
      if (level >= from && level <= to) level,
      to,
      from,
      for (int i = from; i <= to; i++) i,
    }) {
      final double at = y(kScoreLevels[i].from);
      if (drawn.any((d) => (d - at).abs() < tall + 2)) continue;
      drawn.add(at);
      canvas.drawLine(
        Offset(x(0), at),
        Offset(x(wide), at),
        Paint()
          ..color = ink.withValues(alpha: 0.13)
          ..strokeWidth = 1,
      );
      final TextPainter w = words[i - from];
      w.paint(
        canvas,
        Offset(rtl ? 0 : size.width - w.width, at - w.height / 2),
      );
    }

    final double end = wide - 6;
    Offset point(int i) => Offset(x(end * i / (days.length - 1)), y(days[i]));
    if (begun) {
      final Path line = Path()..moveTo(point(0).dx, point(0).dy);
      for (int i = 1; i < days.length; i++) {
        line.lineTo(point(i).dx, point(i).dy);
      }
      canvas.drawPath(
        line,
        Paint()
          ..color = tone
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }
    // Where the reader is now; before the first answer, the start.
    canvas.drawCircle(
      begun ? point(days.length - 1) : Offset(x(5), y(low)),
      5,
      Paint()..color = tone,
    );
    for (final TextPainter w in words) {
      w.dispose();
    }
  }

  @override
  bool shouldRepaint(_LadderPainter old) =>
      old.days != days ||
      old.tone != tone ||
      old.level != level ||
      old.ink != ink;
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

/// The one thing to do today: the next question of the day's few, how many
/// are done, and the button that starts them.
class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.skill,
    required this.read,
    required this.of,
    required this.question,
    required this.onGo,
    this.named = false,
  });

  final Skill skill;

  /// Whether it says whose training it is, on the page of every skill.
  final bool named;
  final int read;
  final int of;

  /// The next one's; null once the day's are all read.
  final String? question;

  /// Null when the skill has no card left to read.
  final VoidCallback? onGo;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Color ink = skillInk(skill);
    final Widget card = Container(
      key: const ValueKey('skill-today'),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        color: skill.colour,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  named
                      ? '${l.todayLabel} · ${l.skillName(skill.name)}'
                      : l.todayLabel,
                  style: AppText.body(
                    size: 14,
                    weight: FontWeight.w700,
                    color: ink,
                  ),
                ),
              ),
              Text(
                l.threeStep(read, of),
                style: AppText.body(
                  size: 13.5,
                  weight: FontWeight.w600,
                  color: ink.withValues(alpha: 0.75),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            question ?? l.skillTodayDone,
            maxLines: 7,
            overflow: TextOverflow.ellipsis,
            style: AppText.display(
              size: 24,
              weight: FontWeight.w600,
              height: 1.16,
              spacing: -0.6,
              color: ink,
            ),
          ),
          if (onGo != null) ...[
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    question == null
                        ? l.skillTodayMore
                        : read > 0
                        ? l.pathContinue
                        : l.skillTrain,
                    style: AppText.body(
                      size: 15,
                      weight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: ink),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 21,
                    color: ink == Colors.white
                        ? const Color(0xFF15130F)
                        : Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
    if (onGo == null) return card;
    return Semantics(
      button: true,
      child: GestureDetector(
        key: const ValueKey('skill-train'),
        onTap: onGo,
        child: card,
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
    final p = context.p;
    final Principle? blind = _blind;
    return Column(
      children: [
        for (final (int i, _Move m) in moves.indexed) ...[
          if (i > 0)
            SizedBox(
              height: 1,
              width: double.infinity,
              child: ColoredBox(color: p.ink.withValues(alpha: 0.13)),
            ),
          _row(context, m, blind),
        ],
      ],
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
          padding: const EdgeInsets.symmetric(vertical: 18),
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
                        size: 21,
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
              const SizedBox(height: 4),
              Text(
                m.move == blind ? l.readBlind : moveLine(l, m.move),
                style: AppText.body(
                  size: 14,
                  height: 1.35,
                  weight: m.move == blind ? FontWeight.w700 : FontWeight.w400,
                  color: m.move == blind ? tone : p.inkMuted,
                ),
              ),
              // The last answers, one mark each: right in the skill's colour.
              if (n > 0) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (final bool ok in given.skip(math.max(0, n - 12)))
                      Container(
                        width: 9,
                        height: 9,
                        margin: const EdgeInsetsDirectional.only(end: 6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: ok ? tone : p.ink.withValues(alpha: 0.2),
                        ),
                      ),
                  ],
                ),
              ],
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

/// Every skill on one page, reached from Explore: the day's training, one
/// of the reader's own skills a day; the ones they want to learn, each with
/// the step it stands on; and the others, a tile each. Every tap leads to a
/// skill's page: nothing is picked here, that is the profile's (owner, 22
/// December 2026).
class SkillsPage extends StatelessWidget {
  const SkillsPage({super.key, required this.app});

  final AppState app;

  /// Whether Explore's row of skills leads here.
  static const RemoteFlag kOn = RemoteFlag('skills.all', fallback: false);

  /// Where each part stands, the lowest first; 0 leaves it out.
  static const RemoteNumber kAtToday = RemoteNumber(
    'skills.allToday',
    fallback: 0,
    min: 0,
    max: 9,
  );
  static const RemoteNumber kAtMine = RemoteNumber(
    'skills.allMine',
    fallback: 2,
    min: 0,
    max: 9,
  );
  static const RemoteNumber kAtOthers = RemoteNumber(
    'skills.allOthers',
    fallback: 3,
    min: 0,
    max: 9,
  );

  static Future<void> open(
    BuildContext context,
    AppState app, {
    required String from,
  }) {
    HapticFeedback.selectionClick();
    Analytics.capture('skills page opened', {'from': from});
    return Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => SkillsPage(app: app)));
  }

  /// The skill trained today: the reader's own in turn, a day each, or all
  /// of them when none is picked.
  Skill get _ofToday {
    final List<Skill> own = pickedSkills(app);
    final List<Skill> from = own.isEmpty ? Skill.values : own;
    return from[app.today.difference(DateTime(2026)).inDays.abs() %
        from.length];
  }

  void _open(BuildContext context, Skill s) =>
      SkillScreen.open(context, app, s, from: 'skills');

  List<Widget> _today(BuildContext context) {
    final Skill skill = _ofToday;
    final List<Pill> day = _dayCards(app, skill);
    if (day.isEmpty) return const [];
    final int read = day.where((c) => app.seenIds.contains(c.id)).length;
    final int next = day.indexWhere((c) => !app.seenIds.contains(c.id));
    return [
      _TodayCard(
        skill: skill,
        named: true,
        read: read,
        of: day.length,
        question: next < 0 ? null : day[next].question,
        // Read through, its own page is where to go on.
        onGo: next < 0
            ? () => _open(context, skill)
            : () {
                Analytics.capture('skill trained', {'skill': skill.name});
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => DeckViewerScreen(
                      app: app,
                      deck: day,
                      title: context.l10n.skillName(skill.name),
                      initialIndex: next,
                      countsAsRead: true,
                      source: 'skill',
                    ),
                  ),
                );
              },
      ),
    ];
  }

  Widget _title(BuildContext context, String words) => Semantics(
    header: true,
    child: Text(
      words,
      style: AppText.body(
        size: 20,
        weight: FontWeight.w700,
        spacing: -0.4,
        color: context.p.ink,
      ),
    ),
  );

  List<Widget> _mine(BuildContext context, List<SkillStanding> all) {
    final List<Skill> own = pickedSkills(app);
    final List<SkillStanding> mine = [
      for (final SkillStanding s in all)
        if (own.contains(s.skill)) s,
    ];
    if (mine.isEmpty) return const [];
    return [
      _title(context, context.l10n.skillsRowTitle),
      const SizedBox(height: 14),
      for (final (int i, SkillStanding s) in mine.indexed) ...[
        if (i > 0) const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 148 * MediaQuery.textScalerOf(context).scale(10) / 10,
          child: SkillTile(
            key: ValueKey('skills-mine-${s.skill.name}'),
            skill: s.skill,
            lined: false,
            onTap: () => _open(context, s.skill),
          ),
        ),
      ],
    ];
  }

  List<Widget> _others(BuildContext context) {
    final List<Skill> own = pickedSkills(app);
    final List<Skill> rest = [
      for (final Skill s in Skill.values)
        if (!own.contains(s)) s,
    ];
    if (rest.isEmpty) return const [];
    return [
      if (own.isNotEmpty) ...[
        _title(context, context.l10n.trainingOthers),
        const SizedBox(height: 14),
      ],
      for (int i = 0; i < rest.length; i += 2) ...[
        if (i > 0) const SizedBox(height: 10),
        SizedBox(
          height: 148 * MediaQuery.textScalerOf(context).scale(10) / 10,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SkillTile(
                  key: ValueKey('skills-other-${rest[i].name}'),
                  skill: rest[i],
                  lined: false,
                  onTap: () => _open(context, rest[i]),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: i + 1 < rest.length
                    ? SkillTile(
                        key: ValueKey('skills-other-${rest[i + 1].name}'),
                        skill: rest[i + 1],
                        lined: false,
                        onTap: () => _open(context, rest[i + 1]),
                      )
                    : const SizedBox(),
              ),
            ],
          ),
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final l = context.l10n;
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    return ScreenView(
      name: 'skills',
      child: Scaffold(
        backgroundColor: p.surface,
        body: ListenableBuilder(
          listenable: app,
          builder: (context, _) {
            final List<SkillStanding> all = skillStandings(app);
            final List<(int, List<Widget> Function())> parts = [
              (kAtToday.value, () => _today(context)),
              (kAtMine.value, () => _mine(context, all)),
              (kAtOthers.value, () => _others(context)),
            ].where((e) => e.$1 > 0).toList();
            mergeSort(parts, compare: (a, b) => a.$1.compareTo(b.$1));
            return _pinned(
              context,
              (context, top) => ListView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  top + 18,
                  20,
                  safe.bottom + 40,
                ),
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l.skillsHubTitle,
                      style: AppText.display(
                        size: 36,
                        weight: FontWeight.w600,
                        height: 1.05,
                        spacing: -1,
                        color: p.ink,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l.skillsHubLine,
                    style: AppText.body(
                      size: 16,
                      height: 1.4,
                      color: p.inkMuted,
                    ),
                  ),
                  for (final (int i, (_, part)) in parts.indexed)
                    if (part() case final List<Widget> shown
                        when shown.isNotEmpty) ...[
                      SizedBox(height: i == 0 ? 24 : 36),
                      ...shown,
                    ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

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
            builder: (context, box) {
              final double mark = box.maxHeight * 0.52;
              return Stack(
                children: [
                  // The mark as the card's picture, in a fine line.
                  PositionedDirectional(
                    end: 14,
                    bottom: 12,
                    child: CustomPaint(
                      size: Size.square(mark),
                      painter: SkillGlyph(skill, tone, weight: 0.55),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 17, 14, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FitText(
                          context.l10n.skillName(skill.name),
                          maxLines: 2,
                          minSize: 14,
                          wholeWords: true,
                          style: AppText.display(
                            size: 22,
                            weight: FontWeight.w600,
                            height: 1.08,
                            spacing: -0.6,
                            color: ink,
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
                ],
              );
            },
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
    final Color ink = skillInk(skill);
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
            gradient: skillLight(skill),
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
