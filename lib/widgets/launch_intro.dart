/// The opening, from the phone's own launch screen into the welcome.
///
/// The phone draws the logo's A alone, cream on black, before the app has
/// drawn anything (ios/Runner/Base.lproj/LaunchScreen.storyboard, Android's
/// launch_background; tool/icons/launch.py makes the pictures). The app's
/// first frame is the same picture at the same size and place ([LaunchMark]),
/// so the hand-over cannot be seen. On a first open the A then comes alive
/// ([LaunchIntro]): the twenty subjects' cards fan out from behind it, one
/// after another round the colour wheel, into the fan of the app's icon;
/// the fan holds a breath, then the cards swing out into a ring, the wheel
/// the welcome's first scene is about, and the welcome comes up through
/// them as the A goes.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../screens/mix_screen.dart' show kMixSubjects;

/// The square the A is laid in, in points: the launch screen's own.
const double kLaunchSquare = 180;

/// The A on black, exactly as the phone's launch screen draws it.
class LaunchMark extends StatelessWidget {
  const LaunchMark({super.key});

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Colors.black,
      child: Center(child: _Letter()),
    );
  }
}

class _Letter extends StatelessWidget {
  const _Letter();

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/brand/launch-a.png',
      key: const ValueKey('launch-a'),
      width: kLaunchSquare,
      height: kLaunchSquare,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
    );
  }
}

/// On a first open, the A comes alive and opens into [child], the welcome;
/// once per run, and never for whoever asked for less motion, who gets the
/// welcome at once.
class LaunchIntro extends StatefulWidget {
  const LaunchIntro({super.key, required this.child});

  final Widget child;

  /// How long the whole opening takes.
  static const Duration length = Duration(milliseconds: 1700);

  /// Whether it has played in this run: going back to the welcome later
  /// (after signing out) does not play it again.
  static bool played = false;

  @override
  State<LaunchIntro> createState() => _LaunchIntroState();
}

class _LaunchIntroState extends State<LaunchIntro>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: LaunchIntro.length,
  );

  /// Whether the opening plays: decided once, as it is first built.
  bool? _plays;

  /// Where in the opening the welcome is laid under it and starts to come
  /// up, as a share of [LaunchIntro.length].
  static const double _welcomeFrom = 0.6;

  bool _welcome = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_plays != null) return;
    _plays = !LaunchIntro.played && !MediaQuery.disableAnimationsOf(context);
    LaunchIntro.played = true;
    if (_plays!) {
      _c.addListener(_tick);
      _c.forward();
    } else {
      _welcome = true;
    }
  }

  void _tick() {
    if (!_welcome && _c.value >= _welcomeFrom) {
      setState(() => _welcome = true);
    }
    if (_c.isCompleted) setState(() => _plays = false);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_plays != true) return widget.child;
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Colors.black),
        if (_welcome)
          AnimatedBuilder(
            animation: _c,
            child: widget.child,
            builder: (context, child) {
              final double t = Curves.easeOut.transform(
                ((_c.value - _welcomeFrom) / (1 - _welcomeFrom)).clamp(
                  0.0,
                  1.0,
                ),
              );
              return Opacity(opacity: t, child: child);
            },
          ),
        // A tap anywhere skips straight to the welcome.
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _c.value = 1,
        ),
        IgnorePointer(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) => LaunchFrame(t: _c.value),
          ),
        ),
      ],
    );
  }
}

/// One frame of the opening, [t] of the way through it, 0 to 1: drawn on
/// its own so a camera can take any frame of it (tool/launch_shots.dart).
class LaunchFrame extends StatelessWidget {
  const LaunchFrame({super.key, required this.t, this.ground = false});

  final double t;

  /// Whether to lay black under it: the camera wants the frame whole.
  final bool ground;

  // The timeline, in shares of the whole: the A held as the phone drew
  // it, the fan opening, the fan held, then the ring and the A going.
  static const double _fanFrom = 0.07, _fanTo = 0.40;
  static const double _ringFrom = 0.50, _ringTo = 0.86;
  static const double _goneTo = 1.0;

