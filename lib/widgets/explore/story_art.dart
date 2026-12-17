import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/topics.dart' show legibleOn;
import '../../theme.dart';

/// The drawings of a true story: a small vocabulary of scenes, one per
/// frame, painted full width at the top of the story player and on a
/// story's cover on Today.
///
/// A frame is a [StoryArt]: a [Backdrop] (a street, the sea, a room, a
/// map...) and a handful of [ArtItem]s placed on it, each a [Prop] from a
/// fixed set of stylised, filled drawings (a car with a plate, a stack of
/// tickets, a counter that ticks up, a pin with a name). Every story's
/// frames are data (lib/data/story_art.dart), so a new story gets rich
/// frames by naming props, not by drawing.
///
/// The style: flat shapes in tones of the card's own colour and ink, a
/// paper tone for the things that are read (plates, tickets, pages), and
/// one accent, all walked to stand off the ground ([legibleOn]). No
/// outlines: shapes are told apart by tone. Motion is quiet: the backdrop
/// draws itself in, the props rise into place one after another, counters
/// count, clocks turn, and the near props drift a little against the far
/// ones while the frame is up.
enum Backdrop {
  none,

  /// A skyline across the back, a pavement and a street with its dashes.
  city,

  /// A horizon with waves and a low sun.
  sea,

  /// Fields to the horizon, in rows.
  field,

  /// A wall, a floor and a window.
  room,

  /// A map: a graticule and land masses.
  map,

  /// Open sky with clouds.
  sky,

  /// A stage: a spotlight onto the floor.
  stage,

  /// Ice floes on a dark sea.
  arctic,

  /// A court: columns under a pediment.
  court,

  /// A lab: tiled wall and a bench.
  lab,
}

/// The drawings an [ArtItem] can be. Each is drawn in a box 100 high and
/// [aspect] × 100 wide, standing on the item's y.
enum Prop {
  car(1.9),
  ticket(0.72),
  building(0.5),
  tower(0.36),
  house(1.0),
  person(0.42),
  crowd(1.7),
  family(0.95),
  coins(1.0),
  banknote(1.7),
  moneybag(0.9),
  calendar(0.9),
  clock(1.0),
  doc(0.76),
  book(1.3),
  phone(0.56),
  bubble(1.5),
  pin(0.7),
  flag(0.85),
  bars(1.4),
  chartUp(1.45),
  chartDown(1.45),
  arrowUp(0.8),
  arrowDown(0.8),
  stamp(1.5),
  ban(1.0),
  check(1.0),
  cross(1.0),
  question(0.72),
  eye(1.6),
  magnifier(1.0),
  snail(1.4),
  tree(0.8),
  rice(1.4),
  bug(1.3),
  ship(1.7),
  shuttle(0.62),
  thermometer(0.34),
  bottle(0.4),
  lemon(1.25),
  microbe(1.1),
  scissors(1.0),
  chair(0.8),
  record(1.0),
  camera(1.35),
  ball(1.0),
  bike(1.7),
  cell(0.9),
  syringe(1.9),
  pills(1.2),
  laptop(1.5),
  balance(1.3),
  gavel(1.25),
  hand(0.9),
  plane(2.0),
  sun(1.0),
  cloud(1.8),
  globe(1.0),
  tv(1.3),
  iceberg(1.6),
  envelope(1.4),
  heart(1.1),
  trophy(0.9),
  coinflip(1.0),
  bed(1.7),
  door(0.58),
  kimono(0.95),
  lantern(0.55),
  drop(0.75),
  counter(1.6),
  label(2.4);

  const Prop(this.aspect);

  /// Width over height of the box the prop is drawn in.
  final double aspect;
}

/// One prop placed on a frame.
///
/// [x] is where its centre stands across the frame, [y] where its foot
/// stands down it, both from 0 to 1; [s] is its height, as a share of the
/// frame's height. [depth] is how near it is, 0 far to 1 near: the near
/// ones move more. [text] is what it says where it says something (a
/// plate, a price, a name); [n] how many where it is many (tickets, coins,
/// people), or the number a [Prop.counter] counts to, from [from], with
/// [pre] and [post] around it; [vals] the heights of [Prop.bars], 0 to 1.
/// [hot] draws it in the accent; [flip] mirrors it; [tilt] turns it, in
/// degrees.
class ArtItem {
  const ArtItem(
    this.prop,
    this.x,
    this.y,
    this.s, {
    this.text = '',
    this.n = 1,
    this.from = 0,
    this.pre = '',
    this.post = '',
    this.vals = const [],
    this.hot = false,
    this.flip = false,
    this.tilt = 0,
    this.depth = 0.6,
  });

  final Prop prop;
  final double x, y, s;
  final String text;
  final num n;
  final num from;
  final String pre, post;
  final List<double> vals;
  final bool hot, flip;
  final double tilt;
  final double depth;
}

/// A frame's drawing: its backdrop and its props, drawn back to front.
class StoryArt {
  const StoryArt(this.backdrop, this.items, {this.dots = true});

  final Backdrop backdrop;
  final List<ArtItem> items;

  /// Whether the halftone disc stands behind it, the stories' signature.
  final bool dots;

  /// The same frame, its props faded back and a question over them: the
  /// stop where the story asks.
  StoryArt asking() => StoryArt(backdrop, [
    for (final ArtItem i in items)
      ArtItem(
        i.prop,
        i.x,
        i.y,
        i.s * 0.92,
        text: i.text,
        n: i.n,
        from: i.from,
        pre: i.pre,
        post: i.post,
        vals: i.vals,
        flip: i.flip,
        tilt: i.tilt,
        depth: 0.1,
      ),
    const ArtItem(Prop.question, 0.5, 0.8, 0.5, depth: 1, hot: true),
  ], dots: dots);
}

/// The tones a drawing is made of, from the card's colour and its ink.
class ArtInk {
  ArtInk._(
    this.ground,
    this.ink,
    this.soft,
    this.mid,
    this.deep,
    this.paper,
    this.accent,
    this.cool,
    this.onAccent,
  );

  factory ArtInk.of(Color ground, Color ink) {
    final bool light = ground.computeLuminance() > 0.34;
    Color mix(double t) => Color.lerp(ground, ink, t)!;
    // The solid shapes: the ink where it is dark; on a ground that takes
    // white words, a deep tone of the ground itself, so the drawing is
    // dark shapes and pale paper rather than all white.
    final Color solid = light
        ? ink
        : Color.lerp(ground, const Color(0xFF10100C), 0.62)!;
    // One accent, from the card itself: the ink on a pale ground, the
    // paper on a deep one. No foreign reds or blues.
    final Color accent = light ? solid : Color.lerp(ground, Colors.white, 0.9)!;
    final Color cool = Color.lerp(ground, solid, 0.55)!;
    final Color paper = light
        ? Color.lerp(ground, Colors.white, 0.8)!
        : Color.lerp(ground, Colors.white, 0.9)!;
    return ArtInk._(
      ground,
      solid,
      mix(0.09),
      mix(0.22),
      light ? mix(0.5) : Color.lerp(ground, solid, 0.4)!,
      paper,
      accent,
      cool,
      light ? Color.lerp(ground, Colors.white, 0.8)! : solid,
    );
  }

  final Color ground, ink, soft, mid, deep, paper, accent, cool;

  /// Words and marks on the accent.
  final Color onAccent;
}

/// Paints a [StoryArt] at [t] of its way in (0 to 1), with [drift] the
/// ambient loop (0 to 1) that moves the near props against the far.
class StoryArtPainter extends CustomPainter {
  StoryArtPainter({
    required this.art,
    required this.tones,
    this.t = 1,
    this.drift = 0,
  });

  final StoryArt art;
  final ArtInk tones;
  final double t;
  final double drift;

