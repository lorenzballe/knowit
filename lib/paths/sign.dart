/// The sign of a path and of each of its chapters: a thing of its own, lit
/// from above, as large as the page lets it (`remote/paths.json`, `sign`;
/// tool/paths/signs/ makes them). No two are the same thing, nor made the
/// same way.
///
/// The picture is only light, with no colour in it: it takes its path's here,
/// by day and by night. So one picture does for both, a chapter that is in
/// two paths wears the colour of the one it is seen in, and a colour changed
/// on the server changes its signs.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../courses/cover_print.dart' show CoverPrint;
import '../remote/knobs.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'path_steps.dart';
import 'paths.dart';

/// Whether a path is told by its sign, wherever it is shown: its card, its
/// chapters' pages, its poster (`path.sign`). Off, by its road
/// (path_road.dart).
const RemoteFlag kPathSign = RemoteFlag('path.sign', fallback: true);

/// How bright the light behind a sign is by night, in hundredths
/// (`path.signGlow`).
const RemoteNumber kPathSignGlow = RemoteNumber(
  'path.signGlow',
  fallback: 14,
  min: 0,
  max: 50,
);

/// How bright the light is on a card that is a sign, in hundredths of its
/// colour (`path.signLight`): Your paths, and every path.
const RemoteNumber kPathSignLight = RemoteNumber(
  'path.signLight',
  fallback: 30,
  min: 0,
  max: 80,
);

/// The sign [chapter] goes by, or its path's where it has none of its own.
String? signOf(LearnPath path, [PathChapter? chapter]) =>
    chapter?.sign ?? path.sign;

/// Whether [path] is told by its sign on this phone.
bool hasSign(AppState app, LearnPath path) =>
    path.sign != null && kPathSign.on(app.remoteHere);

/// What gives [colour] to a picture that is only light: its own where the
/// light is even, paler where it is strong, and in the dark a shade that
/// leans away from yellow, which only goes muddy. [day], the shade stops
/// sooner: on paper a black one would be a hole.
ColorFilter tinged(Color colour, {required bool day}) =>
    _tinged[(colour.toARGB32(), day)] ??= _tinge(colour, day);

final Map<(int, bool), ColorFilter> _tinged = {};

ColorFilter _tinge(Color colour, bool day) {
  final HSLColor own = HSLColor.fromColor(colour);
  final double lean = own.saturation <= 0.12
      ? 0
      : own.hue <= 62
      ? -16
      : own.hue < 250
      ? 14
      : -10;
  final double low = own.lightness * (day ? 0.6 : 0.36);
  // As much colour in the shade as in the light, and a third more: a pale
  // peach goes down to terracotta, not to a red of its own.
  double most(double lightness) => 1 - (2 * lightness - 1).abs();
  final Color shade = own
      .withHue((own.hue + lean) % 360)
      .withLightness(low)
      .withSaturation(
        math.min(
          own.saturation,
          own.saturation * most(own.lightness) * 1.35 / most(low),
        ),
      )
      .toColor();
  // A channel goes up with the light on a straight line, through its shade
  // and its own, or to the pale one where that is steeper.
  List<double> row(int at, double own, double shade) {
    final double up = math.max(
      0,
      math.max((own - shade) / 0.3, (0.84 - own) / 0.5),
    );
    return [
      for (int i = 0; i < 4; i++) i == at ? up : 0,
      (own - up * 0.5) * 255,
    ];
  }

  return ColorFilter.matrix([
    ...row(0, colour.r, shade.r),
    ...row(1, colour.g, shade.g),
    ...row(2, colour.b, shade.b),
    0, 0, 0, 1, 0, //
  ]);
}

/// A picture that is only light, in [colour].
class TingedPrint extends StatelessWidget {
  const TingedPrint(
    this.ref, {
    super.key,
    required this.colour,
    this.alignment = Alignment.center,
    this.fit = BoxFit.contain,
    this.night = false,
  });

  final String ref;
  final Color colour;