  static double _span(double t, double from, double to) =>
      ((t - from) / (to - from)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final double ring = Curves.easeInOutCubic.transform(
      _span(t, _ringFrom, _ringTo),
    );
    // The A: still, then a breath larger as the fan holds, then up and away
    // into the light as the cards swing out.
    final double breath = Curves.easeInOut.transform(
      _span(t, _fanTo, _ringFrom),
    );
    final double away = Curves.easeIn.transform(
      _span(t, _ringFrom + 0.12, _ringFrom + 0.34),
    );
    final double scale = 1 + 0.035 * breath + 0.35 * away;
    final double letter = 1 - away;
    // The cards go last, once the welcome has come up through the ring.
    final double cardsGone = Curves.easeIn.transform(
      _span(t, _ringTo - 0.08, _goneTo),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        if (ground) const ColoredBox(color: Colors.black),
        // A glow under the fan, in the colours of its middle, as it opens.
        Center(
          child: Opacity(
            opacity:
                0.55 *
                Curves.easeOut.transform(_span(t, _fanFrom, _fanTo)) *
                (1 - ring),
            child: Container(
              width: 340,
              height: 340,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Color(0x553D7BFF),
                    Color(0x22B455FF),
                    Color(0x00000000),
                  ],
                  stops: [0, 0.5, 1],
                ),
              ),
            ),
          ),
        ),
        Opacity(
          opacity: 1 - cardsGone,
          child: CustomPaint(
            painter: _FanPainter(t: t, ring: ring),
            size: Size.infinite,
          ),
        ),
        if (letter > 0)
          Center(
            child: Opacity(
              opacity: letter,
              child: Transform.scale(
                scale: scale,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // The letter's inside, black, so the cards never show
                    // through it, as on the icon; gone with the fan, so the
                    // ring is never cut by it.
                    Opacity(
                      opacity: letter,
                      child: Image.asset(
                        'assets/brand/launch-hull.png',
                        width: kLaunchSquare,
                        height: kLaunchSquare,
                        gaplessPlayback: true,
                      ),
                    ),
                    const _Letter(),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The twenty cards: tucked behind the A, fanned out one after another in
/// the colour wheel's order, then swung out into a ring.
class _FanPainter extends CustomPainter {
  _FanPainter({required this.t, required this.ring});

  final double t;
  final double ring;

  static const int n = 20;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset mid = size.center(Offset.zero);
    const double s = kLaunchSquare;
    // The icon's fan: cards a little under a third of the square wide,
    // pivoting on a point under the A's foot.
    const double cw = s * 0.30, ch = s * 0.44;
    final Offset pivot = mid + const Offset(0, s * 0.30);
    const double reach = s * 0.33;
    const double spread = 34 * math.pi / 180;

    final List<(double, int)> order = [
      for (int i = 0; i < n; i++) ((i - (n - 1) / 2).abs(), i),
    ]..sort((a, b) => b.$1.compareTo(a.$1));

    for (final (_, int i) in order) {
      // Each card opens on its own beat, round the wheel from yellow.
      final double from = 0.07 + i * 0.0105;
      final double open = Curves.easeOutCubic.transform(
        ((t - from) / 0.2).clamp(0.0, 1.0),
      );
      if (open <= 0) continue;
      final double side = (i / (n - 1)) * 2 - 1;
      final double angle = side * spread * open;
      final Offset fanAt =
          pivot + Offset(math.sin(angle), -math.cos(angle)) * reach;

      // The ring: round the middle, turning a little as it forms.
      final double a = -math.pi / 2 + i / n * 2 * math.pi + ring * 0.5;
      const double radius = 132;
      final Offset ringAt = mid + Offset(math.cos(a), math.sin(a)) * radius;
      // Round the middle, not across it: the radius and the bearing move,
      // so every card comes out from behind the A and none crosses it.
      final Offset fromMid = fanAt - mid, toMid = ringAt - mid;
      final double r0 = fromMid.distance, r1 = toMid.distance;
      final double b0 = math.atan2(fromMid.dy, fromMid.dx);
      double b1 = math.atan2(toMid.dy, toMid.dx);
      while (b1 - b0 > math.pi) {
        b1 -= 2 * math.pi;
      }
      while (b1 - b0 < -math.pi) {
        b1 += 2 * math.pi;
      }
      final double r = r0 + (r1 - r0) * ring;
      final double b = b0 + (b1 - b0) * ring;
      final Offset at = mid + Offset(math.cos(b), math.sin(b)) * r;
      final double turn = angle + (a + math.pi / 2 - angle) * ring;
      final double scale = 1 - 0.52 * ring;

      final Color colour = kMixSubjects[i].color;
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(turn);
      canvas.scale(scale);
      final RRect card = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: cw, height: ch),
        const Radius.circular(cw * 0.2),
      );
      // Fading in as it leaves the A, so none pops out of nothing.
      final double alpha = (open * 2.2).clamp(0.0, 1.0);
      canvas.drawShadow(
        Path()..addRRect(card),
        Colors.black.withValues(alpha: 0.6 * alpha),
        4,
        false,
      );
      canvas.drawRRect(card, Paint()..color = colour.withValues(alpha: alpha));
      // A breath of light down its top edge, as the icon's glass has.
      canvas.drawRRect(
        card,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: 0.22 * alpha),
              Colors.white.withValues(alpha: 0),
            ],
            stops: const [0, 0.45],
          ).createShader(card.outerRect),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_FanPainter old) => old.t != t || old.ring != ring;
}
