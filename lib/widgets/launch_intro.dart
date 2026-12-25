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

import '../theme.dart';
import '../screens/mix_screen.dart' show kMixSubjects;

/// The square the A is laid in, in points: the launch screen's own.
const double kLaunchSquare = 180;

/// The welcome's wheel of the twenty, in the points of the band it is drawn
/// on (lib/screens/intro_scenes.dart): the radius its arcs run on, the gap
/// between them, in radians, and their stroke. The opening's ring lands on
/// exactly this, at the scale the welcome's stage is fitted to.
const double kWheelRadius = 102;
const double kWheelGap = .075;

/// One of the wheel's arcs, [shown] of the way in: a soft glow under a
/// line. The welcome's wheel and the opening's ring both draw with this, so
/// the hand-over from one to the other is the same pixels.
void paintWheelArc(
  Canvas canvas,
  Rect circle,
  double start,
  double sweep,
  Color c,
  double shown,
) {
  canvas.drawArc(
    circle,
    start,
    sweep,
    false,
    Paint()
      ..color = c.withValues(alpha: .55 * shown)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
  );
  canvas.drawArc(
    circle,
    start,
    sweep,
    false,
    Paint()
      ..color = c.withValues(alpha: shown)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round,
  );
}

/// The A on black, exactly as the phone's launch screen draws it. The
/// phone draws its screen before it can know the theme picked in the app,
/// so it is black for everyone; for a reader on the light theme the black
/// turns to paper and the A to ink as soon as the app stands, and the day
/// comes up on the ground it has.
class LaunchMark extends StatelessWidget {
  const LaunchMark({super.key});

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    if (p.isDark) {
      return const ColoredBox(
        color: Colors.black,
        child: Center(child: _Letter()),
      );
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 260),
      curve: Curves.easeOut,
      builder: (context, t, _) => ColoredBox(
        color: Color.lerp(Colors.black, p.surface, t)!,
        child: Center(
          child: _Letter(ink: Color.lerp(const Color(0xFFF4F1EA), p.ink, t)),
        ),
      ),
    );
  }
}

class _Letter extends StatelessWidget {
  const _Letter({this.ink});

  /// The A in another colour than its own cream, on a light ground.
  final Color? ink;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/brand/launch-a.png',
      key: const ValueKey('launch-a'),
      width: kLaunchSquare,
      height: kLaunchSquare,
      gaplessPlayback: true,
      color: ink,
      filterQuality: FilterQuality.medium,
    );
  }
}

/// Marks where the opening's A comes to rest: the welcome's own mark, the
/// A on its square. The opening flies its A there and hands over to it, so
/// the launch and the welcome are one motion.
class LaunchLanding extends StatefulWidget {
  const LaunchLanding({super.key, required this.child, this.wheel = false});

  final Widget child;

  /// Whether this marks the wheel's square (not turning) rather than the A.
  final bool wheel;

  /// The landings on screen now, if any.
  static BuildContext? _current;
  static BuildContext? _wheel;

  /// How far the welcome's wheel has turned, in radians: the opening's ring
  /// turns with it as it lands, so every card lands on its own arc.
  static double wheelTurn = 0;

  @override
  State<LaunchLanding> createState() => _LaunchLandingState();
}

class _LaunchLandingState extends State<LaunchLanding> {
  @override
  void initState() {
    super.initState();
    if (widget.wheel) {
      LaunchLanding._wheel = context;
    } else {
      LaunchLanding._current = context;
    }
  }

  @override
  void dispose() {
    if (LaunchLanding._current == context) LaunchLanding._current = null;
    if (LaunchLanding._wheel == context) LaunchLanding._wheel = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// On a first open, the A comes alive and opens into [child], the welcome;
/// once per run, and never for whoever asked for less motion, who gets the
/// welcome at once.
class LaunchIntro extends StatefulWidget {
  const LaunchIntro({super.key, required this.child});

  final Widget child;

  /// How long the whole opening takes.
  static const Duration length = Duration(milliseconds: 2400);

  /// Whether it has played in this run: going back to the welcome later
  /// (after signing out) does not play it again.
  static bool played = false;

  /// How much of the welcome's own wheel shows, 0 to 1: none while the
  /// opening's ring stands in for it, coming up under that ring as it hands
  /// over, so there is only ever one ring on the screen.
  static final ValueNotifier<double> wheelShown = ValueNotifier(1);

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
  static const double _welcomeFrom = 0.29;

  bool _welcome = false;

  /// The welcome keeps its state as the opening leaves it: laid under the
  /// opening and then standing alone are two places in the tree, and
  /// without this the welcome was built afresh the moment the opening
  /// ended — its own first beats played twice, a visible jump.
  final GlobalKey _welcomeKey = GlobalKey(debugLabel: 'launch-welcome');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_plays != null) return;
    _plays = !LaunchIntro.played && !MediaQuery.disableAnimationsOf(context);
    LaunchIntro.played = true;
    if (_plays!) {
      LaunchIntro.wheelShown.value = 0;
      _c.addListener(_tick);
      _c.forward();
    } else {
      _welcome = true;
    }
  }