  static double _ease(double v) =>
      Curves.easeOutCubic.transform(v.clamp(0.0, 1.0));

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final double bt = _ease(t / 0.45);
    if (bt > 0) {
      canvas.saveLayer(
        Offset.zero & size,
        Paint()..color = Color.fromRGBO(0, 0, 0, bt * 0.75),
      );
      _backdrop(canvas, size, 1);
      canvas.restore();
    }
    final int n = art.items.length;
    for (int i = 0; i < n; i++) {
      final ArtItem it = art.items[i];
      final double start = 0.1 + (n <= 1 ? 0 : 0.3 * i / (n - 1));
      final double p = _ease((t - start) / 0.5);
      if (p <= 0) continue;
      _item(canvas, size, it, p, i);
    }
    canvas.restore();
  }

  // ── The backdrop ────────────────────────────────────────────────────────

  void _backdrop(Canvas canvas, Size size, double p) {
    final double w = size.width, h = size.height;
    final Paint soft = Paint()..color = tones.soft;
    final Paint mid = Paint()..color = tones.mid;
    final double shift = (drift - 0.5) * w * 0.01;
    switch (art.backdrop) {
      case Backdrop.none:
        return;
      case Backdrop.city:
        // A low, quiet skyline and the pavement it stands on.
        final rnd = math.Random(7);
        double x = -w * 0.02;
        while (x < w * 1.02) {
          final double bw = w * (0.1 + rnd.nextDouble() * 0.08);
          final double bh = h * (0.18 + rnd.nextDouble() * 0.22);
          canvas.drawRect(Rect.fromLTWH(x, h * 0.86 - bh, bw, bh), soft);
          x += bw + w * 0.012;
        }
        canvas.drawRect(Rect.fromLTWH(0, h * 0.86, w, h * 0.14), mid);
      case Backdrop.sea:
        canvas.drawRect(Rect.fromLTWH(0, h * 0.62, w, h * 0.38), soft);
        final Paint wave = Paint()
          ..color = tones.mid
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = math.max(2, h * 0.012);
        for (int row = 0; row < 2; row++) {
          final double y = h * (0.74 + row * 0.12);
          final Path path = Path();
          final double amp = h * 0.012;
          for (double x = 0; x <= w * p; x += 4) {
            final double yy =
                y + math.sin(x / (w * 0.06) + row + drift * math.pi * 2) * amp;
            x == 0 ? path.moveTo(x, yy) : path.lineTo(x, yy);
          }
          canvas.drawPath(path, wave);
        }
      case Backdrop.field:
        canvas.drawRect(Rect.fromLTWH(0, h * 0.58, w, h * 0.42), soft);
        final Paint row = Paint()
          ..color = tones.mid
          ..strokeWidth = math.max(2, h * 0.01)
          ..strokeCap = StrokeCap.round;
        for (int i = -6; i <= 6; i++) {
          final double bx = w * 0.5 + i * w * 0.14;
          canvas.drawLine(
            Offset(w * 0.5 + i * w * 0.02, h * 0.6),
            Offset.lerp(
              Offset(w * 0.5 + i * w * 0.02, h * 0.6),
              Offset(bx, h),
              p,
            )!,
            row,
          );
        }
      case Backdrop.room:
        canvas.drawRect(Rect.fromLTWH(0, h * 0.8, w, h * 0.2), soft);
        final Rect win = Rect.fromLTWH(w * 0.08, h * 0.12, w * 0.24, h * 0.42);
        canvas.drawRRect(
          RRect.fromRectAndRadius(win, Radius.circular(w * 0.01)),
          Paint()..color = tones.paper.withValues(alpha: 0.55 * p),
        );
        canvas.drawRect(
          Rect.fromLTWH(
            win.center.dx - w * 0.006,
            win.top,
            w * 0.012,
            win.height,
          ),
          mid,
        );
        canvas.drawRect(
          Rect.fromLTWH(
            win.left,
            win.center.dy - w * 0.006,
            win.width,
            w * 0.012,
          ),
          mid,
        );
      case Backdrop.map:
        // Two soft land masses, no grid.
        final Paint land = Paint()..color = tones.soft;
        _blob(canvas, Offset(w * 0.26, h * 0.5), w * 0.2, 3, land, p);
        _blob(canvas, Offset(w * 0.74, h * 0.46), w * 0.18, 11, land, p);
      case Backdrop.sky:
        final Paint c = Paint()..color = tones.soft;
        for (final (double x, double y, double r) in [
          (0.15, 0.28, 0.07),
          (0.62, 0.16, 0.05),
          (0.86, 0.42, 0.06),
        ]) {
          final Offset o = Offset(w * x + shift * 2, h * y);
          final double rr = w * r * p;
          canvas.drawCircle(o, rr, c);
          canvas.drawCircle(o + Offset(rr * 1.1, rr * 0.2), rr * 0.8, c);
          canvas.drawCircle(o - Offset(rr * 1.0, -rr * 0.25), rr * 0.7, c);
        }
      case Backdrop.stage:
        final Path cone = Path()
          ..moveTo(w * 0.44, 0)
          ..lineTo(w * 0.56, 0)
          ..lineTo(w * (0.5 + 0.34 * p), h * 0.9)
          ..lineTo(w * (0.5 - 0.34 * p), h * 0.9)
          ..close();
        canvas.drawPath(
          cone,
          Paint()..color = tones.paper.withValues(alpha: 0.22),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.5, h * 0.9),
            width: w * 0.7 * p,
            height: h * 0.1,
          ),
          Paint()..color = tones.paper.withValues(alpha: 0.3),
        );
        canvas.drawRect(Rect.fromLTWH(0, h * 0.9, w, h * 0.1), soft);
      case Backdrop.arctic:
        canvas.drawRect(Rect.fromLTWH(0, h * 0.66, w, h * 0.34), mid);
        final Paint ice = Paint()..color = tones.paper.withValues(alpha: 0.8);
        for (final (double x, double y, double fw) in [
          (0.08, 0.72, 0.2),
          (0.45, 0.8, 0.26),
          (0.8, 0.7, 0.16),
          (0.25, 0.9, 0.18),
        ]) {
          final double ww = w * fw * p;
          canvas.drawPath(
            Path()
              ..moveTo(w * x, h * y)
              ..lineTo(w * x + ww, h * y)
              ..lineTo(w * x + ww * 0.9, h * (y + 0.035))
              ..lineTo(w * x + ww * 0.08, h * (y + 0.035))
              ..close(),
            ice,
          );
        }
      case Backdrop.court:
        final double top = h * 0.2;
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.1, top)
            ..lineTo(w * 0.5, top - h * 0.14 * p)
            ..lineTo(w * 0.9, top)
            ..close(),
          soft,
        );
        canvas.drawRect(Rect.fromLTWH(w * 0.1, top, w * 0.8, h * 0.04), soft);
        for (int i = 0; i < 6; i++) {
          final double cx = w * (0.15 + i * 0.14);
          canvas.drawRect(
            Rect.fromLTWH(
              cx,
              top + h * 0.06,
              w * 0.05,
              (h * 0.84 - top - h * 0.06) * p,
            ),
            soft,
          );
        }
        canvas.drawRect(Rect.fromLTWH(0, h * 0.84, w, h * 0.16), mid);
      case Backdrop.lab:
        canvas.drawRect(Rect.fromLTWH(0, h * 0.84, w, h * 0.16), soft);
        canvas.drawRect(Rect.fromLTWH(0, h * 0.82, w, h * 0.02), mid);
    }
  }

  void _blob(Canvas c, Offset o, double r, int seed, Paint paint, double p) {
    final rnd = math.Random(seed);
    final Path path = Path();
    const int k = 24;
    for (int i = 0; i <= k; i++) {
      final double a = i / k * math.pi * 2;
      final double rr = r * p * (0.86 + rnd.nextDouble() * 0.18);
      final Offset q = o + Offset(math.cos(a) * rr * 1.3, math.sin(a) * rr);
      i == 0 ? path.moveTo(q.dx, q.dy) : path.lineTo(q.dx, q.dy);
    }
    path.close();
    c.drawPath(path, paint);
  }

  // ── The props ───────────────────────────────────────────────────────────

  void _item(Canvas canvas, Size size, ArtItem it, double p, int i) {
    final double k = it.s * size.height / 100;
    final double bw = it.prop.aspect * 100;
    // Near props drift against the far while the frame is up, and every
    // prop rises a little into place.
    const double sway = 0;
    final double rise = (1 - p) * size.height * 0.025;
    // Kept inside the frame: a wide prop near an edge is moved in rather
    // than cut off.
    final double half = bw * k / 2;
    final double margin = size.width * 0.03;
    double cx = it.x * size.width + sway;
    if (half * 2 + margin * 2 < size.width) {
      cx = cx.clamp(half + margin, size.width - half - margin);
    }
    final double foot = it.y * size.height + rise;
    canvas.save();
    canvas.translate(cx, foot);
    if (it.tilt != 0) canvas.rotate(it.tilt * math.pi / 180);
    canvas.scale(k, k);
    canvas.translate(-bw / 2, -100);
    if (it.flip) {
      canvas.translate(bw, 0);
      canvas.scale(-1, 1);
    }
    final bool fade = p < 1 || it.depth < 0.2;
    if (fade) {
      final double a = p * (it.depth < 0.2 ? 0.3 : 1);
      canvas.saveLayer(
        Rect.fromLTWH(-bw, -60, bw * 3, 220),
        Paint()..color = Color.fromRGBO(0, 0, 0, a),
      );
    }
    // Only a counter moves inside itself, and only where it counts.
    _Draw(
      canvas,
      tones,
      it,
      bw,
      it.prop == Prop.counter ? p : 1,
      0.5,
      it.flip,
    ).run();
    if (fade) canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(StoryArtPainter old) =>
      old.art != art ||
      old.t != t ||
      old.drift != drift ||
      old.tones.ground != tones.ground ||
      old.tones.ink != tones.ink;
}

/// Draws one prop in its own box, 100 high and [w] wide.
class _Draw {
  _Draw(this.c, this.k, this.it, this.w, this.p, this.drift, this.flipped);

  final Canvas c;
  final ArtInk k;
  final ArtItem it;
  final double w;
  final double p;
  final double drift;
  final bool flipped;

  Paint fill(Color color) => Paint()..color = color;
  Paint get inkP => fill(k.ink);
  Paint get paperP => fill(k.paper);
  Paint get midP => fill(k.mid);
  Paint get deepP => fill(k.deep);
  Paint get softP => fill(k.soft);
  Paint get hotP => fill(it.hot ? k.accent : k.ink);

  /// Words and marks on a shape filled [hotP].
  Color get onHot => it.hot ? k.onAccent : k.paper;
  Paint stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  RRect rr(double l, double t, double ww, double hh, double r) =>
      RRect.fromRectAndRadius(Rect.fromLTWH(l, t, ww, hh), Radius.circular(r));

