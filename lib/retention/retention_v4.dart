// Design only, round four, per the owner's verdict on each screen. Not
// wired into the app yet.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/topics.dart';
import '../theme.dart';
import 'fx.dart' show fitRing, mix;
import 'retention_screens.dart' show Chunky, kHistory, kScience, kSpace, kSport, kPsych, darker;
import 'retention_v3.dart' show Page3, back;
import 'subject_level.dart';

// ============================================ 1. Storia path, backdrop

/// History in one line drawing, left to right: pyramid, temple, castle,
/// ship, factory. Stroked in the subject's colour, like an engraving.
class HistoryBand extends CustomPainter {
  final Color c;
  final double alpha;
  HistoryBand(this.c, {this.alpha = 0.55});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width, h = size.height, g = h - 2;
    final Paint s = Paint()
      ..color = c.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    // Ground.
    canvas.drawLine(Offset(0, g), Offset(w, g), s);
    // Pyramids.
    canvas.drawPath(Path()..moveTo(w * 0.02, g)..lineTo(w * 0.11, g - h * 0.55)..lineTo(w * 0.20, g), s);
    canvas.drawPath(Path()..moveTo(w * 0.14, g)..lineTo(w * 0.205, g - h * 0.36)..lineTo(w * 0.27, g), s);
    for (int i = 1; i < 5; i++) {
      final double y = g - h * 0.55 * i / 5;
      final double half = w * 0.09 * (1 - i / 5);
      canvas.drawLine(Offset(w * 0.11 - half, y), Offset(w * 0.11 + half, y), s..strokeWidth = 0.8);
    }
    s.strokeWidth = 1.6;
    // Temple.
    final double tl = w * 0.31, tr = w * 0.50, tt = g - h * 0.62;
    canvas.drawPath(Path()..moveTo(tl, tt + h * 0.14)..lineTo((tl + tr) / 2, tt)..lineTo(tr, tt + h * 0.14)..close(), s);
    canvas.drawLine(Offset(tl, tt + h * 0.19), Offset(tr, tt + h * 0.19), s);
    for (int i = 0; i < 5; i++) {
      final double x = tl + 6 + i * (tr - tl - 12) / 4;
      canvas.drawLine(Offset(x, tt + h * 0.21), Offset(x, g - 6), s);
    }
    canvas.drawLine(Offset(tl - 4, g - 4), Offset(tr + 4, g - 4), s);
    // Castle.
    final double cl = w * 0.56, cr = w * 0.72, ct = g - h * 0.5;
    final Path castle = Path()..moveTo(cl, g)..lineTo(cl, ct);
    for (int i = 0; i < 4; i++) {
      final double x = cl + i * (cr - cl) / 4;
      castle
        ..lineTo(x, ct - 8)
        ..lineTo(x + (cr - cl) / 8, ct - 8)
        ..lineTo(x + (cr - cl) / 8, ct)
        ..lineTo(x + (cr - cl) / 4, ct);
    }
    castle.lineTo(cr, g);
    canvas.drawPath(castle, s);
    canvas.drawPath(Path()..moveTo((cl + cr) / 2 - 9, g)..lineTo((cl + cr) / 2 - 9, g - 18)..arcToPoint(Offset((cl + cr) / 2 + 9, g - 18), radius: const Radius.circular(9))..lineTo((cl + cr) / 2 + 9, g), s);
    // Ship.
    final double sx = w * 0.79;
    canvas.drawPath(Path()..moveTo(sx, g - 14)..lineTo(sx + w * 0.16, g - 14)..lineTo(sx + w * 0.13, g - 2)..lineTo(sx + w * 0.03, g - 2)..close(), s);
    canvas.drawLine(Offset(sx + w * 0.08, g - 14), Offset(sx + w * 0.08, g - h * 0.7), s);
    canvas.drawPath(Path()..moveTo(sx + w * 0.08, g - h * 0.68)..quadraticBezierTo(sx + w * 0.15, g - h * 0.45, sx + w * 0.08, g - 20), s);
    canvas.drawPath(Path()..moveTo(sx + w * 0.08, g - h * 0.6)..quadraticBezierTo(sx + w * 0.02, g - h * 0.42, sx + w * 0.08, g - 22), s);
  }

  @override
  bool shouldRepaint(HistoryBand old) => false;
}

class PathV4 extends StatelessWidget {
  const PathV4({super.key});

