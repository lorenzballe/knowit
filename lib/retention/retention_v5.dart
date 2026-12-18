// Design only, round five. Every subject wears its own app icon
// (SubjectIcon), never an invented logo. Not wired into the app yet.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/topics.dart';
import '../theme.dart';
import '../widgets/subject_icon.dart';
import 'fx.dart' show fitRing;
import 'retention_screens.dart' show Chunky, kHistory, kScience, kSpace, kPsych, darker;
import 'retention_v3.dart' show Page3, back;
import 'retention_v4.dart' show FallingConfetti;
import 'subject_level.dart';

/// A subject's own mark on a disc of its colour, with the button lip.
Widget markDisc(String subject, Color c, double d, {bool lip = true}) => Container(
  width: d,
  height: d,
  alignment: Alignment.center,
  decoration: BoxDecoration(
    shape: BoxShape.circle,
    color: c,
    boxShadow: lip ? [BoxShadow(color: darker(c, 0.3), offset: Offset(0, d * 0.07))] : null,
  ),
  child: SubjectIcon(subject: subject, size: d * 0.5, ink: inkOn(c)),
);

// ============================================ 1. Storia path

/// The ground under the road: a survey map. Contour lines drawn like an old
/// atlas, thickening every fifth, fading out under the title. Texture, not
/// pictures; it reads as "a land you cross" without drawing anything.
class _Atlas extends CustomPainter {
  final Color line;
  final double alpha;
  _Atlas(this.line, this.alpha);

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width, h = size.height;
    // Two hills: one under the past, one under the future.
    const List<(double, double, double)> peaks = [(0.18, 0.80, 1.0), (0.86, 0.47, 0.8)];
    double field(double x, double y) {
      double v = 0;
      for (final (px, py, k) in peaks) {
        final double dx = (x - px) / 0.55, dy = (y - py) / 0.3;
        v += k * math.exp(-(dx * dx + dy * dy));
      }
      return v + 0.05 * math.sin(x * 9 + y * 4) + 0.04 * math.sin(y * 13 - x * 3);
    }