  /// Words in the drawing, centred on [at], at most [max] wide.
  void say(
    String s,
    Offset at,
    double size,
    Color color, {
    bool serif = false,
    double? max,
    FontWeight weight = FontWeight.w700,
    double spacing = 0,
  }) {
    if (s.isEmpty) return;
    final TextStyle style = serif
        ? AppText.display(size: size, weight: weight, color: color, height: 1)
        : AppText.label(
            size: size,
            weight: weight,
            color: color,
            spacing: spacing,
            height: 1,
          );
    TextPainter tp = TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    double scale = 1;
    if (max != null && tp.width > max) scale = max / tp.width;
    c.save();
    c.translate(at.dx, at.dy);
    if (flipped) c.scale(-1, 1);
    c.scale(scale, scale);
    tp.paint(c, Offset(-tp.width / 2, -tp.height / 2));
    c.restore();
    tp.dispose();
  }

  void person(double x, double foot, double h, Color body, {Color? head}) {
    final double u = h / 100;
    c.drawCircle(Offset(x, foot - 84 * u), 12 * u, fill(head ?? k.ink));
    c.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(x - 17 * u, foot - 70 * u, 34 * u, 40 * u),
        topLeft: Radius.circular(14 * u),
        topRight: Radius.circular(14 * u),
        bottomLeft: Radius.circular(4 * u),
        bottomRight: Radius.circular(4 * u),
      ),
      fill(body),
    );
    c.drawRRect(
      rr(x - 13 * u, foot - 32 * u, 11 * u, 32 * u, 4 * u),
      fill(head ?? k.ink),
    );
    c.drawRRect(
      rr(x + 2 * u, foot - 32 * u, 11 * u, 32 * u, 4 * u),
      fill(head ?? k.ink),
    );
  }

  void run() {
    switch (it.prop) {
      case Prop.car:
        final Color body = it.hot ? k.accent : k.ink;
        // Cabin.
        c.drawPath(
          Path()
            ..moveTo(w * 0.24, 46)
            ..lineTo(w * 0.36, 18)
            ..lineTo(w * 0.68, 18)
            ..lineTo(w * 0.82, 46)
            ..close(),
          fill(body),
        );
        c.drawPath(
          Path()
            ..moveTo(w * 0.31, 44)
            ..lineTo(w * 0.39, 25)
            ..lineTo(w * 0.51, 25)
            ..lineTo(w * 0.51, 44)
            ..close(),
          paperP..color = k.paper.withValues(alpha: 0.85),
        );
        c.drawPath(
          Path()
            ..moveTo(w * 0.55, 44)
            ..lineTo(w * 0.55, 25)
            ..lineTo(w * 0.66, 25)
            ..lineTo(w * 0.75, 44)
            ..close(),
          fill(k.paper.withValues(alpha: 0.85)),
        );
        c.drawRRect(rr(w * 0.03, 42, w * 0.94, 38, 14), fill(body));
        // Lamps.
        c.drawRRect(rr(w * 0.9, 50, w * 0.07, 9, 4), fill(k.paper));
        c.drawRRect(rr(w * 0.03, 50, w * 0.05, 9, 4), fill(k.accent));
        // Wheels.
        for (final double x in [w * 0.24, w * 0.76]) {
          c.drawCircle(Offset(x, 80), 17, fill(k.deep));
          c.drawCircle(Offset(x, 80), 13, inkP);
          c.drawCircle(Offset(x, 80), 5, paperP);
        }
        if (it.text.isNotEmpty) {
          final Rect plate = Rect.fromCenter(
            center: Offset(w * 0.5, 62),
            width: w * 0.34,
            height: 15,
          );
          c.drawRRect(
            RRect.fromRectAndRadius(plate, const Radius.circular(3)),
            fill(k.paper),
          );
          say(it.text, plate.center, 10, k.ink, max: plate.width - 6);
        }
      case Prop.ticket:
        final int n = it.n.toInt().clamp(1, 12);
        for (int i = n - 1; i >= 0; i--) {
          c.save();
          c.translate(w / 2, 60);
          c.rotate((i.isEven ? 1 : -1) * (i * 3.2) * math.pi / 180);
          c.translate(-w / 2 + i * 1.5, -60 - i * 3.0);
          c.drawRRect(
            rr(4, 6, w - 8, 92, 5),
            fill(i == 0 ? k.paper : Color.lerp(k.paper, k.mid, 0.35)!),
          );
          if (i == 0) {
            c.drawRRect(
              rr(4, 6, w - 8, 18, 5),
              fill(it.hot ? k.accent : k.ink),
            );
            say(
              'TICKET',
              Offset(w / 2, 15),
              8,
              onHot,
              spacing: 1.2,
              max: w - 16,
            );
            final Paint line = fill(k.mid);
            for (int r = 0; r < 4; r++) {
              c.drawRRect(
                rr(12, 32 + r * 9.0, (w - 24) * (r.isEven ? 1 : 0.7), 4, 2),
                line,
              );
            }
            if (it.text.isNotEmpty) {
              say(
                it.text,
                Offset(w / 2, 82),
                17,
                k.accent,
                serif: true,
                max: w - 14,
              );
            }
            // The perforation.
            for (double x = 10; x < w - 8; x += 7) {
              c.drawCircle(Offset(x, 70), 1.4, fill(k.mid));
            }
          }
          c.restore();
        }
      case Prop.building:
        c.drawRect(
          Rect.fromLTWH(0, 8, w, 92),
          fill(it.hot ? k.accent : k.deep),
        );
        c.drawRect(Rect.fromLTWH(w * 0.1, 0, w * 0.8, 10), deepP);
        for (double y = 18; y < 86; y += 10) {
          for (double x = w * 0.14; x < w - 6; x += w * 0.24) {
            c.drawRect(
              Rect.fromLTWH(x, y, w * 0.14, 5),
              fill(k.paper.withValues(alpha: 0.8)),
            );
          }
        }
        if (it.text.isNotEmpty) {
          c.drawRRect(rr(w * 0.1, 86, w * 0.8, 12, 2), paperP);
          say(it.text, Offset(w / 2, 92), 7, k.ink, max: w * 0.75);
        }
      case Prop.tower:
        c.drawRect(Rect.fromLTWH(w * 0.48, 0, w * 0.04, 12), inkP);
        c.drawPath(
          Path()
            ..moveTo(w * 0.3, 22)
            ..lineTo(w * 0.5, 10)
            ..lineTo(w * 0.7, 22)
            ..close(),
          inkP,
        );
        c.drawRect(Rect.fromLTWH(w * 0.2, 22, w * 0.6, 20), inkP);
        c.drawRect(Rect.fromLTWH(w * 0.08, 40, w * 0.84, 60), inkP);
        for (double y = 46; y < 96; y += 7) {
          c.drawRect(
            Rect.fromLTWH(w * 0.18, y, w * 0.64, 2.4),
            fill(k.paper.withValues(alpha: 0.5)),
          );
        }
      case Prop.house:
        c.drawPath(
          Path()
            ..moveTo(w * 0.04, 44)
            ..lineTo(w * 0.5, 6)
            ..lineTo(w * 0.96, 44)
            ..close(),
          fill(it.hot ? k.accent : k.ink),
        );
        c.drawRect(Rect.fromLTWH(w * 0.12, 42, w * 0.76, 58), fill(k.deep));
        c.drawRRect(rr(w * 0.42, 64, w * 0.18, 36, 3), inkP);
        c.drawRRect(rr(w * 0.18, 54, w * 0.18, 16, 2), paperP);
        c.drawRRect(rr(w * 0.66, 54, w * 0.16, 16, 2), paperP);
      case Prop.person:
        person(w / 2, 100, 100, it.hot ? k.accent : k.deep);
      case Prop.crowd:
        final int n = it.n.toInt().clamp(3, 9);
        for (int i = 0; i < n; i++) {
          final bool back = i.isEven;
          final double x = w * (0.08 + 0.84 * i / (n - 1));
          person(
            x,
            back ? 88 : 100,
            back ? 74 : 82,
            i == n ~/ 2 && it.hot
                ? k.accent
                : back
                ? k.mid
                : k.deep,
            head: back ? k.deep : k.ink,
          );
        }
      case Prop.family:
        person(w * 0.24, 100, 100, k.deep);
        person(w * 0.56, 100, 92, it.hot ? k.accent : k.mid, head: k.deep);
        person(w * 0.82, 100, 56, k.deep);
      case Prop.coins:
        final int n = it.n.toInt().clamp(1, 10);
        final double ch = math.min(10, 70 / n);
        for (int i = 0; i < n; i++) {
          final double y = 92 - i * ch;
          c.drawOval(Rect.fromLTWH(w * 0.1, y - 9, w * 0.8, 18), fill(k.deep));
          c.drawOval(
            Rect.fromLTWH(w * 0.1, y - 13, w * 0.8, 18),
            fill(it.hot ? k.accent : k.ink),
          );
        }
        final double top = 92 - (n - 1) * ch - 13;
        c.drawOval(
          Rect.fromLTWH(w * 0.22, top + 3, w * 0.56, 12),
          fill(k.paper.withValues(alpha: 0.3)),
        );
        if (it.text.isNotEmpty) {
          say(it.text, Offset(w / 2, top - 12), 16, k.ink, serif: true, max: w);
        }
      case Prop.banknote:
        for (int i = it.n.toInt().clamp(1, 5) - 1; i >= 0; i--) {
          c.save();
          c.translate(i * 4.0, -i * 5.0);
          c.drawRRect(
            rr(0, 30, w, 60, 5),
            fill(i == 0 ? k.paper : Color.lerp(k.paper, k.mid, 0.4)!),
          );
          if (i == 0) {
            c.drawRRect(rr(6, 36, w - 12, 48, 3), fill(k.soft));
            c.drawCircle(
              Offset(w / 2, 60),
              15,
              fill(it.hot ? k.accent : k.mid),
            );
            say(
              it.text.isEmpty ? '\$' : it.text,
              Offset(w / 2, 60),
              13,
              k.ink,
              serif: true,
              max: 28,
            );
            say('100', const Offset(16, 44), 7, k.deep);
          }
          c.restore();
        }
      case Prop.moneybag:
        c.drawPath(
          Path()
            ..moveTo(w * 0.36, 24)
            ..quadraticBezierTo(w * 0.0, 60, w * 0.12, 90)
            ..quadraticBezierTo(w * 0.5, 104, w * 0.88, 90)
            ..quadraticBezierTo(w * 1.0, 60, w * 0.64, 24)
            ..close(),
          fill(it.hot ? k.accent : k.ink),
        );
        c.drawRRect(rr(w * 0.32, 14, w * 0.36, 12, 5), fill(k.deep));
        say(
          it.text.isEmpty ? '\$' : it.text,
          Offset(w / 2, 66),
          28,
          k.paper,
          serif: true,
          max: w * 0.7,
        );
      case Prop.calendar:
        c.drawRRect(rr(0, 8, w, 92, 8), paperP);
        c.drawRRect(rr(0, 8, w, 26, 8), fill(it.hot ? k.accent : k.ink));
        c.drawRect(Rect.fromLTWH(0, 26, w, 8), fill(it.hot ? k.accent : k.ink));
        for (final double x in [w * 0.28, w * 0.72]) {
          c.drawRRect(rr(x - 3, 0, 6, 16, 3), deepP);
        }
        if (it.text.isNotEmpty) {
          say(it.text, Offset(w / 2, 21), 11, onHot, spacing: 1.4, max: w - 10);
        }
        for (int r = 0; r < 4; r++) {
          for (int col = 0; col < 5; col++) {
            final bool on = r == 2 && col == 3;
            c.drawCircle(
              Offset(w * (0.14 + col * 0.18), 46 + r * 14.0),
              on ? 6 : 3,
              fill(on ? k.accent : k.mid),
            );
          }
        }
      case Prop.clock:
        final Offset o = Offset(w / 2, 52);
        c.drawCircle(o, 46, fill(it.hot ? k.accent : k.ink));
        c.drawCircle(o, 39, paperP);
        for (int i = 0; i < 12; i++) {
          final double a = i / 12 * math.pi * 2;
          c.drawCircle(
            o + Offset(math.cos(a), math.sin(a)) * 32,
            i % 3 == 0 ? 3 : 1.6,
            inkP,
          );
        }
        // The hands turn as it arrives, and slowly while it is up.
        final double spin = (p + drift * 0.08) * math.pi * 2;
        final Paint hand = stroke(k.ink, 5);
        c.drawLine(o, o + Offset(math.sin(spin), -math.cos(spin)) * 26, hand);
        c.drawLine(
          o,
          o + Offset(math.sin(spin * 12), -math.cos(spin * 12)) * 32,
          stroke(k.accent, 3),
        );
        c.drawCircle(o, 4, inkP);
      case Prop.doc:
        c.drawRRect(rr(0, 0, w, 100, 5), paperP);
        c.drawPath(
          Path()
            ..moveTo(w - 18, 0)
            ..lineTo(w, 18)
            ..lineTo(w - 18, 18)
            ..close(),
          midP,
        );
        if (it.text.isNotEmpty) {
          say(it.text, Offset(w / 2, 16), 10, k.ink, max: w - 24, spacing: 1);
        }
        for (int r = 0; r < 6; r++) {
          c.drawRRect(
            rr(9, 30 + r * 9.5, (w - 18) * (r % 3 == 2 ? 0.6 : 1), 4, 2),
            fill(k.mid),
          );
        }
        c.drawCircle(Offset(w - 18, 86), 9, fill(it.hot ? k.accent : k.deep));
      case Prop.book:
        final Color cover = it.hot ? k.accent : k.ink;
        c.drawRRect(rr(0, 18, w, 82, 6), fill(cover));
        c.drawPath(
          Path()
            ..moveTo(w * 0.04, 22)
            ..quadraticBezierTo(w * 0.25, 10, w * 0.49, 20)
            ..lineTo(w * 0.49, 92)
            ..quadraticBezierTo(w * 0.25, 84, w * 0.04, 92)
            ..close(),
          paperP,
        );
        c.drawPath(
          Path()
            ..moveTo(w * 0.96, 22)
            ..quadraticBezierTo(w * 0.75, 10, w * 0.51, 20)
            ..lineTo(w * 0.51, 92)
            ..quadraticBezierTo(w * 0.75, 84, w * 0.96, 92)
            ..close(),
          paperP,
        );
        for (int r = 0; r < 6; r++) {
          final double y = 32 + r * 9.0;
          c.drawRRect(rr(w * 0.1, y, w * 0.32, 3.4, 2), midP);
          c.drawRRect(
            rr(w * 0.58, y, w * (r == 5 ? 0.18 : 0.32), 3.4, 2),
            midP,
          );
        }
        if (it.text.isNotEmpty) {
          say(it.text, Offset(w * 0.27, 84), 8, k.ink, max: w * 0.36);
        }
      case Prop.phone:
        c.drawRRect(rr(0, 0, w, 100, 10), inkP);
        c.drawRRect(rr(4, 8, w - 8, 84, 5), paperP);
        c.drawRRect(rr(w * 0.12, 18, w * 0.66, 18, 7), midP);
        c.drawRRect(
          rr(w * 0.26, 42, w * 0.64, 22, 7),
          fill(it.hot ? k.accent : k.cool),
        );
        if (it.text.isNotEmpty) {
          say(it.text, Offset(w * 0.58, 53), 7, onHot, max: w * 0.56);
        }
        c.drawRRect(rr(w * 0.12, 70, w * 0.5, 14, 7), midP);
      case Prop.bubble:
        final Path b = Path()
          ..addRRect(rr(0, 0, w, 74, 22))
          ..moveTo(w * 0.2, 70)
          ..lineTo(w * 0.12, 98)
          ..lineTo(w * 0.4, 72)
          ..close();
        c.drawPath(b, fill(it.hot ? k.accent : k.paper));
        say(
          it.text,
          Offset(w / 2, 37),
          15,
          it.hot ? k.onAccent : k.ink,
          serif: true,
          max: w - 20,
        );
      case Prop.pin:
        final Color pin = it.hot ? k.accent : k.ink;
        c.drawOval(
          Rect.fromCenter(center: Offset(w / 2, 97), width: w * 0.7, height: 6),
          fill(k.mid),
        );
        c.drawPath(
          Path()
            ..moveTo(w / 2, 96)
            ..quadraticBezierTo(w * 0.0, 50, w * 0.04, 34)
            ..arcToPoint(
              Offset(w * 0.96, 34),
              radius: Radius.circular(w * 0.46),
            )
            ..quadraticBezierTo(w * 1.0, 50, w / 2, 96)
            ..close(),
          fill(pin),
        );
        c.drawCircle(Offset(w / 2, 34), w * 0.18, paperP);
        if (it.text.isNotEmpty) {
          final TextPainter tp = TextPainter(
            text: TextSpan(
              text: it.text,
              style: AppText.label(
                size: 12,
                weight: FontWeight.w800,
                color: k.paper,
                spacing: 1,
                height: 1,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          final double tw = tp.width + 14;
          final double tx = w / 2 - tw / 2;
          c.drawRRect(rr(tx, -22, tw, 18, 9), fill(k.ink));
          c.save();
          if (flipped) {
            c.translate(w, 0);
            c.scale(-1, 1);
          }
          tp.paint(c, Offset(w / 2 - tp.width / 2, -13 - tp.height / 2));
          c.restore();
          tp.dispose();
        }
      case Prop.flag:
        c.drawRRect(rr(4, 0, 5, 100, 2), inkP);
        final double wave = math.sin(drift * math.pi * 2) * 3;
        c.drawPath(
          Path()
            ..moveTo(9, 4)
            ..quadraticBezierTo(w * 0.55, 0 + wave, w, 8)
            ..lineTo(w, 52)
            ..quadraticBezierTo(w * 0.55, 46 - wave, 9, 50)
            ..close(),
          fill(it.hot ? k.accent : k.paper),
        );
        say(
          it.text,
          Offset((9 + w) / 2, 28),
          11,
          it.hot ? k.onAccent : k.ink,
          max: w - 18,
        );
      case Prop.bars:
        final List<double> v = it.vals.isEmpty
            ? const [0.3, 0.5, 0.9]
            : it.vals;
        final double bw = w / (v.length * 1.4);
        c.drawRect(Rect.fromLTWH(0, 97, w, 3), inkP);
        for (int i = 0; i < v.length; i++) {
          final double bh = 92 * v[i] * p;
          final bool last = i == v.length - 1;
          c.drawRRect(
            RRect.fromRectAndCorners(
              Rect.fromLTWH(bw * 0.2 + i * bw * 1.4, 97 - bh, bw, bh),
              topLeft: const Radius.circular(4),
              topRight: const Radius.circular(4),
            ),
            fill(last && it.hot ? k.accent : (last ? k.ink : k.deep)),
          );
        }
        if (it.text.isNotEmpty) {
          say(
            it.text,
            Offset(w - bw * 0.7, 97 - 92 * v.last * p - 10),
            12,
            k.ink,
            serif: true,
            max: bw * 2.4,
          );
        }
      case Prop.chartUp || Prop.chartDown:
        final bool up = it.prop == Prop.chartUp;
        c.drawRect(const Rect.fromLTWH(0, 0, 3, 100), inkP);
        c.drawRect(Rect.fromLTWH(0, 97, w, 3), inkP);
        for (double y = 20; y < 95; y += 20) {
          c.drawRect(Rect.fromLTWH(6, y, w - 6, 1.2), fill(k.mid));
        }
        final List<Offset> pts = [
          for (int i = 0; i <= 6; i++)
            Offset(
              10 + (w - 20) * i / 6,
              up
                  ? 86 - 70 * math.pow(i / 6, 1.6) + (i.isOdd ? 6 : 0)
                  : 16 + 68 * math.pow(i / 6, 0.8) - (i.isOdd ? 6 : 0),
            ),
        ];
        final Path line = Path()..moveTo(pts.first.dx, pts.first.dy);
        final double upto = p * 6;
        Offset end = pts.first;
        for (int i = 1; i <= 6; i++) {
          final double f = (upto - (i - 1)).clamp(0.0, 1.0);
          if (f <= 0) break;
          end = Offset.lerp(pts[i - 1], pts[i], f)!;
          line.lineTo(end.dx, end.dy);
        }
        final Path area = Path.from(line)
          ..lineTo(end.dx, 97)
          ..lineTo(pts.first.dx, 97)
          ..close();
        c.drawPath(
          area,
          fill((it.hot ? k.accent : k.ink).withValues(alpha: 0.14)),
        );
        c.drawPath(line, stroke(it.hot ? k.accent : k.ink, 5));
        c.drawCircle(end, 6.5, fill(it.hot ? k.accent : k.ink));
        c.drawCircle(end, 2.6, paperP);
        if (it.text.isNotEmpty) {
          say(
            it.text,
            end + Offset(-8, up ? -14 : 14),
            13,
            k.ink,
            serif: true,
            max: w * 0.6,
          );
        }
      case Prop.arrowUp || Prop.arrowDown:
        c.save();
        if (it.prop == Prop.arrowDown) {
          c.translate(0, 100);
          c.scale(1, -1);
        }
        c.drawPath(
          Path()
            ..moveTo(w / 2, 0)
            ..lineTo(w, 46)
            ..lineTo(w * 0.68, 46)
            ..lineTo(w * 0.68, 100)
            ..lineTo(w * 0.32, 100)
            ..lineTo(w * 0.32, 46)
            ..lineTo(0, 46)
            ..close(),
          hotP,
        );
        c.restore();
      case Prop.stamp:
        c.save();
        c.translate(w / 2, 50);
        c.rotate(-10 * math.pi / 180);
        final double s = 1.4 - 0.4 * p;
        c.scale(s, s);
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: w * 0.92, height: 46),
            const Radius.circular(10),
          ),
          fill(it.hot ? k.accent : k.ink),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: w * 0.92 - 10,
              height: 36,
            ),
            const Radius.circular(7),
          ),
          stroke(k.paper.withValues(alpha: 0.5), 1.6),
        );
        c.restore();
        c.save();
        c.translate(w / 2, 50);
        c.rotate(-10 * math.pi / 180);
        say(
          it.text,
          Offset.zero,
          17,
          onHot,
          max: w * 0.8,
          spacing: 2,
          weight: FontWeight.w900,
        );
        c.restore();
      case Prop.ban:
        final Offset o = Offset(w / 2, 50);
        c.drawCircle(o, 48, fill(k.accent));
        c.drawCircle(o, 34, fill(k.paper));
        c.save();
        c.translate(o.dx, o.dy);
        c.rotate(math.pi / 4);
        c.drawRect(const Rect.fromLTWH(-42, -7, 84, 14), fill(k.accent));
        c.restore();
      case Prop.check:
        final Offset o = Offset(w / 2, 50);
        c.drawCircle(o, 48, fill(it.hot ? k.accent : k.ink));
        c.drawPath(
          Path()
            ..moveTo(w / 2 - 22, 52)
            ..lineTo(w / 2 - 6, 67)
            ..lineTo(w / 2 + 24, 34),
          stroke(k.paper, 10),
        );
      case Prop.cross:
        final Offset o = Offset(w / 2, 50);
        c.drawCircle(o, 48, fill(it.hot ? k.ink : k.accent));
        final Paint x = stroke(k.paper, 10);
        c.drawLine(o + const Offset(-18, -18), o + const Offset(18, 18), x);
        c.drawLine(o + const Offset(18, -18), o + const Offset(-18, 18), x);
      case Prop.question:
        c.drawCircle(Offset(w / 2, 52), 46, fill(it.hot ? k.accent : k.ink));
        say('?', Offset(w / 2, 54), 64, onHot, serif: true, max: w);
      case Prop.eye:
        final Path almond = Path()
          ..moveTo(0, 50)
          ..quadraticBezierTo(w / 2, -6, w, 50)
          ..quadraticBezierTo(w / 2, 106, 0, 50)
          ..close();
        c.drawPath(almond, fill(it.hot ? k.accent : k.ink));
        final Path white = Path()
          ..moveTo(w * 0.08, 50)
          ..quadraticBezierTo(w / 2, 6, w * 0.92, 50)
          ..quadraticBezierTo(w / 2, 94, w * 0.08, 50)
          ..close();
        c.drawPath(white, paperP);
        final double look = math.sin(drift * math.pi * 2) * 8;
        c.drawCircle(Offset(w / 2 + look, 50), 24, fill(k.cool));
        c.drawCircle(Offset(w / 2 + look, 50), 11, inkP);
        c.drawCircle(Offset(w / 2 + look + 6, 44), 4, paperP);
      case Prop.magnifier:
        c.drawLine(const Offset(62, 62), Offset(w - 4, 96), stroke(k.ink, 14));
        c.drawCircle(const Offset(40, 40), 36, inkP);
        c.drawCircle(const Offset(40, 40), 27, fill(k.paper));
        c.drawCircle(const Offset(32, 32), 8, fill(k.soft));
      case Prop.snail:
        final Color shell = it.hot ? k.accent : k.deep;
        c.drawRRect(rr(w * 0.08, 76, w * 0.88, 22, 11), fill(k.mid));
        c.drawLine(
          Offset(w * 0.86, 78),
          Offset(w * 0.92, 56),
          stroke(k.mid, 4),
        );
        c.drawLine(Offset(w * 0.8, 78), Offset(w * 0.82, 58), stroke(k.mid, 4));
        c.drawCircle(Offset(w * 0.92, 55), 4, inkP);
        c.drawCircle(Offset(w * 0.82, 57), 4, inkP);
        c.drawCircle(Offset(w * 0.42, 50), 38, fill(shell));
        final Path spiral = Path();
        for (double a = 0; a < math.pi * 5; a += 0.2) {
          final double r = 34 * a / (math.pi * 5);
          final Offset q = Offset(
            w * 0.42 + math.cos(a) * r,
            50 + math.sin(a) * r,
          );
          a == 0 ? spiral.moveTo(q.dx, q.dy) : spiral.lineTo(q.dx, q.dy);
        }
        c.drawPath(spiral, stroke(k.paper.withValues(alpha: 0.7), 4));
      case Prop.tree:
        c.drawRect(Rect.fromLTWH(w * 0.42, 60, w * 0.16, 40), fill(k.deep));
        c.drawCircle(
          Offset(w * 0.5, 36),
          w * 0.44,
          fill(it.hot ? k.accent : k.ink),
        );
        c.drawCircle(
          Offset(w * 0.3, 54),
          w * 0.28,
          fill(it.hot ? k.accent : k.ink),
        );
        c.drawCircle(
          Offset(w * 0.72, 52),
          w * 0.3,
          fill(it.hot ? k.accent : k.ink),
        );
        c.drawCircle(
          Offset(w * 0.4, 26),
          w * 0.1,
          fill(k.paper.withValues(alpha: 0.25)),
        );
      case Prop.rice:
        for (int i = 0; i < 7; i++) {
          final double x = w * (0.08 + i * 0.14);
          final double sway = math.sin(drift * math.pi * 2 + i) * 4;
          final Paint stalk = stroke(i.isEven ? k.ink : k.deep, 3.2);
          c.drawLine(Offset(x, 100), Offset(x + sway, 24), stalk);
          c.drawLine(Offset(x, 70), Offset(x - 12, 46), stalk);
          c.drawLine(Offset(x, 64), Offset(x + 12, 40), stalk);
          for (int g = 0; g < 4; g++) {
            c.drawOval(
              Rect.fromCenter(
                center: Offset(x + sway + 4, 24.0 + g * 7),
                width: 6,
                height: 9,
              ),
              fill(it.hot ? k.accent : k.deep),
            );
          }
        }
      case Prop.bug:
        final Color b = it.hot ? k.accent : k.ink;
        final Paint leg = stroke(b, 4);
        for (int i = 0; i < 3; i++) {
          final double x = w * (0.32 + i * 0.16);
          c.drawLine(Offset(x, 60), Offset(x - 12, 92), leg);
          c.drawLine(Offset(x, 60), Offset(x + 10, 94), leg);
        }
        c.drawOval(Rect.fromLTWH(w * 0.18, 30, w * 0.66, 46), fill(b));
        c.drawCircle(Offset(w * 0.86, 50), 14, fill(b));
        c.drawLine(Offset(w * 0.9, 38), Offset(w, 16), leg);
        c.drawPath(
          Path()
            ..moveTo(w * 0.3, 34)
            ..quadraticBezierTo(w * 0.5, 4, w * 0.76, 30)
            ..close(),
          fill(k.paper.withValues(alpha: 0.6)),
        );
      case Prop.ship:
        c.drawPath(
          Path()
            ..moveTo(0, 70)
            ..lineTo(w, 70)
            ..lineTo(w * 0.86, 98)
            ..lineTo(w * 0.12, 98)
            ..close(),
          fill(it.hot ? k.accent : k.ink),
        );
        for (final double x in [w * 0.32, w * 0.62]) {
          c.drawRect(Rect.fromLTWH(x - 2, 4, 4, 66), inkP);
          c.drawPath(
            Path()
              ..moveTo(x + 3, 8)
              ..quadraticBezierTo(x + w * 0.22, 34, x + 3, 64)
              ..close(),
            paperP,
          );
        }
        for (double x = w * 0.2; x < w * 0.85; x += w * 0.12) {
          c.drawCircle(Offset(x, 80), 3, paperP);
        }
      case Prop.shuttle:
        // Flame first, flickering.
        final double f = 1 + math.sin(drift * math.pi * 16) * 0.1;
        c.drawPath(
          Path()
            ..moveTo(w * 0.3, 86)
            ..quadraticBezierTo(w * 0.5, 86 + 30 * f, w * 0.7, 86)
            ..close(),
          fill(k.accent),
        );
        c.drawRRect(rr(w * 0.38, 0, w * 0.24, 88, 12), fill(k.paper));
        c.drawRRect(rr(w * 0.08, 18, w * 0.14, 70, 7), fill(k.deep));
        c.drawRRect(rr(w * 0.78, 18, w * 0.14, 70, 7), fill(k.deep));
        c.drawPath(
          Path()
            ..moveTo(w * 0.5, 30)
            ..lineTo(w * 0.62, 50)
            ..lineTo(w * 0.62, 84)
            ..lineTo(w * 0.38, 84)
            ..lineTo(w * 0.38, 50)
            ..close(),
          inkP,
        );
        if (it.hot) {
          c.drawRect(Rect.fromLTWH(w * 0.08, 60, w * 0.14, 6), fill(k.accent));
        }
      case Prop.thermometer:
        final double lvl = (it.n.toDouble()).clamp(0.05, 1.0) * p;
        c.drawRRect(rr(w * 0.2, 0, w * 0.6, 80, w * 0.3), paperP);
        c.drawCircle(Offset(w / 2, 84), w * 0.48, paperP);
        c.drawCircle(
          Offset(w / 2, 84),
          w * 0.34,
          fill(it.hot ? k.accent : k.cool),
        );
        c.drawRRect(
          rr(w * 0.36, 80 - 70 * lvl, w * 0.28, 70 * lvl + 4, w * 0.14),
          fill(it.hot ? k.accent : k.cool),
        );
      case Prop.bottle:
        c.drawRRect(rr(w * 0.32, 0, w * 0.36, 10, 2), fill(k.deep));
        c.drawRRect(
          rr(w * 0.36, 8, w * 0.28, 22, 2),
          fill(it.hot ? k.accent : k.ink),
        );
        c.drawRRect(rr(0, 26, w, 74, w * 0.3), fill(it.hot ? k.accent : k.ink));
        c.drawRRect(rr(w * 0.1, 50, w * 0.8, 28, 3), paperP);
        say(it.text, Offset(w / 2, 64), 8, k.ink, max: w * 0.74);
      case Prop.lemon:
        c.drawOval(
          Rect.fromLTWH(4, 20, w - 8, 76),
          fill(it.hot ? k.accent : k.ink),
        );
        c.drawCircle(Offset(w - 6, 58), 6, fill(it.hot ? k.accent : k.ink));
        c.drawCircle(const Offset(6, 58), 6, fill(it.hot ? k.accent : k.ink));
        c.drawPath(
          Path()
            ..moveTo(w * 0.5, 22)
            ..quadraticBezierTo(w * 0.7, 0, w * 0.86, 8)
            ..quadraticBezierTo(w * 0.7, 26, w * 0.5, 22),
          fill(k.deep),
        );
        c.drawOval(
          Rect.fromLTWH(w * 0.22, 34, w * 0.22, 14),
          fill(k.paper.withValues(alpha: 0.3)),
        );
      case Prop.microbe:
        final Color b = it.hot ? k.accent : k.ink;
        final Paint tail = stroke(b, 3);
        for (int i = 0; i < 6; i++) {
          final double a = i / 6 * math.pi * 2 + drift * 2;
          final Offset s =
              Offset(w / 2, 52) + Offset(math.cos(a) * 34, math.sin(a) * 28);
          final Offset e =
              s + Offset(math.cos(a + 0.5) * 16, math.sin(a + 0.5) * 16);
          c.drawLine(s, e, tail);
        }
        c.drawOval(
          Rect.fromCenter(center: Offset(w / 2, 52), width: 76, height: 60),
          fill(b),
        );
        c.drawCircle(
          Offset(w / 2 - 12, 46),
          8,
          fill(k.paper.withValues(alpha: 0.6)),
        );
        c.drawCircle(
          Offset(w / 2 + 14, 58),
          5,
          fill(k.paper.withValues(alpha: 0.6)),
        );
      case Prop.scissors:
        final double open = 0.35 + math.sin(drift * math.pi * 6) * 0.08;
        for (final int sgn in [1, -1]) {
          c.save();
          c.translate(w / 2, 52);
          c.rotate(sgn * open);
          c.drawRRect(rr(-6, -52, 12, 56, 6), fill(k.deep));
          c.drawCircle(
            const Offset(0, 26),
            14,
            fill(it.hot ? k.accent : k.ink),
          );
          c.drawCircle(const Offset(0, 26), 7, fill(k.ground));
          c.restore();
        }
        c.drawCircle(Offset(w / 2, 52), 4, paperP);
      case Prop.chair:
        c.drawRRect(
          rr(w * 0.2, 0, w * 0.6, 48, 12),
          fill(it.hot ? k.accent : k.ink),
        );
        c.drawRRect(
          rr(w * 0.08, 44, w * 0.84, 18, 8),
          fill(it.hot ? k.accent : k.ink),
        );
        c.drawRect(Rect.fromLTWH(w * 0.44, 62, w * 0.12, 28), deepP);
        c.drawRRect(rr(w * 0.18, 90, w * 0.64, 10, 4), deepP);
      case Prop.record:
        final Offset o = Offset(w / 2, 50);
        c.drawCircle(o, 49, inkP);
        final Paint groove = stroke(k.deep, 1.2);
        for (double r = 22; r < 46; r += 4) {
          c.drawCircle(o, r, groove);
        }
        c.drawCircle(o, 17, fill(it.hot ? k.accent : k.paper));
        c.drawCircle(o, 3, inkP);
        final double a = drift * math.pi * 2;
        c.drawArc(
          Rect.fromCircle(center: o, radius: 40),
          a,
          0.6,
          false,
          stroke(k.paper.withValues(alpha: 0.35), 4),
        );
      case Prop.camera:
        for (final double x in [w * 0.28, w * 0.58]) {
          c.drawCircle(Offset(x, 20), 19, fill(k.deep));
          c.drawCircle(Offset(x, 20), 6, paperP);
        }
        c.drawRRect(
          rr(0, 38, w * 0.78, 54, 8),
          fill(it.hot ? k.accent : k.ink),
        );
        c.drawPath(
          Path()
            ..moveTo(w * 0.78, 56)
            ..lineTo(w, 42)
            ..lineTo(w, 88)
            ..lineTo(w * 0.78, 74)
            ..close(),
          fill(k.deep),
        );
        c.drawCircle(Offset(w * 0.2, 56), 6, fill(k.accent));
      case Prop.ball:
        c.drawCircle(Offset(w / 2, 50), 48, paperP);
        final Paint seam = stroke(k.accent, 3);
        c.drawArc(
          Rect.fromCircle(center: Offset(w / 2 - 62, 50), radius: 50),
          -0.8,
          1.6,
          false,
          seam,
        );
        c.drawArc(
          Rect.fromCircle(center: Offset(w / 2 + 62, 50), radius: 50),
          math.pi - 0.8,
          1.6,
          false,
          seam,
        );
      case Prop.bike:
        final Paint frame = stroke(it.hot ? k.accent : k.ink, 5);
        final Paint tyre = stroke(k.ink, 6);
        c.drawCircle(Offset(w * 0.2, 74), 24, tyre);
        c.drawCircle(Offset(w * 0.8, 74), 24, tyre);
        c.drawPath(
          Path()
            ..moveTo(w * 0.2, 74)
            ..lineTo(w * 0.42, 40)
            ..lineTo(w * 0.72, 40)
            ..lineTo(w * 0.8, 74)
            ..moveTo(w * 0.42, 40)
            ..lineTo(w * 0.5, 74)
            ..lineTo(w * 0.72, 40)
            ..moveTo(w * 0.5, 74)
            ..lineTo(w * 0.2, 74),
          frame,
        );
        c.drawLine(Offset(w * 0.42, 40), Offset(w * 0.38, 28), frame);
        c.drawLine(
          Offset(w * 0.32, 28),
          Offset(w * 0.46, 28),
          stroke(k.ink, 7),
        );
        c.drawLine(Offset(w * 0.72, 40), Offset(w * 0.76, 22), frame);
      case Prop.cell:
        c.drawRect(Rect.fromLTWH(0, 0, w, 100), fill(k.deep));
        c.drawRect(Rect.fromLTWH(6, 10, w - 12, 90), fill(k.soft));
        for (double x = 10; x < w - 6; x += 12) {
          c.drawRRect(rr(x, 6, 5, 94, 2.5), inkP);
        }
        c.drawRect(Rect.fromLTWH(0, 40, w, 6), inkP);
      case Prop.syringe:
        c.drawRRect(rr(w * 0.12, 34, w * 0.6, 32, 6), paperP);
        c.drawRRect(
          rr(w * 0.14, 38, w * 0.4 * (0.4 + 0.6 * p), 24, 4),
          fill(it.hot ? k.accent : k.cool),
        );
        c.drawRect(Rect.fromLTWH(0, 46, w * 0.12, 8), inkP);
        c.drawRect(Rect.fromLTWH(0, 30, 6, 40), inkP);
        c.drawRect(Rect.fromLTWH(w * 0.72, 44, w * 0.08, 12), inkP);
        c.drawRect(Rect.fromLTWH(w * 0.8, 48, w * 0.2, 3), inkP);
        for (int i = 1; i < 6; i++) {
          c.drawRect(Rect.fromLTWH(w * 0.12 + i * w * 0.1, 34, 2, 10), inkP);
        }
      case Prop.pills:
        for (int i = 0; i < 3; i++) {
          c.save();
          c.translate(w * (0.22 + i * 0.28), 60 + (i.isOdd ? -14 : 8));
          c.rotate((i - 1) * 0.6);
          c.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset.zero, width: 26, height: 60),
              const Radius.circular(13),
            ),
            paperP,
          );
          c.drawRRect(
            RRect.fromRectAndCorners(
              const Rect.fromLTWH(-13, 0, 26, 30),
              bottomLeft: const Radius.circular(13),
              bottomRight: const Radius.circular(13),
            ),
            fill(it.hot ? k.accent : k.ink),
          );
          c.restore();
        }
      case Prop.laptop:
        c.drawRRect(rr(w * 0.1, 0, w * 0.8, 74, 6), inkP);
        c.drawRRect(rr(w * 0.14, 5, w * 0.72, 62, 3), paperP);
        c.drawRRect(rr(0, 76, w, 12, 5), fill(k.deep));
        if (it.text.isNotEmpty) {
          say(
            it.text,
            Offset(w / 2, 36),
            13,
            it.hot ? k.accent : k.ink,
            serif: true,
            max: w * 0.62,
          );
        }
      case Prop.balance:
        final double tip = (it.n.toDouble() - 1).clamp(-1.0, 1.0) * 0.2 * p;
        c.drawRect(Rect.fromLTWH(w / 2 - 3, 14, 6, 80), inkP);
        c.drawRRect(rr(w * 0.3, 92, w * 0.4, 8, 3), inkP);
        c.save();
        c.translate(w / 2, 18);
        c.rotate(tip);
        c.drawRect(Rect.fromLTWH(-w * 0.46, -2.5, w * 0.92, 5), inkP);
        for (final int s in [-1, 1]) {
          final double x = s * w * 0.4;
          c.drawLine(Offset(x, 0), Offset(x - 16, 38), stroke(k.deep, 2));
          c.drawLine(Offset(x, 0), Offset(x + 16, 38), stroke(k.deep, 2));
          c.drawPath(
            Path()
              ..moveTo(x - 22, 38)
              ..quadraticBezierTo(x, 56, x + 22, 38)
              ..close(),
            fill(s == 1 && it.hot ? k.accent : k.ink),
          );
        }
        c.restore();
      case Prop.gavel:
        c.save();
        c.translate(w * 0.5, 40);
        c.rotate(-0.5 + 0.5 * p);
        c.drawRRect(rr(-4, -6, w * 0.5, 10, 4), fill(k.deep));
        c.drawRRect(rr(-30, -24, 26, 46, 6), fill(it.hot ? k.accent : k.ink));
        c.restore();
        c.drawRRect(rr(w * 0.08, 84, w * 0.56, 14, 5), inkP);
      case Prop.hand:
        final Color h = it.hot ? k.accent : k.ink;
        c.drawRRect(rr(w * 0.14, 40, w * 0.72, 56, 18), fill(h));
        for (int i = 0; i < 4; i++) {
          c.drawRRect(
            rr(
              w * (0.16 + i * 0.18),
              6.0 + (i == 0 || i == 3 ? 10 : 0),
              w * 0.15,
              50,
              8,
            ),
            fill(h),
          );
        }
        c.save();
        c.translate(w * 0.14, 64);
        c.rotate(-0.7);
        c.drawRRect(rr(-8, -34, 16, 40, 8), fill(h));
        c.restore();
        if (p < 1 || true) {
          final Paint motion = stroke(k.mid, 3);
          for (int i = 0; i < 3; i++) {
            c.drawLine(
              Offset(w + 6, 30.0 + i * 16),
              Offset(w + 22, 30.0 + i * 16),
              motion,
            );
          }
        }
      case Prop.plane:
        c.drawRRect(rr(0, 40, w, 20, 10), fill(it.hot ? k.accent : k.ink));
        c.drawPath(
          Path()
            ..moveTo(w * 0.4, 46)
            ..lineTo(w * 0.62, 46)
            ..lineTo(w * 0.48, 92)
            ..lineTo(w * 0.38, 92)
            ..close(),
          fill(k.deep),
        );
        c.drawPath(
          Path()
            ..moveTo(w * 0.04, 42)
            ..lineTo(w * 0.1, 16)
            ..lineTo(w * 0.18, 16)
            ..lineTo(w * 0.2, 42)
            ..close(),
          fill(k.deep),
        );
        for (double x = w * 0.3; x < w * 0.86; x += w * 0.07) {
          c.drawCircle(Offset(x, 48), 2.4, paperP);
        }
      case Prop.sun:
        final Offset o = Offset(w / 2, 50);
        final Paint ray = stroke(it.hot ? k.accent : k.ink, 5);
        for (int i = 0; i < 12; i++) {
          final double a = i / 12 * math.pi * 2 + drift * 0.5;
          c.drawLine(
            o + Offset(math.cos(a), math.sin(a)) * 36,
            o + Offset(math.cos(a), math.sin(a)) * 48,
            ray,
          );
        }
        c.drawCircle(o, 28, fill(it.hot ? k.accent : k.ink));
      case Prop.cloud:
        final Paint cl = fill(it.hot ? k.accent : k.paper);
        c.drawCircle(Offset(w * 0.3, 62), 26, cl);
        c.drawCircle(Offset(w * 0.55, 44), 34, cl);
        c.drawCircle(Offset(w * 0.78, 64), 24, cl);
        c.drawRRect(rr(w * 0.12, 58, w * 0.8, 30, 15), cl);
      case Prop.globe:
        final Offset o = Offset(w / 2, 50);
        c.drawCircle(o, 48, fill(k.cool));
        final Paint land = fill(k.paper.withValues(alpha: 0.85));
        c.save();
        c.clipPath(Path()..addOval(Rect.fromCircle(center: o, radius: 48)));
        final double sh = drift * 30;
        c.drawOval(Rect.fromLTWH(10 + sh, 18, 36, 28), land);
        c.drawOval(Rect.fromLTWH(48 + sh, 40, 30, 40), land);
        c.drawOval(Rect.fromLTWH(-40 + sh, 54, 34, 26), land);
        c.restore();
        final Paint line = stroke(k.ink.withValues(alpha: 0.4), 1.5);
        c.drawOval(Rect.fromCenter(center: o, width: 40, height: 96), line);
        c.drawLine(o - const Offset(48, 0), o + const Offset(48, 0), line);
      case Prop.tv:
        c.drawRRect(rr(0, 12, w, 76, 10), inkP);
        c.drawRRect(rr(8, 20, w - 32, 60, 6), fill(k.paper));
        c.drawCircle(Offset(w - 12, 34), 4, fill(k.accent));
        c.drawCircle(Offset(w - 12, 48), 4, fill(k.mid));
        c.drawLine(Offset(w * 0.35, 12), Offset(w * 0.25, 0), stroke(k.ink, 3));
        c.drawLine(Offset(w * 0.35, 12), Offset(w * 0.45, 0), stroke(k.ink, 3));
        c.drawRect(Rect.fromLTWH(w * 0.2, 88, w * 0.1, 12), inkP);
        c.drawRect(Rect.fromLTWH(w * 0.7, 88, w * 0.1, 12), inkP);
        if (it.text.isNotEmpty) {
          say(
            it.text,
            Offset((w - 24) / 2 + 4, 50),
            13,
            it.hot ? k.accent : k.ink,
            serif: true,
            max: w - 44,
          );
        }
      case Prop.iceberg:
        c.drawPath(
          Path()
            ..moveTo(0, 100)
            ..lineTo(w * 0.22, 40)
            ..lineTo(w * 0.36, 52)
            ..lineTo(w * 0.52, 6)
            ..lineTo(w * 0.7, 46)
            ..lineTo(w * 0.82, 36)
            ..lineTo(w, 100)
            ..close(),
          paperP,
        );
        c.drawPath(
          Path()
            ..moveTo(w * 0.52, 6)
            ..lineTo(w * 0.7, 46)
            ..lineTo(w * 0.6, 100)
            ..lineTo(w * 0.48, 100)
            ..close(),
          fill(k.soft),
        );
      case Prop.envelope:
        c.drawRRect(rr(0, 20, w, 70, 6), paperP);
        c.drawPath(
          Path()
            ..moveTo(0, 22)
            ..lineTo(w / 2, 62)
            ..lineTo(w, 22),
          stroke(k.mid, 4),
        );
        c.drawCircle(Offset(w / 2, 62), 9, fill(it.hot ? k.accent : k.ink));
      case Prop.heart:
        final Path h = Path()
          ..moveTo(w / 2, 96)
          ..cubicTo(-w * 0.2, 50, w * 0.16, -14, w / 2, 24)
          ..cubicTo(w * 0.84, -14, w * 1.2, 50, w / 2, 96)
          ..close();
        final double beat = 1 + math.sin(drift * math.pi * 8) * 0.03;
        c.save();
        c.translate(w / 2, 55);
        c.scale(beat, beat);
        c.translate(-w / 2, -55);
        c.drawPath(h, fill(it.hot ? k.accent : k.ink));
        c.restore();
      case Prop.trophy:
        final Color g = it.hot ? k.accent : k.ink;
        c.drawPath(
          Path()
            ..moveTo(w * 0.16, 4)
            ..lineTo(w * 0.84, 4)
            ..quadraticBezierTo(w * 0.84, 58, w * 0.5, 62)
            ..quadraticBezierTo(w * 0.16, 58, w * 0.16, 4)
            ..close(),
          fill(g),
        );
        c.drawCircle(Offset(w * 0.1, 22), 12, stroke(g, 5));
        c.drawCircle(Offset(w * 0.9, 22), 12, stroke(g, 5));
        c.drawRect(Rect.fromLTWH(w * 0.44, 60, w * 0.12, 22), fill(g));
        c.drawRRect(rr(w * 0.22, 82, w * 0.56, 16, 4), fill(k.deep));
        say(it.text, Offset(w / 2, 28), 16, k.paper, serif: true, max: w * 0.5);
      case Prop.coinflip:
        final double spin = math.cos((p * 3 + drift) * math.pi * 2);
        c.drawLine(Offset(w * 0.2, 96), Offset(w * 0.3, 70), stroke(k.mid, 3));
        c.drawLine(Offset(w * 0.8, 96), Offset(w * 0.7, 70), stroke(k.mid, 3));
        c.drawOval(
          Rect.fromCenter(
            center: Offset(w / 2, 40),
            width: 70,
            height: 70 * spin.abs().clamp(0.15, 1.0),
          ),
          fill(it.hot ? k.accent : k.ink),
        );
        if (spin.abs() > 0.6) {
          say(
            spin > 0 ? 'H' : 'T',
            Offset(w / 2, 41),
            28,
            k.paper,
            serif: true,
          );
        }
      case Prop.bed:
        c.drawRRect(rr(0, 30, 10, 70, 3), fill(k.deep));
        c.drawRRect(rr(w - 10, 50, 10, 50, 3), fill(k.deep));
        c.drawRRect(rr(0, 62, w, 22, 5), fill(k.ink));
        c.drawRRect(rr(14, 46, w * 0.22, 18, 8), paperP);
        c.drawRRect(
          rr(w * 0.3, 50, w * 0.66, 14, 6),
          fill(it.hot ? k.accent : k.mid),
        );
      case Prop.door:
        c.drawRRect(rr(0, 0, w, 100, 4), fill(k.deep));
        c.drawRRect(rr(6, 6, w - 12, 94, 3), fill(it.hot ? k.accent : k.ink));
        c.drawRRect(rr(14, 14, w - 28, 30, 3), fill(k.deep));
        c.drawRRect(rr(14, 52, w - 28, 40, 3), fill(k.deep));
        c.drawCircle(Offset(w - 16, 56), 4, paperP);
      case Prop.kimono:
        final Path robe = Path()
          ..moveTo(w * 0.3, 4)
          ..lineTo(w * 0.7, 4)
          ..lineTo(w, 30)
          ..lineTo(w * 0.86, 46)
          ..lineTo(w * 0.78, 40)
          ..lineTo(w * 0.8, 100)
          ..lineTo(w * 0.2, 100)
          ..lineTo(w * 0.22, 40)
          ..lineTo(w * 0.14, 46)
          ..lineTo(0, 30)
          ..close();
        c.drawPath(robe, fill(k.deep));
        // Sober stripes outside.
        c.save();
        c.clipPath(robe);
        for (double x = 0; x < w; x += 9) {
          c.drawRect(
            Rect.fromLTWH(x, 0, 3, 100),
            fill(k.ink.withValues(alpha: 0.35)),
          );
        }
        c.restore();
        // The lavish lining at the opening.
        c.drawPath(
          Path()
            ..moveTo(w * 0.36, 4)
            ..lineTo(w * 0.64, 4)
            ..lineTo(w * 0.56, 100)
            ..lineTo(w * 0.44, 100)
            ..close(),
          fill(it.hot ? k.accent : k.paper),
        );
        if (it.hot) {
          for (int i = 0; i < 5; i++) {
            c.drawCircle(Offset(w * 0.5, 16.0 + i * 18), 3, fill(k.paper));
          }
        }
        c.drawRect(Rect.fromLTWH(w * 0.21, 50, w * 0.58, 10), inkP);
      case Prop.lantern:
        c.drawRect(Rect.fromLTWH(w * 0.46, 0, w * 0.08, 10), inkP);
        c.drawRRect(rr(w * 0.2, 8, w * 0.6, 8, 3), inkP);
        c.drawOval(
          Rect.fromLTWH(0, 12, w, 78),
          fill(it.hot ? k.accent : k.ink),
        );
        for (double y = 26; y < 84; y += 12) {
          c.drawLine(
            Offset(w * 0.06, y),
            Offset(w * 0.94, y),
            stroke(k.deep, 1.5),
          );
        }
        c.drawRRect(rr(w * 0.2, 86, w * 0.6, 8, 3), inkP);
      case Prop.drop:
        c.drawPath(
          Path()
            ..moveTo(w / 2, 0)
            ..quadraticBezierTo(w, 58, w * 0.92, 70)
            ..arcToPoint(
              Offset(w * 0.08, 70),
              radius: Radius.circular(w * 0.46),
            )
            ..quadraticBezierTo(0, 58, w / 2, 0)
            ..close(),
          fill(it.hot ? k.accent : k.ink),
        );
        c.drawOval(
          Rect.fromLTWH(w * 0.26, 52, w * 0.16, 22),
          fill(k.paper.withValues(alpha: 0.35)),
        );
      case Prop.counter:
        final double v = it.from + (it.n - it.from) * p;
        final bool whole =
            it.n == it.n.roundToDouble() && it.from == it.from.roundToDouble();
        final String num = whole ? _grouped(v.round()) : v.toStringAsFixed(1);
        c.drawRRect(rr(0, 0, w, 100, 14), fill(k.paper));
        say(
          '${it.pre}$num${it.post}',
          Offset(w / 2, it.text.isEmpty ? 50 : 44),
          46,
          k.ink,
          serif: true,
          max: w - 24,
        );
        if (it.text.isNotEmpty) {
          c.drawRect(
            Rect.fromLTWH(w / 2 - 10, 70, 20, 1.5),
            fill(k.ink.withValues(alpha: 0.35)),
          );
          say(
            it.text.toUpperCase(),
            Offset(w / 2, 84),
            8.5,
            k.ink.withValues(alpha: 0.65),
            spacing: 1.6,
            max: w - 22,
          );
        }
      case Prop.label:
        c.drawRRect(rr(0, 30, w, 50, 25), fill(it.hot ? k.accent : k.paper));
        say(
          it.text,
          Offset(w / 2, 55),
          20,
          it.hot ? k.onAccent : k.ink,
          serif: true,
          max: w - 24,
        );
    }
  }

  static String _grouped(int v) {
    final String s = v.abs().toString();
    // Years and small counts are set plain: 1795, not 1,795.
    if (v.abs() < 10000) return v.toString();
    final StringBuffer b = StringBuffer(v < 0 ? '-' : '');
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
      b.write(s[i]);
    }
    return b.toString();
  }
}

