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
import '../l10n/l10n.dart';
import '../models/pill.dart' show Pill, kReviewLadder;
import '../paths/path_road.dart' show PathCrop;
import '../paths/path_steps.dart' show pathName, stepTitle;
import '../paths/paths.dart';
import '../screens/personalize_screen.dart'
    show ColourCard, ColourTick, HourSky;
import '../state/personal_answers.dart';
import '../theme.dart';
import '../widgets/fit_text.dart';
import '../widgets/ui.dart' show clockTime;
import 'start_flame.dart';
import 'start_icons.dart';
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
                      74,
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
  static const double _beside = 13 + 23 + 9 + 6;

  static TextStyle _nameStyle(StartGeo geo) => AppText.body(
    size: geo.pick(15, small: 14),
    height: 1.2,
    weight: FontWeight.w600,
    spacing: -0.2,
    color: kStartInk,
  );

  Widget _tile(String key, bool full, double size) {
    final StartGeo geo = StartGeo.of(context);
    final bool on = widget.model.skills.contains(key);
    final String name = context.l10n.skillName(key);
    // Each skill has its colour: its sign wears it, and picked the whole tile
    // does, as a subject's.
    final Color colour = Skill.of(key)?.colour ?? kStartInk;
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
            padding: const EdgeInsetsDirectional.only(start: 13, end: 6),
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
                          ink: colour,
                          weight: 2,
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
                const SizedBox(width: 9),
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

  /// Each line's colour, deep enough for white to be read on it.
  static const Map<Brake, Color> _colours = {
    Brake.time: Color(0xFF2B5CFF),
    Brake.where: Color(0xFF0B8560),
    Brake.stop: Color(0xFF6E3AFF),
    Brake.forget: Color(0xFFE0245E),
  };

  /// The same, lighter, for its sign on black.
  static const Map<Brake, Color> _signs = {
    Brake.time: Color(0xFF5B8CFF),
    Brake.where: Color(0xFF00D99A),
    Brake.stop: Color(0xFFA46BFF),
    Brake.forget: Color(0xFFFF4F86),
  };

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
    final double rest =
        geo.pick<double>(104, middle: 88, small: 72) * (0.6 + 0.4 * letters);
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
              radius: 22,
              colour: _colours[brake],
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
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
                              size: 24,
                              weight: 2,
                              ink: Color.lerp(
                                _signs[brake],
                                Colors.white,
                                open.clamp(0, 1),
                              )!,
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
                            StartTick(
                              on: on,
                              disc: Colors.white,
                              ink: _colours[brake]!,
                            ),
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
                                      weight: FontWeight.w500,
                                      color: _onColour,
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

/// Words that come second on a line's own colour.
const Color _onColour = Color(0xE0FFFFFF);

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
                        color: Colors.white,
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
                        color: i == 0 ? Colors.white : null,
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
                          color: i == 0 ? Colors.black : _onColour,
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
                          color: i == 0 ? Colors.white : _onColour,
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
                  color: _onColour,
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
                                            color: Colors.white,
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
                                          child: StartFlame(width: 48),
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
                          color: i == 4 ? Colors.white : _onColour,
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
                      color: _onColour,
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
      ..color = _onColour;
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
              Colors.white.withValues(alpha: 0.34 * under),
              Colors.white.withValues(alpha: 0),
            ],
          ),
      );
    }
    final Paint ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.white;
    for (final ui.PathMetric m in held.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * line), ink);
    }
    for (final (int i, double x) in const [42.0, 110.0, 216.0].indexed) {
      if (dots[i] <= 0) continue;
      canvas.drawCircle(
        Offset(x, 22),
        4.5 * dots[i],
        Paint()..color = Colors.white,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CurvePainter old) =>
      old.line != line || old.under != under || !listEquals(old.dots, dots);
}

// ── When ────────────────────────────────────────────────────────────────

/// What a page with its values right above its button leaves free.
double _aboveScale(StartGeo geo) =>
    geo.foot +
    geo.button +
    geo.pick<double>(22, middle: 18, small: 12) +
    21 +
    geo.pick<double>(12, middle: 10, small: 8);

