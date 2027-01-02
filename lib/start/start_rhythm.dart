/// The start's third part, the reader's rhythm: what to train, what stops
/// them and what the app does about it, when they read, and the promise.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../data/skills.dart' show Skill;
import '../data/topics.dart' show inkOn, kTopics;
import '../l10n/dates.dart';
import '../l10n/l10n.dart';
import '../models/pill.dart' show Pill, kReviewLadder;
import '../paths/path_road.dart' show PathCrop;
import '../paths/path_steps.dart' show pathName, stepTitle;
import '../paths/paths.dart';
import '../state/personal_answers.dart';
import '../theme.dart';
import '../widgets/fit_text.dart';
import '../widgets/ui.dart' show clockTime;
import 'start_flame.dart';
import 'start_icons.dart';
import 'start_hues.dart';
import 'start_look.dart';
import 'start_model.dart';
import 'start_remote.dart';
import 'start_tastes.dart';

// ── What to train ───────────────────────────────────────────────────────

/// The sign of each skill, in the start's own hand.
const Map<String, String> _skillSigns = {
  'decisions': 'split',
  'critical': 'scan-search',
  'people': 'users',
  'talk': 'message-circle',
  'money': 'coins',
  'focus': 'focus',
  'fakes': 'shield-alert',
  'persuade': 'megaphone',
  'numbers': 'chart-no-axes-column',
  'science': 'flask-conical',
  'lead': 'flag',
  'culture': 'landmark',
};

class StartSkills extends StatefulWidget {
  const StartSkills({super.key, required this.model});

  final StartModel model;

  @override
  State<StartSkills> createState() => _StartSkillsState();
}