  static const List<(int, String, IconData)> stops = [
    (4, 'Egitto', Icons.change_history_rounded),
    (5, 'Roma', Icons.account_balance_rounded),
    (6, 'Medioevo', Icons.castle_rounded),
    (7, 'Esplorazioni', Icons.sailing_rounded),
    (8, 'Rivoluzioni', Icons.flag_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final bool dark = p.isDark;
    final Color hue = kHistory;
    final SubjectLevel s = SubjectLevel('Storia', hue, 5, 21);
    // A surface tinted by the subject, deep at the top like a page's head.
    final Color top = dark ? const Color(0xFF1C1408) : const Color(0xFFFCEBCB);
    final Color ground = dark ? const Color(0xFF0D0B08) : const Color(0xFFF8F4EC);
    final Color off = dark ? const Color(0xFF221D16) : Colors.white;
    return Scaffold(
      backgroundColor: ground,
      body: LayoutBuilder(builder: (context, box) {
        final double W = box.maxWidth, H = box.maxHeight;
        const List<double> xs = [0.64, 0.32, 0.64, 0.34, 0.62];
        const List<double> ys = [0.82, 0.70, 0.585, 0.485, 0.395];
        Offset at(int i) => Offset(W * xs[i], H * ys[i]);
        return Stack(children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: H * 0.42,
            child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [top, ground]))),
          ),
          // The engraving: history as a skyline, under the title.
          Positioned(left: 24, right: 24, top: H * 0.215, height: 92, child: CustomPaint(painter: HistoryBand(legibleOn(hue, ground), alpha: dark ? 0.55 : 0.7))),
          Positioned.fill(
            child: CustomPaint(
              painter: _Road4([for (int i = 0; i < stops.length; i++) at(i)], hue, off, 1),
            ),
          ),
          for (int i = 0; i < stops.length; i++) _node(context, i, at(i), s, hue, off),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                back(context),
                const SizedBox(height: 18),
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Storia', style: AppText.body(size: 15, weight: FontWeight.w600, color: legibleOn(hue, top))),
                      Text('Livello 5', style: AppText.display(size: 44, height: 1.05, spacing: -1.2, color: p.ink)),
                    ]),
                  ),
                  Padding(padding: const EdgeInsets.only(bottom: 8), child: Text('${s.left} carte al Medioevo', style: AppText.body(size: 14, color: p.inkMuted))),
                ]),
                const Spacer(),
                Chunky('Continua con Roma', color: hue),
              ]),
            ),
          ),
        ]);
      }),
    );
  }

  Widget _node(BuildContext context, int i, Offset at, SubjectLevel s, Color hue, Color off) {
    final p = context.p;
    final (int lv, String era, IconData icon) = stops[i];
    final int state = lv < s.level ? 1 : lv == s.level ? 2 : 0;
    final double d = state == 2 ? 76 : 52;
    final bool right = at.dx < 200;
    final Widget disc = Container(
      width: d,
      height: d,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: state == 0 ? off : hue,
        boxShadow: [BoxShadow(color: state == 0 ? Colors.black.withValues(alpha: p.isDark ? 0.6 : 0.08) : darker(hue, 0.3), offset: const Offset(0, 5))],
      ),
      child: Icon(state == 1 ? Icons.check_rounded : icon, size: state == 2 ? 34 : 22, color: state == 0 ? p.inkFaint : inkOn(hue)),
    );
    final double nd = state == 2 ? 100 : d;
    final Widget node = state == 2 ? fitRing(100, s.progress, [hue, hue], 6, hue.withValues(alpha: 0.18), child: disc) : disc;
    return Positioned(
      left: right ? at.dx - nd / 2 : null,
      right: right ? null : MediaQuery.sizeOf(context).width - at.dx - nd / 2,
      top: at.dy - nd / 2,
      child: Row(mainAxisSize: MainAxisSize.min, textDirection: right ? TextDirection.ltr : TextDirection.rtl, children: [
        node,
        const SizedBox(width: 12),
        Column(crossAxisAlignment: right ? CrossAxisAlignment.start : CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
          Text(era, style: AppText.display(size: state == 2 ? 20 : 16, color: state == 0 ? p.inkMuted : p.ink)),
          Text(state == 2 ? '${s.done} di ${s.need} carte' : 'Livello $lv', style: AppText.body(size: 12, color: p.inkMuted)),
        ]),
      ]),
    );
  }
}