/// When they read: three skies to pick from, and the one notification the app
/// sends at that hour, in its real words, as the phone will show it.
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
    final bool said = model.whenSaid > 0;
    return StartPageFrame(
      title: StartTitle(l.startWhenTitle),
      sub: StartSub(l.startWhenLine),
      needs: all.length * 122,
      bottom: geo.bottom + geo.pick(8, small: 2),
      child: Padding(
        padding: EdgeInsets.only(top: geo.pick(22, small: 12)),
        child: LayoutBuilder(
          builder: (context, box) {
            final double gap = geo.pick(12, small: 8);
            final double tall = math.min(
              176,
              (box.maxHeight - gap * (all.length - 1)) / all.length,
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (int i, ReadWhen w) in all.indexed) ...[
                  if (i > 0) SizedBox(height: gap),
                  SizedBox(
                    height: tall,
                    child: Rise(
                      2,
                      after: i * 60,
                      child: _Hour(
                        key: ValueKey('start-when-${w.name}'),
                        at: i,
                        name: names[i],
                        time: clockTime(context, PersonalAnswers.timeOf(w)),
                        picked: said && model.when == w,
                        dimmed: said && model.when != w,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          model.sayWhen(w);
                        },
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// An hour to be told at: its own sky, drawn as the reasons are, its name and
/// the time.
class _Hour extends StatelessWidget {
  const _Hour({
    super.key,
    required this.at,
    required this.name,
    required this.time,
    required this.picked,
    required this.dimmed,
    required this.onTap,
  });

  /// Its place in the day: 0 in the morning, 1 at noon, 2 at night.
  final int at;
  final String name;
  final String time;
  final bool picked;
  final bool dimmed;
  final VoidCallback onTap;

  static const List<Color> _airs = [
    Color(0xFF5B1FD1),
    Color(0xFF1478FF),
    Color(0xFF1C1170),
  ];

  @override
  Widget build(BuildContext context) {
    final StartGeo geo = StartGeo.of(context);
    const Color ink = Colors.white;
    return ColourCard(
      colour: _airs[at],
      picked: picked,
      dimmed: dimmed,
      onTap: onTap,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : Duration(milliseconds: 1100 + 160 * at),
            curve: Curves.easeOutCubic,
            builder: (context, up, child) => CustomPaint(
              painter: HourSky(at.toDouble(), wide: true, up: up),
              child: child,
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: 22,
                end: 16,
                bottom: geo.pick(16, small: 10),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 58,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FitText(
                          name,
                          maxLines: 1,
                          minSize: 18,
                          style: AppText.display(
                            size: geo.pick(29, small: 25),
                            height: 1.05,
                            spacing: -0.9,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          time,
                          maxLines: 1,
                          style: AppText.body(
                            size: 16,
                            height: 1.3,
                            weight: FontWeight.w500,
                            color: ink.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(flex: 42),
                ],
              ),
            ),
          ),
          Positioned(
            top: 14,
            right: 14,
            child: ColourTick(shown: picked, ink: ink, ground: _airs[at]),
          ),
        ],
      ),
    );
  }
}

/// The notification itself, as the phone will show it: it comes down over the
/// page when an hour is picked, stays long enough to be read and goes, or
/// goes with a finger.
class StartNudge extends StatefulWidget {
  const StartNudge({super.key, required this.model, required this.here});

  final StartModel model;

  /// Whether the page of the hours is the one in sight.
  final bool here;

  @override
  State<StartNudge> createState() => _StartNudgeState();
}

class _StartNudgeState extends State<StartNudge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _down = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
    reverseDuration: const Duration(milliseconds: 300),
  );
  late int _said = widget.model.whenSaid;
  Timer? _wait;
  double _pulled = 0;

  @override
  void didUpdateWidget(StartNudge old) {
    super.didUpdateWidget(old);
    if (!widget.here) {
      _wait?.cancel();
      if (_down.value > 0) _down.reverse();
      _said = widget.model.whenSaid;
    } else if (widget.model.whenSaid != _said) {
      _said = widget.model.whenSaid;
      _bring();
    }
  }

  void _bring() {
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 260), () {
      if (!mounted) return;
      HapticFeedback.lightImpact();
      setState(() => _pulled = 0);
      _down.forward(from: 0);
      _wait = Timer(Duration(milliseconds: kStartNudge.value), _away);
    });
  }

  void _away() {
    _wait?.cancel();
    if (mounted) _down.reverse();
  }

  @override
  void dispose() {
    _wait?.cancel();
    _down.dispose();
    super.dispose();
  }

  /// The phone's own letters.
  static TextStyle _system(double size, double height, FontWeight weight) =>
      TextStyle(
        fontFamily: defaultTargetPlatform == TargetPlatform.iOS
            ? 'CupertinoSystemText'
            : 'Roboto',
        fontSize: size,
        height: height / size,
        fontWeight: weight,
        color: Colors.white,
        decoration: TextDecoration.none,
      );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartModel model = widget.model;
    final String at = PersonalAnswers.timeOf(model.when);
    final String question = model.app
        .nudgeOn(model.app.firstNudgeAt(at))
        .question;
    return Positioned(
      top: MediaQuery.paddingOf(context).top + 2,
      left: 8,
      right: 8,
      child: AnimatedBuilder(
        animation: _down,
        builder: (context, child) {
          if (_down.value == 0) return const SizedBox.shrink();
          final double k = _down.status == AnimationStatus.reverse
              ? Curves.easeInCubic.transform(_down.value)
              : const Cubic(0.2, 1.18, 0.35, 1).transform(_down.value);
          return Transform.translate(
            offset: Offset(0, -170 * (1 - k) + _pulled),
            child: child,
          );
        },
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _away,
              onVerticalDragUpdate: (d) =>
                  setState(() => _pulled = math.min(0, _pulled + d.delta.dy)),
              onVerticalDragEnd: (_) =>
                  _pulled < -14 ? _away() : setState(() => _pulled = 0),
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.2,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x99000000),
                        blurRadius: 30,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: BackdropFilter(
                      filter: ui.ImageFilter.blur(sigmaX: 26, sigmaY: 26),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(14, 13, 16, 14),
                        decoration: BoxDecoration(
                          color: const Color(0xE62B2B30),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: const Color(0x1FFFFFFF),
                            width: 0.7,
                          ),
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
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          l.nudgeTitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: _system(
                                            15.5,
                                            20,
                                            FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        l.notifPreNow,
                                        style: _system(13, 18, FontWeight.w400)
                                            .copyWith(
                                              color: const Color(0x99FFFFFF),
                                            ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    question,
                                    maxLines: 4,
                                    overflow: TextOverflow.ellipsis,
                                    style: _system(15.5, 20, FontWeight.w400),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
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
              child: SizedBox.expand(
                child: FittedBox(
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
                l.startGoalSteady,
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
    final double grown = 0.86 + 0.14 * ((model.goal - 3) / 27).clamp(0, 1);
    return Semantics(
      label: '${model.goal}',
      excludeSemantics: true,
      child: CustomPaint(
        painter: _DaysPainter(on),
        child: Center(
          child: Transform.translate(
            offset: const Offset(0, -5) + shake,
            child: SizedBox(
              width: _flame,
              height: _flame * StartFlame.ratio,
              child: AnimatedScale(
                scale: grown,
                alignment: _foot,
                duration: const Duration(milliseconds: 500),
                curve: const Cubic(0.2, 1.4, 0.4, 1),
                child: Transform.scale(
                  scale: 1 + 0.2 * k,
                  alignment: _foot,
                  child: FlameNumber(model.goal, width: _flame),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// How wide the flame is drawn in the ring, the air round it included, and
  /// the foot it grows from.
  static const double _flame = 288;
  static const Alignment _foot = Alignment(0, 0.72);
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

/// The promise kept: the sparks come together and are the flame, whole, the
/// number in its heart, and nothing else on the page.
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
          days: model.goal,
          centre: Alignment(0, cy / size.height * 2 - 1),
          size: s,
          from: Alignment(
            0,
            (size.height - geo.foot - geo.button / 2) / size.height * 2 - 1,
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
