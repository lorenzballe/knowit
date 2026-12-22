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
import '../explore/blocks/core/cover_block.dart' show CoverGrid, kCoverSpacing;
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
import '../widgets/chunky.dart';
import '../widgets/explore/card_tiles.dart';
import '../widgets/explore/first_shelves.dart' show ShelfLink;
import '../widgets/move_words.dart';
import '../widgets/skill_score.dart';
import '../widgets/training.dart' show pickedSkills;
import '../widgets/explore/card_tiles.dart' show BoxTile;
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

/// The skill's mark in its own colour on a faint disc of it: the hub's and
/// the page's. Flat, at the weight the subjects' marks are drawn, so a skill
/// and a subject read as one hand (owner, 20 December 2026).
class SkillDisc extends StatelessWidget {
  const SkillDisc({super.key, required this.skill, required this.size});

  final Skill skill;
  final double size;

  @override
  Widget build(BuildContext context) {
    final Color tone = skill.mark(context.p.isDark);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: tone.withValues(alpha: context.p.isDark ? 0.16 : 0.12),
      ),
      child: CustomPaint(
        size: Size.square(size * 0.56),
        painter: SkillGlyph(skill, tone, weight: 1.75),
      ),
    );
  }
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

  /// How wide the front card of the day's training is on its page.
  static const RemoteNumber kDeckWide = RemoteNumber(
    'skills.deckWide',
    fallback: 250,
    min: 160,
    max: 300,
  );

  /// How many cards make one round of a move: its bar fills towards the
  /// next round, not towards the hundreds the bank holds.
  static const RemoteNumber kMoveRound = RemoteNumber(
    'skills.moveRound',
    fallback: 12,
    min: 3,
    max: 50,
  );

  /// How many books and courses are shown before See all.
  static const RemoteNumber kPageBooks = RemoteNumber(
    'skills.pageBooks',
    fallback: 10,
    min: 0,
    max: 5,
  );
  static const RemoteNumber kPageCourses = RemoteNumber(
    'skills.pageCourses',
    fallback: 8,
    min: 0,
    max: 5,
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
    fallback: 0,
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

  /// Where the bar is going: the end of the round the reader is in.
  int get goal {
    final int round = SkillScreen.kMoveRound.value;
    return math.min(cards.length, (read ~/ round + 1) * round);
  }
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

  List<Pill> get _today => _dayCards(app, skill, _cards);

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
      _DayDeck(
        key: const ValueKey('skill-today'),
        skill: skill,
        cards: more.isEmpty ? deck : more,
        isRead: (c) => app.seenIds.contains(c.id),
        onCard: (c) {
          final List<Pill> of = more.isEmpty ? deck : more;
          _train(of, of.indexOf(c));
        },
        read: deck.where((p) => app.seenIds.contains(p.id)).length,
        of: deck.length,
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
      const SizedBox(height: 6),
      for (final _Move m in moves)
        _MoveRow(
          key: ValueKey('skill-move-${m.move.name}'),
          move: m,
          skill: skill,
          onTap: () => _push(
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
      for (final CardBook b in books.skip(3))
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
              edgeAtRest: false,
              (context, top) => ListView(
                padding: EdgeInsets.only(bottom: safe.bottom + 40),
                children: _inset([
                  _Bleed(
                    _SkillHead(
                      standing: s,
                      top: top,
                      books: booksForSkill(
                        skill,
                        booksOf(PillBank.live, today: app.today),
                      ).take(3).toList(),
                      onBook: (b) =>
                          openBookPage(context, app, b, from: 'skill'),
                    ),
                  ),
                  for (final (_, part) in parts)
                    if (part(context) case final List<Widget> shown
                        when shown.isNotEmpty) ...[
                      SizedBox(
                        height: identical(part, parts.first.$2) ? 20 : 40,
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
  Widget Function(BuildContext context, double top) page, {
  bool edgeAtRest = true,
}) => BackHeaderPage(
  edgeAtRest: edgeAtRest,
  header: Align(
    alignment: AlignmentDirectional.centerStart,
    child: BackCircle(
      floating: true,
      onPressed: () => Navigator.of(context).maybePop(),
    ),
  ),
  builder: page,
);

/// The ink that reads on a skill's own flat colour.
Color skillInk(Skill skill) => skill.colour.computeLuminance() > 0.32
    ? const Color(0xFF15130F)
    : Colors.white;

/// What the skill is, on its own colour to the top of the screen: its name,
/// what it is for, where the reader stands, and the books it is learnt from
/// standing on the foot of it.
class _SkillHead extends StatelessWidget {
  const _SkillHead({
    required this.standing,
    required this.top,
    required this.books,
    required this.onBook,
  });

  final SkillStanding standing;
  final double top;
  final List<CardBook> books;
  final ValueChanged<CardBook> onBook;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Skill skill = standing.skill;
    final Color ink = skillInk(skill);
    return ColoredBox(
      color: skill.colour,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20, top + 22, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: FitText(
                    l.skillName(skill.name),
                    maxLines: 3,
                    minSize: 30,
                    wholeWords: true,
                    style: AppText.display(
                      size: 46,
                      weight: FontWeight.w600,
                      height: 1,
                      spacing: -1.7,
                      color: ink,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l.skillLine(skill.name),
                  style: AppText.body(
                    size: 17,
                    weight: FontWeight.w500,
                    height: 1.35,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 8),
                KeyedSubtree(
                  key: const ValueKey('skill-steps'),
                  child: _Stand(
                    standing: standing,
                    tone: ink.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          if (books.isNotEmpty)
            SkillBooks(books: books, height: 178, width: 128, onBook: onBook)
          else
            const SizedBox(height: 8),
        ],
      ),
    );
  }
}

/// The books a skill is learnt from, their real covers held in a fan and cut
/// by the foot of what they stand on.
class SkillBooks extends StatelessWidget {
  const SkillBooks({
    super.key,
    required this.books,
    required this.height,
    required this.width,
    this.onBook,
  });

  final List<CardBook> books;

  /// How much of them is seen.
  final double height;

  /// A cover's width.
  final double width;
  final ValueChanged<CardBook>? onBook;

  @override
  Widget build(BuildContext context) {
    // The first in front, in the middle; the others lean out behind it.
    Widget one(int i) {
      final double side = i == 0 ? 0 : (i == 1 ? 1 : -1);
      final Widget cover = Transform.translate(
        offset: Offset(side * width * 0.78, i == 0 ? 0 : width * 0.13),
        child: Transform.rotate(
          angle: side * 0.12,
          child: DecoratedBox(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.28),
                  blurRadius: width * 0.14,
                  offset: Offset(0, width * 0.04),
                ),
              ],
            ),
            child: ExcludeSemantics(
              child: IgnorePointer(
                child: BookCover(book: books[i], width: width),
              ),
            ),
          ),
        ),
      );
      if (onBook == null) return cover;
      return Semantics(
        button: true,
        label: bookTitleOf(books[i].id),
        child: GestureDetector(
          key: ValueKey('skill-book-${books[i].id}'),
          onTap: () => onBook!(books[i]),
          child: cover,
        ),
      );
    }

    return ClipRect(
      clipper: const _FootOnly(),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: OverflowBox(
          alignment: Alignment.topCenter,
          maxHeight: double.infinity,
          child: Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [for (int i = books.length - 1; i >= 0; i--) one(i)],
          ),
        ),
      ),
    );
  }
}

/// Cuts at the foot and the sides, never the top a shadow or a leaning
/// corner reaches over.
class _FootOnly extends CustomClipper<Rect> {
  const _FootOnly();

  @override
  Rect getClip(Size size) => Rect.fromLTRB(0, -60, size.width, size.height);

  @override
  bool shouldReclip(_FootOnly old) => false;
}

/// Where the reader stands in a line: the level, and what the next asks.
class _Stand extends StatelessWidget {
  const _Stand({required this.standing, required this.tone});

  final SkillStanding standing;
  final Color tone;

  @override
  Widget build(BuildContext context) => Text(
    [
      if (standing.answersLeft == 0) standing.name(context),
      standing.toNext(context),
    ].join(' · '),
    style: AppText.body(size: 14, weight: FontWeight.w700, color: tone),
  );
}

/// The day's training: the button that starts it, and its cards laid as
/// Explore lays its cover, one large and the rest around it.
class _DayDeck extends StatelessWidget {
  const _DayDeck({
    super.key,
    required this.skill,
    required this.cards,
    required this.isRead,
    required this.read,
    required this.of,
    required this.onGo,
    required this.onCard,
  });

  final Skill skill;
  final List<Pill> cards;
  final bool Function(Pill) isRead;
  final int read;
  final int of;
  final VoidCallback? onGo;
  final ValueChanged<Pill> onCard;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final l = context.l10n;
    final bool done = read >= of;
    // The longest question is the poster; the two shortest stand beside it.
    final List<Pill> byLength = [...cards]
      ..sort((a, b) => a.question.length - b.question.length);
    Widget tile(Pill c, Size box) => GestureDetector(
      onTap: () => onCard(c),
      child: BoxTile(pill: c, box: box, read: isRead(c)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onGo != null)
          ChunkyButton(
            key: const ValueKey('skill-train'),
            label: done
                ? l.skillTodayMore
                : read > 0
                ? l.pathContinue
                : l.skillTrain,
            fill: p.ink,
            ink: p.surface,
            height: 56,
            onPressed: onGo,
          ),
        const SizedBox(height: 32),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                l.todayLabel,
                style: AppText.body(
                  size: 20,
                  weight: FontWeight.w700,
                  spacing: -0.4,
                  color: p.ink,
                ),
              ),
            ),
            Text(
              done ? l.skillTodayDone : l.threeStep(read, of),
              style: AppText.body(
                size: 14.5,
                weight: FontWeight.w600,
                color: p.inkMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, room) {
            const double gap = kCoverSpacing;
            final CoverGrid grid = CoverGrid(room.maxWidth);
            final List<Pill> rest = [...byLength];
            final List<Widget> rows = [];
            if (rest.length >= 3) {
              final Pill large = rest.removeLast();
              final Pill a = rest.removeAt(0);
              final Pill b = rest.removeAt(0);
              rows.add(
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    tile(large, grid.largeBox),
                    const SizedBox(width: gap),
                    Column(
                      children: [
                        tile(a, grid.smallBox),
                        const SizedBox(height: gap),
                        tile(b, grid.smallBox),
                      ],
                    ),
                  ],
                ),
              );
            }
            for (int i = 0; i < rest.length; i += 2) {
              final bool two = i + 1 < rest.length;
              final double w = two ? (room.maxWidth - gap) / 2 : room.maxWidth;
              rows.add(
                Row(
                  children: [
                    tile(rest[i], Size(w, 176)),
                    if (two) ...[
                      const SizedBox(width: gap),
                      tile(rest[i + 1], Size(w, 176)),
                    ],
                  ],
                ),
              );
            }
            return Column(
              children: [
                for (final (int i, Widget r) in rows.indexed) ...[
                  if (i > 0) const SizedBox(height: gap),
                  r,
                ],
              ],
            );
          },
        ),
      ],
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
    // On the page of them all, the skill's own flat colour; on its own page,
    // under its name, the raised ground with the colour on the button.
    final Color ink = named ? skillInk(skill) : context.p.ink;
    final Color fill = named ? skill.colour : context.p.surfaceRaised;
    return Container(
      key: const ValueKey('skill-today'),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        color: fill,
        boxShadow: named ? null : cardShadow(context.p),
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
          const SizedBox(height: 10),
          Row(
            children: [
              for (int i = 0; i < of; i++) ...[
                if (i > 0) const SizedBox(width: 5),
                Expanded(
                  child: Container(
                    height: 5,
                    decoration: BoxDecoration(
                      color: ink.withValues(alpha: i < read ? 1 : 0.22),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),
          Text(
            question ?? l.skillTodayDone,
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
            style: AppText.display(
              size: 23,
              weight: FontWeight.w600,
              height: 1.2,
              spacing: -0.4,
              color: ink,
            ),
          ),
          if (onGo != null) ...[
            const SizedBox(height: 22),
            ChunkyButton(
              key: const ValueKey('skill-train'),
              label: question == null
                  ? l.skillTodayMore
                  : read > 0
                  ? l.pathContinue
                  : l.skillTrain,
              fill: named ? ink : skill.colour,
              ink: named
                  ? (ink == Colors.white
                        ? const Color(0xFF15130F)
                        : Colors.white)
                  : skillInk(skill),
              height: 54,
              onPressed: onGo,
            ),
          ],
        ],
      ),
    );
  }
}

/// A move in the list of what the skill trains: its name, what it is in a
/// line, and how far the reader is through this round of it once begun.
class _MoveRow extends StatelessWidget {
  const _MoveRow({
    super.key,
    required this.move,
    required this.skill,
    required this.onTap,
  });

  final _Move move;
  final Skill skill;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final l = context.l10n;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      moveName(l, move.move),
                      style: AppText.display(
                        size: 24,
                        weight: FontWeight.w600,
                        height: 1.15,
                        spacing: -0.6,
                        color: p.ink,
                      ),
                    ),
                  ),
                  if (move.read > 0) ...[
                    const SizedBox(width: 12),
                    Text(
                      l.threeStep(move.read, move.goal),
                      style: AppText.body(
                        size: 13.5,
                        weight: FontWeight.w600,
                        color: skill.mark(p.isDark),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                moveLine(l, move.move),
                style: AppText.body(size: 15, height: 1.35, color: p.inkMuted),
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

/// Every skill on one page, reached from Explore: the day's training, one
/// of the reader's own skills a day; the ones they want to learn, each with
/// the step it stands on; and the others, a tile each. Every tap leads to a
/// skill's page: nothing is picked here, that is the profile's (owner, 22
/// December 2026).
class SkillsPage extends StatelessWidget {
  const SkillsPage({super.key, required this.app});

  final AppState app;

  /// Whether Explore's row of skills leads here.
  static const RemoteFlag kOn = RemoteFlag('skills.all', fallback: true);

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
        _MySkill(
          standing: s,
          books: _booksOf(s.skill),
          onTap: () => _open(context, s.skill),
        ),
      ],
    ];
  }

  List<CardBook> _booksOf(Skill s) => booksForSkill(
    s,
    booksOf(PillBank.live, today: app.today),
  ).take(3).toList();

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
          height: 184 * MediaQuery.textScalerOf(context).scale(10) / 10,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SkillTile(
                  key: ValueKey('skills-other-${rest[i].name}'),
                  skill: rest[i],
                  book: skillFace(app, rest[i]),
                  onTap: () => _open(context, rest[i]),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: i + 1 < rest.length
                    ? SkillTile(
                        key: ValueKey('skills-other-${rest[i + 1].name}'),
                        skill: rest[i + 1],
                        book: skillFace(app, rest[i + 1]),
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

/// The book on the front of [skill]'s tile: the first chosen for it that no
/// skill before it already shows, so no two tiles carry the same cover.
CardBook? skillFace(AppState app, Skill skill) {
  final Object from = PillBank.live;
  if (!identical(from, _facesFrom) || _facesDay != app.today) {
    _facesFrom = from;
    _facesDay = app.today;
    _faces.clear();
    final List<CardBook> all = booksOf(PillBank.live, today: app.today);
    final Set<String> taken = {};
    for (final Skill s in Skill.values) {
      final List<CardBook> own = booksForSkill(s, all);
      if (own.isEmpty) continue;
      final CardBook face = own.firstWhere(
        (b) => !taken.contains(b.id),
        orElse: () => own.first,
      );
      taken.add(face.id);
      _faces[s] = face;
    }
  }
  return _faces[skill];
}

final Map<Skill, CardBook> _faces = {};
Object? _facesFrom;
DateTime? _facesDay;

/// One of the reader's own skills, across the page: its name on its colour,
/// where they stand, and its books standing on the foot of it.
class _MySkill extends StatelessWidget {
  const _MySkill({
    required this.standing,
    required this.books,
    required this.onTap,
  });

  final SkillStanding standing;
  final List<CardBook> books;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Skill skill = standing.skill;
    final Color ink = skillInk(skill);
    return Semantics(
      button: true,
      child: GestureDetector(
        key: ValueKey('skills-mine-${skill.name}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: ColoredBox(
            color: skill.colour,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FitText(
                        context.l10n.skillName(skill.name),
                        maxLines: 2,
                        minSize: 20,
                        wholeWords: true,
                        style: AppText.display(
                          size: 32,
                          weight: FontWeight.w600,
                          height: 1.02,
                          spacing: -1,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _Stand(
                        standing: standing,
                        tone: ink.withValues(alpha: 0.72),
                      ),
                    ],
                  ),
                ),
                SkillBooks(books: books, height: 128, width: 104),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A skill as a card of its own flat colour: its name, and a book it is
/// learnt from leaning out of the corner. Explore's row and the page of
/// them all.
class SkillTile extends StatelessWidget {
  const SkillTile({
    super.key,
    required this.skill,
    required this.onTap,
    this.book,
  });

  final Skill skill;
  final VoidCallback onTap;
  final CardBook? book;

  @override
  Widget build(BuildContext context) {
    final Color ink = skillInk(skill);
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: ColoredBox(
            color: skill.colour,
            child: LayoutBuilder(
              builder: (context, box) {
                final double cover = box.maxHeight * 0.52;
                return Stack(
                  children: [
                    if (book case final CardBook book)
                      Positioned(
                        right: -cover * 0.06,
                        bottom: -cover * 0.42,
                        child: Transform.rotate(
                          angle: 0.3,
                          child: DecoratedBox(
                            decoration: const BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0x47000000),
                                  blurRadius: 14,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ExcludeSemantics(
                              child: BookCover(book: book, width: cover),
                            ),
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(15, 14, 12, 14),
                      child: FitText(
                        context.l10n.skillName(skill.name),
                        maxLines: 3,
                        minSize: 13,
                        wholeWords: true,
                        style: AppText.display(
                          size: 20,
                          weight: FontWeight.w600,
                          height: 1.08,
                          spacing: -0.5,
                          color: ink,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
