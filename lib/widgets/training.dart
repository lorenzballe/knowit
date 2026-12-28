/// The reader's training: the skills they picked to get better at
/// (lib/data/skills.dart, picked on What to learn) and their score in each,
/// a number with no top that every answer moves, shown from 0
/// (lib/data/skill_scores.dart).
///
/// One vocabulary across the app: the skill's badge (its glyph on its two
/// hues), its score and its line over the month (lib/widgets/skill_score.dart).
/// The subjects are coloured pills, what the reader reads; the skills are
/// never pills, they are what the reading trains. Shown in two places: the
/// first chapter of Your journey ([TrainingChapter]), where every score
/// counts from where the reader last saw it, and a box on the profile
/// ([ProfileTraining]). What the day's cards did to the scores is not said
/// over the finished day any more: the journey says it, counting.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/learn_reading.dart' show SkillTally, skillTallies;
import '../data/skill_scores.dart';
import '../data/skills.dart';
import '../l10n/l10n.dart';
import '../screens/skills_hub_screen.dart' show SkillScreen, skillGround;
import '../remote/knobs.dart';
import '../state/app_state.dart';
import '../state/debug_looks.dart';
import '../theme.dart';
import 'card_edge.dart' show cardLift;
import 'count_since.dart';
import 'fit_text.dart';
import '../data/levels.dart' show LevelMemory, LevelStanding, ScoreLevel;
import '../screens/levels_screen.dart' show LevelsScreen;
import 'level_sun.dart';
import 'level_up.dart' show levelStandingOf;
import 'skill_score.dart';
import 'skills_sheet.dart' show SkillsReading, showSkillsSheet;
import 'ui.dart' show Eyebrow;

/// The skills [app]'s reader picked, in the order they picked them, that
/// this build knows.
List<Skill> pickedSkills(AppState app) => [
  for (final String k in app.skills)
    if (Skill.of(k) case final Skill s) s,
];

/// Opens the page where skills are picked, the profile's one list
/// (lib/widgets/skills_sheet.dart), from wherever it is asked for: the hub
/// of tiles that stood between is gone (owner, 21 December 2026).
void openSkills(BuildContext context, AppState app, {required String from}) =>
    showSkillsSheet(context, app, from: from);

/// A skill's badge: its mark in the skill's own ink on a square of the
/// page's faint ground, as What to learn, the mark's sheet and Your journey
/// draw it. No fill of colour: where a skill is picked its row's edge says
/// its colour, and a wall of bright tiles read as stickers, not a page.
class SkillBadge extends StatelessWidget {
  const SkillBadge({super.key, required this.skill, required this.size});

  final Skill skill;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    // The mark alone, nothing drawn behind it (the owner, 22 December 2026).
    return SizedBox.square(
      dimension: size,
      child: Center(
        child: CustomPaint(
          size: Size.square(size * 0.76),
          painter: SkillGlyph(skill, skill.mark(p.isDark), weight: 1.7),
        ),
      ),
    );
  }
}

/// The colour a skill's line is drawn in: its own, a shade darker on paper.
Color lineColour(BuildContext context, Skill s) => s.mark(context.p.isDark);

/// A score's number as the training sets it: the reader's digits, in
/// figures of one width, so a score counting up does not shake.
TextStyle _figures(TextStyle style) =>
    style.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

/// A score that counts from where the reader last saw it on the journey
/// (count_since.dart): [builder] draws the number at each step, and the
/// mark of how far it went.
Widget _counted(
  String id,
  SkillScore score,
  Widget Function(BuildContext context, String number, Widget? mark) builder,
) => CountSince(
  id: id,
  value: score.now.toDouble(),
  shows: (v) => '${v.round()}',
  builder: (context, v, mark) =>
      builder(context, scoreNumber(context, v.round()), mark),
);

/// One skill the reader picked, tight: its badge, its name and how far its
/// score moved this week, its line over the month, small, and the score,
/// with the mark of how far it went since the reader last looked under it.
class _SkillRow extends StatelessWidget {
  const _SkillRow({required this.skill, required this.score});