class _Road4 extends CustomPainter {
  final List<Offset> pts;
  final Color hue;
  final Color off;
  final int doneUntil;
  _Road4(this.pts, this.hue, this.off, this.doneUntil);

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < pts.length - 1; i++) {
      final Offset a = pts[i], b = pts[i + 1];
      final double my = (a.dy + b.dy) / 2;
      canvas.drawPath(
        Path()..moveTo(a.dx, a.dy)..cubicTo(a.dx, my, b.dx, my, b.dx, b.dy),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12
          ..strokeCap = StrokeCap.round
          ..color = i < doneUntil ? hue : off,
      );
    }
  }

  @override
  bool shouldRepaint(_Road4 old) => false;
}

// ============================================ 1c. end of day, rings

class DayEndV4 extends StatelessWidget {
  const DayEndV4({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final List<SubjectLevel> subs = [
      SubjectLevel('Storia', kHistory, 5, 29),
      SubjectLevel('Scienza', kScience, 3, 12),
      SubjectLevel('Spazio', kSpace, 2, 7),
    ];
    return Page3(children: [
      const SizedBox(height: 30),
      Text('Giovedì', style: AppText.body(size: 15, weight: FontWeight.w600, color: p.inkMuted)),
      const SizedBox(height: 4),
      Text('Hai letto tutte e cinque.', style: AppText.display(size: 34, height: 1.05, spacing: -1, color: p.ink)),
      const SizedBox(height: 34),
      Center(
        child: SizedBox(
          width: 230,
          height: 230,
          child: Stack(alignment: Alignment.center, children: [
            for (int i = 0; i < subs.length; i++)
              fitRing(230 - i * 54.0, subs[i].progress, [subs[i].color, subs[i].color], 22, subs[i].color.withValues(alpha: p.isDark ? 0.2 : 0.18)),
            Text('5/5', style: AppText.display(size: 34, color: p.ink)),
          ]),
        ),
      ),
      const SizedBox(height: 34),
      for (final s in subs) ...[
        Row(children: [
          Container(width: 12, height: 12, decoration: BoxDecoration(color: s.color, shape: BoxShape.circle)),
          const SizedBox(width: 12),
          Text(s.name, style: AppText.body(size: 17, weight: FontWeight.w700, color: p.ink)),
          const SizedBox(width: 8),
          Text('livello ${s.level}', style: AppText.body(size: 15, color: p.inkMuted)),
          const Spacer(),
          Text(s.left == 1 ? 'manca 1 carta' : 'mancano ${s.left} carte', style: AppText.body(size: 14, weight: FontWeight.w600, color: s.left == 1 ? legibleOn(s.color, p.surface) : p.inkMuted)),
        ]),
        const SizedBox(height: 16),
      ],
      const Spacer(),
      const Chunky('A domani'),
      const SizedBox(height: 6),
    ]);
  }
}

// ==================================================== 1d. level up

/// The subject's mark as a line drawing, large: here, a temple front.
class TempleMark extends CustomPainter {
  final Color c;
  TempleMark(this.c);

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width, h = size.height;
    final Paint s = Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(Path()..moveTo(w * 0.04, h * 0.3)..lineTo(w * 0.5, h * 0.02)..lineTo(w * 0.96, h * 0.3)..close(), s);
    canvas.drawCircle(Offset(w * 0.5, h * 0.2), h * 0.05, s);
    canvas.drawRect(Rect.fromLTRB(w * 0.04, h * 0.34, w * 0.96, h * 0.42), s);
    for (int i = 0; i < 6; i++) {
      final double x = w * 0.1 + i * w * 0.8 / 5;
      canvas.drawRect(Rect.fromCenter(center: Offset(x, h * 0.66), width: w * 0.055, height: h * 0.4), s);
    }
    canvas.drawRect(Rect.fromLTRB(w * 0.02, h * 0.88, w * 0.98, h * 0.94), s);
    canvas.drawLine(Offset(0, h * 0.99), Offset(w, h * 0.99), s);
  }

  @override
  bool shouldRepaint(TempleMark old) => false;
}

/// Confetti falling: narrow papers in tints of one colour, tilted, more at
/// the top, thinning as they fall.
class FallingConfetti extends CustomPainter {
  final Color c;
  FallingConfetti(this.c);

  @override
  void paint(Canvas canvas, Size size) {
    final math.Random r = math.Random(11);
    final List<Color> tints = [c, mix(c, Colors.white, 0.35), mix(c, Colors.white, 0.65), darker(c, 0.15)];
    for (int i = 0; i < 60; i++) {
      final double y = math.pow(r.nextDouble(), 1.6) * size.height * 0.3;
      final double x = r.nextDouble() * size.width;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(r.nextDouble() * math.pi);
      final double w = 9 + r.nextDouble() * 7;
      final double h = 4 + r.nextDouble() * 2.5;
      // Seen edge-on or flat: a paper turning as it falls.
      final double turn = 0.3 + r.nextDouble() * 0.7;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: w * turn, height: h), const Radius.circular(1)),
        Paint()..color = tints[i % tints.length].withValues(alpha: 1 - y / size.height * 1.6),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(FallingConfetti old) => false;
}

