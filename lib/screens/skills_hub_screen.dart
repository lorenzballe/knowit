/// Skills as a way to grow, beside the subjects: what the reader can do,
/// not only what they know (the owner's design, lib/retention/skills_v2.dart).
///
/// The hub shows the skill trained most as a lit card, its level and how
/// far the next one is, and every other skill as a tile: the ones picked
/// first. One skill's page says what it trains — its reasoning moves, each
/// with how many of its cards the reader has read — the books chosen for it
/// (`remote/books/skills.json`, editable from the server) and five minutes
/// of its cards.
///
/// Levels are the Astute score's own (lib/data/levels.dart), worked out from
/// each skill's score: the same names, the same steps, so a skill's level
/// and the reader's level read alike.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../analytics.dart';
import '../data/books.dart';
import '../data/learn_for.dart';
import '../data/levels.dart';
import '../data/pill_bank.dart';
import '../data/skill_levels.dart';
import '../data/skill_scores.dart';
import '../data/skills.dart';
import '../explore/blocks/core/books_block.dart' show BookCover, openBookPage;
import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../remote/knobs.dart';
import '../retention/fx.dart' show fitRing;
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/chunky.dart';
import '../widgets/move_words.dart';
import '../widgets/skill_score.dart';
import '../widgets/training.dart' show pickedSkills;
import '../widgets/ui.dart' show BackCircle, ScreenView;
import 'deck_viewer_screen.dart';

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
      return l.levelAnswersTo(answersLeft, l.scoreLevel(kScoreLevels[0].id));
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

/// Opens the skills' hub.
void openSkillsHub(
  BuildContext context,
  AppState app, {
  required String from,
  bool choosing = false,
}) {
  HapticFeedback.selectionClick();
  Analytics.capture('skills hub opened', {'from': from, 'choosing': choosing});
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => SkillsHubScreen(app: app, choosing: choosing),
    ),
  );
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

class SkillsHubScreen extends StatefulWidget {
  const SkillsHubScreen({super.key, required this.app, this.choosing = false});

  final AppState app;

  /// Opened to choose: wherever the reader is asked what to focus on, this
  /// screen answers, and the old list is gone (owner, 20 December 2026).
  final bool choosing;

  /// How the hub is laid when the reader is not choosing. 2: the skills
  /// they train as lit cards, then every other skill as a line of one
  /// list, a score only where there are answers. 1: one lit card and a
  /// grid of tiles, a nought on each (owner, 21 December 2026: twelve
  /// alike tiles of noughts read as made by a machine).
  static const RemoteNumber kLook = RemoteNumber(
    'skills.look',
    fallback: 2,
    min: 1,
    max: 2,
  );

  @override
  State<SkillsHubScreen> createState() => _SkillsHubScreenState();
}

class _SkillsHubScreenState extends State<SkillsHubScreen> {
  late bool _choosing = widget.choosing;
  late final List<String> _before = List.of(widget.app.skills);

  AppState get app => widget.app;

  @override
  void dispose() {
    final List<String> now = app.skills;
    if (now.join(',') != _before.join(',')) {
      Analytics.capture('skills saved', {
        'skills': now.join(','),
        'count': now.length,
        'added': now.where((k) => !_before.contains(k)).length,
        'removed': _before.where((k) => !now.contains(k)).length,
      });
    }
    super.dispose();
  }

  void _toggle(Skill s) {
    HapticFeedback.selectionClick();
    final List<String> next = List.of(app.skills);
    if (!next.remove(s.name)) next.add(s.name);
    app.setSkills(next);
  }

