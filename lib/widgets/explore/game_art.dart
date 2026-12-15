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

/// A game's tile art, drawn like an editorial infographic rather than a
/// toy: flat fills, thin precise strokes, one colour and its quiet tints —
/// a stopwatch whose elapsed sector is shaded, a small and a large disc on
/// a baseline, an interval bracketed on a scale, four bars in ascending
/// order on a timeline, a crossword with one answer filled. [t], 0 to 1, is
/// how far its single short entrance has played; at 1 it rests whole.
class ChallengePosterPainter extends CustomPainter {
  ChallengePosterPainter(this.mark, {required this.colours, this.t = 1});

  final ChallengeMark mark;
  final PosterColours colours;
  final double t;

  static double _ease(double x) =>
      Curves.easeOutCubic.transform(x.clamp(0.0, 1.0));

  double _part(double a, double b) => _ease((t - a) / (b - a));

  /// The colour, quietened a little.
  Color get _v {
    final HSLColor c = HSLColor.fromColor(colours.vivid);
    return c.withSaturation(c.saturation * 0.82).toColor();
  }

  Color _tint(double a) => _v.withValues(alpha: a);
  Color _inkA(double a) => colours.ink.withValues(alpha: a);

  Paint _fill(Color c) => Paint()..color = c;
  Paint _line(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = math.min(size.width, size.height);
    final double w = math.max(1.0, s * 0.022);
    switch (mark) {
      case ChallengeMark.sixty:
        _sixty(canvas, size, w);
      case ChallengeMark.bigger:
        _bigger(canvas, size, w);
      case ChallengeMark.range:
        _range(canvas, size, w);
      case ChallengeMark.order:
        _order(canvas, size, w);
      case ChallengeMark.crossword:
        _crossword(canvas, size, w);
      default:
        canvas.save();
        canvas.translate((size.width - s) / 2, (size.height - s) / 2);
        ChallengeMarkPainter(
          mark,
          colour: _v,
          time: t,
        ).paint(canvas, Size.square(s));
        canvas.restore();
    }
  }

