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
