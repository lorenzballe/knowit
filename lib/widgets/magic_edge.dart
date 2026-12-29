import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../data/topics.dart' show kSpectrum;

/// The colours the light can take ([MagicEdgeFrame.look]).
enum MagicEdgeLook {
  /// Blue, from sky to royal: the light the owner asked for.
  blue,

  /// The app's own spectrum.
  spectrum,

  /// One colour at a time, the whole way round: all of it turns together
  /// through the spectrum (the owner, 29 December 2026). Where it has got to
  /// is [MagicEdgeFrame.hue].
  turning,
}

/// One instant of the light round the edge of the screen: what
/// [paintMagicEdge] draws. All of it plain numbers, so that a camera or a
/// test can ask for any instant it likes.
@immutable
class MagicEdgeFrame {
  const MagicEdgeFrame({
    required this.seconds,
    this.ring = 1,
    this.wave = 0,
    this.flood = 0,
    this.open = 0,
    this.strength = 1,
    this.thick = 1,
    this.corner = 55,
    this.hue = 0,
    this.look = MagicEdgeLook.blue,
  });

  /// How long the light has been running: its colours travel and its inner
  /// edge breathes with it.
  final double seconds;

  /// How much of the edge is lit, from the middle of the foot up both sides:
  /// 0 none, 1 closed at the top.
  final double ring;

  /// How high the light stands at the foot of the screen: 0 none, 1 its two
  /// peaks at a little under a third of the height.
  final double wave;

  /// How far a sheet of the same light has swept up the screen, the new
  /// ground right behind it: 0 not begun, 1 gone past the top.
  final double flood;

  /// How far the ring has let go, outwards: 0 in its place, 1 off the screen.
  final double open;

  /// The whole light's opacity.
  final double strength;

  /// The ring's thickness, 1 as the owner's picture has it.
  final double thick;

  /// How round the screen's own corners are, which the light follows.
  final double corner;

  /// Where on the spectrum a light of one colour is, 0 to 1 and round again.
  final double hue;

  final MagicEdgeLook look;
}

// Taken from the owner's picture, 28 December 2026.
const Color _kDeep = Color(0xFF0066FF);
const Color _kCrest = Color(0xFF5CC4FF);

/// The blue the light goes out through on black, and what it is at the very
/// edge there.
const Color _kNight = Color(0xFF0A3CFF);
const Color _kHot = Color(0xFF8FD8FF);
const List<Color> _kBlues = [
  Color(0xFF1D79FF),
  Color(0xFF2896FF),
  Color(0xFF13ACFA),
  Color(0xFF6CC2FF),
  Color(0xFF2A98FA),
  Color(0xFF1A62FF),
  Color(0xFF1438FF),
  Color(0xFF1A55FF),
];

List<Color> _wheel(MagicEdgeLook look) => switch (look) {
  MagicEdgeLook.blue => _kBlues,
  MagicEdgeLook.spectrum || MagicEdgeLook.turning => kSpectrum,
};

/// Draws the light of [f] over [size], on whatever is already there. [ground]
/// is what the sheet of light leaves behind it ([MagicEdgeFrame.flood]), and
/// says how light falls off here: into paper it goes from deep to pale, on
/// black from pale to deep.
void paintMagicEdge(Canvas canvas, Size size, MagicEdgeFrame f, Color ground) {
  final double a = f.strength.clamp(0, 1).toDouble();
  final bool night = ground.computeLuminance() < 0.2;
  if (f.flood > 0) _paintFlood(canvas, size, f, ground);
  if (a <= 0) return;
  if (f.wave > 0) _paintWave(canvas, size, f, a, night: night);
  if (f.ring > 0 && f.open < 1) _paintRing(canvas, size, f, a, night: night);
}

// ── The ring ───────────────────────────────────────────────────────────────