    // Marching squares, coarse grid, lines joined per cell.
    const int nx = 70, ny = 150;
    for (int lv = 1; lv <= 22; lv++) {
      final double iso = lv * 0.045;
      final Paint p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = lv % 5 == 0 ? 1.4 : 0.8
        ..strokeCap = StrokeCap.round;
      for (int j = 0; j < ny; j++) {
        final double y0 = j / ny, y1 = (j + 1) / ny;
        // Fade under the title, fully drawn from 40% down.
        final double fade = ((y0 - 0.2) / 0.2).clamp(0.0, 1.0);
        if (fade == 0) continue;
        p.color = line.withValues(alpha: alpha * fade * (lv % 5 == 0 ? 1.6 : 1));
        for (int i = 0; i < nx; i++) {
          final double x0 = i / nx, x1 = (i + 1) / nx;
          final double a = field(x0, y0), b = field(x1, y0), c = field(x1, y1), d = field(x0, y1);
          final List<Offset> pts = [];
          void edge(double va, double vb, Offset pa, Offset pb) {
            if ((va - iso) * (vb - iso) < 0) {
              final double t = (iso - va) / (vb - va);
              pts.add(Offset.lerp(pa, pb, t)!);
            }
          }

          final Offset pa = Offset(x0 * w, y0 * h), pb = Offset(x1 * w, y0 * h), pc = Offset(x1 * w, y1 * h), pd = Offset(x0 * w, y1 * h);
          edge(a, b, pa, pb);
          edge(b, c, pb, pc);
          edge(c, d, pc, pd);
          edge(d, a, pd, pa);
          if (pts.length >= 2) canvas.drawLine(pts[0], pts[1], p);
          if (pts.length == 4) canvas.drawLine(pts[2], pts[3], p);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_Atlas old) => false;
}

class PathV5 extends StatelessWidget {
  const PathV5({super.key});

  static const List<(int, String)> stops = [(4, 'Egitto'), (5, 'Roma'), (6, 'Medioevo'), (7, 'Esplorazioni'), (8, 'Rivoluzioni')];

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final bool dark = p.isDark;
    final Color hue = kHistory;
    final SubjectLevel s = SubjectLevel('Storia', hue, 5, 21);
    final Color ground = dark ? const Color(0xFF110E09) : const Color(0xFFF7EFDF);
    final Color top = dark ? const Color(0xFF1E160A) : const Color(0xFFFBE6C0);
    final Color off = dark ? const Color(0xFF2A2318) : Colors.white;
    return Scaffold(
      backgroundColor: ground,
      body: LayoutBuilder(builder: (context, box) {
        final double W = box.maxWidth, H = box.maxHeight;
        const List<double> xs = [0.64, 0.32, 0.64, 0.34, 0.62];
        const List<double> ys = [0.80, 0.68, 0.565, 0.455, 0.355];
        Offset at(int i) => Offset(W * xs[i], H * ys[i]);
        return Stack(children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [top, ground, ground], stops: const [0, 0.35, 1])),
            ),
          ),
          Positioned.fill(child: CustomPaint(painter: _Atlas(darker(hue, dark ? 0 : 0.25), dark ? 0.16 : 0.2))),
          // A soft pool of light where you stand.
          Positioned(
            left: at(1).dx - 170,
            top: at(1).dy - 170,
            width: 340,
            height: 340,
            child: DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(colors: [ground, ground.withValues(alpha: 0)]))),
          ),
          Positioned.fill(child: CustomPaint(painter: _Road5([for (int i = 0; i < stops.length; i++) at(i)], hue, off, 1, dark))),
          for (int i = 0; i < stops.length; i++) _node(context, i, at(i), s, hue, off),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                back(context),
                const SizedBox(height: 18),
                Row(children: [
                  SubjectIcon(subject: 'History', size: 18, ink: legibleOn(hue, top)),
                  const SizedBox(width: 8),
                  Text('Storia', style: AppText.body(size: 15, weight: FontWeight.w700, color: legibleOn(hue, top))),
                ]),
                const SizedBox(height: 2),
                Text('Livello 5', style: AppText.display(size: 44, height: 1.05, spacing: -1.2, color: p.ink)),
                const SizedBox(height: 4),
                Text('${s.tier} · ${s.left} carte al Medioevo', style: AppText.body(size: 15, color: p.inkMuted)),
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
    final (int lv, String era) = stops[i];
    final int state = lv < s.level ? 1 : lv == s.level ? 2 : 0;
    final double d = state == 2 ? 76 : 52;
    final bool right = at.dx < 200;
    final Widget disc = state == 2
        ? markDisc('History', hue, d)
        : Container(
            width: d,
            height: d,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: state == 0 ? off : hue,
              boxShadow: [BoxShadow(color: state == 0 ? Colors.black.withValues(alpha: p.isDark ? 0.6 : 0.1) : darker(hue, 0.3), offset: const Offset(0, 4))],
            ),
            child: state == 1
                ? Icon(Icons.check_rounded, size: 26, color: inkOn(hue))
                : Text('$lv', style: AppText.display(size: 22, color: p.inkFaint)),
          );
    final double nd = state == 2 ? 100 : d;
    final Widget node = state == 2 ? fitRing(100, s.progress, [hue, hue], 6, hue.withValues(alpha: 0.2), child: disc) : disc;
    return Positioned(
      left: right ? at.dx - nd / 2 : null,
      right: right ? null : MediaQuery.sizeOf(context).width - at.dx - nd / 2,
      top: at.dy - nd / 2,
      child: Row(mainAxisSize: MainAxisSize.min, textDirection: right ? TextDirection.ltr : TextDirection.rtl, children: [
        node,
        const SizedBox(width: 12),
        Column(crossAxisAlignment: right ? CrossAxisAlignment.start : CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
          Text(era, style: AppText.display(size: state == 2 ? 22 : 17, color: state == 0 ? p.inkMuted : p.ink)),
          Text(state == 2 ? '${s.done} di ${s.need} carte' : state == 1 ? 'Fatto' : 'Livello $lv', style: AppText.body(size: 13, color: p.inkMuted)),
        ]),
      ]),
    );
  }
}