class LevelUpV4 extends StatelessWidget {
  const LevelUpV4({super.key});

  @override
  Widget build(BuildContext context) {
    final Color hue = kHistory;
    const Color black = Colors.black;
    const int at = 2;
    return Page3(
      ground: black,
      layers: [Positioned.fill(child: CustomPaint(painter: FallingConfetti(hue)))],
      children: [
        const Spacer(flex: 3),
        Center(child: SizedBox(width: 220, height: 170, child: CustomPaint(painter: TempleMark(hue)))),
        const SizedBox(height: 40),
        Text('Storia, livello 6', textAlign: TextAlign.center, style: AppText.body(size: 16, weight: FontWeight.w600, color: hue)),
        const SizedBox(height: 8),
        Text('Sei Esperto.', textAlign: TextAlign.center, style: AppText.display(size: 56, height: 1, spacing: -2, color: Colors.white)),
        const SizedBox(height: 30),
        Row(children: [
          for (int i = 0; i < kTiers.length; i++)
            Expanded(
              child: Container(
                height: 8,
                margin: EdgeInsets.only(right: i == kTiers.length - 1 ? 0 : 5),
                decoration: BoxDecoration(color: i <= at ? hue : Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(4)),
              ),
            ),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Text('Curioso', style: AppText.body(size: 12, color: Colors.white.withValues(alpha: 0.5))),
          const Spacer(),
          Text('Esperto', style: AppText.body(size: 13, weight: FontWeight.w700, color: Colors.white)),
          const Spacer(),
          Text('Maestro', style: AppText.body(size: 12, color: Colors.white.withValues(alpha: 0.5))),
        ]),
        const Spacer(flex: 4),
        Chunky('Continua', color: hue),
        const SizedBox(height: 6),
      ],
    );
  }
}

// ======================================================== 4b. toast

class LessToastV4 extends StatelessWidget {
  const LessToastV4({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final Color ink = inkOn(kHistory);
    return Page3(children: [
      Text('4 di 5', style: AppText.body(size: 14, weight: FontWeight.w600, color: p.inkMuted)),
      const SizedBox(height: 14),
      Expanded(
        child: Stack(children: [
          Positioned.fill(
            child: Container(
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(color: kHistory, borderRadius: BorderRadius.circular(32)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Storia', style: AppText.body(size: 14, weight: FontWeight.w700, color: ink)),
                const Spacer(),
                Text('La città che ha cambiato nome sette volte in un secolo.', style: AppText.display(size: 32, height: 1.06, spacing: -0.6, color: ink)),
                const SizedBox(height: 12),
                Text('Da Costantinopoli a Istanbul, passando per nomi che nessuno ricorda.', style: AppText.body(size: 16, height: 1.4, color: ink.withValues(alpha: 0.75))),
                const SizedBox(height: 90),
              ]),
            ),
          ),
          // The toast floats over the foot of the next card, like the
          // system's own: a small glass bar, the subject named in its colour.
          Positioned(
            left: 14,
            right: 14,
            bottom: 14,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              decoration: BoxDecoration(
                color: const Color(0xFF1B1B1F).withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.28), blurRadius: 24, offset: const Offset(0, 10))],
              ),
              child: Row(children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(color: kSport, borderRadius: BorderRadius.circular(9)),
                  child: Icon(Icons.remove_rounded, size: 20, color: inkOn(kSport)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    Text('Meno Sport', style: AppText.body(size: 15, weight: FontWeight.w700, color: Colors.white)),
                    Text('Da domani', style: AppText.body(size: 12, color: Colors.white.withValues(alpha: 0.6))),
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Text('Annulla', style: AppText.body(size: 15, weight: FontWeight.w700, color: kSport)),
                ),
              ]),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 6),
    ]);
  }
}

// =================================================== 4c. understood