void _paintRing(
  Canvas canvas,
  Size size,
  MagicEdgeFrame f,
  double alpha, {
  required bool night,
}) {
  final bool blue = f.look == MagicEdgeLook.blue;
  final double out = f.open * 34;
  final double fade = alpha * (1 - f.open);
  final Path outer = Path()..addRect((Offset.zero & size).inflate(90));

  void band({
    required double inset,
    required double radius,
    required double sway,
    required double soft,
    required double after,
    required double strong,
    required Color Function(double u) colour,
  }) {
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        outer,
        _inner(
          size,
          inset: inset * f.thick - out,
          radius: radius,
          sway: sway * f.thick,
          seconds: f.seconds + after,
        ),
      ),
      Paint()
        ..isAntiAlias = true
        ..shader = _along(size, f, fade * strong, colour)
        ..maskFilter = ui.MaskFilter.blur(BlurStyle.normal, soft * f.thick),
    );
  }

  if (night) {
    // On black the light is brightest at the very edge and goes out through
    // its deepest blue: a wide deep glow, the band, and a thin hot line.
    band(
      inset: 9,
      radius: f.corner,
      sway: 3.4,
      soft: 13,
      after: 3,
      strong: 0.75,
      colour: (u) =>
          blue ? _kNight : _shade(f, u + 0.06, const Color(0xFF000000), 0.22),
    );
    band(
      inset: 6.4,
      radius: f.corner,
      sway: 2.6,
      soft: 5.2,
      after: 0,
      strong: 1,
      colour: (u) => _travelling(f, u),
    );
    band(
      inset: 1.6,
      radius: f.corner + 1,
      sway: 1,
      soft: 2.4,
      after: 5,
      strong: 0.75,
      colour: (u) => Color.lerp(
        _travelling(f, u + 0.1),
        blue ? _kHot : const Color(0xFFFFFFFF),
        blue ? 0.6 : 0.5,
      )!,
    );
    return;
  }
  // On paper, as in the picture: a pale sky first into the page, then the
  // band, half its strength 8 points in and gone by 20, its inner edge never
  // quite still; and its deepest blue in the four corners, where the light
  // gathers.
  band(
    inset: 12,
    radius: f.corner + 6,
    sway: 3.6,
    soft: 8,
    after: 3,
    strong: 0.62,
    colour: (u) => blue
        ? const Color(0xFF6CC8FF)
        : _shade(f, u + 0.05, const Color(0xFFFFFFFF), 0.3),
  );
  band(
    inset: 8.4,
    radius: f.corner + 2,
    sway: 2.8,
    soft: 5.2,
    after: 0,
    strong: 1,
    colour: (u) => _travelling(f, u),
  );
  band(
    inset: 2.4,
    radius: f.corner + 16,
    sway: 0.8,
    soft: 6.5,
    after: 7,
    strong: 0.95,
    colour: (u) => blue ? _kDeep : _travelling(f, u + 0.08),
  );
}

/// The colour at [u] of the way round, travelling; or, all the way round, the
/// one the light has turned to.
Color _travelling(MagicEdgeFrame f, double u) {
  final List<Color> wheel = _wheel(f.look);
  final double at =
      (f.look == MagicEdgeLook.turning ? f.hue : u - f.seconds * 0.17) %
      1 *
      wheel.length;
  final int i = at.floor();
  final double x = at - i;
  return Color.lerp(
    wheel[i % wheel.length],
    wheel[(i + 1) % wheel.length],
    x * x * (3 - 2 * x),
  )!;
}

/// The same colour, and with one colour all round a shade of it, or the
/// light would be flat.
Color _shade(MagicEdgeFrame f, double u, Color to, double by) {
  final Color c = _travelling(f, u);
  return f.look == MagicEdgeLook.turning ? Color.lerp(c, to, by)! : c;
}

/// A sweep about the middle that lays [colour] evenly along the edge — by
/// the way walked, not by the angle, or the light would race down the long
/// sides — and only as far up as [MagicEdgeFrame.ring] has climbed.
Shader _along(
  Size size,
  MagicEdgeFrame f,
  double alpha,
  Color Function(double u) colour,
) {
  const int n = 56;
  final Offset c = size.center(Offset.zero);
  final double round = 2 * (size.width + size.height);
  // The front of the light as it climbs, soft over a sixth of the way.
  const double soft = 0.17;
  final double front = f.ring * (1 + soft);
  final List<(double, Color)> marks = [];
  for (int i = 0; i < n; i++) {
    final double u = i / n;
    final Offset p = _onEdge(size, u * round);
    final double turn =
        (math.atan2(p.dy - c.dy, p.dx - c.dx) / (2 * math.pi)) % 1;
    final double way = 1 - (2 * u - 1).abs();
    final double lit = ((front - way) / soft).clamp(0, 1).toDouble();
    marks.add((turn, colour(u).withValues(alpha: alpha * lit)));
  }
  marks.sort((a, b) => a.$1.compareTo(b.$1));
  final double gap = 1 - marks.last.$1 + marks.first.$1;
  final Color seam = Color.lerp(
    marks.last.$2,
    marks.first.$2,
    gap <= 0 ? 0 : (1 - marks.last.$1) / gap,
  )!;
  return ui.Gradient.sweep(
    c,
    [seam, for (final m in marks) m.$2, seam],
    [0, for (final m in marks) m.$1, 1],
  );
}

/// The point [s] along the screen's edge, from the middle of its foot, the
/// left side first.
Offset _onEdge(Size size, double s) {
  final double w = size.width;
  final double h = size.height;
  double at = s;
  if (at < w / 2) return Offset(w / 2 - at, h);
  at -= w / 2;
  if (at < h) return Offset(0, h - at);
  at -= h;
  if (at < w) return Offset(at, 0);
  at -= w;
  if (at < h) return Offset(w, at);
  at -= h;
  return Offset(w - at, h);
}