class _StartSkillsState extends State<StartSkills>
    with SingleTickerProviderStateMixin {
  /// The grid's own no, when there is no room for one more.
  late final AnimationController _no = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );

  @override
  void dispose() {
    _no.dispose();
    super.dispose();
  }

  void _pick(String key) {
    if (widget.model.toggleSkill(key)) return;
    HapticFeedback.mediumImpact();
    if (!MediaQuery.disableAnimationsOf(context)) _no.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final List<Skill> skills = startSkills();
    final bool full = widget.model.skills.length >= kStartSkillsMost.value;
    final double gap = geo.pick(8, small: 7);
    return StartPageFrame(
      title: StartTitle(l.startSkillsTitle),
      sub: StartSub(l.startSkillsLine),
      needs: geo.pick(470, middle: 440, small: 365),
      child: Padding(
        padding: EdgeInsets.only(top: geo.pick(24, middle: 20, small: 14)),
        child: Rise(
          2,
          child: AnimatedBuilder(
            animation: _no,
            builder: (context, child) => Transform.translate(
              offset: Offset(math.sin(_no.value * math.pi * 3) * 5, 0),
              child: child,
            ),
            child: LayoutBuilder(
              builder: (context, box) {
                final int rows = (skills.length / 2).ceil();
                // Twelve names in one size: the one the longest asks for.
                final double size = startOneSize(
                  context,
                  [for (final Skill s in skills) l.skillName(s.name)],
                  _nameStyle(geo),
                  width: (box.maxWidth - gap) / 2 - _beside - 1,
                  lines: 2,
                );
                final double tall =
                    ((box.maxHeight - 40 - gap * (rows - 1)) / rows).clamp(
                      geo.pick(54, small: 46),
                      64,
                    );
                return Column(
                  children: [
                    for (int r = 0; r < rows; r++) ...[
                      if (r > 0) SizedBox(height: gap),
                      SizedBox(
                        height: tall,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (int c = 0; c < 2; c++) ...[
                              if (c > 0) SizedBox(width: gap),
                              Expanded(
                                child: r * 2 + c < skills.length
                                    ? _tile(skills[r * 2 + c].name, full, size)
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// What stands beside a tile's name: its margins, its sign and the air
  /// between them.
  static const double _beside = 14 + 23 + 10 + 8;

  static TextStyle _nameStyle(StartGeo geo) => AppText.body(
    size: geo.pick(15, small: 14),
    height: 1.2,
    weight: FontWeight.w500,
    color: kStartInk,
  );

  Widget _tile(String key, bool full, double size) {
    final StartGeo geo = StartGeo.of(context);
    final bool on = widget.model.skills.contains(key);
    final String name = context.l10n.skillName(key);
    // Picked, it takes the colour of a subject the reader loves, the first
    // of the first: three skills, their own three colours.
    final Color colour = startFlat(
      widget.model.loved,
      math.max(0, widget.model.skills.indexOf(key)),
    );
    final Color ink = on ? inkOn(colour) : kStartInk;
    return StartTap(
      key: ValueKey('start-skill-$key'),
      label: name,
      picked: on,
      onTap: () => _pick(key),
      child: AnimatedOpacity(
        opacity: full && !on ? 0.5 : 1,
        duration: const Duration(milliseconds: 300),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: on ? 1 : 0),
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOut,
          builder: (context, lit, child) => StartGlass(
            lit: lit,
            radius: 18,
            strong: 1.3,
            colour: colour,
            child: child!,
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 14, end: 8),
            child: Row(
              children: [
                SizedBox.square(
                  dimension: 23,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedOpacity(
                        opacity: on ? 0 : 1,
                        duration: const Duration(milliseconds: 160),
                        child: StartSign(
                          _skillSigns[key] ?? 'compass',
                          size: 21,
                          ink: kStartInk.withValues(alpha: 0.88),
                        ),
                      ),
                      StartTick(
                        on: on,
                        size: 23,
                        disc: ink,
                        ink: on ? colour : kStartOnInk,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: _nameStyle(geo).copyWith(fontSize: size, color: ink),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── What stops them ─────────────────────────────────────────────────────

/// Four things that stop people, and the app's own answer to each, shown
/// rather than told: the line opens, and a piece of the app is in it.
class StartBrake extends StatelessWidget {
  const StartBrake({super.key, required this.model});

  final StartModel model;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final List<Brake> all = [
      for (final String name in kStartBrakes.value)
        ...Brake.values.where((b) => b.name == name),
    ];
    return StartPageFrame(
      title: StartTitle(l.startBrakeTitle),
      sub: StartSub(l.startBrakeLine),
      needs: geo.pick(520, middle: 486, small: 430),
      child: Column(
        children: [
          SizedBox(height: geo.pick(24, middle: 14, small: 11)),
          for (final (int i, Brake b) in all.indexed)
            Padding(
              padding: EdgeInsets.only(
                top: i == 0 ? 0 : geo.pick(9, middle: 7, small: 7),
              ),
              child: Rise(
                2 + math.min(i, 2),
                child: _BrakeRow(
                  key: ValueKey('start-brake-${b.name}'),
                  brake: b,
                  model: model,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BrakeRow extends StatelessWidget {
  const _BrakeRow({super.key, required this.brake, required this.model});

  final Brake brake;
  final StartModel model;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final bool chosen = model.brake != null;
    final bool on = model.brake == brake;
    final (
      String sign,
      String title,
      String line,
      String said,
      String why,
    ) = switch (brake) {
      Brake.time => (
        'timer',
        l.startBrakeTime,
        l.startBrakeTimeLine,
        l.startBrakeTimeSaid,
        l.startBrakeTimeWhy,
      ),
      Brake.where => (
        'compass',
        l.startBrakeWhere,
        l.startBrakeWhereLine,
        l.startBrakeWhereSaid,
        l.startBrakeWhereWhy,
      ),
      Brake.stop => (
        'repeat',
        l.startBrakeStop,
        l.startBrakeStopLine,
        l.startBrakeStopSaid,
        l.startBrakeStopWhy,
      ),
      Brake.forget => (
        'brain',
        l.startBrakeForget,
        l.startBrakeForgetLine,
        l.startBrakeForgetSaid,
        l.startBrakeForgetWhy(
          kReviewLadder[0],
          kReviewLadder[1],
          kReviewLadder[2],
        ),
      ),
    };
    final double letters = MediaQuery.textScalerOf(context).scale(16) / 16;
    final double rest = geo.pick<double>(88, small: 72) * (0.6 + 0.4 * letters);
    final double shut =
        geo.pick<double>(60, middle: 52, small: 50) * (0.6 + 0.4 * letters);
    return StartTap(
      picked: on,
      onTap: () {
        if (on) return;
        model.sayBrake(brake);
        // With large letters the page scrolls, and an answer that opens at
        // its foot is brought up whole.
        Future<void>.delayed(const Duration(milliseconds: 540), () {
          if (!context.mounted || Scrollable.maybeOf(context) == null) return;
          Scrollable.ensureVisible(
            context,
            duration: const Duration(milliseconds: 320),
            curve: kStartEase,
            alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
          );
        });
      },
      child: AnimatedOpacity(
        opacity: chosen && !on ? 0.58 : 1,
        duration: const Duration(milliseconds: 300),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: chosen ? 1 : 0),
          duration: const Duration(milliseconds: 520),
          curve: const Cubic(0.2, 0.86, 0.25, 1),
          builder: (context, c, _) => TweenAnimationBuilder<double>(
            tween: Tween(end: on ? 1 : 0),
            duration: const Duration(milliseconds: 520),
            curve: const Cubic(0.2, 0.86, 0.25, 1),
            builder: (context, open, _) => StartGlass(
              lit: open.clamp(0, 1),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: ui.lerpDouble(rest, shut, c),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: 20,
                          end: 18,
                        ),
                        child: Row(
                          children: [
                            StartSign(
                              sign,
                              size: 23,
                              ink: kStartInk.withValues(alpha: 0.88),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  FitText(
                                    title,
                                    maxLines: 1,
                                    minSize: 14,
                                    style: AppText.body(
                                      size: geo.pick(17, small: 16),
                                      height: 22 / 17,
                                      weight: FontWeight.w600,
                                      color: kStartInk,
                                    ),
                                  ),
                                  ClipRect(
                                    child: Align(
                                      alignment: Alignment.topLeft,
                                      heightFactor: 1 - c.clamp(0, 1),
                                      child: Opacity(
                                        opacity: (1 - c * 2).clamp(0, 1),
                                        child: FitText(
                                          line,
                                          maxLines: 1,
                                          minSize: 12,
                                          style: AppText.body(
                                            size: 14,
                                            height: 20 / 14,
                                            color: kStartMuted,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            StartTick(on: on),
                          ],
                        ),
                      ),
                    ),
                    if (open > 0.001)
                      ClipRect(
                        child: Align(
                          alignment: Alignment.topCenter,
                          heightFactor: open.clamp(0, 1),
                          child: Opacity(
                            opacity: ((open - 0.3) / 0.5).clamp(0, 1),
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                geo.pick(18, small: 16),
                                geo.pick(4, middle: 0, small: 0),
                                geo.pick(18, small: 16),
                                geo.pick(18, middle: 15, small: 13),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _BrakeScene(brake: brake, model: model),
                                  SizedBox(
                                    height: geo.pick(16, middle: 12, small: 10),
                                  ),
                                  FitText(
                                    said,
                                    maxLines: 1,
                                    minSize: 15,
                                    style: AppText.display(
                                      size: geo.pick(19, small: 17),
                                      height: 25 / 19,
                                      spacing: -0.15,
                                      color: kStartInk,
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    why,
                                    style: AppText.body(
                                      size: geo.pick(15, small: 14),
                                      height: 1.4,
                                      color: kStartMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The piece of the app inside an answer, playing once as it opens.
class _BrakeScene extends StatefulWidget {
  const _BrakeScene({required this.brake, required this.model});

  final Brake brake;
  final StartModel model;

  @override
  State<_BrakeScene> createState() => _BrakeSceneState();
}

class _BrakeSceneState extends State<_BrakeScene>
    with SingleTickerProviderStateMixin {
  static const double _span = 2800;
  late final AnimationController _play = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_play.status != AnimationStatus.dismissed) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _play.value = 1;
    } else {
      _play.forward();
    }
  }

  @override
  void dispose() {
    _play.dispose();
    super.dispose();
  }

  /// How far along, from [from] for [long] milliseconds.
  double _t(double from, double long, [Curve curve = Curves.linear]) =>
      curve.transform(((_play.value * _span - from) / long).clamp(0, 1));

  @override
  Widget build(BuildContext context) => MediaQuery.withNoTextScaling(
    child: AnimatedBuilder(
      animation: _play,
      builder: (context, _) => switch (widget.brake) {
        Brake.time => _time(context),
        Brake.where => _where(context),
        Brake.stop => _stop(context),
        Brake.forget => _forget(context),
      },
    ),
  );

  /// Two minutes going by while the five are read.
  Widget _time(BuildContext context) {
    final StartGeo geo = StartGeo.of(context);
    final List<Pill> five = widget.model.app.todaysDeck.take(5).toList();
    final double k = _t(480, 2200);
    final int s = (120 * k).round();
    final double w = geo.pick(60, small: 48), h = w / StartCardFace.ratio;
    final double over = geo.pick(29, small: 23);
    return SizedBox(
      height: geo.pick(104, small: 82),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}',
                  style:
                      AppText.display(
                        size: geo.pick(50, small: 44),
                        height: 1.1,
                        spacing: -1.5,
                        color: kStartInk,
                      ).copyWith(
                        fontFeatures: const [
                          ui.FontFeature.tabularFigures(),
                          ui.FontFeature.liningFigures(),
                        ],
                      ),
                ),
              ),
            ),
          ),
          if (five.isNotEmpty)
            SizedBox(
              width: w + (five.length - 1) * (w - over),
              height: h + 6,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  for (final (int i, Pill p) in five.indexed)
                    Positioned(
                      left: i * (w - over),
                      top: (i - 2) * (i - 2) * 1.1,
                      child: Opacity(
                        opacity: _t(140 + i * 50, 300),
                        child: Transform.translate(
                          offset: Offset(
                            30 * (1 - _t(140 + i * 50, 500, kStartEase)),
                            0,
                          ),
                          child: Transform.rotate(
                            angle: (i - 2) * 1.6 * math.pi / 180,
                            child: Stack(
                              children: [
                                StartPicture(
                                  width: w,
                                  height: h,
                                  radius: 8,
                                  child: StartCardFace(pill: p),
                                ),
                                Positioned(
                                  left: 5,
                                  bottom: 6,
                                  child: StartTick(
                                    on: k * 5 >= i + 0.999,
                                    size: 19,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// The first three steps of the path of the subject loved first.
  Widget _where(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final LearnPath? path = startPath(widget.model);
    if (path == null) return const SizedBox.shrink();
    final List<PathStep> steps = [
      for (final PathChapter c in path.chapters) ...c.steps,
    ];
    final double w = geo.pick(84, middle: 74, small: 66);
    return Row(
      children: [
        StartPicture(
          width: w,
          height: w * 136 / 84,
          radius: 12,
          child: PathCrop(path),
        ),
        SizedBox(width: geo.pick(18, small: 15)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (int i, PathStep s) in steps.take(3).indexed) ...[
                if (i > 0) SizedBox(height: geo.pick(9, middle: 6, small: 5)),
                Row(
                  children: [
                    Container(
                      width: geo.pick(26, small: 22),
                      height: geo.pick(26, small: 22),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == 0 ? kStartInk : null,
                        border: i == 0
                            ? null
                            : Border.all(color: const Color(0x33FFFFFF)),
                        boxShadow: i == 0
                            ? const [
                                BoxShadow(
                                  color: Color(0x24FFFFFF),
                                  spreadRadius: 5,
                                ),
                              ]
                            : null,
                      ),
                      child: Text(
                        '${i + 1}',
                        style: AppText.body(
                          size: 13,
                          height: 1,
                          weight: FontWeight.w600,
                          color: i == 0 ? Colors.black : kStartMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: FitText(
                        stepTitle(context, s),
                        maxLines: 2,
                        minSize: 13,
                        ellipsis: true,
                        style: AppText.body(
                          size: geo.pick(15, small: 14),
                          height: 19 / 15,
                          weight: i == 0 ? FontWeight.w600 : FontWeight.w500,
                          color: i == 0 ? kStartInk : kStartMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              SizedBox(height: geo.pick(12, middle: 9, small: 8)),
              FitText(
                l.startSteps(steps.length, pathName(context, path)),
                maxLines: 1,
                minSize: 12,
                style: AppText.body(
                  size: 13,
                  height: 17 / 13,
                  color: kStartMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// A week with a day missed, and the spare day that held it.
  Widget _stop(BuildContext context) {
    final String tag = Localizations.localeOf(context).toLanguageTag();
    final DateFormat narrow = DateFormat('EEEEE', tag);
    // Any Monday: only its letters are read.
    final DateTime monday = DateTime(2024, 1, 1);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: LayoutBuilder(
        builder: (context, box) {
          final double w = math.min(44, box.maxWidth / 7);
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (int i = 0; i < 7; i++)
                SizedBox(
                  width: w,
                  child: Column(
                    children: [
                      SizedBox(
                        height: 44,
                        child: Builder(
                          builder: (context) {
                            final bool spare = i == 4;
                            final double from = spare ? 1150 : 250 + i * 100;
                            final double k = _t(from, 460, kStartSpring);
                            return Opacity(
                              opacity: 0.2 + 0.8 * _t(from, 300),
                              child: Transform.scale(
                                scale: 0.8 + 0.2 * k,
                                child: spare
                                    ? Center(
                                        child: Container(
                                          width: 36,
                                          height: 36,
                                          alignment: Alignment.center,
                                          decoration: const BoxDecoration(
                                            color: kStartInk,
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: Color(0x66FFFFFF),
                                                blurRadius: 20,
                                                spreadRadius: -2,
                                              ),
                                            ],
                                          ),
                                          child: const StartSign(
                                            'shield-check',
                                            size: 22,
                                            ink: Colors.black,
                                            weight: 1.9,
                                          ),
                                        ),
                                      )
                                    : const Center(
                                        child: OverflowBox(
                                          maxWidth: 60,
                                          maxHeight: 60,
                                          child: StartFlame(
                                            width: 48,
                                            halo: 0.7,
                                          ),
                                        ),
                                      ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        narrow.format(monday.add(Duration(days: i))),
                        style: AppText.body(
                          size: 13,
                          height: 16 / 13,
                          weight: FontWeight.w500,
                          color: i == 4 ? kStartInk : kStartMuted,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  /// What is kept of a thing read once, and of one that comes back.
  Widget _forget(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final double k = box.maxWidth / 306;
        return SizedBox(
          height: geo.pick<double>(118, small: 102) * math.min(k, 1) + 18,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                bottom: 18,
                child: CustomPaint(
                  painter: _CurvePainter(
                    line: _t(250, 1500, const Cubic(0.5, 0.1, 0.3, 1)),
                    under: _t(1100, 600),
                    dots: [
                      for (int i = 0; i < 3; i++)
                        _t(550 + i * 360, 350, kStartSpring),
                    ],
                  ),
                ),
              ),
              for (final (int i, double x) in const [
                42.0,
                110.0,
                216.0,
              ].indexed)
                Positioned(
                  left: x * k - 50,
                  width: 100,
                  bottom: 0,
                  child: Text(
                    l.startDays(kReviewLadder[i]),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: AppText.body(
                      size: 13,
                      height: 16 / 13,
                      weight: FontWeight.w500,
                      color: kStartMuted,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// The path the start speaks of: the first loved subject that has one, or
/// the first subject of all that does.
LearnPath? startPath(StartModel model) {
  for (final String key in [...model.loved, ...kTopics.keys]) {
    if (subjectPath(key) case final LearnPath p when p.chapters.isNotEmpty) {
      return p;
    }
  }
  return null;
}

/// The curve of what is forgotten, dashed, and the one held up by the card
/// that comes back three times.
class _CurvePainter extends CustomPainter {
  const _CurvePainter({
    required this.line,
    required this.under,
    required this.dots,
  });

  final double line;
  final double under;
  final List<double> dots;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 306, size.height / 118);
    final Path lost = Path()
      ..moveTo(4, 22)
      ..cubicTo(18, 62, 44, 84, 96, 92)
      ..cubicTo(170, 99, 240, 101, 302, 102);
    final Path held = Path()
      ..moveTo(4, 22)
      ..cubicTo(10, 44, 22, 58, 42, 66)
      ..lineTo(42, 22)
      ..cubicTo(56, 38, 78, 50, 110, 56)
      ..lineTo(110, 22)
      ..cubicTo(140, 32, 180, 40, 216, 43)
      ..lineTo(216, 22)
      ..cubicTo(246, 25, 276, 27, 302, 28);
    final Path area = Path.from(held)
      ..lineTo(302, 104)
      ..lineTo(4, 104)
      ..close();
    // The forgetting, dashed.
    final Paint dash = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..color = kStartMuted.withValues(alpha: 0.6);
    for (final ui.PathMetric m in lost.computeMetrics()) {
      for (double d = 0; d < m.length; d += 8) {
        canvas.drawPath(m.extractPath(d, math.min(d + 3, m.length)), dash);
      }
    }
    if (under > 0) {
      canvas.drawPath(
        area,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, 22),
            const Offset(0, 104),
            [
              kStartInk.withValues(alpha: 0.26 * under),
              kStartInk.withValues(alpha: 0),
            ],
          ),
      );
    }
    final Paint ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = kStartInk;
    for (final ui.PathMetric m in held.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * line), ink);
    }
    for (final (int i, double x) in const [42.0, 110.0, 216.0].indexed) {
      if (dots[i] <= 0) continue;
      canvas.drawCircle(
        Offset(x, 22),
        4.5 * dots[i],
        Paint()..color = kStartInk,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CurvePainter old) =>
      old.line != line || old.under != under || !listEquals(old.dots, dots);
}

// ── When ────────────────────────────────────────────────────────────────

/// What a page with a line of values right above its button leaves free.
double _aboveScale(StartGeo geo) =>
    geo.foot +
    geo.button +
    geo.pick<double>(22, middle: 18, small: 12) +
    21 +
    geo.pick<double>(12, middle: 10, small: 8);

/// When they read: the phone as it will be at that hour, with the one
/// notification the app sends on it, its real words.
class StartWhen extends StatelessWidget {
  const StartWhen({super.key, required this.model});

  final StartModel model;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final List<ReadWhen> all = ReadWhen.values;
    final List<String> names = [
      l.reminderAskMorning,
      l.startWhenBreak,
      l.reminderAskEvening,
    ];
    return StartPageFrame(
      title: StartTitle(l.startWhenTitle),
      sub: StartSub(l.startWhenLine),
      needs: geo.pick(430, middle: 410, small: 376),
      bottom: _aboveScale(geo),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: geo.pick(22, middle: 16, small: 12)),
          Expanded(
            child: Rise(2, child: _Phone(model: model)),
          ),
          SizedBox(height: geo.pick(14, small: 8)),
          Rise(
            3,
            child: StartScale(
              key: const ValueKey('start-when'),
              names: names,
              under: [
                for (final ReadWhen w in all)
                  clockTime(context, PersonalAnswers.timeOf(w)),
              ],
              at: all.indexOf(model.when),
              height: geo.pick(60, small: 52),
              radius: 18,
              onPick: (i) => model.sayWhen(all[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _Phone extends StatefulWidget {
  const _Phone({required this.model});

  final StartModel model;

  @override
  State<_Phone> createState() => _PhoneState();
}

class _PhoneState extends State<_Phone> with TickerProviderStateMixin {
  /// The notification coming down.
  late final AnimationController _drop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );

  /// The sky turning from one hour to another.
  late final AnimationController _sky = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    value: 1,
  );
  late int _from = _at, _to = _at;
  Timer? _wait;
  bool _first = true;

  int get _at => ReadWhen.values.indexOf(widget.model.when);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_first && _drop.value == 0 && _wait == null) _bring();
  }

  @override
  void didUpdateWidget(_Phone old) {
    super.didUpdateWidget(old);
    if (_at != _to) {
      _from = _to;
      _to = _at;
      _sky.forward(from: 0);
      _bring();
    }
  }

  void _bring() {
    _wait?.cancel();
    if (MediaQuery.disableAnimationsOf(context)) {
      _drop.value = 1;
      _sky.value = 1;
      return;
    }
    _drop.value = 0;
    _wait = Timer(Duration(milliseconds: _first ? 760 : 240), () {
      if (!mounted) return;
      if (!_first) HapticFeedback.lightImpact();
      _first = false;
      _drop.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _wait?.cancel();
    _drop.dispose();
    _sky.dispose();
    super.dispose();
  }

  /// The phone's own letters, as its lock screen sets them.
  static TextStyle _system(double size, double height, FontWeight weight) =>
      TextStyle(
        fontFamily: defaultTargetPlatform == TargetPlatform.iOS
            ? (size >= 20 ? 'CupertinoSystemDisplay' : 'CupertinoSystemText')
            : 'Roboto',
        fontSize: size,
        height: height / size,
        fontWeight: weight,
        color: Colors.white,
      );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final String at = PersonalAnswers.timeOf(widget.model.when);
    final DateTime day = widget.model.app.firstNudgeAt(at);
    final String tag = Localizations.localeOf(context).toLanguageTag();
    final String question = widget.model.app.nudgeOn(day).question;
    final bool tight = geo.room != StartRoom.large;
    return ExcludeSemantics(
      child: MediaQuery.withNoTextScaling(
        child: LayoutBuilder(
          builder: (context, box) {
            final double wide = math.min(360, box.maxWidth);
            // The whole question is said, a hair smaller where the phone is
            // narrow, and the phone stays in sight as far down as it goes.
            double size = 15;
            int lines = 1;
            for (; ; size -= 0.5) {
              final TextPainter words = TextPainter(
                text: TextSpan(
                  text: question,
                  style: _system(size, size * 1.3, FontWeight.w400),
                ),
                textDirection: Directionality.of(context),
                maxLines: _Nudge.lines,
              )..layout(maxWidth: wide - 18 - 20 - 28 - 51);
              final bool whole = !words.didExceedMaxLines;
              lines = words.computeLineMetrics().length;
              words.dispose();
              if (whole || size <= 13) break;
            }
            final double end = tight ? 168.0 : 198.0;
            final double low = 9 + end + 46 + size * 1.3 * lines + 8;
            final double from = (low / box.maxHeight).clamp(0.7, 0.9);
            return ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (r) => LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: const [Colors.black, Colors.black, Color(0x00000000)],
                stops: [0, from, 1],
              ).createShader(r),
              child: ClipRect(
                clipper: const _SidesOut(),
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: 640,
                  maxHeight: 640,
                  minWidth: wide,
                  maxWidth: wide,
                  child: CustomPaint(
                    painter: const _FramePainter(),
                    child: Padding(
                      padding: const EdgeInsets.all(9),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(49),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: AnimatedBuilder(
                                animation: _sky,
                                builder: (context, _) => CustomPaint(
                                  painter: _SkyPainter(_from, _to, _sky.value),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 13,
                              left: 0,
                              right: 0,
                              child: Center(
                                child: Container(
                                  width: 100,
                                  height: 29,
                                  decoration: BoxDecoration(
                                    color: Colors.black,
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: tight ? 54 : 64,
                              left: 20,
                              right: 20,
                              child: FitText(
                                formatDay(DateFormat.MMMMEEEEd(tag), day),
                                maxLines: 1,
                                minSize: 13,
                                textAlign: TextAlign.center,
                                style: _system(
                                  18,
                                  23,
                                  FontWeight.w600,
                                ).copyWith(color: const Color(0xF0FFFFFF)),
                              ),
                            ),
                            Positioned(
                              top: tight ? 72 : 84,
                              left: 16,
                              right: 16,
                              child: ShaderMask(
                                blendMode: BlendMode.srcIn,
                                shaderCallback: (r) => const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xF5FFFFFF),
                                    Color(0xB3FFFFFF),
                                  ],
                                ).createShader(r),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    // A lock screen says the hour and its
                                    // minutes alone, whichever way it counts.
                                    clockTime(
                                      context,
                                      at,
                                    ).replaceAll(RegExp(r'[^0-9:.]'), ''),
                                    style:
                                        _system(
                                          tight ? 76 : 88,
                                          tight ? 84 : 96,
                                          FontWeight.w600,
                                        ).copyWith(
                                          letterSpacing: -3,
                                          fontFeatures: const [
                                            ui.FontFeature.tabularFigures(),
                                          ],
                                        ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: end,
                              left: 10,
                              right: 10,
                              child: AnimatedBuilder(
                                animation: _drop,
                                builder: (context, child) {
                                  final double k = const Cubic(
                                    0.2,
                                    1.25,
                                    0.35,
                                    1,
                                  ).transform(_drop.value);
                                  return Opacity(
                                    opacity: (_drop.value * 2).clamp(0, 1),
                                    child: Transform.translate(
                                      offset: Offset(0, -34 * (1 - k)),
                                      child: Transform.scale(
                                        scale: 0.92 + 0.08 * k,
                                        child: child,
                                      ),
                                    ),
                                  );
                                },
                                child: AnimatedBuilder(
                                  animation: _sky,
                                  builder: (context, _) => _Nudge(
                                    glass: Color.lerp(
                                      _glassOf(_from),
                                      _glassOf(_to),
                                      _sky.value,
                                    )!,
                                    title: l.nudgeTitle,
                                    question: question,
                                    size: size,
                                    now: l.notifPreNow,
                                    style: _system,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Darker where the sky behind it is bright, so its words are read.
  static Color _glassOf(int i) => const [
    Color(0x742F274F),
    Color(0x730A3A94),
    Color(0x38FFFFFF),
  ][i.clamp(0, 2)];
}

/// Cuts what is under the phone's page, not the keys at its sides.
class _SidesOut extends CustomClipper<Rect> {
  const _SidesOut();

  @override
  Rect getClip(Size size) => Rect.fromLTRB(-4, -1, size.width + 4, size.height);

  @override
  bool shouldReclip(_SidesOut old) => false;
}

class _Nudge extends StatelessWidget {
  const _Nudge({
    required this.glass,
    required this.title,
    required this.question,
    required this.size,
    required this.now,
    required this.style,
  });

  final Color glass;
  final String title;
  final String question;

  /// The size the question is set in.
  final double size;
  final String now;
  final TextStyle Function(double, double, FontWeight) style;

  /// How many lines of a notification a lock screen shows.
  static const int lines = 4;

  /// The glass of a lock screen: what is behind it blurred, and its colours
  /// woken a little.
  static final ui.ImageFilter _frost = ui.ImageFilter.compose(
    outer: const ColorFilter.matrix([
      1.5512, -0.5006, -0.0505, 0, 0, //
      -0.1488, 1.1994, -0.0505, 0, 0, //
      -0.1488, -0.5006, 1.6495, 0, 0, //
      0, 0, 0, 1, 0, //
    ]),
    inner: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
  );

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(26),
    child: BackdropFilter(
      filter: _frost,
      child: Container(
        padding: const EdgeInsets.fromLTRB(13, 13, 15, 13),
        decoration: BoxDecoration(
          color: glass,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: const Color(0x66FFFFFF), width: 0.7),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/brand/mark-light.png',
                width: 40,
                height: 40,
                filterQuality: FilterQuality.medium,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: FitText(
                          title,
                          maxLines: 1,
                          minSize: 12,
                          style: style(15, 20, FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        now,
                        style: style(
                          13,
                          18,
                          FontWeight.w400,
                        ).copyWith(color: const Color(0xB8FFFFFF)),
                      ),
                    ],
                  ),
                  Text(
                    question,
                    maxLines: lines,
                    overflow: TextOverflow.ellipsis,
                    style: style(size, size * 1.3, FontWeight.w400),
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

/// The phone's edge: dark metal, with a hair of light round it.
class _FramePainter extends CustomPainter {
  const _FramePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final RRect body = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(58),
    );
    final Paint key = Paint()..color = const Color(0xFF3A3A3F);
    for (final Rect r in [
      const Rect.fromLTWH(-3, 112, 3, 58),
      const Rect.fromLTWH(-3, 186, 3, 58),
      Rect.fromLTWH(size.width, 138, 3, 86),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(2)),
        key,
      );
    }
    canvas.drawRRect(body, Paint()..color = const Color(0xFF050506));
    void ring(double inset, double width, Color c) => canvas.drawRRect(
      body.deflate(inset + width / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = c,
    );
    ring(3, 1, const Color(0xFF55555B));
    ring(1, 2, const Color(0xFF2B2B2F));
    ring(0, 1, const Color(0xFF8B8B92));
  }

  @override
  bool shouldRepaint(_FramePainter old) => false;
}

/// The three skies of a day, one turning into the next.
class _SkyPainter extends CustomPainter {
  const _SkyPainter(this.from, this.to, this.k);

  final int from;
  final int to;
  final double k;

  @override
  void paint(Canvas canvas, Size size) {
    if (k < 1) _sky(canvas, size, from, 1);
    _sky(canvas, size, to, Curves.easeInOut.transform(k.clamp(0, 1)));
  }

  static void _sky(Canvas canvas, Size size, int which, double a) {
    if (a <= 0) return;
    Color on(int argb) {
      final Color c = Color(argb);
      return c.withValues(alpha: c.a * a);
    }

    final (List<int> air, List<double> at) = switch (which) {
      0 => (
        const [0xFF1F3F8A, 0xFF6F7EC9, 0xFFE39AA6, 0xFFFFB98A, 0xFFFFD9A0],
        const [0.0, 0.20, 0.40, 0.54, 0.70],
      ),
      1 => (
        const [0xFF0B57DD, 0xFF2F8BFF, 0xFF7FC0FF, 0xFFCFE9FF],
        const [0.0, 0.24, 0.48, 0.72],
      ),
      _ => (
        const [0xFF090A2C, 0xFF1B1864, 0xFF4A2CA6, 0xFF9A46B8, 0xFFEE7F93],
        const [0.0, 0.22, 0.44, 0.60, 0.78],
      ),
    };
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, Offset(0, size.height), [
          for (final int c in air) on(c),
        ], at),
    );
    // The light in it: a sun coming up, one high, a moon.
    final (
      Offset c,
      double rx,
      double ry,
      List<int> glow,
      List<double> gs,
    ) = switch (which) {
      0 => (
        const Offset(0.50, 0.66),
        0.70,
        0.34,
        const [0xFFFFF3D0, 0x66FFD99A, 0x00FFD99A],
        const [0.0, 0.46, 1.0],
      ),
      1 => (
        const Offset(0.82, 0.04),
        0.60,
        0.30,
        const [0xB8FFFFFF, 0x2EFFFFFF, 0x00FFFFFF],
        const [0.0, 0.52, 1.0],
      ),
      _ => (
        const Offset(0.78, 0.12),
        0.46,
        0.24,
        const [0x6BFFFFFF, 0x26B9A8FF, 0x00B9A8FF],
        const [0.0, 0.54, 1.0],
      ),
    };
    final double w = size.width * rx, h = size.height * ry;
    canvas
      ..save()
      ..translate(size.width * c.dx, size.height * c.dy)
      ..scale(w / h, 1)
      ..drawCircle(
        Offset.zero,
        h,
        Paint()
          ..shader = ui.Gradient.radial(Offset.zero, h, [
            for (final int g in glow) on(g),
          ], gs),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_SkyPainter old) =>
      old.k != k || old.from != from || old.to != to;
}

// ── The promise ─────────────────────────────────────────────────────────

const List<int> kStartGoals = [3, 7, 14, 30];

/// How many days in a row, to begin with: a ring of thirty that lights as
/// far as the number goes, round the flame that will stand on Today.
class StartGoal extends StatelessWidget {
  const StartGoal({super.key, required this.model, required this.hold});

  final StartModel model;

  /// How far the button under it is held, 0 to 1.
  final ValueNotifier<double> hold;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    return StartPageFrame(
      title: StartTitle(l.personalGoalTitle),
      sub: StartSub(l.startGoalLine),
      needs: 360,
      bottom: _aboveScale(geo),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: geo.pick(16, small: 8)),
          Expanded(
            child: Rise(
              2,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox.square(
                    dimension: 300,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: model.goal.toDouble()),
                      duration: const Duration(milliseconds: 760),
                      curve: kStartEase,
                      builder: (context, lit, _) =>
                          ValueListenableBuilder<double>(
                            valueListenable: hold,
                            builder: (context, k, _) => _ring(lit, k),
                          ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: geo.pick(18, small: 8)),
          Rise(
            3,
            child: StartScale(
              key: const ValueKey('start-goal'),
              names: [for (final int g in kStartGoals) '$g'],
              under: [
                l.startGoalEasy,
                l.personalGoalPopular,
                l.startGoalSerious,
                l.startGoalIntense,
              ],
              at: kStartGoals.indexOf(model.goal),
              height: geo.pick(60, small: 52),
              radius: 18,
              onPick: (i) => model.sayGoal(kStartGoals[i]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ring(double lit, double k) {
    // Held, the days light again one by one, and the flame grows.
    final double on = k > 0 ? math.max(0.01, k * model.goal) : lit;
    final math.Random r = math.Random((k * 997).round());
    final Offset shake = k > 0
        ? Offset((r.nextDouble() - 0.5) * k * 2, (r.nextDouble() - 0.5) * k * 2)
        : Offset.zero;
    final double grown = 0.84 + 0.16 * ((model.goal - 3) / 27).clamp(0, 1);
    return Semantics(
      label: '${model.goal}',
      excludeSemantics: true,
      child: CustomPaint(
        painter: _DaysPainter(on),
        child: Center(
          child: Transform.translate(
            offset: const Offset(0, -5) + shake,
            child: SizedBox(
              width: 226,
              height: 213,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedScale(
                    scale: grown,
                    alignment: const Alignment(0, 0.76),
                    duration: const Duration(milliseconds: 500),
                    curve: const Cubic(0.2, 1.4, 0.4, 1),
                    child: Transform.scale(
                      scale: 1 + 0.3 * k,
                      alignment: const Alignment(0, 0.76),
                      child: const StartFlame(width: 226),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 213 * 0.61 - 27,
                    child: Text(
                      '${model.goal}',
                      textAlign: TextAlign.center,
                      textScaler: TextScaler.noScaling,
                      style:
                          AppText.display(
                            size: 74,
                            height: 1,
                            spacing: -2.6,
                            color: const Color(0xFF2B0906),
                          ).copyWith(
                            fontFeatures: const [
                              ui.FontFeature.liningFigures(),
                            ],
                          ),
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

/// The ring of thirty days, lit up to [lit].
class _DaysPainter extends CustomPainter {
  const _DaysPainter(this.lit);

  final double lit;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    // Drawn 302 across, edge to edge.
    final double k = size.width / 302;
    canvas.scale(k);
    final RRect day = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-3, -151, 6, 21),
      const Radius.circular(3),
    );
    for (int i = 0; i < 30; i++) {
      final double on = (lit - i).clamp(0, 1);
      final Color c = on > 0
          ? Color.lerp(
              const Color(0xFFFFC93C),
              const Color(0xFFFF3B2E),
              i / 29,
            )!.withValues(alpha: math.max(0.16, on))
          : kStartInk.withValues(alpha: 0.16);
      canvas
        ..save()
        ..rotate((i + 0.5) * 12 * math.pi / 180)
        ..drawRRect(day, Paint()..color = c)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_DaysPainter old) => old.lit != lit;
}

/// The promise kept: the flame made of its own sparks, the number in it, and
/// nothing else on the page.
class StartPromised extends StatelessWidget {
  const StartPromised({super.key, required this.model});

  final StartModel model;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final Size size = geo.size;
    final double s = math.min(size.width * 0.84, size.height * 0.42);
    final double cy = size.height * 0.36;
    return Stack(
      fit: StackFit.expand,
      children: [
        EmberFlame(
          centre: Alignment(0, cy / size.height * 2 - 1),
          size: s,
          from: Alignment(
            0,
            (size.height - geo.foot - geo.button / 2) / size.height * 2 - 1,
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: cy + s * 0.13 - s * 0.15,
          child: Rise(
            0,
            after: 420,
            child: Text(
              '${model.goal}',
              textAlign: TextAlign.center,
              textScaler: TextScaler.noScaling,
              style:
                  AppText.display(
                    size: s * 0.3,
                    height: 1,
                    spacing: -s * 0.009,
                    color: Colors.white,
                  ).copyWith(
                    fontFeatures: const [ui.FontFeature.liningFigures()],
                    shadows: const [
                      Shadow(
                        color: Color(0xFFC4123A),
                        blurRadius: 22,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
            ),
          ),
        ),
        Positioned(
          left: geo.side,
          right: geo.side,
          bottom: geo.low + geo.pick(128, small: 104),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Rise(
                1,
                after: 420,
                child: StartTitle(
                  l.startPromisedTitle,
                  size: geo.pick(46, small: 40),
                ),
              ),
              const SizedBox(height: 8),
              Rise(
                2,
                after: 420,
                child: StartSub(l.startPromisedLine('${model.goal}'), size: 17),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