  final Skill skill;
  final SkillScore score;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final l = context.l10n;
    return Semantics(
      container: true,
      child: Row(
        key: ValueKey('training-row-${skill.name}'),
        children: [
          SkillBadge(skill: skill, size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.skillName(skill.name),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(
                    size: 14.5,
                    weight: FontWeight.w700,
                    height: 1.2,
                    color: p.ink,
                  ),
                ),
                const SizedBox(height: 1),
                ScoreWeek(score: score, size: 12),
              ],
            ),
          ),
          if (score.answers > 0) ...[
            const SizedBox(width: 10),
            ExcludeSemantics(
              child: SizedBox(
                width: 44,
                child: ScoreSpark(
                  values: score.days,
                  colour: lineColour(context, skill),
                  height: 18,
                ),
              ),
            ),
          ],
          const SizedBox(width: 12),
          _counted(
            'skill.${skill.name}',
            score,
            (context, number, mark) => Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  number,
                  style: _figures(
                    AppText.display(
                      size: 19,
                      weight: FontWeight.w600,
                      height: 1.1,
                      color: p.ink,
                    ),
                  ),
                ),
                ?mark,
              ],
            ),
          ),
          const SizedBox(width: 6),
          // It leads somewhere, and says so.
          Icon(
            Icons.chevron_right_rounded,
            size: 22,
            color: p.ink.withValues(alpha: 0.6),
          ),
        ],
      ),
    );
  }
}

/// The first chapter of Your journey: the reader's Astute score, every
/// answer's, set large, with its week and its month; under it, tight, each
/// skill they picked with its own; the others in a zone of their own below,
/// two to a row, each with its score. With none picked, what training is
/// and the way to pick. The chapter's head carries the way to change them
/// ([TrainingChapter.change]). Every score counts from where the reader
/// last saw it on the journey.
///
/// The skills were each a row as large as the Astute score's own, a badge,
/// a name, a number and a line apiece, four of them as tall as a phone: the
/// owner asked for the one number to stay large and the rest to be smaller
/// and tighter.
class TrainingChapter extends StatelessWidget {
  const TrainingChapter({
    super.key,
    required this.app,
    this.skills = true,
    this.label = true,
  });

  final AppState app;

  /// Whether the strong point and the blind spot stand under the scores:
  /// off, each skill's record says it where it can be acted on (owner, 22
  /// December 2026: the chapter was too long).
  static const RemoteFlag kReading = RemoteFlag(
    'skills.reading',
    fallback: false,
  );

  /// How many skills stand under the score at least: the reader's own, and
  /// after them the ones they score highest in, up to this many. The rest
  /// are behind See all.
  static const RemoteNumber kSkills = RemoteNumber(
    'journey.skills',
    fallback: 3,
    min: 1,
    max: 12,
  );

  /// Whether the skills follow the score: false for the looks of What to
  /// learn that have none (lib/widgets/learn_looks.dart), where the chapter
  /// is the Astute score, its line over the month and its level.
  final bool skills;

  /// Whether the score carries its name over it: false where the chapter's
  /// head already says it.
  final bool label;

