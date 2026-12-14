/// The four games' own art: each game's emblem, drawn rather than picked
/// from an icon set (a stopwatch for Sixty seconds, two bars for Which is
/// bigger?, a target in brackets for Bet a range, a stepped timeline for In
/// order); the 3-2-1 before a round; the flash and shake of an answer; and
/// the confetti of a round well played. Nothing here moves for a reader who
/// asked for less motion.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme.dart';
import 'challenge_marks.dart';
import 'game_feel.dart';

/// Whether [mark] has an emblem of its own.
bool hasEmblem(ChallengeMark mark) =>
    mark == ChallengeMark.sixty ||
    mark == ChallengeMark.bigger ||
    mark == ChallengeMark.range ||
    mark == ChallengeMark.order;

/// A game's emblem, [size] square, set on its own colour [vivid]. [t], from
/// 0 to 1, is where its little loop stands: the hand round the dial, the
/// bars rising, the brackets closing, the steps lighting one by one.
class GameEmblem extends StatelessWidget {
  const GameEmblem({
    super.key,
    required this.mark,
    required this.vivid,
    required this.size,
    this.t = 0.3,
  });

  final ChallengeMark mark;
  final Color vivid;
  final double size;
  final double t;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: ChallengeMarkPainter(mark, colour: vivid, time: t),
      ),
    ),
  );
}

/// The emblem, its loop running for as long as it is shown; still for a
/// reader who asked for less motion. [bob] floats it gently up and down.
class LiveGameEmblem extends StatefulWidget {
  const LiveGameEmblem({
    super.key,
    required this.mark,
    required this.vivid,
    required this.size,
    this.bob = true,
    this.period = const Duration(milliseconds: 4200),
  });

  final ChallengeMark mark;
  final Color vivid;
  final double size;
  final bool bob;
  final Duration period;

  @override
  State<LiveGameEmblem> createState() => _LiveGameEmblemState();
}

class _LiveGameEmblemState extends State<LiveGameEmblem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool calm = MediaQuery.disableAnimationsOf(context);
    if (calm) {
      _loop.stop();
      _loop.value = 0.3;
    } else if (!_loop.isAnimating) {
      _loop.repeat();
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _loop,
    builder: (context, _) {
      final double t = _loop.value;
      final double lift = widget.bob
          ? math.sin(t * 2 * math.pi) * widget.size * 0.025
          : 0;
      return Transform.translate(
        offset: Offset(0, lift),
        child: GameEmblem(
          mark: widget.mark,
          vivid: widget.vivid,
          size: widget.size,
          t: t,
        ),
      );
    },
  );
}


// ── 3-2-1 ────────────────────────────────────────────────────────────────

/// Three, two, one, each numeral landing large and fading, then [onDone].
/// With motion reduced, [onDone] at once.
class GameCountdown extends StatefulWidget {
  const GameCountdown({
    super.key,
    required this.colour,
    required this.ink,
    required this.onDone,
  });

  final Color colour;
  final Color ink;
  final VoidCallback onDone;

  static const Duration beat = Duration(milliseconds: 650);

  @override
  State<GameCountdown> createState() => _GameCountdownState();
}