  /// Where the welcome's mark stands, from the middle of the opening, how
  /// large its A is against the opening's, and how large the welcome's
  /// wheel is drawn against the band it is drawn on: measured on every frame
  /// once the welcome is laid under the opening, in the opening's own
  /// points, after every transform (the stage fits its band to the width of
  /// the screen; the safe area can arrive a frame or two late on a phone).
  Offset _shift = Offset.zero;
  double _land = 1;
  double _wheelScale = 1;
  bool _found = false;

  static (Offset, double)? _measure(BuildContext? c, RenderBox self) {
    final RenderObject? box = c?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    final Offset a = box.localToGlobal(Offset.zero, ancestor: self);
    final Offset b = box.localToGlobal(
      Offset(box.size.width, 0),
      ancestor: self,
    );
    final Offset mid = box.localToGlobal(
      box.size.center(Offset.zero),
      ancestor: self,
    );
    return (mid, (b - a).distance);
  }

  void _findLanding() {
    final RenderObject? self = context.findRenderObject();
    if (self is! RenderBox || !self.hasSize) return;
    final mark = _measure(LaunchLanding._current, self);
    if (mark == null) return;
    final wheel = _measure(LaunchLanding._wheel, self);
    final Offset shift = (wheel?.$1 ?? mark.$1) - self.size.center(Offset.zero);
    // The two pictures draw their A at the same share of their square
    // (assets/brand/launch-a.png, mark-light.png), so the A lands at the
    // mark's drawn width over the opening's.
    final double land = mark.$2 / kLaunchSquare;
    final double wheelScale = wheel == null
        ? land * kLaunchSquare / 82
        : wheel.$2 / (2 * (kWheelRadius + 4));
    if (_found &&
        (shift - _shift).distance < 0.01 &&
        (land - _land).abs() < 1e-4 &&
        (wheelScale - _wheelScale).abs() < 1e-4) {
      return;
    }
    setState(() {
      _found = true;
      _shift = shift;
      _land = land;
      _wheelScale = wheelScale;
    });
  }

  void _tick() {
    if (!_welcome && _c.value >= _welcomeFrom) {
      setState(() => _welcome = true);
    }
    if (_welcome) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _plays == true) _findLanding();
      });
    }
    LaunchIntro.wheelShown.value = _found
        ? LaunchFrame.handOver(_c.value)
        : (_c.isCompleted ? 1 : 0);
    if (_c.isCompleted) {
      LaunchIntro.wheelShown.value = 1;
      setState(() => _plays = false);
    }
  }

  @override
  void dispose() {
    LaunchIntro.wheelShown.value = 1;
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget welcome = KeyedSubtree(key: _welcomeKey, child: widget.child);
    if (_plays != true) return welcome;
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Colors.black),
        if (_welcome)
          AnimatedBuilder(
            animation: _c,
            child: welcome,
            builder: (context, child) =>
                LaunchReveal(t: _c.value, child: child!),
          ),
        // A tap anywhere skips straight to the welcome.
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _c.value = 1,
        ),
        IgnorePointer(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) => LaunchFrame(
              t: _c.value,
              lands: _found,
              shift: _shift,
              land: _land,
              wheelScale: _wheelScale,
              wheelTurn: LaunchLanding.wheelTurn,
            ),
          ),
        ),
      ],
    );
  }
}

/// One frame of the opening, [t] of the way through it, 0 to 1: drawn on
/// its own so a camera can take any frame of it (tool/launch_shots.dart).
class LaunchFrame extends StatelessWidget {
  const LaunchFrame({
    super.key,
    required this.t,
    this.ground = false,
    this.lands = false,
    this.shift = Offset.zero,
    this.land = 1,
    this.wheelScale = 1,
    this.wheelTurn = 0,
    this.solid = 1,
    this.paper,
    this.ink,
  });

  final double t;