  /// The link at the end of the chapter's head: to What to learn.
  static Widget change(BuildContext context, AppState app) => Semantics(
    button: true,
    child: GestureDetector(
      key: const ValueKey('training-change'),
      behavior: HitTestBehavior.opaque,
      onTap: () => openSkills(context, app, from: 'journey'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          context.l10n.edit,
          style: AppText.body(
            size: 12.5,
            weight: FontWeight.w600,
            color: context.p.link,
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final l = context.l10n;
    final ScoreBook book = scoreBookOf(app);
    final List<Skill> picked = pickedSkills(app);
    final List<Skill> others = [
      for (final Skill s in Skill.values)
        if (!picked.contains(s)) s,
    ]..sort((a, b) => book.of(b).now.compareTo(book.of(a).now));
    // The one number is every reader's, skills picked or not: the sun of the
    // level it has reached, and how far the next one is.
    final Widget score = ScoreSun(app: app, score: book.overall, label: label);
    if (!skills) return score;
    final List<Skill> shown = [
      ...picked,
      ...others.take(math.max(0, kSkills.value - picked.length)),
    ];
    // The one number first; then the reader's own (picked in the first run,
    // changed with Edit at the chapter's head), each a box that opens its
    // record.
    final Widget top = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        score,
        const SizedBox(height: 18),
        for (final Skill s in shown) ...[
          const SizedBox(height: 8),
          GestureDetector(
            key: ValueKey('training-skill-${s.name}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => SkillScreen.open(context, app, s, from: 'journey'),
            child: Semantics(
              button: true,
              // Lit in its own colour: what the reader is getting better at
              // stands out from the others (owner, 22 December 2026).
              child: Container(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 13, 10, 13),
                decoration: skillGround(context, s, radius: 22),
                child: _SkillRow(skill: s, score: book.of(s)),
              ),
            ),
          ),
        ],
      ],
    );
    final List<SkillTally> ranked = [
      for (final SkillTally t in skillTallies(app))
        if (t.ranked) t,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        top,
        if (shown.length < Skill.values.length)
          Semantics(
            button: true,
            child: GestureDetector(
              key: const ValueKey('training-all'),
              behavior: HitTestBehavior.opaque,
              onTap: () => openSkills(context, app, from: 'journey others'),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                child: Text(
                  l.learnSeeAll,
                  textAlign: TextAlign.center,
                  style: AppText.body(
                    size: 15,
                    weight: FontWeight.w600,
                    color: p.ink,
                  ),
                ),
              ),
            ),
          ),
        // Under the scores, in the owner's mix, the reading of the answers:
        // where the reader sees clearly, and their blind spot.
        if (kReading.on(app.remoteHere) &&
            DebugLooks.learnPicked == LearnLook.mix) ...[
          const SizedBox(height: 8),
          SkillsReading(
            best: ranked.isEmpty ? null : ranked.first,
            blind: ranked.length > 1 ? ranked.last : null,
            onTap: (s) => SkillScreen.open(context, app, s, from: 'journey'),
          ),
        ],
      ],
    );
  }
}

/// The Astute score at the head of Your training: the sun of the level the
/// reader is on, one ring for every level reached, their number on its disc;
/// under it the level's name, how far the next one is, and how the week
/// went. A tap opens every level (lib/screens/levels_screen.dart).
class ScoreSun extends StatefulWidget {
  const ScoreSun({
    super.key,
    required this.app,
    required this.score,
    this.label = true,
  });

  final AppState app;
  final SkillScore score;

  /// Whether the number carries its name under it on the disc.
  final bool label;

  /// How wide the sun stands, in points.
  static const RemoteNumber kSize = RemoteNumber(
    'journey.sun',
    fallback: 286,
    min: 180,
    max: 350,
  );

  @override
  State<ScoreSun> createState() => _ScoreSunState();
}

class _ScoreSunState extends State<ScoreSun> {
  /// The highest level told, once read: until then, the score's own.
  int? _told;

