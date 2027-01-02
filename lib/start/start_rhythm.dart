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
import 'start_lines.dart';
import 'start_icons.dart';
import 'start_look.dart';
import 'start_model.dart';
import 'start_posters.dart';
import 'start_remote.dart';
import 'start_scenes.dart';
import 'start_tastes.dart';

// ── What to train ───────────────────────────────────────────────────────

/// What do you want to train? Six posters that fill the page, each with the
/// one thing it is known by (owner, 2 January 2027: the twelve tiles were the
/// page of the subjects over again); picked, a tick comes at its corner, and
/// the others step back into the dark. The server can bring the twelve back
/// ([kStartSkillsDrawn]).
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
    final bool drawn = kStartSkillsDrawn.on(widget.model.app.remoteHere);
    return StartPageFrame(
      title: StartTitle(l.startSkillsTitle),
      sub: StartSub(l.startSkillsLine),
      needs: geo.pick(440, middle: 400, small: 340),
      child: AnimatedBuilder(
        animation: _no,
        builder: (context, child) => Transform.translate(
          offset: Offset(math.sin(_no.value * math.pi * 3) * 5, 0),
          child: child,
        ),
        child: drawn ? _posters(context) : _tiles(context),
      ),
    );
  }

  /// The six with a drawing of their own (lib/start/start_posters.dart).
  Widget _posters(BuildContext context) {
    final l = context.l10n;
    final StartModel model = widget.model;
    return StartPosters(
      key: const ValueKey('start-skills'),
      all: [
        for (final Skill s in startSkills(model.app.remoteHere))
          StartPoster(
            id: ValueKey('start-skill-${s.name}'),
            name: l.startSkillCard(s.name),
            says:
                '${l.startSkillCard(s.name).replaceAll('\n', ' ')}. '
                '${l.skillLine(s.name)}',
            ground: SkillPoster.grounds[s] ?? s.colour,
            dark: s == Skill.money,
            art: (shown) => SkillPoster(s, shown),
            on: model.skills.contains(s.name),
            onTap: () => _pick(s.name),
          ),
      ],
    );
  }

  /// The twelve, each a tile of its own colour with its sign.
  Widget _tiles(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final List<Skill> all = startSkills(widget.model.app.remoteHere);
    final int rows = (all.length + 1) ~/ 2;
    final double gap = geo.pick(10, middle: 9, small: 7);
    return Padding(
      padding: EdgeInsets.only(top: geo.pick(22, middle: 16, small: 10)),
      child: LayoutBuilder(
        builder: (context, box) {
          final double w = (box.maxWidth - gap) / 2;
          final double h = math.min(
            (box.maxHeight - gap * (rows - 1)) / rows,
            96,
          );
          // Its sign stands over its name, or beside it where there is no
          // room for two lines of it: a small phone, or larger letters.
          final bool over =
              h >= 44 + 2.2 * MediaQuery.textScalerOf(context).scale(15.5);
          final TextStyle style = AppText.display(
            size: over ? 15.5 : 14.5,
            weight: FontWeight.w600,
            height: 1.1,
            spacing: -0.3,
          );
          // One size for the twelve: the longest word decides it.
          final TextStyle names = style.copyWith(
            fontSize: startOneSize(
              context,
              [for (final Skill s in all) l.skillName(s.name)],
              style,
              width: w - (over ? 22 : 56),
              lines: 2,
              least: 11.5,
            ),
          );
          return Column(
            key: const ValueKey('start-skills'),
            children: [
              for (int r = 0; r < rows; r++) ...[
                if (r > 0) SizedBox(height: gap),
                SizedBox(
                  height: h,
                  child: Rise(
                    1,
                    after: r * 46,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (int c = 0; c < 2; c++) ...[
                          if (c > 0) SizedBox(width: gap),
                          SizedBox(
                            width: w,
                            child: r * 2 + c < all.length
                                ? _SkillTile(
                                    key: ValueKey(
                                      'start-skill-${all[r * 2 + c].name}',
                                    ),
                                    skill: all[r * 2 + c],
                                    on: widget.model.skills.contains(
                                      all[r * 2 + c].name,
                                    ),
                                    any: widget.model.skills.isNotEmpty,
                                    over: over,
                                    style: names,
                                    onTap: () => _pick(all[r * 2 + c].name),
                                  )
                                : null,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SkillTile extends StatelessWidget {
  const _SkillTile({
    super.key,
    required this.skill,
    required this.on,
    required this.any,
    required this.over,
    required this.style,
    required this.onTap,
  });

  final Skill skill;
  final bool on;

  /// Whether one is picked, this or another.
  final bool any;

  /// Whether its sign stands over its name rather than beside it.
  final bool over;
  final TextStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final Color full = skill.colour;
    final bool off = any && !on;
    final Color ink = off ? Colors.white.withValues(alpha: 0.86) : inkOn(full);
    final String name = l.skillName(skill.name);
    return StartTap(
      onTap: onTap,
      picked: on,
      label: '$name. ${l.skillLine(skill.name)}',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: off ? Color.lerp(full, Colors.black, 0.56) : full,
          borderRadius: BorderRadius.circular(geo.pick(20, small: 16)),
        ),
        child: over
            ? Stack(
                children: [
                  Positioned(
                    left: 13,
                    top: 9,
                    child: CustomPaint(
                      size: const Size.square(22),
                      painter: SkillGlyph(skill, ink),
                    ),
                  ),
                  Positioned(
                    left: 14,
                    right: 8,
                    bottom: 9,
                    child: Text(
                      name,
                      maxLines: 2,
                      style: style.copyWith(color: ink),
                    ),
                  ),
                  Positioned(
                    right: 11,
                    top: 10,
                    child: StartTick(on: on, size: 22, disc: ink, ink: full),
                  ),
                ],
              )
            : Padding(
                padding: const EdgeInsets.fromLTRB(13, 0, 12, 0),
                child: Row(
                  children: [
                    SizedBox.square(
                      dimension: 21,
                      // Here the tick takes the sign's place: beside a name
                      // this close to the edge it would break the name.
                      child: on
                          ? StartTick(on: on, size: 21, disc: ink, ink: full)
                          : CustomPaint(painter: SkillGlyph(skill, ink)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 2,
                        style: style.copyWith(color: ink),
                      ),
                    ),
                  ],
                ),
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
                drawing: (shown) =>
                    BrakePainter(b, shown, open: model.brake == b),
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
    return Padding(
      padding: EdgeInsets.fromLTRB(
        22,
        geo.pick(8, small: 4),
        22,
        geo.pick(22, middle: 18, small: 12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: box.maxWidth,
                  child: _BrakeScene(brake: brake, model: model),
                ),
              ),
            ),
          ),
          SizedBox(height: geo.pick(10, small: 6)),
          FitText(
            said,
            maxLines: 1,
            minSize: 15,
            style: AppText.display(
              size: geo.pick(22, small: 18),
              height: 1.25,
              spacing: -0.3,
              color: ink,
            ),
          ),
          const SizedBox(height: 2),
          FitText(
            why,
            maxLines: 1,
            minSize: geo.pick(14, small: 13),
            balanced: true,
            style: AppText.body(
              size: geo.pick(16, small: 14),
              height: 1.35,
              weight: FontWeight.w500,
              color: ink.withValues(alpha: 0.9),
            ),
          ),
        ],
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
                child: LineFlame(
                  days: model.goal,
                  size: kStartGoalFlame.value.toDouble(),
                  held: k,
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