class _Road5 extends CustomPainter {
  final List<Offset> pts;
  final Color hue, off;
  final int doneUntil;
  final bool dark;
  _Road5(this.pts, this.hue, this.off, this.doneUntil, this.dark);

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < pts.length - 1; i++) {
      final Offset a = pts[i], b = pts[i + 1];
      final double my = (a.dy + b.dy) / 2;
      final Path path = Path()..moveTo(a.dx, a.dy)..cubicTo(a.dx, my, b.dx, my, b.dx, b.dy);
      // A soft shadow lifts the road off the map.
      canvas.drawPath(path.shift(const Offset(0, 3)), Paint()..style = PaintingStyle.stroke..strokeWidth = 14..strokeCap = StrokeCap.round..color = Colors.black.withValues(alpha: dark ? 0.35 : 0.06));
      canvas.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 14..strokeCap = StrokeCap.round..color = i < doneUntil ? hue : off);
    }
  }

  @override
  bool shouldRepaint(_Road5 old) => false;
}

// ============================================ 1c. end of day

class DayEndV5 extends StatelessWidget {
  const DayEndV5({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final List<(SubjectLevel, String)> subs = [
      (SubjectLevel('Storia', kHistory, 5, 29), 'History'),
      (SubjectLevel('Scienza', kScience, 3, 12), 'Science'),
      (SubjectLevel('Spazio', kSpace, 2, 7), 'Space'),
    ];
    final SubjectLevel h = subs.first.$1;
    return Page3(children: [
      const SizedBox(height: 30),
      Text('Giovedì · 5 carte', style: AppText.body(size: 15, weight: FontWeight.w600, color: p.inkMuted)),
      const SizedBox(height: 4),
      Text('Hai letto tutte e cinque.', style: AppText.display(size: 34, height: 1.05, spacing: -1, color: p.ink)),
      const SizedBox(height: 30),
      Center(
        child: SizedBox(
          width: 212,
          height: 212,
          child: Stack(alignment: Alignment.center, children: [
            for (int i = 0; i < subs.length; i++)
              fitRing(212 - i * 50.0, subs[i].$1.progress, [subs[i].$1.color, subs[i].$1.color], 19, subs[i].$1.color.withValues(alpha: p.isDark ? 0.18 : 0.16)),
            Text('5/5', style: AppText.display(size: 32, color: p.ink)),
          ]),
        ),
      ),
      const SizedBox(height: 30),
      for (final (SubjectLevel s, String key) in subs) ...[
        Row(children: [
          markDisc(key, s.color, 34, lip: false),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(s.name, style: AppText.body(size: 16, weight: FontWeight.w700, color: p.ink)),
                const SizedBox(width: 6),
                Text('liv. ${s.level}', style: AppText.body(size: 14, color: p.inkMuted)),
                const Spacer(),
                Text('${s.done}/${s.need}', style: AppText.body(size: 14, weight: FontWeight.w600, color: p.inkMuted)),
              ]),
            ]),
          ),
        ]),
        const SizedBox(height: 14),
      ],
      const Spacer(),
      // The next step, already in sight: tomorrow is a level.
      Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(color: h.color.withValues(alpha: p.isDark ? 0.16 : 0.14), borderRadius: BorderRadius.circular(20)),
        child: Row(children: [
          markDisc('History', h.color, 40),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Domani, una carta di Storia', style: AppText.body(size: 15, weight: FontWeight.w700, color: p.ink)),
              const SizedBox(height: 2),
              Text('e diventi Esperto.', style: AppText.body(size: 15, color: p.inkMuted)),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 14),
      const Chunky('A domani'),
      const SizedBox(height: 6),
    ]);
  }
}

// ============================================ 1d. level up

class LevelUpV5 extends StatelessWidget {
  const LevelUpV5({super.key});