  void _sixty(Canvas canvas, Size size, double w) {
    final double r = math.min(size.width, size.height) * 0.38;
    final Offset c = Offset(size.width / 2, size.height / 2 + r * 0.12);
    // Crown.
    canvas.drawLine(
      c.translate(0, -r),
      c.translate(0, -r * 1.16),
      _line(_v, w * 1.4),
    );
    canvas.drawLine(
      c.translate(-r * 0.16, -r * 1.2),
      c.translate(r * 0.16, -r * 1.2),
      _line(_v, w * 1.6),
    );
    canvas.drawCircle(c, r, _fill(_tint(0.10)));
    final double sweep = (0.05 + 0.7 * _part(0, 1)) * 2 * math.pi;
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      sweep,
      true,
      _fill(_tint(0.32)),
    );
    canvas.drawCircle(c, r, _line(_v, w * 1.3));
    for (int i = 0; i < 12; i++) {
      final double a = i / 12 * 2 * math.pi;
      final Offset d = Offset(math.sin(a), -math.cos(a));
      canvas.drawLine(
        c + d * r * (i % 3 == 0 ? 0.74 : 0.82),
        c + d * r * 0.9,
        _line(_inkA(i % 3 == 0 ? 0.55 : 0.28), w * 0.8),
      );
    }
    final Offset tip = c + Offset(math.sin(sweep), -math.cos(sweep)) * r * 0.86;
    canvas.drawLine(c, tip, _line(colours.ink.withValues(alpha: 0.85), w));
    canvas.drawCircle(c, w * 1.4, _fill(_inkA(0.85)));
  }

  void _bigger(Canvas canvas, Size size, double w) {
    final double h = size.height;
    final double base = h * 0.84;
    final double grow = _part(0, 1);
    final double big = h * 0.34 * (0.85 + 0.15 * grow);
    final double small = h * 0.17;
    final Offset sc = Offset(size.width * 0.24, base - small);
    final Offset bc = Offset(size.width * 0.64, base - big);
    canvas.drawLine(
      Offset(size.width * 0.06, base),
      Offset(size.width * 0.94, base),
      _line(_inkA(0.3), w * 0.8),
    );
    canvas.drawCircle(sc, small, _fill(_tint(0.12)));
    canvas.drawCircle(sc, small, _line(_v, w * 1.1));
    canvas.drawCircle(bc, big, _fill(_tint(0.85)));
    // The measure of each: a hairline diameter.
    canvas.drawLine(
      sc.translate(-small, 0),
      sc.translate(small, 0),
      _line(_inkA(0.35), w * 0.7),
    );
    canvas.drawLine(
      bc.translate(-big, 0),
      bc.translate(big, 0),
      _line(colours.ground.withValues(alpha: 0.45), w * 0.7),
    );
  }

  void _range(Canvas canvas, Size size, double w) {
    final double sw = size.width, h = size.height;
    final double y = h * 0.64;
    final double left = sw * 0.06, right = sw * 0.94;
    canvas.drawLine(
      Offset(left, y),
      Offset(right, y),
      _line(_inkA(0.4), w * 0.8),
    );
    for (int i = 0; i <= 10; i++) {
      final double x = left + (right - left) * i / 10;
      canvas.drawLine(
        Offset(x, y),
        Offset(x, y + (i % 5 == 0 ? h * 0.1 : h * 0.05)),
        _line(_inkA(i % 5 == 0 ? 0.45 : 0.25), w * 0.7),
      );
    }
    final double open = _part(0, 1);
    final double mid = sw * 0.56;
    final double half = sw * (0.1 + 0.12 * open);
    final Rect band = Rect.fromLTRB(mid - half, y - h * 0.26, mid + half, y);
    canvas.drawRect(band, _fill(_tint(0.2)));
    final double lip = sw * 0.035;
    for (final double side in [-1.0, 1.0]) {
      final double x = mid + side * half;
      canvas.drawPath(
        Path()
          ..moveTo(x - side * lip, band.top)
          ..lineTo(x, band.top)
          ..lineTo(x, y + h * 0.06)
          ..lineTo(x - side * lip, y + h * 0.06),
        _line(_v, w * 1.3),
      );
    }
    // The true value: a fine marker inside the interval.
    final double vx = mid + half * 0.35;
    canvas.drawLine(
      Offset(vx, band.top - h * 0.06),
      Offset(vx, y),
      _line(_inkA(0.8 * open), w * 0.9),
    );
    canvas.drawCircle(
      Offset(vx, band.top - h * 0.06),
      w * 1.6,
      _fill(_inkA(0.8 * open)),
    );
  }

  void _order(Canvas canvas, Size size, double w) {
    final double sw = size.width, h = size.height;
    final double y = h * 0.86;
    canvas.drawLine(
      Offset(sw * 0.06, y),
      Offset(sw * 0.94, y),
      _line(_inkA(0.35), w * 0.8),
    );
    const int n = 4;
    final double bw = sw * 0.12;
    final double step = (sw * 0.88 - bw) / (n - 1);
    for (int i = 0; i < n; i++) {
      final double rise = _part(i * 0.12, 0.55 + i * 0.12);
      final double x = sw * 0.06 + i * step;
      final double bh = h * (0.18 + 0.14 * i) * rise;
      canvas.drawRect(
        Rect.fromLTWH(x, y - w * 2 - bh, bw, bh),
        _fill(_tint(0.3 + 0.55 * i / (n - 1))),
      );
      canvas.drawCircle(
        Offset(x + bw / 2, y),
        w * 1.3,
        _fill(i == n - 1 ? _v : _inkA(0.45)),
      );
    }
  }

  void _crossword(Canvas canvas, Size size, double w) {
    const int n = 5;
    final double s = math.min(size.width, size.height) * 0.86;
    final double cell = s / n;
    final Offset o = Offset((size.width - s) / 2, (size.height - s) / 2);
    const Set<int> black = {3, 6, 13, 18, 21};
    const List<int> word = [10, 11, 12, 14, 4, 9];
    canvas.drawRect(o & Size.square(s), _fill(_tint(0.08)));
    for (int i = 0; i < n * n; i++) {
      final Rect r = Rect.fromLTWH(
        o.dx + (i % n) * cell,
        o.dy + (i ~/ n) * cell,
        cell,
        cell,
      );
      if (black.contains(i)) {
        canvas.drawRect(r, _fill(_inkA(0.78)));
        continue;
      }
      final int at = word.indexOf(i);
      if (at >= 0) {
        final double lit = _part(at * 0.08, 0.4 + at * 0.08);
        canvas.drawRect(r, _fill(_tint(0.75 * lit)));
      }
    }
    final Paint grid = _line(_inkA(0.35), w * 0.6)..strokeCap = StrokeCap.butt;
    for (int k = 0; k <= n; k++) {
      canvas.drawLine(o.translate(k * cell, 0), o.translate(k * cell, s), grid);
      canvas.drawLine(o.translate(0, k * cell), o.translate(s, k * cell), grid);
    }
  }

  @override
  bool shouldRepaint(ChallengePosterPainter old) =>
      old.t != t ||
      old.mark != mark ||
      old.colours.vivid != colours.vivid ||
      old.colours.ink != colours.ink;
}

/// A game's poster, playing its single short entrance when it first shows
/// (and again whenever [replay] changes), then resting. Still for a reader
/// who asked for less motion.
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
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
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
        builder: (context, _) => CustomPaint(
          painter: ChallengePosterPainter(
            widget.mark,
            colours: widget.colours,
            t: _clock.value,
          ),
          size: Size.infinite,
        ),
      ),
    ),
  );
}
