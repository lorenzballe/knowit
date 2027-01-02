/// How much do you know? The subjects loved, each a tile with the landscape
/// its path is walked in (lib/paths/), its name, and the three answers in
/// plain sight: a tap each. The more the reader knows, the nearer they stand
/// to what the road goes to, and one line says what the app does with it.
///
/// It was columns to fill, and before them questions: both were told to go
/// (owner, 2 January 2027).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../courses/cover_print.dart' show CoverPrint, coursePicture;
import '../data/topics.dart' show inkOn;
import '../l10n/l10n.dart';
import '../paths/path_road.dart' show kPathShape;
import '../paths/paths.dart';
import '../screens/mix_screen.dart' show MixSubject;
import '../theme.dart';
import '../widgets/fit_text.dart';
import '../widgets/subject_icon.dart';
import 'start_look.dart';
import 'start_model.dart';

class StartLevel extends StatelessWidget {
  const StartLevel({super.key, required this.model});

  final StartModel model;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final int n = math.max(1, model.loved.length);
    final double gap = geo.pick(10, small: 8);
    return StartPageFrame(
      title: StartTitle(l.startLevelTitle),
      sub: StartSub(l.startLevelLine),
      needs: n * 118 + (n - 1) * gap,
      child: Padding(
        padding: EdgeInsets.only(top: geo.pick(22, middle: 16, small: 12)),
        child: LayoutBuilder(
          builder: (context, box) {
            final double tall = math.min(
              196,
              (box.maxHeight - gap * (n - 1)) / n,
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (int i, String key) in model.loved.indexed) ...[
                  if (i > 0) SizedBox(height: gap),
                  SizedBox(
                    height: tall,
                    child: Rise(
                      1,
                      after: i * 70,
                      child: _Tile(
                        key: ValueKey('start-level-$key'),
                        subject: key,
                        model: model,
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

class _Tile extends StatelessWidget {
  const _Tile({super.key, required this.subject, required this.model});

  final String subject;
  final StartModel model;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final MixSubject? s = model.subject(subject);
    if (s == null) return const SizedBox.shrink();
    final int level = model.levelOf(subject);
    final List<String> names = [
      l.startLevelZero,
      l.startLevelSome,
      l.startLevelLots,
    ];
    final String does = switch (level) {
      0 => l.startLevelZeroDoes,
      1 => l.startLevelSomeDoes,
      _ => l.startLevelLotsDoes,
    };
    final Color ground = Color.lerp(s.color, Colors.black, 0.82)!;
    final double bar = geo.pick(44, small: 38);
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: ColoredBox(
        color: ground,
        child: LayoutBuilder(
          builder: (context, box) => Stack(
            fit: StackFit.expand,
            children: [
              PositionedDirectional(
                end: 0,
                top: 0,
                bottom: 0,
                width: box.maxWidth * 0.66,
                child: _Land(
                  subject: subject,
                  name: s.name,
                  colour: s.color,
                  level: level,
                  ground: ground,
                  free: box.maxHeight - bar - 12,
                ),
              ),
              Positioned(
                left: 20,
                top: 0,
                bottom: bar + 12,
                width: box.maxWidth * 0.5,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FitText(
                      l.subjectOf(s.name),
                      maxLines: 2,
                      minSize: 18,
                      wholeWords: true,
                      style: AppText.display(
                        size: geo.pick(26, small: 22),
                        weight: FontWeight.w600,
                        height: 1.06,
                        spacing: -0.6,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      layoutBuilder: (now, before) => Stack(
                        children: [...before, ?now],
                      ),
                      child: FitText(
                        does,
                        key: ValueKey(level),
                        maxLines: 2,
                        minSize: 12,
                        style: AppText.body(
                          size: geo.pick(14, small: 13),
                          height: 1.3,
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 10,
                right: 10,
                bottom: 10,
                height: bar,
                child: _Three(
                  names: names,
                  at: level,
                  colour: s.color,
                  onPick: (to) => model.sayLevel(subject, to),
                  tag: subject,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The three answers on one bar of dark glass, the one picked in the
/// subject's own colour.
class _Three extends StatelessWidget {
  const _Three({
    required this.names,
    required this.at,
    required this.colour,
    required this.onPick,
    required this.tag,
  });

  final List<String> names;
  final int at;
  final Color colour;
  final ValueChanged<int> onPick;
  final String tag;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0x8F000000),
      borderRadius: BorderRadius.circular(17),
    ),
    child: Padding(
      padding: const EdgeInsets.all(3),
      child: LayoutBuilder(
        builder: (context, box) {
          final double wide = box.maxWidth / names.length;
          final double size = startOneSize(
            context,
            names,
            AppText.body(size: 15, weight: FontWeight.w600, height: 1.2),
            width: wide - 10,
            least: 12,
          );
          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 320),
                curve: kStartEase,
                left: wide * at,
                top: 0,
                bottom: 0,
                width: wide,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colour,
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (int i, String name) in names.indexed)
                    Expanded(
                      child: StartTap(
                        key: ValueKey('start-level-$tag-$i'),
                        onTap: () => onPick(i),
                        picked: i == at,
                        label: name,
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 200),
                            style: AppText.body(
                              size: size,
                              weight: FontWeight.w600,
                              height: 1.2,
                              color: i == at
                                  ? inkOn(colour)
                                  : Colors.white.withValues(alpha: 0.86),
                            ),
                            child: Text(name, maxLines: 1),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    ),
  );
}

/// The subject's landscape at the tile's end, lost in the tile's own dark
/// towards its words; nearer and nearer as the level goes up. Until the
/// picture is there, the subject's sign.
class _Land extends StatelessWidget {
  const _Land({
    required this.subject,
    required this.name,
    required this.colour,
    required this.level,
    required this.ground,
    required this.free,
  });

  final String subject;
  final String name;
  final Color colour;
  final int level;
  final Color ground;

  /// How much of the tile is over the answers.
  final double free;

  /// Where the middle of what the road goes to is, in every picture.
  static const double _heart = 0.27;

  @override
  Widget build(BuildContext context) {
    final String? art = subjectPath(subject)?.art;
    final Widget sign = Align(
      alignment: const Alignment(0.3, -0.4),
      child: SubjectIcon(subject: name, size: 64, ink: colour, stroke: 1.3),
    );
    if (art == null) return sign;
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (r) => const LinearGradient(
        colors: [Color(0x00000000), Color(0x66000000), Colors.black],
        stops: [0, 0.22, 0.5],
      ).createShader(r),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: level.toDouble()),
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOutCubic,
        builder: (context, at, _) => LayoutBuilder(
          builder: (context, box) {
            final double w = box.maxWidth * (1 + 0.17 * at);
            final double h = w / kPathShape;
            final double up = (_heart * h - free * 0.54).clamp(
              0,
              math.max(0, h - box.maxHeight),
            );
            return Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned(
                  left: (box.maxWidth - w) / 2,
                  top: -up,
                  width: w,
                  height: h,
                  child: CoverPrint(art, shape: kPathShape, under: sign),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Asks for the landscapes of [subjects] before their page is there, so that
/// it opens with them.
void startLands(BuildContext context, List<String> subjects) {
  for (final String s in subjects) {
    if (subjectPath(s)?.art case final String art) {
      unawaited(
        precacheImage(coursePicture(art), context, onError: (_, _) {}),
      );
    }
  }
}