  @override
  Widget build(BuildContext context) {
    final Color hue = kHistory;
    const int at = 2;
    return Page3(
      ground: Colors.black,
      layers: [Positioned.fill(child: CustomPaint(painter: FallingConfetti(hue)))],
      children: [
        const Spacer(flex: 3),
        Center(child: SubjectIcon(subject: 'History', size: 150, ink: hue, stroke: 1.5)),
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

// ============================================ 2. stai migliorando

class ImprovingV5 extends StatelessWidget {
  const ImprovingV5({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final Color hue = kHistory;
    final Color c = legibleOn(hue, p.surface);
    const List<int> days = [6, 6, 7, 6, 7, 8, 8];
    const List<String> d = ['L', 'M', 'M', 'G', 'V', 'S', 'Oggi'];
    return Page3(children: [
      const SizedBox(height: 30),
      Text('La tua prima settimana', style: AppText.body(size: 15, weight: FontWeight.w600, color: p.inkMuted)),
      const SizedBox(height: 4),
      Text('In Storia rispondi meglio.', style: AppText.display(size: 36, height: 1.05, spacing: -1, color: p.ink)),
      const SizedBox(height: 24),
      Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
        decoration: BoxDecoration(color: p.surfaceRaised, borderRadius: BorderRadius.circular(24)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('8', style: AppText.display(size: 56, height: 0.9, color: c)),
            Padding(padding: const EdgeInsets.only(left: 4, bottom: 6), child: Text('su 10', style: AppText.body(size: 16, weight: FontWeight.w600, color: p.ink))),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: hue.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(20)),
              child: Text('+2 da lunedì', style: AppText.body(size: 13, weight: FontWeight.w700, color: c)),
            ),
          ]),
          const SizedBox(height: 4),
          Text('risposte giuste, oggi', style: AppText.body(size: 14, color: p.inkMuted)),
          const SizedBox(height: 20),
          SizedBox(
            height: 130,
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              for (int i = 0; i < 7; i++)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i == 6 ? 0 : 8),
                    child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                      Container(
                        height: 100 * (days[i] - 3) / 5,
                        decoration: BoxDecoration(color: i == 6 ? hue : hue.withValues(alpha: p.isDark ? 0.28 : 0.3), borderRadius: BorderRadius.circular(6)),
                      ),
                      const SizedBox(height: 8),
                      Text(d[i], style: AppText.body(size: 12, weight: i == 6 ? FontWeight.w700 : FontWeight.w400, color: i == 6 ? p.ink : p.inkMuted)),
                    ]),
                  ),
                ),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 28),
      Text('Anche qui', style: AppText.body(size: 15, weight: FontWeight.w600, color: p.inkMuted)),
      const SizedBox(height: 12),
      for (final (String n, String key, Color col, int a, int b) in [('Scienza', 'Science', kScience, 5, 7), ('Psicologia', 'Psychology', kPsych, 7, 8)]) ...[
        Row(children: [
          markDisc(key, col, 34, lip: false),
          const SizedBox(width: 14),
          Expanded(child: Text(n, style: AppText.body(size: 16, weight: FontWeight.w600, color: p.ink))),
          Text('$a', style: AppText.body(size: 16, color: p.inkFaint)),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: Icon(Icons.arrow_forward_rounded, size: 14, color: p.inkFaint)),
          Text('$b su 10', style: AppText.body(size: 16, weight: FontWeight.w700, color: p.ink)),
        ]),
        const SizedBox(height: 14),
      ],
      const Spacer(),
      const Chunky('Continua'),
      const SizedBox(height: 6),
    ]);
  }
}

// ============================================ 3. weekly 5/7