/// The dark middle the light stops at: a rounded sheet [inset] from the
/// edge, its sides swaying by [sway].
Path _inner(
  Size size, {
  required double inset,
  required double radius,
  required double sway,
  required double seconds,
}) {
  final Rect r = (Offset.zero & size).deflate(inset);
  final RRect sheet = RRect.fromRectAndRadius(r, Radius.circular(radius));
  final ui.PathMetric way = (Path()..addRRect(sheet)).computeMetrics().first;
  const int n = 120;
  final Path path = Path();
  for (int i = 0; i < n; i++) {
    final double u = i / n;
    final ui.Tangent? t = way.getTangentForOffset(way.length * u);
    if (t == null) continue;
    // Two slow waves of different lengths, whole numbers of them round the
    // sheet so its end meets its beginning.
    final double by =
        sway *
        (0.62 * math.sin(2 * math.pi * (3 * u) + seconds * 1.9) +
            0.38 * math.sin(2 * math.pi * (5 * u) - seconds * 2.7));
    final Offset middle = r.center - t.position;
    final double far = middle.distance;
    final Offset p = far == 0
        ? t.position
        : t.position + middle / far * (by + sway * 0.4);
    i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
  }
  return path..close();
}

// ── The wave at the foot ───────────────────────────────────────────────────

/// The hill of light: how high it stands at [x] of the width, a shoulder on
/// the left and its peak past the middle, both drifting.
double _hill(double x, double seconds) {
  double peak(double at, double wide) {
    final double d = (x - at) / wide;
    return math.exp(-d * d);
  }

  final double drift = math.sin(seconds * 1.3) * 0.03;
  return 0.66 * peak(0.29 + drift, 0.105) +
      0.92 * peak(0.61 - drift, 0.125) +
      0.2 * peak(0.46, 0.34);
}

Path _hillPath(Size size, double tall, double seconds, {double foot = 0}) {
  final double h = size.height;
  final Path path = Path()..moveTo(-140, h + 160);
  const int n = 56;
  for (int i = 0; i <= n; i++) {
    final double x = -0.36 + 1.72 * i / n;
    path.lineTo(x * size.width, h - foot - tall * _hill(x, seconds) + 10);
  }
  return path
    ..lineTo(size.width + 140, h + 160)
    ..close();
}

void _paintWave(
  Canvas canvas,
  Size size,
  MagicEdgeFrame f,
  double alpha, {
  required bool night,
}) {
  final bool blue = f.look == MagicEdgeLook.blue;
  final double tall = size.height * 0.18 * f.wave;
  final double near = math.min(1, f.wave * 1.6) * alpha;
  void hill(double share, Color c, double strong, double soft) {
    canvas.drawPath(
      _hillPath(size, tall * share, f.seconds),
      Paint()
        ..color = c.withValues(alpha: strong * near)
        ..maskFilter = ui.MaskFilter.blur(BlurStyle.normal, soft),
    );
  }

  if (night) {
    hill(1.3, blue ? _kNight : _travelling(f, 0.1), 0.75, 34);
    hill(1.06, blue ? _kDeep : _travelling(f, 0), 0.9, 24);
    hill(0.62, blue ? _kCrest : _travelling(f, 0.9), 0.8, 26);
    return;
  }
  hill(1.3, blue ? _kCrest : _travelling(f, 0.12), 0.5, 30);
  hill(1.08, blue ? _kBlues[1] : _travelling(f, 0.06), 0.72, 25);
  hill(0.8, blue ? _kDeep : _travelling(f, 0), 1, 23);
}

// ── The sheet of light, from one ground to the next ────────────────────────

void _paintFlood(Canvas canvas, Size size, MagicEdgeFrame f, Color ground) {
  final double h = size.height;
  final bool blue = f.look == MagicEdgeLook.blue;
  // Each hill starts under the foot and ends well past the top, the new
  // ground's a third of a screen behind the light.
  double foot(double late) {
    final double x = ((f.flood * (1 + late) - late) / 1).clamp(0, 1).toDouble();
    return -160 + (h + 420) * x;
  }

  void hill(double at, double tall, Color c, double soft) {
    canvas.drawPath(
      _hillPath(size, tall, f.seconds, foot: at),
      Paint()
        ..color = c
        ..maskFilter = ui.MaskFilter.blur(BlurStyle.normal, soft),
    );
  }

  hill(foot(0), h * 0.2, blue ? _kDeep : _travelling(f, 0), 34);
  hill(foot(0.22), h * 0.2, blue ? _kCrest : _travelling(f, 0.12), 34);
  hill(foot(0.34), h * 0.2, ground, 30);
}

/// Draws the light an animation is at, over the whole of its box.
class MagicEdgePainter extends CustomPainter {
  MagicEdgePainter({required this.frame, required this.ground, super.repaint});

  /// The instant to draw, asked for at each paint.
  final MagicEdgeFrame Function() frame;
  final Color ground;

  @override
  void paint(Canvas canvas, Size size) =>
      paintMagicEdge(canvas, size, frame(), ground);

  @override
  bool shouldRepaint(MagicEdgePainter old) => true;
}