/// Tomorrow's week drawn as the cards themselves: 35 small cards, one per
/// card you will read, coloured by subject. Before above, after below.
class UnderstoodV4 extends StatelessWidget {
  const UnderstoodV4({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    List<Color> week(List<(Color, int)> mix) => [for (final (c, n) in mix) for (int i = 0; i < n; i++) c];
    final List<Color> before = week([(kHistory, 7), (kScience, 8), (kPsych, 6), (kSpace, 7), (kSport, 7)]);
    final List<Color> after = week([(kHistory, 12), (kScience, 8), (kPsych, 7), (kSpace, 7), (kSport, 1)]);
    Widget grid(List<Color> cs) => LayoutBuilder(builder: (_, box) {
      final double w = (box.maxWidth - 6 * 6) / 7;
      return Wrap(spacing: 6, runSpacing: 6, children: [
        for (final c in cs) Container(width: w, height: w * 1.3, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(8))),
      ]);
    });
    return Page3(children: [
      const SizedBox(height: 30),
      Text('Abbiamo capito', style: AppText.body(size: 15, weight: FontWeight.w600, color: p.inkMuted)),
      const SizedBox(height: 4),
      Text('Meno Sport, più Storia.', style: AppText.display(size: 36, height: 1.05, spacing: -1, color: p.ink)),
      const SizedBox(height: 10),
      Text('La tua prossima settimana, carta per carta.', style: AppText.body(size: 16, color: p.inkMuted)),
      const SizedBox(height: 26),
      grid(after),
      const SizedBox(height: 16),
      Row(children: [
        Text('12 di Storia', style: AppText.body(size: 14, weight: FontWeight.w700, color: legibleOn(kHistory, p.surface))),
        const SizedBox(width: 16),
        Text('1 di Sport', style: AppText.body(size: 14, weight: FontWeight.w700, color: p.ink)),
        const Spacer(),
        Text('prima 7 e 7', style: AppText.body(size: 14, color: p.inkMuted)),
      ]),
      const SizedBox(height: 14),
      Text('Sport non sparisce: ne vedrai una ogni tanto.', style: AppText.body(size: 14, color: p.inkMuted)),
      const Spacer(),
      const Chunky('Va bene'),
      const SizedBox(height: 16),
      Center(child: Text('Cambia il mix', style: AppText.body(size: 15, weight: FontWeight.w700, color: p.ink))),
      const SizedBox(height: 8),
    ]);
  }
}

// ============================================ 5. weekly suggestion

/// The end of the day, and under it one small card that asks one thing.
class SuggestionV4 extends StatelessWidget {
  const SuggestionV4({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final Color hue = kHistory;
    final Color tone = legibleOn(hue, p.surfaceRaised);
    return Page3(children: [
      const SizedBox(height: 30),
      Text('Giovedì', style: AppText.body(size: 15, weight: FontWeight.w600, color: p.inkMuted)),
      const SizedBox(height: 4),
      Text('Fatto per oggi.', style: AppText.display(size: 36, height: 1.05, spacing: -1, color: p.ink)),
      const SizedBox(height: 8),
      Text('Cinque carte, quattro risposte giuste.', style: AppText.body(size: 16, color: p.inkMuted)),
      const SizedBox(height: 26),
      Row(children: [
        for (final (Color c, bool ok) in [(kHistory, true), (kScience, true), (kHistory, true), (kPsych, false), (kSpace, true)]) ...[
          Expanded(
            child: AspectRatio(
              aspectRatio: 0.72,
              child: Container(
                decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(10)),
                alignment: Alignment.bottomLeft,
                padding: const EdgeInsets.all(8),
                child: Icon(ok ? Icons.check_rounded : Icons.close_rounded, size: 18, color: inkOn(c)),
              ),
            ),
          ),
          if (c != kSpace) const SizedBox(width: 8),
        ],
      ]),
      const Spacer(),
      Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 16, 16),
        decoration: BoxDecoration(color: p.surfaceRaised, borderRadius: BorderRadius.circular(24)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Questa settimana', style: AppText.body(size: 13, weight: FontWeight.w700, color: tone)),
                const SizedBox(height: 6),
                Text('Hai finito tutte e sei le carte sull\'antica Roma.', style: AppText.display(size: 20, height: 1.15, color: p.ink)),
              ]),
            ),
            const SizedBox(width: 12),
            SizedBox(width: 58, height: 46, child: CustomPaint(painter: TempleMark(tone))),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: Container(
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: hue, borderRadius: BorderRadius.circular(14)),
                child: Text('Più storia antica', style: AppText.body(size: 15, weight: FontWeight.w700, color: inkOn(hue))),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: p.line, borderRadius: BorderRadius.circular(14)),
              child: Text('No, grazie', style: AppText.body(size: 15, weight: FontWeight.w600, color: p.ink)),
            ),
          ]),
        ]),
      ),
      const SizedBox(height: 16),
      const Chunky('A domani'),
      const SizedBox(height: 6),
    ]);
  }
}