  /// Whether what it stands on is dark, whatever the theme.
  final bool night;
  final Alignment alignment;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ColorFiltered(
      colorFilter: tinged(colour, day: !night && !context.p.isDark),
      child: CoverPrint(ref, shape: 1, alignment: alignment, fit: fit),
    ),
  );
}

/// The sign of [chapter] of [path], or the path's own, over the room it is
/// given.
class PathSign extends StatelessWidget {
  const PathSign(
    this.path, {
    super.key,
    this.chapter,
    this.colour,
    this.alignment = Alignment.center,
    this.night = false,
  });

  final LearnPath path;
  final PathChapter? chapter;

  /// The colour it is in; null, its chapter's.
  final Color? colour;
  final Alignment alignment;

  /// Whether what it stands on is dark, whatever the theme.
  final bool night;

  @override
  Widget build(BuildContext context) => switch (signOf(path, chapter)) {
    final String ref => TingedPrint(
      ref,
      colour: colour ?? lookOf(context, path, chapter).colour,
      alignment: alignment,
      night: night,
    ),
    null => const SizedBox.shrink(),
  };
}

/// A path's sign as the picture of a card, edge to edge, in both themes: in
/// the dark, in the light of its own colour.
class SignPicture extends StatelessWidget {
  const SignPicture(
    this.path, {
    super.key,
    this.chapter,
    required this.room,
    this.alignment = Alignment.center,
  });

  final LearnPath path;
  final PathChapter? chapter;

  /// How far in from the edges the sign stands: the words have the rest.
  final EdgeInsets room;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final Color own = nightOf(context, path, chapter);
    final Color colour = glowOf(own);
    final double bright = kPathSignLight.value / 100;
    const Color dark = Color(0xFF0B0B0D);
    return ColoredBox(
      color: dark,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(alignment.x * 0.6, -0.55),
            radius: 1.15,
            colors: [
              Color.lerp(dark, colour, bright)!,
              Color.lerp(dark, colour, bright * 0.42)!,
              dark,
            ],
            stops: const [0, 0.52, 1],
          ),
        ),
        child: Pad(
          padding: room,
          child: PathSign(
            path,
            chapter: chapter,
            colour: own,
            alignment: alignment,
            night: true,
          ),
        ),
      ),
    );
  }
}

/// [colour] as light: a little yellow over black is olive, and it is lit
/// amber.
Color glowOf(Color colour) {
  final HSLColor own = HSLColor.fromColor(colour);
  return own.hue > 44 && own.hue < 72 ? own.withHue(40).toColor() : colour;
}

/// The light a sign stands in: its colour, from above, going out before the
/// words begin. By day a breath of it on the paper.
class SignGlow extends StatelessWidget {
  const SignGlow({
    super.key,
    required this.colour,
    this.centre = const Alignment(0.2, -1.1),
    this.radius = 1.1,
  });

  final Color colour;
  final Alignment centre;

  /// How far it goes, of the shorter side.
  final double radius;

  @override
  Widget build(BuildContext context) {
    final double bright =
        kPathSignGlow.value / 100 * (context.p.isDark ? 1 : 1.3);
    final Color colour = glowOf(this.colour);
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: centre,
            radius: radius,
            colors: [
              colour.withValues(alpha: bright),
              colour.withValues(alpha: bright * 0.36),
              colour.withValues(alpha: 0),
            ],
            stops: const [0, 0.5, 1],
          ),
        ),
      ),
    );
  }
}

/// [colour] as a card that is open wears it: lit from above, its own a little
/// further down, and a shade deeper at its foot.
LinearGradient litCard(Color colour) {
  final HSLColor own = HSLColor.fromColor(colour);
  return LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: const [0, 0.38, 1],
    colors: [
      Color.lerp(colour, Colors.white, own.lightness > 0.45 ? 0.36 : 0.22)!,
      colour,
      own.withLightness(own.lightness * 0.94).toColor(),
    ],
  );
}