class _GameCountdownState extends State<GameCountdown>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: GameCountdown.beat * 3,
  );
  int _shown = 3;

  @override
  void initState() {
    super.initState();
    _c.addListener(() {
      final int now = 3 - (_c.value * 3).floor().clamp(0, 2);
      if (now != _shown) {
        _shown = now;
        GameFeel.tick();
      }
    });
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onDone();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        widget.onDone();
      } else {
        GameFeel.tick();
        _c.forward();
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, _) {
      final double v = _c.value * 3;
      final int i = v.floor().clamp(0, 2);
      final double f = (v - i).clamp(0.0, 1.0);
      final double scale =
          1.5 - 0.5 * Curves.easeOutBack.transform(math.min(1, f * 2.2));
      final double opacity = f < 0.75 ? 1 : (1 - (f - 0.75) / 0.25);
      return ColoredBox(
        color: widget.colour,
        child: Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              // A ring filling with each beat.
              SizedBox.square(
                dimension: 220,
                child: CircularProgressIndicator(
                  value: f,
                  strokeWidth: 10,
                  strokeCap: StrokeCap.round,
                  color: widget.ink.withValues(alpha: 0.9),
                  backgroundColor: widget.ink.withValues(alpha: 0.14),
                ),
              ),
              Opacity(
                opacity: opacity.clamp(0.0, 1.0),
                child: Transform.scale(
                  scale: scale,
                  child: Text(
                    '${3 - i}',
                    key: ValueKey('countdown-${3 - i}'),
                    textScaler: TextScaler.noScaling,
                    style: AppText.display(
                      size: 132,
                      weight: FontWeight.w800,
                      height: 1,
                      spacing: -4,
                      color: widget.ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

// ── The answer felt ──────────────────────────────────────────────────────

/// The round, flashing green or red at its edges as each answer is told,
/// bouncing a little when it is right and shaking when it is wrong.
class GameAnswerFeedback extends StatefulWidget {
  const GameAnswerFeedback({
    super.key,
    required this.right,
    required this.wrong,
    required this.child,
  });

  final Color right;
  final Color wrong;
  final Widget child;

  @override
  State<GameAnswerFeedback> createState() => _GameAnswerFeedbackState();
}

class _GameAnswerFeedbackState extends State<GameAnswerFeedback>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  bool _right = true;
  int _seen = 0;

  @override
  void initState() {
    super.initState();
    _seen = GameFeel.told.value.n;
    GameFeel.told.addListener(_told);
  }

  void _told() {
    final ({int n, bool right}) v = GameFeel.told.value;
    if (v.n == _seen || !mounted) return;
    _seen = v.n;
    if (MediaQuery.disableAnimationsOf(context)) return;
    setState(() => _right = v.right);
    _c.forward(from: 0);
  }

  @override
  void dispose() {
    GameFeel.told.removeListener(_told);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (context, child) {
      final double v = _c.value;
      final bool on = _c.isAnimating || (v > 0 && v < 1);
      final double fade = on ? (1 - v) : 0;
      // No shake, no bounce: only a faint wash at the screen's edges.
      const double dx = 0;
      const double scale = 1;
      final Color tint = _right ? widget.right : widget.wrong;
      return Stack(
        fit: StackFit.expand,
        children: [
          Transform.translate(
            offset: Offset(dx, 0),
            child: Transform.scale(scale: scale, child: child),
          ),
          if (fade > 0)
            IgnorePointer(
              child: DecoratedBox(
                key: const ValueKey('game-flash'),
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: 1.1,
                    colors: [
                      tint.withValues(alpha: 0),
                      tint.withValues(alpha: 0.05 * fade),
                      tint.withValues(alpha: 0.16 * fade),
                    ],
                    stops: const [0.3, 0.75, 1],
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

// ── Confetti ─────────────────────────────────────────────────────────────

/// A burst of confetti from the top of the screen, once, falling and
/// turning as it goes; nothing for a reader who asked for less motion.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({
    super.key,
    required this.colours,
    this.count = 90,
    this.seed = 7,
  });

  final List<Color> colours;
  final int count;
  final int seed;

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _Bit {
  _Bit(math.Random r, this.colour)
    : x = 0.5 + (r.nextDouble() - 0.5) * 0.3,
      vx = (r.nextDouble() - 0.5) * 1.5,
      vy = -0.55 - r.nextDouble() * 0.75,
      spin = (r.nextDouble() - 0.5) * 18,
      w = 6 + r.nextDouble() * 7,
      h = 4 + r.nextDouble() * 5,
      round = r.nextDouble() < 0.3,
      wobble = r.nextDouble() * math.pi * 2,
      delay = r.nextDouble() * 0.12;

  final double x, vx, vy, spin, w, h, wobble, delay;
  final bool round;
  final Color colour;
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  late final List<_Bit> _bits = () {
    final math.Random r = math.Random(widget.seed);
    return [
      for (int i = 0; i < widget.count; i++)
        _Bit(r, widget.colours[i % widget.colours.length]),
    ];
  }();
  bool _calm = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _calm = MediaQuery.disableAnimationsOf(context);
    if (!_calm && !_c.isAnimating && _c.value == 0) _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_calm) return const SizedBox.shrink();
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          key: const ValueKey('game-confetti'),
          size: Size.infinite,
          painter: _ConfettiPainter(_bits, _c),
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.bits, this.time) : super(repaint: time);

  final List<_Bit> bits;
  final Animation<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    final double t = time.value;
    if (t <= 0 || t >= 1) return;
    const double g = 1.6;
    for (final _Bit b in bits) {
      final double s = (t - b.delay).clamp(0.0, 1.0) * 2.6;
      if (s <= 0) continue;
      final double x =
          (b.x + b.vx * s * 0.35 + math.sin(b.wobble + s * 4) * 0.02) *
          size.width;
      final double y = size.height * (0.25 + b.vy * s * 0.6 + g * 0.22 * s * s);
      final double fade = t > 0.8 ? (1 - t) / 0.2 : 1;
      final Paint p = Paint()
        ..color = b.colour.withValues(alpha: fade.clamp(0.0, 1.0));
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(b.spin * s * 0.3);
      // A flat piece turning in the air: its height breathing.
      final double hh = b.h * (0.35 + 0.65 * math.cos(b.wobble + s * 9).abs());
      if (b.round) {
        canvas.drawCircle(Offset.zero, b.h * 0.6, p);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: b.w, height: hh),
            const Radius.circular(1.5),
          ),
          p,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => false;
}

// ── The big button ───────────────────────────────────────────────────────

/// One big, thick button raised on a solid ledge of its own colour, pressed
/// down onto it under the finger: the way into a round.
class GameBigButton extends StatefulWidget {
  const GameBigButton({
    super.key,
    required this.label,
    required this.colour,
    required this.ink,
    required this.onTap,
    this.icon,
  });

  final String label;
  final Color colour;
  final Color ink;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  State<GameBigButton> createState() => _GameBigButtonState();
}

class _GameBigButtonState extends State<GameBigButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final bool calm = MediaQuery.disableAnimationsOf(context);
    final Color ledge = Color.alphaBlend(
      widget.colour.computeLuminance() > 0.4
          ? const Color(0x52000000)
          : const Color(0x33FFFFFF),
      widget.colour,
    );
    return Semantics(
      button: true,
      label: widget.label,
      excludeSemantics: true,
      onTap: widget.onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: () {
          GameFeel.commit();
          widget.onTap();
        },
        child: SizedBox(
          height: 70,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 64,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: ledge,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
              AnimatedPositioned(
                duration: calm
                    ? Duration.zero
                    : const Duration(milliseconds: 70),
                left: 0,
                right: 0,
                top: _down ? 5 : 0,
                height: 64,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: widget.colour,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.label.toUpperCase(),
                          textScaler: MediaQuery.textScalerOf(context)
                              .clamp(maxScaleFactor: 1.3),
                          style: AppText.body(
                            size: 18,
                            weight: FontWeight.w800,
                            spacing: 1.2,
                            height: 1,
                            color: widget.ink,
                          ),
                        ),
                        if (widget.icon != null) ...[
                          const SizedBox(width: 8),
                          Icon(widget.icon, size: 22, color: widget.ink),
                        ],
                      ],
                    ),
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

// ── Posters ──────────────────────────────────────────────────────────────

/// The colours a game's poster is painted in: its own [vivid] colour, a
/// [pale] of it, the [ground] it sits on and the [ink] that stands off it.
@immutable
class PosterColours {
  const PosterColours({
    required this.vivid,
    required this.pale,
    required this.ground,
    required this.ink,
  });

  final Color vivid;
  final Color pale;
  final Color ground;
  final Color ink;
}

/// Whether [mark] has a poster of its own (the rest fall back to its mark).
bool hasPoster(ChallengeMark mark) =>
    hasEmblem(mark) || mark == ChallengeMark.crossword;

/// A game's tile art: a small filled illustration rather than a line icon —
/// a stopwatch whose sweep fills its face, two discs of different sizes, a
/// bracket closing on a scale, cards climbing a timeline, a crossword whose
/// word fills in. [t], 0 to 1, is how far its little entrance has played; at
/// 1 it rests whole. [breath], 0 to 1, is a slow idle phase on top of it.
class ChallengePosterPainter extends CustomPainter {
  ChallengePosterPainter(
    this.mark, {
    required this.colours,
    this.t = 1,
    this.breath = 0,
  });

  final ChallengeMark mark;
  final PosterColours colours;
  final double t;
  final double breath;

  static double _ease(double x) => Curves.easeOutCubic.transform(x.clamp(0, 1));

  /// [t] mapped onto the part of the entrance from [a] to [b].
  double _part(double a, double b) => _ease((t - a) / (b - a));

  @override
  void paint(Canvas canvas, Size size) {
    switch (mark) {
      case ChallengeMark.sixty:
        _sixty(canvas, size);
      case ChallengeMark.bigger:
        _bigger(canvas, size);
      case ChallengeMark.range:
        _range(canvas, size);
      case ChallengeMark.order:
        _order(canvas, size);
      case ChallengeMark.crossword:
        _crossword(canvas, size);
      default:
        final double s = math.min(size.width, size.height);
        canvas.save();
        canvas.translate((size.width - s) / 2, (size.height - s) / 2);
        ChallengeMarkPainter(
          mark,
          colour: colours.vivid,
          time: t,
        ).paint(canvas, Size.square(s));
        canvas.restore();
    }
  }

  Paint _fill(Color c) => Paint()
    ..color = c
    ..isAntiAlias = true;

  /// A soft pool of light under the art.
  void _glow(Canvas canvas, Offset c, double r) {
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            colours.vivid.withValues(alpha: 0.38),
            colours.vivid.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
  }

  void _sixty(Canvas canvas, Size size) {
    final double r = math.min(size.width, size.height) * 0.40;
    final Offset c = Offset(size.width / 2, size.height / 2 + r * 0.1);
    _glow(canvas, c, r * 1.7);
    // The crown and the two buttons.
    final Paint body = _fill(colours.vivid);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: c.translate(0, -r * 1.12),
          width: r * 0.34,
          height: r * 0.24,
        ),
        Radius.circular(r * 0.06),
      ),
      body,
    );
    for (final double side in [-1, 1]) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(side * math.pi / 4);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(0, -r * 1.02),
            width: r * 0.2,
            height: r * 0.2,
          ),
          Radius.circular(r * 0.05),
        ),
        body,
      );
      canvas.restore();
    }
    // The case and its face.
    canvas.drawCircle(c, r, body);
    canvas.drawCircle(c, r * 0.82, _fill(colours.pale));
    // The sweep of the seconds gone.
    final double sweep = (0.08 + 0.74 * _part(0, 1)) * 2 * math.pi +
        math.sin(breath * 2 * math.pi) * 0.05 * math.pi;
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r * 0.82),
      -math.pi / 2,
      sweep,
      true,
      _fill(colours.vivid.withValues(alpha: 0.55)),
    );
    // The ticks.
    final Paint tick = Paint()
      ..color = colours.ground.withValues(alpha: 0.55)
      ..strokeWidth = math.max(1, r * 0.05)
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 12; i++) {
      final double a = i / 12 * 2 * math.pi;
      final double inner = i % 3 == 0 ? 0.6 : 0.68;
      canvas.drawLine(
        c + Offset(math.sin(a), -math.cos(a)) * r * inner,
        c + Offset(math.sin(a), -math.cos(a)) * r * 0.75,
        tick,
      );
    }
    // The hand, at the sweep's edge.
    final double a = sweep;
    canvas.drawLine(
      c,
      c + Offset(math.sin(a), -math.cos(a)) * r * 0.7,
      Paint()
        ..color = colours.ground
        ..strokeWidth = math.max(1.5, r * 0.08)
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(c, r * 0.1, _fill(colours.ground));
  }

  void _bigger(Canvas canvas, Size size) {
    final double h = size.height;
    final double base = h * 0.88;
    final double grow = _part(0, 0.8);
    final double big = h * 0.40 * (0.55 + 0.45 * grow) *
        (1 + 0.025 * math.sin(breath * 2 * math.pi));
    final double small = h * 0.21 * (0.7 + 0.3 * _part(0.2, 1));
    final Offset bc = Offset(size.width * 0.62, base - big);
    final Offset sc = Offset(size.width * 0.2, base - small);
    _glow(canvas, bc, big * 1.6);
    // Their shadows on the ground line.
    final Paint shade = _fill(colours.ground.withValues(alpha: 0.18));
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(bc.dx, base),
        width: big * 1.7,
        height: big * 0.18,
      ),
      shade,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(sc.dx, base),
        width: small * 1.7,
        height: small * 0.18,
      ),
      shade,
    );
    canvas.drawCircle(sc, small, _fill(colours.pale));
    canvas.drawCircle(
      bc,
      big,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.4, -0.5),
          colors: [
            Color.lerp(colours.vivid, Colors.white, 0.35)!,
            colours.vivid,
          ],
        ).createShader(Rect.fromCircle(center: bc, radius: big)),
    );
    // The question between them: a chevron opening to the bigger.
    final double m = (sc.dx + small + bc.dx - big) / 2;
    final double cy = base - small;
    final double k = h * 0.06;
    canvas.drawPath(
      Path()
        ..moveTo(m - k * 0.6, cy - k)
        ..lineTo(m + k * 0.6, cy)
        ..lineTo(m - k * 0.6, cy + k),
      Paint()
        ..color = colours.ink.withValues(alpha: 0.7 * _part(0.4, 1))
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.5, h * 0.035)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _range(Canvas canvas, Size size) {
    final double w = size.width, h = size.height;
    final double y = h * 0.66;
    final double left = w * 0.06, right = w * 0.94;
    // The scale.
    final Paint rule = Paint()
      ..color = colours.ink.withValues(alpha: 0.28)
      ..strokeWidth = math.max(1, h * 0.022)
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(left, y), Offset(right, y), rule);
    for (int i = 0; i <= 10; i++) {
      final double x = left + (right - left) * i / 10;
      canvas.drawLine(
        Offset(x, y),
        Offset(x, y + (i % 5 == 0 ? h * 0.12 : h * 0.06)),
        rule,
      );
    }
    // The bet: a band between two brackets, opening from the middle.
    final double open = _part(0, 0.7);
    final double mid = w * 0.55 + math.sin(breath * 2 * math.pi) * w * 0.015;
    final double half = w * (0.06 + 0.16 * open);
    final Rect band = Rect.fromLTRB(mid - half, y - h * 0.3, mid + half, y);
    _glow(canvas, band.center, w * 0.32);
    canvas.drawRRect(
      RRect.fromRectAndRadius(band, Radius.circular(h * 0.05)),
      _fill(colours.vivid.withValues(alpha: 0.42)),
    );
    final Paint bracket = Paint()
      ..color = colours.vivid
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2, h * 0.055)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final double lip = w * 0.04;
    for (final double side in [-1, 1]) {
      final double x = mid + side * half;
      canvas.drawPath(
        Path()
          ..moveTo(x - side * lip, band.top)
          ..lineTo(x, band.top)
          ..lineTo(x, y + h * 0.04)
          ..lineTo(x - side * lip, y + h * 0.04),
        bracket,
      );
    }
    // The answer, dropping into the bet.
    final double drop = _part(0.45, 1);
    final Offset pin = Offset(
      mid + half * 0.3,
      y - h * 0.15 - (1 - drop) * h * 0.4,
    );
    canvas.drawCircle(
      pin,
      h * 0.075,
      _fill(colours.pale.withValues(alpha: drop.clamp(0, 1))),
    );
  }

  void _order(Canvas canvas, Size size) {
    final double w = size.width, h = size.height;
    final double y = h * 0.9;
    final Paint rule = Paint()
      ..color = colours.ink.withValues(alpha: 0.28)
      ..strokeWidth = math.max(1, h * 0.022)
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.04, y), Offset(w * 0.96, y), rule);
    const int n = 4;
    final double cw = w * 0.17, gap = (w * 0.92 - n * cw) / (n - 1);
    _glow(canvas, Offset(w * 0.7, h * 0.45), w * 0.4);
    for (int i = 0; i < n; i++) {
      final double rise = _part(i * 0.15, 0.4 + i * 0.15);
      final double x = w * 0.04 + i * (cw + gap);
      final double ch = h * (0.3 + 0.15 * i) * (0.4 + 0.6 * rise);
      final double bob = math.sin((breath + i * 0.25) * 2 * math.pi) * h * 0.012;
      final Rect card = Rect.fromLTWH(x, y - h * 0.06 - ch + bob, cw, ch);
      final Color c = Color.lerp(colours.pale, colours.vivid, i / (n - 1))!;
      canvas.drawRRect(
        RRect.fromRectAndRadius(card, Radius.circular(cw * 0.2)),
        _fill(c),
      );
      // A line of type on each card.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x + cw * 0.2, card.top + cw * 0.25, cw * 0.6, cw * 0.12),
          Radius.circular(cw * 0.06),
        ),
        _fill(colours.ground.withValues(alpha: 0.35)),
      );
      canvas.drawCircle(
        Offset(x + cw / 2, y),
        h * 0.035,
        _fill(i == n - 1 ? colours.vivid : colours.ink.withValues(alpha: 0.4)),
      );
    }
  }

  void _crossword(Canvas canvas, Size size) {
    const int n = 5;
    final double s = math.min(size.width, size.height) * 0.94;
    final double cell = s / n;
    final Offset o = Offset((size.width - s) / 2, (size.height - s) / 2);
    _glow(canvas, size.center(Offset.zero), s * 0.7);
    const Set<int> black = {3, 6, 13, 18, 21};
    // The word that fills in: across the third row, then down the fifth
    // column.
    const List<int> word = [10, 11, 12, 14, 4, 9];
    final double gapPx = math.max(1.5, cell * 0.1);
    for (int i = 0; i < n * n; i++) {
      final Rect r = Rect.fromLTWH(
        o.dx + (i % n) * cell + gapPx / 2,
        o.dy + (i ~/ n) * cell + gapPx / 2,
        cell - gapPx,
        cell - gapPx,
      );
      final RRect rr = RRect.fromRectAndRadius(r, Radius.circular(cell * 0.2));
      if (black.contains(i)) {
        canvas.drawRRect(rr, _fill(colours.ink.withValues(alpha: 0.10)));
        continue;
      }
      final int at = word.indexOf(i);
      final double lit = at < 0 ? 0 : _part(at * 0.1, 0.35 + at * 0.1);
      canvas.drawRRect(
        rr,
        _fill(Color.lerp(colours.pale, colours.vivid, lit)!),
      );
      if (lit > 0.5) {
        // A letter, as a small bar.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: r.center,
              width: cell * 0.32,
              height: cell * 0.12,
            ),
            Radius.circular(cell * 0.06),
          ),
          _fill(colours.ground.withValues(alpha: (lit - 0.5) * 1.2)),
        );
      }
    }
    // The cursor's breath on the next free cell.
    final Rect next = Rect.fromLTWH(
      o.dx + 0 * cell + gapPx / 2,
      o.dy + 2 * cell + gapPx / 2,
      cell - gapPx,
      cell - gapPx,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(next, Radius.circular(cell * 0.2)),
      _fill(Colors.white.withValues(
        alpha: 0.12 + 0.12 * math.sin(breath * 2 * math.pi).abs(),
      )),
    );
  }

  @override
  bool shouldRepaint(ChallengePosterPainter old) =>
      old.t != t ||
      old.breath != breath ||
      old.mark != mark ||
      old.colours.vivid != colours.vivid ||
      old.colours.ground != colours.ground;
}