/// A frame's drawing, drawn in as it arrives and drifting while it is up;
/// still, and drawn whole at once, with animations off.
class StoryArtView extends StatefulWidget {
  const StoryArtView({
    super.key,
    required this.art,
    required this.ground,
    required this.ink,
    this.still = false,
  });

  final StoryArt art;
  final Color ground;
  final Color ink;

  /// Drawn whole, at once, and never moving: a cover.
  final bool still;

  @override
  State<StoryArtView> createState() => _StoryArtViewState();
}

class _StoryArtViewState extends State<StoryArtView>
    with TickerProviderStateMixin {
  late final AnimationController _in = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  );
  bool _calm = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _calm = widget.still || MediaQuery.disableAnimationsOf(context);
    _play();
  }

  @override
  void didUpdateWidget(StoryArtView old) {
    super.didUpdateWidget(old);
    if (!identical(old.art, widget.art)) _play(again: true);
  }

  void _play({bool again = false}) {
    if (_calm) {
      _in.value = 1;
      _drift.stop();
      return;
    }
    if (again || _in.value == 0) _in.forward(from: 0);
    // No ambient loop: one gentle entrance, then the frame holds still.
  }

  @override
  void dispose() {
    _in.dispose();
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ArtInk tones = ArtInk.of(widget.ground, widget.ink);
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: Listenable.merge([_in, _drift]),
          builder: (context, _) => CustomPaint(
            size: Size.infinite,
            painter: StoryArtPainter(
              art: widget.art,
              tones: tones,
              t: _in.value,
              drift: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}
