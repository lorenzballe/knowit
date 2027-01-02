/// The start's third part, the reader's rhythm: what to train, what stops
/// them and what the app does about it, and the promise. When they read is in
/// start_phone.dart.
library;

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
import '../paths/path_steps.dart' show chapterTitle, pathName;
import '../paths/paths.dart';
import '../state/personal_answers.dart';
import '../theme.dart';
import '../widgets/fit_text.dart';
import '../data/skills.dart' show SkillGlyph;
import 'start_big.dart';
import 'start_flame.dart';
import 'start_icons.dart';
import 'start_look.dart';
import 'start_model.dart';
import 'start_remote.dart';
import 'start_scenes.dart';
import 'start_tastes.dart';

// ── What to train ───────────────────────────────────────────────────────

/// What do you want to train? A list to go down, a line each: the sign, the
/// name and what it is for, on the skill's own colour held back; picked, the
/// colour is whole and a tick comes at its end, as on the page of the
/// subjects.
class StartSkills extends StatefulWidget {
  const StartSkills({super.key, required this.model});

  final StartModel model;

  @override
  State<StartSkills> createState() => _StartSkillsState();
}

class _StartSkillsState extends State<StartSkills>
    with SingleTickerProviderStateMixin {
  /// The list's own no, when there is no room for one more.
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
    if (widget.model.toggleSkill(key)) {
      HapticFeedback.selectionClick();
      return;
    }
    HapticFeedback.mediumImpact();
    if (!MediaQuery.disableAnimationsOf(context)) _no.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final double under = geo.foot + geo.button;
    return StartPageFrame(
      title: StartTitle(l.startSkillsTitle),
      sub: StartSub(l.startSkillsLine),
      needs: 300,
      bottom: 0,
      child: AnimatedBuilder(
        animation: _no,
        builder: (context, child) => Transform.translate(
          offset: Offset(math.sin(_no.value * math.pi * 3) * 5, 0),
          child: child,
        ),
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          // Lost under the title as it goes up, and under the button.
          shaderCallback: (r) => LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: const [
              Color(0x00000000),
              Colors.black,
              Colors.black,
              Color(0x00000000),
            ],
            stops: [
              0,
              geo.pick(20, small: 12) / r.height,
              1 - (under + 52) / r.height,
              1 - (under + 2) / r.height,
            ],
          ).createShader(r),
          child: ListView(
            key: const ValueKey('start-skills'),
            padding: EdgeInsets.only(
              top: geo.pick(24, middle: 20, small: 14),
              bottom: under + 30,
            ),
            physics: const BouncingScrollPhysics(),
            children: [
              for (final (int i, Skill s) in startSkills().indexed)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
                  child: Rise(
                    1,
                    after: math.min(i, 8) * 42,
                    child: _SkillLine(
                      key: ValueKey('start-skill-${s.name}'),
                      skill: s,
                      on: widget.model.skills.contains(s.name),
                      onTap: () => _pick(s.name),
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

class _SkillLine extends StatelessWidget {
  const _SkillLine({
    super.key,
    required this.skill,
    required this.on,
    required this.onTap,
  });

  final Skill skill;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final Color full = skill.colour;
    final Color ink = on ? inkOn(full) : Colors.white;
    final String name = l.skillName(skill.name);
    final String line = l.skillLine(skill.name);
    return StartTap(
      onTap: onTap,
      picked: on,
      label: '$name. $line',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        height: geo.pick(76, middle: 72, small: 64),
        padding: const EdgeInsets.fromLTRB(18, 0, 16, 0),
        decoration: BoxDecoration(
          color: on ? full : Color.lerp(full, Colors.black, 0.6),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            CustomPaint(
              size: Size.square(geo.pick(32, small: 28)),
              painter: SkillGlyph(skill, ink),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FitText(
                    name,
                    maxLines: 1,
                    minSize: 14,
                    style: AppText.display(
                      size: geo.pick(19, small: 17),
                      weight: FontWeight.w600,
                      height: 1.2,
                      spacing: -0.35,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  FitText(
                    line,
                    maxLines: 2,
                    minSize: 12,
                    balanced: true,
                    style: AppText.body(
                      size: 13,
                      height: 1.25,
                      color: ink.withValues(alpha: 0.76),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox.square(
              dimension: 26,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedOpacity(
                    opacity: on ? 0 : 1,
                    duration: const Duration(milliseconds: 160),
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.32),
                          width: 1.4,
                        ),
                      ),
                    ),
                  ),
                  StartTick(on: on, size: 26, disc: ink, ink: full),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── What stops them ─────────────────────────────────────────────────────

/// Four things that stop people, each a card with its drawing, and the app's
/// own answer to the one picked, shown rather than told: the card opens, and
/// a piece of the app is in it, on its own colour.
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
    (String, String) words(Brake b) => switch (b) {
      Brake.time => (l.startBrakeTime, l.startBrakeTimeLine),
      Brake.where => (l.startBrakeWhere, l.startBrakeWhereLine),
      Brake.stop => (l.startBrakeStop, l.startBrakeStopLine),
      Brake.forget => (l.startBrakeForget, l.startBrakeForgetLine),
    };
    final int at = model.brake == null ? -1 : all.indexOf(model.brake!);
    return StartPageFrame(
      title: StartTitle(l.startBrakeTitle),
      needs: geo.pick(500, middle: 470, small: 410),
      child: Padding(
        padding: EdgeInsets.only(top: geo.pick(20, small: 12)),
        child: StartBig(
          answers: [
            for (final Brake b in all)
              BigAnswer(
                id: ValueKey('start-brake-${b.name}'),
                title: words(b).$1,
                line: words(b).$2,
                ground: BrakePainter.grounds[b]!,
                ink: BrakePainter.inks[b]!,
                drawing: (shown) => BrakePainter(b, shown),
              ),
          ],
          picked: at < 0 ? null : at,
          onPick: (i) => model.sayBrake(all[i]),
          open: geo.pick(112, middle: 96, small: 84),
          shut: geo.pick(50, middle: 44, small: 38),
          size: geo.pick(26, small: 22),
          inside: model.brake == null
              ? null
              : _BrakeAnswer(
                  key: ValueKey(model.brake),
                  brake: model.brake!,
                  model: model,
                ),
        ),
      ),
    );
  }
}

/// What the app does about it: a piece of it, moving, and two lines.
class _BrakeAnswer extends StatelessWidget {
  const _BrakeAnswer({super.key, required this.brake, required this.model});

  final Brake brake;
  final StartModel model;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final (String said, String why) = switch (brake) {
      Brake.time => (l.startBrakeTimeSaid, l.startBrakeTimeWhy),
      Brake.where => (l.startBrakeWhereSaid, l.startBrakeWhereWhy),
      Brake.stop => (l.startBrakeStopSaid, l.startBrakeStopWhy),
      Brake.forget => (
        l.startBrakeForgetSaid,
        l.startBrakeForgetWhy(
          kReviewLadder[0],
          kReviewLadder[1],
          kReviewLadder[2],
        ),
      ),
    };
    final Color ink = BrakePainter.inks[brake]!;
    return LayoutBuilder(
      builder: (context, box) => FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: box.maxWidth,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              22,
              geo.pick(16, small: 10),
              22,
              geo.pick(18, small: 12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _BrakeScene(brake: brake, model: model),
                SizedBox(height: geo.pick(18, middle: 14, small: 10)),
                FitText(
                  said,
                  maxLines: 1,
                  minSize: 15,
                  style: AppText.display(
                    size: geo.pick(21, small: 18),
                    height: 1.25,
                    spacing: -0.3,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 2),
                FitText(
                  why,
                  maxLines: 2,
                  minSize: 13,
                  style: AppText.body(
                    size: geo.pick(15.5, small: 14),
                    height: 1.35,
                    weight: FontWeight.w500,
                    color: ink.withValues(alpha: 0.82),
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
                        color: BrakePainter.inks[Brake.time],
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

  /// Where the path of the subject loved first starts from: the first three of
  /// its parts.
  Widget _where(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final LearnPath? path = startPath(widget.model);
    if (path == null) return const SizedBox.shrink();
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
              for (final (int i, PathChapter c)
                  in path.chapters.take(3).indexed) ...[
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
                        chapterTitle(context, c),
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
                l.startTopics(path.chapters.length, pathName(context, path)),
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

/// What a page with its values right above its button leaves free.
double _aboveScale(StartGeo geo) =>
    geo.foot +
    geo.button +
    geo.pick<double>(22, middle: 18, small: 12) +
    21 +
    geo.pick<double>(12, middle: 10, small: 8);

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
      sub: StartSub(
        model.daily == 2 ? l.startGoalLine : l.personalGoalLine(model.daily),
      ),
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
            child: AnimatedScale(
              scale: grown,
              alignment: _foot,
              duration: const Duration(milliseconds: 500),
              curve: const Cubic(0.2, 1.4, 0.4, 1),
              child: Transform.scale(
                scale: 1 + 0.16 * k,
                alignment: _foot,
                child: SizedBox.square(
                  dimension: 300,
                  child: EmberFlame(
                    days: model.goal,
                    centre: const Alignment(0, 0.03),
                    size: 208,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Where the flame grows from.
  static const Alignment _foot = Alignment(0, 0.66);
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
                after: 1080,
                child: StartTitle(
                  l.startPromisedTitle,
                  size: geo.pick(46, small: 40),
                ),
              ),
              const SizedBox(height: 8),
              Rise(
                2,
                after: 1080,
                child: StartSub(
                  model.daily == 2
                      ? l.startPromisedLine('${model.goal}')
                      : l.startPromisedMinutes(model.goal, model.daily),
                  size: 17,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