/// A game's poster, playing its entrance once when it first shows (and
/// again whenever [replay] changes), then breathing for a few slow beats
/// and coming to rest — so a page of tiles settles. Still for a reader who
/// asked for less motion.
class LiveChallengePoster extends StatefulWidget {
  const LiveChallengePoster({
    super.key,
    required this.mark,
    required this.colours,
    this.replay = 0,
  });

  final ChallengeMark mark;
  final PosterColours colours;
  final int replay;

  @override
  State<LiveChallengePoster> createState() => _LiveChallengePosterState();
}

class _LiveChallengePosterState extends State<LiveChallengePoster>
    with SingleTickerProviderStateMixin {
  static const double _entrance = 1.4, _breaths = 3, _beat = 2.6;

  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: Duration(
      milliseconds: ((_entrance + _breaths * _beat) * 1000).round(),
    ),
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock.value = 1;
    } else if (!_started) {
      _started = true;
      _clock.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(LiveChallengePoster old) {
    super.didUpdateWidget(old);
    if (old.replay != widget.replay &&
        !MediaQuery.disableAnimationsOf(context)) {
      _clock.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: AnimatedBuilder(
        animation: _clock,
        builder: (context, _) {
          final double secs =
              _clock.value * (_entrance + _breaths * _beat);
          final double t = (secs / _entrance).clamp(0.0, 1.0);
          final double idle = math.max(0, secs - _entrance) / _beat;
          // Fades out over the last beat, so the rest is the pose at 0.
          final double breath = _clock.value >= 1 ? 0 : idle % 1;
          return CustomPaint(
            painter: ChallengePosterPainter(
              widget.mark,
              colours: widget.colours,
              t: t,
              breath: breath,
            ),
            size: Size.infinite,
          );
        },
      ),
    ),
  );
}