  /// How much of the black behind the A's own holes is there, which keeps
  /// the fan out of them: at 0 what passes under the A shows through it.
  final double solid;

  /// By day: the light ground it stands on and the ink its A is cut in,
  /// black and white the other way round. Without them, the night's.
  final Color? paper, ink;

  /// Where the A comes to rest, from the middle, and at what size: the
  /// welcome's mark. Without one it goes up and away into the light.
  final bool lands;
  final Offset shift;
  final double land;

  /// The welcome's wheel: its scale against the band it is drawn on, and
  /// how far it has turned. The ring lands on it exactly.
  final double wheelScale;
  final double wheelTurn;

  /// Whether to lay black under it: the camera wants the frame whole.
  final bool ground;

  // The timeline, in milliseconds of [LaunchIntro.length]: the A held as
  // the phone drew it, the fan opening, a breath, then one long calm glide
  // of the A to the welcome's mark while the fan swings round into the
  // wheel, and last the hand-over.
  static const double _ms = 2400;
  static const double _fanFrom = 100, _fanTo = 700;
  static const double _moveFrom = 800, _moveTo = 1760;
  static const double _arcFrom = 1640, _arcTo = 2000;
  static const double _goneFrom = 1720, _goneTo = 2300;
  static const double _handFrom = 2000;

  /// How far the welcome's own wheel has come up under the ring, [t] of
  /// the way through the opening.
  ///
  /// A swap, never a cross-fade: the ring and the wheel are the same
  /// pixels, so both at once would add their glow and the ring would flare
  /// for a moment. At [_handFrom] the wheel is all there and the ring gone.
  static double handOver(double t) => t * _ms >= _handFrom ? 1 : 0;

  /// The glide: quick to leave, long to settle, never past the mark.
  static const Curve glide = Cubic(0.2, 0, 0, 1);