class WeeklyV5 extends StatelessWidget {
  const WeeklyV5({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    const List<int> week = [1, 1, 2, 1, 1, 3, 0];
    const List<String> days = ['L', 'M', 'M', 'G', 'V', 'S', 'D'];
    // Past weeks, oldest first: 1 full, 0 not.
    const List<int> past = [0, 1, 1, 1];
    return Page3(children: [
      const SizedBox(height: 30),
      Text('Questa settimana', style: AppText.body(size: 15, weight: FontWeight.w600, color: p.inkMuted)),
      const SizedBox(height: 4),
      Row(children: [
        Expanded(child: Text('Cinque giorni su sette.', style: AppText.display(size: 36, height: 1.05, spacing: -1, color: p.ink))),
        const SizedBox(width: 12),
        fitRing(92, 5 / 7, [p.ink, p.ink], 11, p.line, child: Text('5', style: AppText.display(size: 32, color: p.ink))),
      ]),
      const SizedBox(height: 10),
      Text('Oggi o domani, e la settimana è piena.', style: AppText.body(size: 16, color: p.inkMuted)),
      const SizedBox(height: 26),
      Row(children: [
        for (int i = 0; i < 7; i++)
          Expanded(
            child: Column(children: [
              Container(
                height: 50,
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: week[i] == 1 ? p.ink : week[i] == 2 ? p.ink.withValues(alpha: 0.14) : week[i] == 3 ? p.surfaceRaised : p.line,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: week[i] == 3 ? [BoxShadow(color: Colors.black.withValues(alpha: p.isDark ? 0.5 : 0.08), blurRadius: 10, offset: const Offset(0, 3))] : null,
                ),
                child: week[i] == 1
                    ? Icon(Icons.check_rounded, color: p.surface, size: 20)
                    : week[i] == 2
                    ? Icon(Icons.ac_unit_rounded, color: p.ink, size: 18)
                    : week[i] == 3
                    ? Center(child: Text('oggi', style: AppText.body(size: 12, weight: FontWeight.w700, color: p.ink)))
                    : null,
              ),
              const SizedBox(height: 8),
              Text(days[i], style: AppText.body(size: 12, weight: week[i] == 3 ? FontWeight.w700 : FontWeight.w400, color: week[i] == 3 ? p.ink : p.inkMuted)),
            ]),
          ),
      ]),
      const SizedBox(height: 24),
      Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        decoration: BoxDecoration(color: p.surfaceRaised, borderRadius: BorderRadius.circular(22)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('3 settimane piene di fila', style: AppText.body(size: 16, weight: FontWeight.w700, color: p.ink)),
                const SizedBox(height: 2),
                Text('Questa sarebbe la quarta.', style: AppText.body(size: 14, color: p.inkMuted)),
              ]),
            ),
            for (final int w in past) ...[
              Container(
                width: 22,
                height: 34,
                margin: const EdgeInsets.only(left: 5),
                decoration: BoxDecoration(color: w == 1 ? p.ink : p.line, borderRadius: BorderRadius.circular(6)),
              ),
            ],
            Container(
              width: 22,
              height: 34,
              margin: const EdgeInsets.only(left: 5),
              alignment: Alignment.bottomCenter,
              decoration: BoxDecoration(color: p.line, borderRadius: BorderRadius.circular(6)),
              child: FractionallySizedBox(
                heightFactor: 5 / 7,
                widthFactor: 1,
                child: DecoratedBox(decoration: BoxDecoration(color: p.ink.withValues(alpha: 0.45), borderRadius: BorderRadius.circular(6))),
              ),
            ),
          ]),
          const SizedBox(height: 14),
          Container(height: 1, color: p.line),
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.ac_unit_rounded, size: 20, color: p.ink),
            const SizedBox(width: 12),
            Expanded(
              child: Text.rich(TextSpan(children: [
                TextSpan(text: '2 jolly. ', style: AppText.body(size: 15, weight: FontWeight.w700, color: p.ink)),
                TextSpan(text: 'Coprono un giorno saltato. Ne guadagni uno a ogni settimana piena.', style: AppText.body(size: 15, height: 1.4, color: p.inkMuted)),
              ])),
            ),
          ]),
        ]),
      ),
      const Spacer(),
      Text('Sabato sera, se oggi manca', style: AppText.body(size: 13, color: p.inkMuted)),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(color: p.surfaceRaised, borderRadius: BorderRadius.circular(22)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: p.inverse, borderRadius: BorderRadius.circular(10)),
            child: Text('A', style: AppText.display(size: 20, color: p.onInverse)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text('Astute', style: AppText.body(size: 13, weight: FontWeight.w700, color: p.ink))),
                Text('20:30', style: AppText.body(size: 12, color: p.inkMuted)),
              ]),
              Text('Un giorno alla quarta settimana piena', style: AppText.body(size: 15, weight: FontWeight.w600, color: p.ink)),
              Text('Cinque carte, tre minuti.', style: AppText.body(size: 14, color: p.inkMuted)),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 6),
    ]);
  }
}