  /// The calm hub: what the reader trains, lit; then the rest, a line each.
  List<Widget> _calm(BuildContext context, List<SkillStanding> all) {
    final p = context.p;
    final List<SkillStanding> mine = [
      for (final SkillStanding s in all)
        if (app.skills.contains(s.skill.name)) s,
    ];
    final SkillStanding strongest = all.reduce(
      (a, b) => b.score.answers > a.score.answers ? b : a,
    );
    // Nothing picked: the one trained most leads, once there are answers.
    final List<SkillStanding> lit = mine.isNotEmpty
        ? mine
        : [if (strongest.score.answers > 0) strongest];
    final List<SkillStanding> rest = [
      for (final SkillStanding s in all)
        if (!lit.contains(s)) s,
    ];
    void open(SkillStanding s, String from) =>
        SkillScreen.open(context, app, s.skill, from: from);
    return [
      for (final SkillStanding s in lit) ...[
        _Hero(
          key: ValueKey('skills-hero-${s.skill.name}'),
          s: s,
          label: s == strongest && s.score.answers > 0,
          // Room for the level, the week and the ring once begun.
          height: s.score.answers > 0 ? 196 : (lit.length > 1 ? 132 : 168),
          onTap: () => open(s, 'hub hero'),
        ),
        const SizedBox(height: 12),
      ],
      const SizedBox(height: 6),
      Container(
        decoration: BoxDecoration(
          color: p.surfaceRaised,
          borderRadius: BorderRadius.circular(24),
          boxShadow: cardShadow(p),
        ),
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            for (final SkillStanding s in rest)
              _Line(
                key: ValueKey('skills-tile-${s.skill.name}'),
                s: s,
                onTap: () => open(s, 'hub tile'),
              ),
          ],
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final l = context.l10n;
    final double top = MediaQuery.paddingOf(context).top;
    return ScreenView(
      name: 'skills hub',
      child: Scaffold(
        backgroundColor: p.surface,
        body: ListenableBuilder(
          listenable: app,
          builder: (context, _) {
            final List<SkillStanding> all = skillStandings(app);
            // The most trained: the most answers, the score breaking a tie.
            final SkillStanding hero = all.reduce(
              (a, b) => b.score.answers > a.score.answers ? b : a,
            );
            final List<SkillStanding> rest = [
              for (final SkillStanding s in all)
                if (s != hero) s,
            ];
            final Widget pick = ChunkyButton(
              key: const ValueKey('skills-hub-pick'),
              label: _choosing ? l.skillsDone : l.skillsHubPick,
              fill: p.inverse,
              ink: p.onInverse,
              height: 54,
              onPressed: () {
                HapticFeedback.selectionClick();
                // Opened to choose, Done goes back to who asked.
                if (_choosing && widget.choosing) {
                  Navigator.of(context).maybePop();
                  return;
                }
                setState(() => _choosing = !_choosing);
              },
            );
            return Stack(
              children: [
                ListView(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    top + 8,
                    20,
                    MediaQuery.paddingOf(context).bottom +
                        (_choosing ? 28 + 54 + 12 : 28),
                  ),
                  children: [
                    // The room of the back button, which is pinned over the
                    // page ([_pinnedBack]) and not laid in the list: on the
                    // phone the system's glass ring, scrolled with a list, stood
                    // lower than its place and lay on the title (owner, 20
                    // December 2026).
                    const SizedBox(height: 44 + 18),
                    Semantics(
                      header: true,
                      child: Text(
                        l.skillsHubTitle,
                        style: AppText.display(
                          size: 40,
                          weight: FontWeight.w600,
                          height: 1.02,
                          spacing: -1.1,
                          color: p.ink,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _choosing ? l.skillsLine : l.skillsHubLine,
                      style: AppText.body(
                        size: 16,
                        height: 1.4,
                        color: p.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 22),
                    if (!_choosing && SkillsHubScreen.kLook.value >= 2)
                      ..._calm(context, all)
                    else ...[
                      _Hero(
                        key: ValueKey('skills-hero-${hero.skill.name}'),
                        s: hero,
                        choosing: _choosing,
                        picked: app.skills.contains(hero.skill.name),
                        onTap: () => _choosing
                            ? _toggle(hero.skill)
                            : SkillScreen.open(
                                context,
                                app,
                                hero.skill,
                                from: 'hub hero',
                              ),
                      ),
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, box) {
                          const double gap = 12;
                          final double w = (box.maxWidth - gap) / 2;
                          return Wrap(
                            spacing: gap,
                            runSpacing: gap,
                            children: [
                              for (final SkillStanding s in rest)
                                SizedBox(
                                  width: w,
                                  child: _Tile(
                                    key: ValueKey(
                                      'skills-tile-${s.skill.name}',
                                    ),
                                    s: s,
                                    picked: app.skills.contains(s.skill.name),
                                    choosing: _choosing,
                                    onTap: () => _choosing
                                        ? _toggle(s.skill)
                                        : SkillScreen.open(
                                            context,
                                            app,
                                            s.skill,
                                            from: 'hub tile',
                                          ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                    if (!_choosing) ...[const SizedBox(height: 22), pick],
                  ],
                ),
                // While choosing, Done stays under the thumb.
                if (_choosing)
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: MediaQuery.paddingOf(context).bottom + 12,
                    child: pick,
                  ),
                Positioned(
                  left: 20,
                  top: top + 8,
                  child: BackCircle(
                    onPressed: () => Navigator.of(context).maybePop(),
                    floating: true,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The skill trained most, lit in its hues.
class _Hero extends StatelessWidget {
  const _Hero({
    super.key,
    required this.s,
    required this.onTap,
    this.choosing = false,
    this.picked = false,
    this.label = true,
    this.height = 206,
  });

  final SkillStanding s;
  final bool choosing;
  final bool picked;
  final VoidCallback onTap;

  /// Whether it says "Your strongest" over its name.
  final bool label;
  final double height;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Skill sk = s.skill;
    final Color ink = sk.onHues;
    // A skill nobody has answered in yet shows no score: a ring round a
    // nought read as a mark against the reader (owner, 21 December 2026).
    final bool begun = s.score.answers > 0 || SkillsHubScreen.kLook.value < 2;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: sk.hues,
            ),
            boxShadow: [
              BoxShadow(
                color: Color.lerp(sk.hues.last, Colors.black, 0.28)!,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(-0.9, -1.2),
                      radius: 1.3,
                      colors: [
                        Colors.white.withValues(alpha: 0.24),
                        Colors.white.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
              // The skill's mark, large and faint: an illustration.
              Positioned(
                right: -36,
                bottom: -46,
                child: ExcludeSemantics(
                  child: Opacity(
                    opacity: 0.12,
                    child: CustomPaint(
                      size: const Size.square(150),
                      painter: SkillGlyph(sk, ink),
                    ),
                  ),
                ),
              ),
              if (choosing)
                Positioned(
                  right: 16,
                  top: 16,
                  child: _Pick(on: picked, tone: ink, check: sk.hues.last),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 20, 20, 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (label)
                            Text(
                              l.skillsHubTop.toUpperCase(),
                              style: AppText.label(
                                size: 12,
                                weight: FontWeight.w700,
                                spacing: 1.4,
                                color: ink.withValues(alpha: 0.72),
                              ),
                            ),
                          const Spacer(),
                          Text(
                            l.skillName(sk.name),
                            maxLines: 2,
                            style: AppText.display(
                              size: 28,
                              weight: FontWeight.w600,
                              height: 1.04,
                              spacing: -0.6,
                              color: ink,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            s.name(context),
                            style: AppText.body(
                              size: 14,
                              weight: FontWeight.w700,
                              color: ink.withValues(alpha: 0.86),
                            ),
                          ),
                          if (s.score.week > 0) ...[
                            const SizedBox(height: 2),
                            Text(
                              l.skillsHubWeek(
                                signedNumber(context, s.score.week),
                              ),
                              style: AppText.body(
                                size: 13,
                                color: ink.withValues(alpha: 0.72),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (begun)
                      fitRing(
                        98,
                        s.progress,
                        [ink.withValues(alpha: 0.75), ink],
                        9,
                        ink.withValues(alpha: 0.18),
                        child: Text(
                          scoreNumber(context, s.score.now),
                          style: AppText.display(
                            size: 30,
                            weight: FontWeight.w600,
                            color: ink,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Any other skill: its disc, its score, its name, its level and bar.
class _Tile extends StatelessWidget {
  const _Tile({
    super.key,
    required this.s,
    required this.picked,
    required this.onTap,
    this.choosing = false,
  });

  final SkillStanding s;
  final bool picked;
  final bool choosing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final l = context.l10n;
    final Color tone = s.skill.mark(p.isDark);
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 172,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          decoration: BoxDecoration(
            color: p.surfaceRaised,
            borderRadius: BorderRadius.circular(22),
            boxShadow: cardShadow(p),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkillDisc(skill: s.skill, size: 42),
                  const Spacer(),
                  if (choosing)
                    _Pick(on: picked, tone: tone, check: p.surfaceRaised)
                  else
                    Text(
                      scoreNumber(context, s.score.now),
                      style: AppText.display(
                        size: 24,
                        weight: FontWeight.w600,
                        color: p.ink,
                      ),
                    ),
                ],
              ),
              const Spacer(),
              Text(
                l.skillName(s.skill.name),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.display(
                  size: 17,
                  weight: FontWeight.w600,
                  height: 1.1,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                s.name(context),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(
                  size: 12.5,
                  weight: FontWeight.w600,
                  color: picked ? tone : p.inkMuted,
                ),
              ),
              const SizedBox(height: 9),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: s.progress,
                  minHeight: 5,
                  color: tone,
                  backgroundColor: tone.withValues(alpha: 0.16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A skill as one line of the hub's list: its disc, its name, and, once
/// the reader has answered in it, its level and score.
class _Line extends StatelessWidget {
  const _Line({super.key, required this.s, required this.onTap});

  final SkillStanding s;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final l = context.l10n;
    final bool begun = s.score.answers > 0;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 14, 10),
          child: Row(
            children: [
              SkillDisc(skill: s.skill, size: 40),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.skillName(s.skill.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.display(
                        size: 17,
                        weight: FontWeight.w600,
                        color: p.ink,
                      ),
                    ),
                    if (begun) ...[
                      const SizedBox(height: 2),
                      Text(
                        s.name(context),
                        style: AppText.body(
                          size: 13,
                          weight: FontWeight.w600,
                          color: s.skill.mark(p.isDark),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (begun) ...[
                const SizedBox(width: 10),
                Text(
                  scoreNumber(context, s.score.now),
                  style: AppText.display(
                    size: 20,
                    weight: FontWeight.w600,
                    color: p.ink,
                  ),
                ),
              ],
              const SizedBox(width: 6),
              Icon(Icons.chevron_right_rounded, size: 22, color: p.inkFaint),
            ],
          ),
        ),
      ),
    );
  }
}

/// Chosen or not, while the reader chooses: a full disc with a tick, or a
/// faint empty one. Filled, never outlined.
class _Pick extends StatelessWidget {
  const _Pick({required this.on, required this.tone, required this.check});

  final bool on;
  final Color tone;
  final Color check;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: on ? tone : tone.withValues(alpha: 0.16),
      ),
      child: on ? Icon(Icons.check_rounded, size: 19, color: check) : null,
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

class SkillScreen extends StatelessWidget {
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

  /// Five cards that train the skill, the unread first.
  List<Pill> _deck() {
    final List<Pill> all = [
      for (final Pill p in PillBank.live)
        if (p.book == null && p.place == null && skill.trains(p)) p,
    ];
    final List<Pill> unread = [
      for (final Pill p in all)
        if (!app.seenIds.contains(p.id)) p,
    ];
    return (unread.length >= 5 ? unread : all).take(5).toList();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final l = context.l10n;
    final double top = MediaQuery.paddingOf(context).top;
    final SkillStanding s = SkillStanding(skill, scoreBookOf(app).of(skill));
    final Color tone = skill.mark(p.isDark);
    final List<Principle> moves = [
      for (final Principle m in skill.moves)
        if (m.isReal) m,
    ].take(4).toList();
    int readOf(Principle m) => [
      for (final Pill c in PillBank.live)
        if (c.principle == m && app.seenIds.contains(c.id)) c,
    ].length;
    final List<CardBook> books = booksForSkill(
      skill,
      booksOf(PillBank.live, today: app.today),
    ).take(3).toList();
    final List<Pill> deck = _deck();
    return ScreenView(
      name: 'skill',
      child: Scaffold(
        backgroundColor: p.surface,
        body: Stack(
          children: [
            ListView(
              padding: EdgeInsets.fromLTRB(20, top + 8, 20, 130),
              children: [
                SizedBox(
                  height: 44,
                  child: Row(
                    children: [
                      BackCircle(
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: fitRing(
                    150,
                    s.progress,
                    skill.hues,
                    10,
                    p.ink.withValues(alpha: p.isDark ? 0.1 : 0.07),
                    child: SkillDisc(skill: skill, size: 104),
                  ),
                ),
                const SizedBox(height: 16),
                Semantics(
                  header: true,
                  child: Text(
                    l.skillName(skill.name),
                    textAlign: TextAlign.center,
                    style: AppText.display(
                      size: 32,
                      weight: FontWeight.w600,
                      height: 1.05,
                      spacing: -0.8,
                      color: p.ink,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${s.name(context)} · ${s.toNext(context)}',
                  textAlign: TextAlign.center,
                  style: AppText.body(
                    size: 14,
                    weight: FontWeight.w600,
                    color: tone,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l.skillLine(skill.name),
                  textAlign: TextAlign.center,
                  style: AppText.body(size: 15, height: 1.4, color: p.inkMuted),
                ),
                if (moves.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    l.skillMoves,
                    style: AppText.display(
                      size: 20,
                      weight: FontWeight.w600,
                      color: p.ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    decoration: BoxDecoration(
                      color: p.surfaceRaised,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: cardShadow(p),
                    ),
                    child: Column(
                      children: [
                        for (final Principle m in moves)
                          _MoveRow(
                            name: moveName(l, m),
                            line: moveLine(l, m),
                            read: readOf(m),
                            skill: skill,
                          ),
                      ],
                    ),
                  ),
                ],
                if (books.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    l.skillBooks,
                    style: AppText.display(
                      size: 20,
                      weight: FontWeight.w600,
                      color: p.ink,
                    ),
                  ),
                  const SizedBox(height: 14),
                  LayoutBuilder(
                    builder: (context, box) {
                      const double gap = 14;
                      final double w = (box.maxWidth - gap * 2) / 3;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final (int i, CardBook b) in books.indexed) ...[
                            if (i > 0) const SizedBox(width: gap),
                            _Book(
                              key: ValueKey('skill-book-${b.id}'),
                              book: b,
                              width: w,
                              first: i == 0,
                              onTap: () =>
                                  openBookPage(context, app, b, from: 'skill'),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ],
              ],
            ),
            if (deck.isNotEmpty)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    30,
                    20,
                    MediaQuery.paddingOf(context).bottom + 10,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        p.surface.withValues(alpha: 0),
                        p.surface,
                        p.surface,
                      ],
                      stops: const [0, 0.42, 1],
                    ),
                  ),
                  child: ChunkyButton(
                    key: const ValueKey('skill-train'),
                    label: l.skillTrain,
                    fill: skill.hues.first,
                    ink: skill.onHues,
                    height: 56,
                    onPressed: () {
                      Analytics.capture('skill trained', {'skill': skill.name});
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => DeckViewerScreen(
                            app: app,
                            deck: deck,
                            title: l.skillName(skill.name),
                            initialIndex: 0,
                            countsAsRead: true,
                            source: 'skill',
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MoveRow extends StatelessWidget {
  const _MoveRow({
    required this.name,
    required this.line,
    required this.read,
    required this.skill,
  });

  final String name;
  final String line;
  final int read;
  final Skill skill;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final l = context.l10n;
    final bool met = read > 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: met
                  ? skill.hues.first
                  : p.ink.withValues(alpha: p.isDark ? 0.08 : 0.06),
            ),
            child: Icon(
              met ? Icons.check_rounded : Icons.north_east_rounded,
              size: 18,
              color: met ? skill.onHues : p.inkMuted,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppText.body(
                    size: 15,
                    weight: FontWeight.w700,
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
                const SizedBox(height: 3),
                Text(
                  l.skillMoveRead(read),
                  style: AppText.body(
                    size: 12,
                    weight: FontWeight.w600,
                    color: met ? skill.mark(p.isDark) : p.inkFaint,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Book extends StatelessWidget {
  const _Book({
    super.key,
    required this.book,
    required this.width,
    required this.first,
    required this.onTap,
  });

  final CardBook book;
  final double width;
  final bool first;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                BookCover(book: book, width: width),
                if (first)
                  Positioned(
                    left: 6,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        context.l10n.skillBooksStart,
                        style: AppText.body(
                          size: 12,
                          weight: FontWeight.w800,
                          color: const Color(0xFF15130F),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
