import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/topics.dart';
import '../l10n/l10n.dart';
import '../state/debug_looks.dart' show IntroLook;
import '../theme.dart';
import '../widgets/ambient.dart';
import '../widgets/launch_intro.dart'
    show LaunchIntro, LaunchLanding, kWheelGap, kWheelRadius, paintWheelArc;
import '../widgets/subject_icon.dart';
import 'intro_more_scenes.dart';
import 'mix_screen.dart' show MixSubject, kMixSubjects;

/// The pictures of the welcome (lib/screens/intro_screen.dart): six
/// scenes, each drawn on a band 344 by 252 that the stage fits to the
/// width of the screen.
///
/// The first is the look's own, one of three the developer tools let a
/// phone try (IntroLook): the name over the mark in two orbits that carry
/// the twenty subjects, the way it opened before; five real cards, fanned;
/// or the twenty fanned as a book of colour swatches, five standing out.
/// The other two are every look's: how sure, and how often right when that
/// sure; and a card's back, with its source.
///
/// The cards' own words are in English, as every card is for now: a card
/// drawn in Italian here would promise an Italian card on the first
/// morning. Everything around them is the app's and speaks the reader's
/// language — the subject, "How sure are you?", what was said and how
/// often it was right, the source's label.
///
/// Every movement is played once as a scene comes up, or loops slowly
/// while it stays; with the system asking for less motion, each scene is
/// drawn still, as it rests at the end.
const double kIntroBandWidth = 344;
const double kIntroBandHeight = 252;

/// The first scene's name, over its picture: how tall its line is.
const double kIntroNameHeight = 34;

/// The real cards the welcome shows, left to right across the fan: the
/// wheel's colours from violet round to red, the opener of a first day
/// (lib/data/first_days.dart) in the middle. Each is the front of the card
/// as tool/cards/thumbs.cjs photographed it, made small by
/// tool/intro_cards.py, and shipped with the app, so the welcome is whole
/// before the network is there. test/intro_test.dart holds them to the
/// bank and to the files.
const List<String> kIntroCards = [
  'psychology-stroop-other-way',
  'space-bones-in-orbit',
  'nature-mosquito-blood-eggs',
  'history-baia-sunken-city',
  'medicine-mri-field-strength',
];

/// Where the front of [card] ships.
String introCardAsset(String card) => 'assets/welcome/$card.webp';

/// The front's shape, as photographed: 915 by 1515.
const double kIntroCardRatio = 915 / 1515;

/// The card the second scene asks how sure of, its subject and its
/// question as the bank has them.
const String kIntroSureCard = 'science-fourth-power-glow';
const String kIntroSureSubject = 'science';
const String kIntroSureQuestion =
    'Steel made a little hotter radiates how much more heat?';

/// What the second scene says was said, and how often it was right: an
/// example, as the chart on the site is one, and the common one — sure at
/// ninety, right at seventy.
const int kIntroSaidSure = 90;
const int kIntroRightOfTen = 7;

/// The card the third scene turns over, its subject, its question, what to
/// keep and its source, as the bank has them: the opener of a first day.
const String kIntroSourceCard = 'nature-mosquito-blood-eggs';
const String kIntroSourceSubject = 'nature';
const String kIntroSourceQuestion =
    'What does a female mosquito actually live on?';
const String kIntroSourceMove =
    'Mosquitoes bite to make eggs, not to feed themselves.';
const String kIntroSource =
    'Geopop, “La zanzara che ciuccia il sangue al microscopio: ha una '
    'maledetta proboscide a sei aghi” (YouTube, 2022)';

/// The question on the last scene's card, tomorrow's: an economics card,
/// as the card's colour says, and a hard one.
const String kIntroTomorrowQuestion =
    'Can average pay rise while everyone earns less?';

/// The scene [index] of the welcome, as [look] draws it.
Widget introScene(IntroLook look, int index) => switch (index) {
  0 => const _Cover(
    child: Stack(
      fit: StackFit.expand,
      children: [
        IntroFadeAway(child: IntroOrbits(bare: true)),
        IntroRibbon(gather: true),
      ],
    ),
  ),
  1 => const IntroTwentyChips(),
  2 => const IntroSure(),
  3 => const IntroSource(),
  _ => const IntroTomorrow(),
};