  static double _span(double t, double from, double to) =>
      ((t * _ms - from) / (to - from)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final double ring = glide.transform(_span(t, _moveFrom, _moveTo));
    final double breath = Curves.easeInOut.transform(
      _span(t, _fanTo - 100, _moveFrom),
    );
    final double away = lands
        ? 0
        : Curves.easeIn.transform(_span(t, _moveFrom + 200, _moveTo));
    final double move = lands ? ring : 0;
    final double handOver = lands ? _span(t, 2200, 2400) : 0;
    final double grown = 1 + 0.03 * breath * (1 - move) + 0.35 * away;
    final double scale = grown + (land - 1) * move;
    final double letter = (1 - away) * (1 - handOver);
    // Landed, the ring is the welcome's wheel and stays till the end, the
    // wheel itself come up under it; without a wheel to land on, it fades.
    final double cardsGone = lands
        ? LaunchFrame.handOver(t)
        : Curves.easeInOut.transform(_span(t, _goneFrom, _goneTo));
    return Stack(
      fit: StackFit.expand,
      children: [
        if (ground) ColoredBox(color: paper ?? Colors.black),
        Transform.translate(
          offset: shift * move,
          child: Opacity(
            opacity: 1 - cardsGone,
            child: CustomPaint(
              painter: _FanPainter(
                t: t * _ms,
                scale: lands ? wheelScale : 1,
                turn: lands ? wheelTurn : 0,
                arc: lands
                    ? Curves.easeInOut.transform(_span(t, _arcFrom, _arcTo))
                    : 0,
              ),
              size: Size.infinite,
            ),
          ),
        ),
        if (letter > 0)
          Center(
            child: Transform.translate(
              offset: shift * move,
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
                        opacity: letter * solid,
                        child: Image.asset(
                          'assets/brand/launch-hull.png',
                          width: kLaunchSquare,
                          height: kLaunchSquare,
                          gaplessPlayback: true,
                          color: paper,
                        ),
                      ),
                      _Letter(ink: ink),
                    ],
                  ),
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
  _FanPainter({required this.t, this.scale = 1, this.turn = 0, this.arc = 0});

  /// Milliseconds into the opening.
  final double t;

  /// The welcome's wheel the ring lands on: its scale and its turn; and how
  /// far the landed cards have become its arcs, 0 to 1.
  final double scale, turn, arc;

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

    for (final (double off, int i) in order) {
      // Each card opens on its own beat, round the wheel from yellow.
      final double from = LaunchFrame._fanFrom + i * 12;
      final double open = Curves.easeOutCubic.transform(
        ((t - from) / 360).clamp(0.0, 1.0),
      );
      if (open <= 0) continue;
      // Into the wheel, the ring blooming open and turning on as one, so
      // no card ever crosses another: the last of the fan, with furthest
      // to go, a beat first.
      final double ring = LaunchFrame.glide.transform(
        ((t - LaunchFrame._moveFrom - (n - 1 - i) * 5) /
                (LaunchFrame._moveTo - LaunchFrame._moveFrom))
            .clamp(0.0, 1.0),
      );
      final double side = (i / (n - 1)) * 2 - 1;
      final double angle = side * spread * open;
      final Offset fanAt =
          pivot + Offset(math.sin(angle), -math.cos(angle)) * reach;

      // The ring: on the welcome's wheel, each card on its own segment.
      final double a = -math.pi / 2 + (i + 0.5) / n * 2 * math.pi + turn;
      final double radius = kWheelRadius * scale;
      final Offset ringAt = mid + Offset(math.cos(a), math.sin(a)) * radius;
      // Round the middle, never across it: the radius and the bearing
      // move, every bearing turning the same way.
      final Offset fromMid = fanAt - mid, toMid = ringAt - mid;
      final double r0 = fromMid.distance, r1 = toMid.distance;
      final double b0 = math.atan2(fromMid.dy, fromMid.dx);
      double b1 = math.atan2(toMid.dy, toMid.dx);
      while (b1 < b0) {
        b1 += 2 * math.pi;
      }
      while (b1 - b0 >= 2 * math.pi) {
        b1 -= 2 * math.pi;
      }
      final double r = r0 + (r1 - r0) * ring;
      final double b = b0 + (b1 - b0) * ring;
      final Offset at = mid + Offset(math.cos(b), math.sin(b)) * r;
      final double cardTurn = angle + (b1 + math.pi / 2 - angle) * ring;
      // From a card to the wheel's segment: long along the ring, thin.
      final double w = cw + (28 * scale - cw) * ring;
      final double h = ch + (7 * scale - ch) * ring;

      final Color colour = kMixSubjects[i].color;
      // Landed, the card becomes the wheel's arc: the same paint the
      // welcome's wheel is drawn with, at its size and turn.
      if (arc > 0) {
        canvas.save();
        canvas.translate(mid.dx, mid.dy);
        canvas.scale(scale);
        const double each = 2 * math.pi / n;
        paintWheelArc(
          canvas,
          Rect.fromCircle(center: Offset.zero, radius: kWheelRadius),
          -math.pi / 2 + i * each + kWheelGap / 2 + turn,
          each - kWheelGap,
          colour,
          arc,
        );
        canvas.restore();
        if (arc >= 1) continue;
      }
      final double fade = 1 - arc;
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(cardTurn);
      final RRect card = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: w, height: h),
        Radius.circular(math.min(w, h) * 0.5 * ring + cw * 0.2 * (1 - ring)),
      );
      // Fading in as it leaves the A, so none pops out of nothing.
      final double alpha = (open * 2.2).clamp(0.0, 1.0) * fade;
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
  bool shouldRepaint(_FanPainter old) =>
      old.t != t || old.scale != scale || old.turn != turn || old.arc != arc;
}

/// The welcome coming up under the opening, [t] of the way through it: once
/// the A has all but landed, top to bottom, the name first, then the words,
/// then the button, each a breath after the one above, rising a little.
class LaunchReveal extends StatelessWidget {
  const LaunchReveal({super.key, required this.t, required this.child});

  final double t;
  final Widget child;

  static const double _from = 1380, _to = 2300;

  @override
  Widget build(BuildContext context) {
    final double r = ((t * LaunchFrame._ms - _from) / (_to - _from)).clamp(
      0.0,
      1.0,
    );
    if (r <= 0) return Opacity(opacity: 0, child: child);
    if (r >= 1) return child;
    // Each height on the screen comes up over 0.6 of the reveal, the foot
    // of the screen 0.4 behind the top: about 110 ms between the name, the
    // words and the button.
    double at(double f) =>
        Curves.easeOut.transform(((r - 0.4 * f) / 0.6).clamp(0.0, 1.0));
    const int k = 9;
    final List<double> stops = [for (int j = 0; j < k; j++) j / (k - 1)];
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [for (final f in stops) Colors.white.withValues(alpha: at(f))],
        stops: stops,
      ).createShader(rect),
      child: Transform.translate(
        offset: Offset(0, 6 * (1 - Curves.easeOut.transform(r))),
        child: child,
      ),
    );
  }
}