  @override
  void initState() {
    super.initState();
    LevelMemory.read().then((int? told) {
      if (mounted && told != _told) setState(() => _told = told);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final l = context.l10n;
    final LevelStanding s = levelStandingOf(widget.app, _told);
    final ScoreLevel? next = s.next;
    final bool still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      child: GestureDetector(
        key: const ValueKey('training-score'),
        behavior: HitTestBehavior.opaque,
        onTap: () => LevelsScreen.open(context, widget.app),
        child: _counted(
          'score',
          widget.score,
          (context, number, mark) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: SizedBox.square(
                  dimension: kSunSize(context),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: still ? 1 : 0, end: 1),
                    duration: still
                        ? Duration.zero
                        : const Duration(milliseconds: 900),
                    curve: Curves.easeOutBack,
                    builder: (context, t, child) => LevelSun(
                      reached: s.reached,
                      newest: t,
                      ground: p.surface,
                      child: child,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          number,
                          style: _figures(
                            AppText.display(
                              size: 50,
                              weight: FontWeight.w600,
                              height: 1,
                              spacing: -1.4,
                              color: LevelSun.ink,
                            ),
                          ),
                        ),
                        if (widget.label)
                          Text(
                            l.scoreTitle,
                            style: AppText.body(
                              size: 13,
                              weight: FontWeight.w700,
                              color: LevelSun.ink,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FitText(
                l.scoreLevel(s.level.id),
                key: const ValueKey('level-line'),
                maxLines: 1,
                minSize: 24,
                textAlign: TextAlign.center,
                style: AppText.display(
                  size: 40,
                  weight: FontWeight.w600,
                  height: 1.15,
                  spacing: -1,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                next == null
                    ? l.levelTop
                    : s.answersShort > 0
                    ? l.levelAnswersTo(s.answersShort, l.scoreLevel(next.id))
                    : l.levelPointsTo(s.pointsShort!, l.scoreLevel(next.id)),
                textAlign: TextAlign.center,
                style: AppText.body(
                  size: 16,
                  weight: FontWeight.w500,
                  height: 1.35,
                  color: p.ink.withValues(alpha: .66),
                ),
              ),
              const SizedBox(height: 3),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(child: ScoreWeek(score: widget.score, size: 14)),
                  if (mark != null) ...[const SizedBox(width: 8), mark],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The sun, never wider than the page.
  static double kSunSize(BuildContext context) => math.min(
    ScoreSun.kSize.value.toDouble(),
    MediaQuery.sizeOf(context).width - 40,
  );
}

/// The profile's training: under the subjects, which are coloured pills, not
/// a second wall of pills but the skills picked, at most three, each with its
/// badge, its score and its week; with none picked, what training is. The
/// whole box opens What to learn, where they are picked and every score is.
class ProfileTraining extends StatelessWidget {
  const ProfileTraining({super.key, required this.app});

  final AppState app;

  /// How many of the skills picked the box shows.
  static const int shown = 3;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final l = context.l10n;
    final List<Skill> picked = pickedSkills(app);
    final ScoreBook book = scoreBookOf(app);
    final Widget inside = picked.isEmpty
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.trainingPick,
                style: AppText.body(
                  size: 15,
                  weight: FontWeight.w600,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                l.skillsPickLine,
                style: AppText.body(
                  size: 13.5,
                  height: 1.35,
                  color: p.inkMuted,
                ),
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (int i, Skill s) in picked.take(shown).indexed) ...[
                if (i > 0) const SizedBox(height: 13),
                _row(context, s, book.of(s)),
              ],
              if (picked.length > shown) ...[
                const SizedBox(height: 11),
                Text(
                  l.trainingMore(picked.length - shown),
                  style: AppText.body(
                    size: 12.5,
                    weight: FontWeight.w600,
                    color: p.ink.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ],
          );
    return Semantics(
      container: true,
      button: true,
      label: [
        l.trainingTitle,
        for (final Skill s in picked.take(shown))
          '${l.skillName(s.name)}, ${scoreNumber(context, book.of(s).now)}',
        if (picked.isEmpty) ...[l.trainingPick, l.skillsPickLine],
      ].join('. '),
      hint: l.edit,
      excludeSemantics: true,
      child: GestureDetector(
        key: const ValueKey('profile-skills'),
        behavior: HitTestBehavior.opaque,
        // The owner's mix: the skills as they are, behind a tap, in a sheet
        // like the goal's (lib/widgets/skills_sheet.dart).
        onTap: () => openSkills(context, app, from: 'profile'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: Eyebrow(l.trainingTitle)),
                // Nothing picked, nothing to edit: the box says "Choose
                // skills" itself.
                if (picked.isNotEmpty)
                  Text(
                    l.edit,
                    style: AppText.body(
                      size: 12.5,
                      weight: FontWeight.w500,
                      color: p.link,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 11),
            // The profile's own card, as Your journey's under it.
            Container(
              key: const ValueKey('profile-training'),
              padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
              decoration: BoxDecoration(
                color: p.surfaceRaised,
                borderRadius: BorderRadius.circular(18),
                // Filled, never outlined: a soft lift on paper, none at night.
                boxShadow: cardLift(p),
              ),
              child: Row(
                children: [
                  Expanded(child: inside),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 22,
                    color: p.ink.withValues(alpha: 0.4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, Skill s, SkillScore score) {
    final p = context.p;
    final l = context.l10n;
    return Row(
      key: ValueKey('profile-training-${s.name}'),
      children: [
        SkillBadge(skill: s, size: 30),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.skillName(s.name),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(
                  size: 14.5,
                  weight: FontWeight.w700,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 2),
              ScoreWeek(score: score, size: 12),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          scoreNumber(context, score.now),
          style: AppText.display(
            size: 19,
            weight: FontWeight.w600,
            color: p.ink,
          ),
        ),
      ],
    );
  }
}