// ============================================ 5. done for today + suggestion

class SuggestionV5 extends StatelessWidget {
  const SuggestionV5({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final Color hue = kHistory;
    final Color tone = legibleOn(hue, p.surfaceRaised);
    final List<(Color, String, bool)> today = [
      (kHistory, 'History', true),
      (kScience, 'Science', true),
      (kHistory, 'History', true),
      (kPsych, 'Psychology', false),
      (kSpace, 'Space', true),
    ];
    return Page3(children: [
      const SizedBox(height: 30),
      Text('Giovedì', style: AppText.body(size: 15, weight: FontWeight.w600, color: p.inkMuted)),
      const SizedBox(height: 4),
      Text('Fatto per oggi.', style: AppText.display(size: 36, height: 1.05, spacing: -1, color: p.ink)),
      const SizedBox(height: 8),
      Text('Cinque carte, quattro risposte giuste.', style: AppText.body(size: 16, color: p.inkMuted)),
      const SizedBox(height: 24),
      Row(children: [
        for (int i = 0; i < today.length; i++) ...[
          Expanded(
            child: AspectRatio(
              aspectRatio: 0.7,
              child: Container(
                decoration: BoxDecoration(color: today[i].$1, borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.all(8),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SubjectIcon(subject: today[i].$2, size: 16, ink: inkOn(today[i].$1)),
                  const Spacer(),
                  Icon(today[i].$3 ? Icons.check_rounded : Icons.close_rounded, size: 18, color: inkOn(today[i].$1)),
                ]),
              ),
            ),
          ),
          if (i < today.length - 1) const SizedBox(width: 8),
        ],
      ]),
      const SizedBox(height: 28),
      // Tomorrow, already decided: the reason to come back.
      Text('Domani', style: AppText.body(size: 15, weight: FontWeight.w600, color: p.inkMuted)),
      const SizedBox(height: 10),
      for (final (String key, Color c, String a, String b) in [
        ('History', kHistory, 'Sali a Esperto in Storia', 'Ti manca una carta'),
        ('Psychology', kPsych, 'Rivedi la carta sbagliata', 'Il bias del sopravvissuto'),
      ]) ...[
        Row(children: [
          markDisc(key, c, 36, lip: false),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(a, style: AppText.body(size: 16, weight: FontWeight.w700, color: p.ink)),
              Text(b, style: AppText.body(size: 14, color: p.inkMuted)),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
      ],
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
        decoration: BoxDecoration(color: p.surfaceRaised, borderRadius: BorderRadius.circular(22)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Questa settimana', style: AppText.body(size: 13, weight: FontWeight.w700, color: tone)),
                const SizedBox(height: 4),
                Text('Hai finito tutte le carte sull\'antica Roma.', style: AppText.display(size: 19, height: 1.15, color: p.ink)),
              ]),
            ),
            const SizedBox(width: 12),
            markDisc('History', hue, 44),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: Container(
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: hue, borderRadius: BorderRadius.circular(13)),
                child: Text('Più storia antica', style: AppText.body(size: 15, weight: FontWeight.w700, color: inkOn(hue))),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: p.line, borderRadius: BorderRadius.circular(13)),
              child: Text('No, grazie', style: AppText.body(size: 15, weight: FontWeight.w600, color: p.ink)),
            ),
          ]),
        ]),
      ),
      const Spacer(),
      const Chunky('A domani'),
      const SizedBox(height: 6),
    ]);
  }
}