/// The first scene's frame: the name, and the look's picture under it.
class _Cover extends StatelessWidget {
  const _Cover({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: kIntroBandWidth,
      height: kIntroBandHeight,
      child: Column(
        children: [
          SizedBox(
            height: kIntroNameHeight,
            child: _Rise(
              child: Text(
                context.l10n.appName,
                key: const ValueKey('intro-wordmark'),
                textAlign: TextAlign.center,
                style: AppText.display(
                  size: 32,
                  weight: FontWeight.w600,
                  height: 1,
                  spacing: -1.1,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

// ── A · the orbits ─────────────────────────────────────────────────────

/// A: the mark, held in two orbits turning opposite ways, as the welcome
/// opened before its first page was a question. Now the orbits say
/// something: the outer one is the twenty subjects, each in its own colour,
/// the wheel the cards are dealt from; the inner one carries five, a day's.
class IntroOrbits extends StatelessWidget {
  const IntroOrbits({super.key, this.bare = false});

  /// Without the name over it: the wheel alone, for the first scene to turn
  /// into the ribbon.
  final bool bare;

  /// The five on the inner orbit: five subjects, far apart on the wheel.
  static const List<String> five = [
    'space',
    'nature',
    'art',
    'history',
    'psychology',
  ];

  @override
  Widget build(BuildContext context) {
    final List<Color> twenty = [for (final s in kMixSubjects) s.color];
    final Widget body = _Once(
      duration: const Duration(milliseconds: 1800),
      builder: (context, t) {
        final double rings = Curves.easeOutCubic.transform(_part(t, 0, .45));
        return Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            const _Breath(size: 168, color: Color(0x992B4BFF)),
            // The wheel, drawing itself round as it comes in, then turning
            // the other way from the five.
            // The wheel's square, keyed where it does not turn: a circle
            // turning stays in it.
            // Under the opening (LaunchIntro), its ring stands in for the
            // wheel and lands on it exactly; the wheel comes up under it as
            // it hands over, drawn whole, so only one ring is ever seen.
            LaunchLanding(
              wheel: true,
              child: SizedBox.square(
                key: const ValueKey('intro-wheel'),
                dimension: 2 * (kWheelRadius + 4),
                child: ValueListenableBuilder<double>(
                  valueListenable: LaunchIntro.wheelShown,
                  builder: (context, shown, child) => Opacity(
                    opacity: LaunchIntro.played ? shown : rings,
                    child: child,
                  ),
                  child: AmbientLoop(
                    period: const Duration(seconds: 90),
                    reverse: false,
                    builder: (context, s) {
                      LaunchLanding.wheelTurn = -s * 2 * math.pi;
                      return Transform.rotate(
                        angle: -s * 2 * math.pi,
                        child: CustomPaint(
                          size: const Size.square(2 * (kWheelRadius + 4)),
                          painter: _WheelPainter(
                            colors: twenty,
                            drawn: LaunchIntro.played ? 1 : _part(t, .12, .8),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            Opacity(
              opacity: rings,
              child: Transform.scale(
                scale: .9 + .1 * rings,
                child: AmbientLoop(
                  period: const Duration(seconds: 40),
                  reverse: false,
                  builder: (context, s) => Transform.rotate(
                    angle: s * 2 * math.pi,
                    child: _Orbit(
                      diameter: 148,
                      colors: [for (final k in five) kTopics[k]!.color],
                    ),
                  ),
                ),
              ),
            ),
            // Where the A of the opening lands (LaunchIntro): drawn there already,
            // not popped in under it.
            _Pop(
              t: LaunchIntro.played ? 1 : _part(t, .05, .5),
              child: const LaunchLanding(child: _Mark(size: 82)),
            ),
          ],
        );
      },
    );
    return bare ? body : _Cover(child: body);
  }
}

/// The app's mark, on its rounded square, lit from under.
class _Mark extends StatelessWidget {
  const _Mark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * .24),
        boxShadow: const [
          BoxShadow(
            color: Color(0xB3000000),
            blurRadius: 50,
            offset: Offset(0, 20),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/brand/mark-light.png',
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}

/// A hairline orbit with [colors] on it, as many small cards, evenly apart,
/// each standing along the line from the middle.
class _Orbit extends StatelessWidget {
  const _Orbit({required this.diameter, required this.colors});

  final double diameter;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final double r = diameter / 2;
    return SizedBox.square(
      dimension: diameter + 24,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: diameter,
            height: diameter,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: .14)),
            ),
          ),
          for (int i = 0; i < colors.length; i++)
            Builder(
              builder: (context) {
                final double a = -math.pi / 2 + i * 2 * math.pi / colors.length;
                return Transform.translate(
                  offset: Offset(r * math.cos(a), r * math.sin(a)),
                  child: Transform.rotate(
                    angle: a + math.pi / 2,
                    child: _Moon(color: colors[i]),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

/// A card no bigger than a planet, in its subject's colour, that glows: one
/// of a day's five, going round.
class _Moon extends StatelessWidget {
  const _Moon({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 14,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2.6),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: .85), blurRadius: 16),
        ],
      ),
    );
  }
}

/// The twenty subjects as a ring: one short arc each, in its colour, in the
/// wheel's order, a little apart. [drawn] is how much of the way round they
/// have come in, 0 to 1.
class _WheelPainter extends CustomPainter {
  const _WheelPainter({required this.colors, this.drawn = 1});

  final List<Color> colors;
  final double drawn;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect circle = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: kWheelRadius,
    );
    final double each = 2 * math.pi / colors.length;
    for (int i = 0; i < colors.length; i++) {
      // Each arc comes in over its own share of [drawn], round from the top.
      final double shown = (drawn * colors.length - i).clamp(0.0, 1.0);
      if (shown <= 0) continue;
      paintWheelArc(
        canvas,
        circle,
        -math.pi / 2 + i * each + kWheelGap / 2,
        (each - kWheelGap) * Curves.easeOut.transform(shown),
        colors[i],
        shown,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WheelPainter old) =>
      old.drawn != drawn || old.colors != colors;
}

// ── B · the deck ───────────────────────────────────────────────────────

/// B: five real cards, fanned as a hand is: what a day is, before a word
/// is read. They are dealt out from the middle one, and then the fan
/// breathes, a little wider and a little narrower, each card lifting in
/// turn.
class IntroDeck extends StatelessWidget {
  const IntroDeck({super.key});

  static const double _width = 108;
  static const double _height = _width / kIntroCardRatio;

  /// Where the fan turns about, under the band, and how far up from it the
  /// middle of each card stands: the middle card's top a little under the
  /// name, the outside cards' corners just inside the band.
  static const Offset _pivot = Offset(kIntroBandWidth / 2, 411);
  static const double _reach = 300;

  /// Each card's angle, in degrees, left to right.
  static const List<double> _angles = [-12, -6, 0, 6, 12];

  /// The order they are painted in: the outside ones first, the middle one
  /// on top.
  static const List<int> _order = [0, 4, 1, 3, 2];

  @override
  Widget build(BuildContext context) {
    return _Cover(
      child: _Once(
        duration: const Duration(milliseconds: 1500),
        builder: (context, t) => AmbientLoop(
          period: const Duration(seconds: 9),
          reverse: false,
          builder: (context, s) {
            final double breath = math.sin(s * 2 * math.pi);
            return Stack(
              clipBehavior: Clip.none,
              children: [for (final int i in _order) _card(i, t, s, breath)],
            );
          },
        ),
      ),
    );
  }

  Widget _card(int i, double t, double s, double breath) {
    // Dealt from the middle out: the middle card first, its two neighbours,
    // then the outside two.
    final int ring = (i - 2).abs();
    final double dealt = Curves.easeOutCubic.transform(
      _part(t, .08 * ring, .55 + .08 * ring),
    );
    final double angle =
        _angles[i] * dealt * (1 + .045 * breath) * math.pi / 180;
    final Offset middle =
        _pivot + Offset(math.sin(angle), -math.cos(angle)) * _reach;
    // Each card lifts a little in turn, a wave along the fan.
    final double lift = 2.4 * math.sin((s * 2 + i / 5) * 2 * math.pi);
    final double rise = 34 * (1 - dealt);
    return Positioned(
      left: middle.dx - _width / 2,
      top: middle.dy - _height / 2 + rise - lift * dealt,
      child: Opacity(
        opacity: _part(t, .08 * ring, .3 + .08 * ring),
        child: Transform.rotate(
          angle: angle,
          child: _CardFront(
            card: kIntroCards[i],
            width: _width,
            key: ValueKey('intro-deck-${kIntroCards[i]}'),
          ),
        ),
      ),
    );
  }
}

/// The front of one of the welcome's real cards, as photographed.
class _CardFront extends StatelessWidget {
  const _CardFront({super.key, required this.card, required this.width});

  final String card;
  final double width;

  @override
  Widget build(BuildContext context) {
    final double height = width / kIntroCardRatio;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(width * .1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x99000000),
            blurRadius: 26,
            offset: Offset(0, 14),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        introCardAsset(card),
        width: width,
        height: height,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}

// ── C · the twenty ──────────────────────────────────────────────────────

/// C: the twenty subjects as a book of colour swatches, fanned open from
/// the app's mark at its pin: each swatch a subject, in its colour, its
/// mark at the tip. Five stand out from the fan, lit: a day's. And every
/// few seconds another five do, as every morning does.
class IntroTwenty extends StatelessWidget {
  const IntroTwenty({super.key});

  /// Where the swatches are pinned, in the drawing under the name, and
  /// how long and wide each is.
  static const Offset _pin = Offset(kIntroBandWidth / 2, 206);
  static const double _length = 164;
  static const double _width = 25;

  /// How far the outermost swatch turns from upright, either way: as far
  /// as keeps it inside the band when it stands out of the fan.
  static const double _spread = 68;

  /// The fives that stand out, one after another: five subjects far apart
  /// on the wheel each time, by their place in it.
  static const List<List<int>> _fives = [
    [2, 7, 10, 13, 18],
    [0, 4, 9, 15, 17],
    [3, 6, 11, 14, 19],
    [1, 5, 8, 12, 16],
  ];

  /// How long each five stands out for, and how long the change takes.
  static const double _hold = 3.2;
  static const double _change = .5;

  @override
  Widget build(BuildContext context) {
    final int n = kMixSubjects.length;
    final double cycle = _fives.length * _hold;
    return _Cover(
      child: _Once(
        duration: const Duration(milliseconds: 1700),
        builder: (context, t) => AmbientLoop(
          period: Duration(milliseconds: (cycle * 1000).round()),
          reverse: false,
          builder: (context, s) {
            // Which five, and how far into standing out: up over the first
            // [_change] seconds of its hold, down over the last.
            final double at = s * cycle;
            final int which = (at / _hold).floor() % _fives.length;
            final double into = at - which * _hold;
            final double lit = math.min(
              _part(into, 0, _change),
              1 - _part(into, _hold - _change, _hold),
            );
            // Not before the fan is open: the first five rise as it opens.
            final double open = Curves.easeOutCubic.transform(
              _part(t, .05, .7),
            );
            final double rise = _part(t, .55, .9);
            // Still, for a phone asking for less motion: the first five
            // stand out, and no other five follow.
            final bool still = MediaQuery.disableAnimationsOf(context);
            return Stack(
              clipBehavior: Clip.none,
              children: [
                for (int i = 0; i < n; i++)
                  _swatch(
                    i,
                    open: open,
                    out: still
                        ? (_fives.first.contains(i) ? 1 : 0)
                        : (_fives[which].contains(i) ? lit * rise : 0),
                  ),
                Positioned(
                  left: _pin.dx - 19,
                  top: _pin.dy - 19,
                  child: _Pop(t: _part(t, 0, .4), child: const _Mark(size: 38)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// The swatch [i] of the twenty, fanned [open] of the way, standing [out]
  /// of the fan, 0 to 1.
  Widget _swatch(int i, {required double open, required double out}) {
    final MixSubject subject = kMixSubjects[i];
    final int n = kMixSubjects.length;
    final double angle =
        (-_spread + 2 * _spread * i / (n - 1)) * open * math.pi / 180;
    final double lift = 14 * Curves.easeOutCubic.transform(out);
    final Color ink = inkOn(subject.color);
    return Positioned(
      left: _pin.dx - _width / 2,
      top: _pin.dy - _length,
      child: Transform(
        // Turned about the pin, at the swatch's foot.
        alignment: Alignment.bottomCenter,
        transform: Matrix4.rotationZ(angle)..translateByDouble(0, -lift, 0, 1),
        child: Container(
          key: ValueKey('intro-swatch-${subject.key}'),
          width: _width,
          height: _length,
          padding: const EdgeInsets.only(top: 9),
          alignment: Alignment.topCenter,
          decoration: BoxDecoration(
            color: Color.lerp(
              Color.alphaBlend(
                subject.color.withValues(alpha: .42),
                const Color(0xFF060608),
              ),
              subject.color,
              out,
            ),
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
              color: Colors.black.withValues(alpha: .35),
              width: .6,
            ),
            boxShadow: [
              BoxShadow(
                color: out > 0
                    ? subject.color.withValues(alpha: .55 * out)
                    : const Color(0x66000000),
                blurRadius: out > 0 ? 18 : 8,
                offset: Offset(0, out > 0 ? 0 : 3),
              ),
            ],
          ),
          child: Opacity(
            opacity: .45 + .55 * out,
            child: SubjectIcon(
              subject: subject.name,
              size: 13,
              ink: ink.withValues(alpha: .9),
            ),
          ),
        ),
      ),
    );
  }
}

// ── A into B · the mix ─────────────────────────────────────────────────

/// A and B in one: the mark in its orbits, the twenty subjects drawn round
/// it and five small cards going round inside them; then the orbits slow
/// to a stop, the wheel and the mark fade back, and the five rise and open
/// into the five real cards, fanned as B has them. One slow movement: the
/// day dealt out of the wheel it comes from. With the system asking for
/// less motion, the fan as it rests.
class IntroMix extends StatelessWidget {
  const IntroMix({super.key});

  /// The five small cards, by the card each becomes: the real cards'
  /// subjects, left to right across the fan.
  static const List<String> five = [
    'psychology',
    'space',
    'nature',
    'history',
    'medicine',
  ];

  /// Where each of the five stands on the orbit once it has stopped, in
  /// degrees round from the right: left to right on the orbit is left to
  /// right in the fan, so no path crosses another, and the middle card
  /// comes from the top.
  static const List<double> _stops = [198, 126, -90, 54, -18];

  /// The orbits' middle, in the drawing under the name, and the inner
  /// orbit's radius.
  static const Offset _middle = Offset(
    kIntroBandWidth / 2,
    (kIntroBandHeight - kIntroNameHeight) / 2,
  );
  static const double _radius = 74;

  @override
  Widget build(BuildContext context) {
    final List<Color> twenty = [for (final s in kMixSubjects) s.color];
    return _Cover(
      child: _Once(
        duration: const Duration(milliseconds: 3800),
        builder: (context, t) => AmbientLoop(
          period: const Duration(seconds: 9),
          reverse: false,
          builder: (context, s) {
            // The orbits come in over the first part, then hold.
            final double rings = Curves.easeOutCubic.transform(_part(t, 0, .3));
            // They turn as they come in, slower and slower, and stop.
            final double turn =
                1 - Curves.easeOutCubic.transform(_part(t, 0, .5));
            // Then the gathering: one long ease, in and out, while the
            // wheel and the mark fade back.
            final double g = Curves.easeInOutCubic.transform(_part(t, .44, 1));
            final double away = Curves.easeInOut.transform(_part(t, .44, .8));
            // Once gathered, the fan breathes as B's does.
            final double breath = math.sin(s * 2 * math.pi) * g;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                if (away < 1)
                  Positioned.fill(
                    child: Opacity(
                      opacity: 1 - away,
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          const _Breath(size: 168, color: Color(0x992B4BFF)),
                          SizedBox.square(
                            key: const ValueKey('intro-wheel'),
                            dimension: 212,
                            child: Opacity(
                              opacity: rings,
                              child: Transform.scale(
                                scale: 1 + .08 * away,
                                child: Transform.rotate(
                                  angle: -.5 * turn,
                                  child: CustomPaint(
                                    size: const Size.square(212),
                                    painter: _WheelPainter(
                                      colors: twenty,
                                      drawn: _part(t, .04, .3),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Opacity(
                            opacity: rings,
                            child: Container(
                              width: 2 * _radius,
                              height: 2 * _radius,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: .14),
                                ),
                              ),
                            ),
                          ),
                          Transform.scale(
                            scale: 1 - .2 * away,
                            child: _Pop(
                              t: _part(t, .02, .2),
                              child: const _Mark(size: 82),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                for (final int i in IntroDeck._order)
                  _card(i, t, s, turn, g, breath),
              ],
            );
          },
        ),
      ),
    );
  }

  /// The card [i]: a small card on the orbit, [turn] of the way still to
  /// turn, [g] of the way gathered into its place in the fan.
  Widget _card(
    int i,
    double t,
    double s,
    double turn,
    double g,
    double breath,
  ) {
    final double a = (_stops[i] - 40 * turn) * math.pi / 180;
    final Offset onOrbit = _middle + Offset(math.cos(a), math.sin(a)) * _radius;
    final double angle =
        IntroDeck._angles[i] * (1 + .045 * breath) * math.pi / 180;
    final double lift = 2.4 * math.sin((s * 2 + i / 5) * 2 * math.pi) * g;
    final Offset inFan =
        IntroDeck._pivot +
        Offset(math.sin(angle), -math.cos(angle)) * IntroDeck._reach -
        Offset(0, lift);
    final Offset at = Offset.lerp(onOrbit, inFan, g)!;
    final double width = 10 + (IntroDeck._width - 10) * g;
    final double height = 14 + (IntroDeck._height - 14) * g;
    final Color color = kTopics[five[i]]!.color;
    // The picture comes up once the card is big enough to hold it.
    final double shown = Curves.easeIn.transform(_part(g, .15, .75));
    return Positioned(
      left: at.dx - width / 2,
      top: at.dy - height / 2,
      child: Opacity(
        opacity: _part(t, .08 + .03 * i, .26 + .03 * i),
        child: Transform.rotate(
          angle: angle * g,
          child: Container(
            key: ValueKey('intro-mix-${kIntroCards[i]}'),
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2.6 + (width * .1 - 2.6) * g),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: .85 * (1 - g)),
                  blurRadius: 16,
                ),
                BoxShadow(
                  color: Color.fromRGBO(0, 0, 0, .6 * g),
                  blurRadius: 26,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: shown <= 0
                ? null
                : Opacity(
                    opacity: shown,
                    child: Image.asset(
                      introCardAsset(kIntroCards[i]),
                      width: width,
                      height: height,
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.medium,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

// ── Every look: how sure, and how often right ──────────────────────────

/// The third scene: a card asks how sure, ninety is chosen, and a ruler
/// from fifty to a hundred sets what was said against how often it was
/// right — "You said 90% sure", then "7 of 10 right" slid back to seventy.
class IntroSure extends StatelessWidget {
  const IntroSure({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final TopicStyle subject = kTopics[kIntroSureSubject]!;
    final Color ink = subject.ink;
    return SizedBox(
      width: kIntroBandWidth,
      height: kIntroBandHeight,
      child: _Once(
        duration: const Duration(milliseconds: 3600),
        builder: (context, t) {
          // The highlight slides from fifty to ninety as the card settles.
          final double slide = Curves.easeInOutCubic.transform(
            _part(t, .2, .38),
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Rise(
                child: Container(
                  key: const ValueKey('intro-sure-card'),
                  margin: const EdgeInsets.symmetric(horizontal: 14),
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  decoration: BoxDecoration(
                    color: subject.color,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x80000000),
                        blurRadius: 30,
                        offset: Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Eyebrow(subject: subject, ink: ink),
                      const SizedBox(height: 8),
                      Text(
                        kIntroSureQuestion,
                        maxLines: 2,
                        style: AppText.display(
                          size: 16,
                          weight: FontWeight.w700,
                          height: 1.12,
                          spacing: -.35,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 11),
                      Text(
                        l.howSureAreYou,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          size: 11.5,
                          weight: FontWeight.w600,
                          color: ink.withValues(alpha: .6),
                        ),
                      ),
                      const SizedBox(height: 7),
                      _Chips(
                        ink: ink,
                        fill: subject.color,
                        at: 4 * slide,
                        shown: _part(t, .06, .22),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // What was said and how often it was right, on one ruler from
              // fifty to a hundred: the mark set at ninety, and the one the
              // answers put at seventy sliding back to it. A measure, read
              // as a chart in a paper is read, where the ten cards that
              // turned over before read as a game.
              Padding(
                key: const ValueKey('intro-sure-ruler'),
                padding: const EdgeInsets.symmetric(horizontal: 26),
                child: SizedBox(
                  height: 86,
                  child: CustomPaint(
                    painter: _RulerPainter(
                      said: kIntroSaidSure.toDouble(),
                      right: kIntroRightOfTen * 10.0,
                      shown: _part(t, .36, .48),
                      slid: Curves.easeInOutCubic.transform(_part(t, .5, .78)),
                      named: _part(t, .74, .9),
                      saidLabel: l.youSaidPercentSure(kIntroSaidSure),
                      rightLabel: l.rightOfAsked(kIntroRightOfTen, 10),
                      accent: subject.color,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// A card's subject, as its head says it: the subject's mark and its name.
class _Eyebrow extends StatelessWidget {
  const _Eyebrow({required this.subject, required this.ink});

  final TopicStyle subject;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SubjectIcon(
          subject: subject.name,
          size: 12,
          ink: ink.withValues(alpha: .7),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            context.l10n.subjectOf(subject.name).toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.label(
              size: 9.5,
              weight: FontWeight.w700,
              spacing: 1.5,
              color: ink.withValues(alpha: .7),
            ),
          ),
        ),
      ],
    );
  }
}

/// The five steps of how sure, fifty to ninety, as a card draws them, the
/// chosen one filled: [at] is where the fill stands, 0 at fifty and 4 at
/// ninety, on its way between them.
class _Chips extends StatelessWidget {
  const _Chips({
    required this.ink,
    required this.fill,
    required this.at,
    required this.shown,
  });

  final Color ink;
  final Color fill;
  final double at;
  final double shown;

  static const double _height = 30;
  static const double _gap = 7;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final double each = (box.maxWidth - 4 * _gap) / 5;
        return SizedBox(
          height: _height,
          child: Stack(
            children: [
              for (int i = 0; i < 5; i++)
                Positioned(
                  left: i * (each + _gap),
                  width: each,
                  top: 0,
                  bottom: 0,
                  child: Opacity(
                    opacity: (shown * 5 - i).clamp(0.0, 1.0),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(_height / 2),
                        border: Border.all(
                          color: ink.withValues(alpha: .3),
                          width: 1.2,
                        ),
                      ),
                      child: Text(
                        '${50 + 10 * i}%',
                        style: AppText.body(
                          size: 12,
                          weight: FontWeight.w700,
                          color: ink.withValues(alpha: .72),
                        ),
                      ),
                    ),
                  ),
                ),
              // The choice, sliding to its step.
              if (shown >= 1)
                Positioned(
                  left: at * (each + _gap),
                  width: each,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    key: const ValueKey('intro-sure-chosen'),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: ink,
                      borderRadius: BorderRadius.circular(_height / 2),
                    ),
                    child: Text(
                      '${50 + 10 * at.round()}%',
                      style: AppText.body(
                        size: 12,
                        weight: FontWeight.w800,
                        color: fill,
                      ),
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

/// The ruler of how sure: fifty to a hundred, what was said over it as a
/// white mark, and how often that was right as a mark in the card's colour
/// that slides back from it to where the answers put it, named under it.
class _RulerPainter extends CustomPainter {
  _RulerPainter({
    required this.said,
    required this.right,
    required this.shown,
    required this.slid,
    required this.named,
    required this.saidLabel,
    required this.rightLabel,
    required this.accent,
  });

  final double said;
  final double right;
  final double shown;
  final double slid;
  final double named;
  final String saidLabel;
  final String rightLabel;
  final Color accent;

  static const double _line = 40;

  @override
  void paint(Canvas canvas, Size size) {
    if (shown == 0) return;
    double x(double percent) => (percent - 50) / 50 * size.width;
    final Color white = Colors.white.withValues(alpha: .9 * shown);
    final Paint rule = Paint()
      ..color = Colors.white.withValues(alpha: .28 * shown)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, _line), Offset(size.width, _line), rule);
    for (int p = 50; p <= 100; p += 10) {
      final double at = x(p.toDouble());
      canvas.drawLine(Offset(at, _line - 4), Offset(at, _line + 4), rule);
      _text(
        canvas,
        '$p',
        Offset(at, _line + 8),
        size.width,
        AppText.body(
          size: 9.5,
          weight: FontWeight.w500,
          color: Colors.white.withValues(alpha: .4 * shown),
        ),
      );
    }
    final double from = x(said);
    final double to = from + (x(right) - from) * slid;
    // The gap between what was said and what was so, drawn on the ruler.
    canvas.drawLine(
      Offset(to, _line),
      Offset(from, _line),
      Paint()
        ..color = accent.withValues(alpha: shown)
        ..strokeWidth = 3,
    );
    canvas.drawCircle(Offset(from, _line), 5.5, Paint()..color = white);
    _text(
      canvas,
      saidLabel,
      Offset(from, 6),
      size.width,
      AppText.body(size: 12, weight: FontWeight.w500, color: white),
    );
    if (slid > 0) {
      canvas.drawCircle(
        Offset(to, _line),
        5.5,
        Paint()..color = accent.withValues(alpha: shown),
      );
    }
    if (named > 0) {
      _text(
        canvas,
        rightLabel,
        Offset(to, 62),
        size.width,
        AppText.display(
          size: 19,
          weight: FontWeight.w600,
          spacing: -.4,
          color: Colors.white.withValues(alpha: named),
        ),
      );
    }
  }

  /// [words] centred on [at], kept inside the ruler's width.
  void _text(
    Canvas canvas,
    String words,
    Offset at,
    double width,
    TextStyle style,
  ) {
    final TextPainter p = TextPainter(
      text: TextSpan(text: words, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: width + 40);
    final double left = (at.dx - p.width / 2).clamp(
      -20.0,
      width + 20 - p.width,
    );
    p.paint(canvas, Offset(left, at.dy));
  }

  @override
  bool shouldRepaint(_RulerPainter old) =>
      old.shown != shown ||
      old.slid != slid ||
      old.named != named ||
      old.saidLabel != saidLabel ||
      old.rightLabel != rightLabel;
}

/// The third scene: a card turned over, the opener of a first day, its
/// question, what to keep, and at its foot the source it names — which a
/// highlight runs under as it lands. Two more cards behind it, in their
/// own colours: every card names one.
class IntroSource extends StatelessWidget {
  const IntroSource({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final TopicStyle subject = kTopics[kIntroSourceSubject]!;
    final Color ink = subject.ink;
    return SizedBox(
      width: kIntroBandWidth,
      height: kIntroBandHeight,
      child: _Once(
        duration: const Duration(milliseconds: 2600),
        builder: (context, t) {
          final double marked = Curves.easeInOutCubic.transform(
            _part(t, .42, .78),
          );
          return Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              _behind(
                kTopics['psychology']!.color,
                -9,
                const Offset(-40, 6),
                t,
              ),
              _behind(kTopics['medicine']!.color, 8, const Offset(40, 10), t),
              _Rise(
                child: Transform.rotate(
                  angle: -1.6 * math.pi / 180,
                  child: Container(
                    key: const ValueKey('intro-source-card'),
                    width: 246,
                    height: 228,
                    padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
                    decoration: BoxDecoration(
                      color: subject.color,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x99000000),
                          blurRadius: 36,
                          offset: Offset(0, 18),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Eyebrow(subject: subject, ink: ink),
                        const SizedBox(height: 8),
                        Text(
                          kIntroSourceQuestion,
                          maxLines: 2,
                          style: AppText.display(
                            size: 16,
                            weight: FontWeight.w700,
                            height: 1.12,
                            spacing: -.35,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.fromLTRB(10, 8, 10, 9),
                          decoration: BoxDecoration(
                            color: ink.withValues(alpha: .08),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.barMoveCaps,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.label(
                                  size: 8.5,
                                  weight: FontWeight.w700,
                                  spacing: 1.3,
                                  color: ink.withValues(alpha: .55),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                kIntroSourceMove,
                                maxLines: 3,
                                style: AppText.body(
                                  size: 11.5,
                                  weight: FontWeight.w600,
                                  height: 1.3,
                                  color: ink.withValues(alpha: .9),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        _Marked(
                          marked: marked,
                          ink: ink,
                          child: Text(
                            l.sourceLabel(kIntroSource),
                            key: const ValueKey('intro-source'),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(
                              size: 10.5,
                              weight: FontWeight.w600,
                              height: 1.35,
                              color: ink.withValues(alpha: .86),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// A card behind the one turned over, its colour showing round it.
  Widget _behind(Color color, double degrees, Offset by, double t) {
    final double shown = Curves.easeOutCubic.transform(_part(t, .08, .4));
    return Opacity(
      opacity: shown,
      child: Transform.translate(
        offset: by * shown,
        child: Transform.rotate(
          angle: degrees * shown * math.pi / 180,
          child: Container(
            width: 228,
            height: 220,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(22),
            ),
          ),
        ),
      ),
    );
  }
}

/// [child] with a highlighter run under it, left to right: [marked] is how
/// far along it has run, 0 to 1.
class _Marked extends StatelessWidget {
  const _Marked({required this.marked, required this.ink, required this.child});

  final double marked;
  final Color ink;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          left: -6,
          right: -6,
          top: -4,
          bottom: -4,
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: marked,
              heightFactor: 1,
              child: DecoratedBox(
                key: const ValueKey('intro-source-mark'),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .5),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

// ── How they move ───────────────────────────────────────────────────────

/// How far [t] is through the part of a scene from [from] to [to], 0 to 1.
double _part(double t, double from, double to) =>
    ((t - from) / (to - from)).clamp(0.0, 1.0);

/// Plays once, over [duration], as the scene comes up: [builder] is given
/// how far, 0 to 1. With the system asking for less motion, it is given 1,
/// the scene as it rests.
class _Once extends StatefulWidget {
  const _Once({required this.duration, required this.builder});

  final Duration duration;
  final Widget Function(BuildContext context, double t) builder;

  @override
  State<_Once> createState() => _OnceState();
}

class _OnceState extends State<_Once> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return widget.builder(context, 1);
    }
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => widget.builder(context, _c.value),
    );
  }
}

/// Rises into place and fades in, as the scene comes up.
class _Rise extends StatelessWidget {
  const _Rise({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return _Once(
      duration: const Duration(milliseconds: 650),
      builder: (context, raw) {
        final double t = Curves.ease.transform(raw);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - t)),
            child: child,
          ),
        );
      },
    );
  }
}

/// Scales up past its resting size and settles, [t] of the way: from .82
/// and a little low, over 1.05, to 1.
class _Pop extends StatelessWidget {
  const _Pop({required this.t, required this.child});

  final double t;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (t <= 0) return const SizedBox.shrink();
    final double scale = t < .62
        ? .82 + (1.05 - .82) * Curves.easeOut.transform(t / .62)
        : 1.05 - .05 * Curves.easeOut.transform((t - .62) / .38);
    final double lift = 12 * (1 - math.min(1, t / .62));
    return Opacity(
      opacity: math.min(1, t / .4),
      child: Transform.translate(
        offset: Offset(0, lift),
        child: Transform.scale(scale: scale, child: child),
      ),
    );
  }
}

/// A glow that breathes, slowly, behind the mark.
class _Breath extends StatelessWidget {
  const _Breath({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AmbientLoop(
      period: const Duration(milliseconds: 6500),
      builder: (context, raw) {
        final double t = Curves.easeInOut.transform(raw);
        return Opacity(
          opacity: .45 + .35 * t,
          child: Transform.scale(
            scale: 1 + .14 * t,
            child: Bloom(color: color, size: size),
          ),
        );
      },
    );
  }
}
