// Design only, round two: the retention screens raised to the level of a
// paid app. Each one has a scene (light, depth, colour), one strong number
// or image, and type that leads. Not wired into the app yet.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/topics.dart';
import '../theme.dart';
import 'fx.dart';
import 'retention_screens.dart' show Chunky, kHistory, kScience, kSpace, kSport, kPsych, kJolly, darker;
import 'subject_level.dart';

const Color kNight = Color(0xFF07070A);

/// A full-bleed scene: background, then [layers], then the safe content.
class Scene extends StatelessWidget {
  final Color? ground;
  final List<Widget> layers;
  final List<Widget> children;
  final EdgeInsets pad;
  const Scene({super.key, this.ground, this.layers = const [], required this.children, this.pad = const EdgeInsets.fromLTRB(20, 10, 20, 12)});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: ground ?? context.p.surface,
    body: Stack(
      children: [
        ...layers,
        SafeArea(
          child: Padding(
            padding: pad,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          ),
        ),
      ],
    ),
  );
}

Widget kicker(String t, Color c) => Text(t.toUpperCase(), style: AppText.label(size: 12, weight: FontWeight.w700, spacing: 1.6, color: c));

Widget roundBtn(BuildContext context, IconData i, {Color? bg, Color? fg}) {
  final p = context.p;
  return Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(color: bg ?? (p.isDark ? Colors.white.withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.8)), shape: BoxShape.circle),
    child: Icon(i, size: 18, color: fg ?? p.ink),
  );
}

// ======================================================= 1. level path

/// One stop on a subject's road: an era, its mark, its level.
typedef Stop = (int level, String era, IconData icon);

class PathV2 extends StatelessWidget {
  const PathV2({super.key});

  static const List<Stop> stops = [
    (4, 'Egitto', Icons.change_history_rounded),
    (5, 'Roma', Icons.account_balance_rounded),
    (6, 'Medioevo', Icons.castle_rounded),
    (7, 'Esplorazioni', Icons.sailing_rounded),
    (8, 'Rivoluzioni', Icons.flag_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final Color hue = kHistory;
    final bool dark = p.isDark;
    final SubjectLevel s = SubjectLevel('Storia', hue, 5, 21);
    final Color ground = dark ? const Color(0xFF0B0805) : const Color(0xFFFBF1DE);
    final Color ink = dark ? Colors.white : const Color(0xFF2A1A05);
    final Color muted = ink.withValues(alpha: 0.62);
    return Scaffold(
      backgroundColor: ground,
      body: LayoutBuilder(builder: (context, box) {
        final double W = box.maxWidth, H = box.maxHeight;
        // The road, bottom to top: current near the lower middle.
        const List<double> xs = [0.62, 0.32, 0.64, 0.36, 0.62];
        const List<double> ys = [0.78, 0.645, 0.52, 0.42, 0.34];
        Offset at(int i) => Offset(W * xs[i], H * ys[i]);
        final List<Widget> nodes = [];
        for (int i = 0; i < stops.length; i++) {
          final Stop st = stops[i];
          final int state = st.$1 < s.level ? 1 : st.$1 == s.level ? 2 : 0;
          nodes.add(_PathNode(st, state, hue, at(i), s, ink, dark));
        }
        return Stack(
          children: [
            // Sky: the subject's light from above, dimming into the land.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: dark
                        ? [const Color(0xFF1A1206), mix(kNight, hue, 0.10), const Color(0xFF0B0805)]
                        : [const Color(0xFFFFE7B8), const Color(0xFFFFF3DC), const Color(0xFFFBF1DE)],
                  ),
                ),
              ),
            ),
            Glow(const Alignment(0.5, -0.75), hue, radius: 0.8, alpha: dark ? 0.35 : 0.45),
            if (dark) Positioned.fill(child: CustomPaint(painter: Motes(Colors.white, count: 50))),
            // The land the road crosses, in layers.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: H * 0.78,
              child: CustomPaint(painter: Hills(hue, ground)),
            ),
            // The road.
            Positioned.fill(child: CustomPaint(painter: _Road([for (int i = 0; i < stops.length; i++) at(i)], hue, dark, 1))),
            // The road ahead, into a haze.
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: H * 0.36,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [ground, ground.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
            ...nodes,
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      roundBtn(context, Icons.arrow_back_ios_new_rounded, fg: ink),
                      const Spacer(),
                      GlassPill(
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.local_fire_department_rounded, size: 16, color: hue),
                          const SizedBox(width: 6),
                          Text('4 giorni', style: AppText.body(size: 13, weight: FontWeight.w700, color: ink)),
                        ]),
                      ),
                    ]),
                    const SizedBox(height: 18),
                    kicker('Il tuo viaggio · Storia', legibleOn(hue, ground)),
                    const SizedBox(height: 6),
                    Text('Livello ${s.level}', style: AppText.display(size: 44, height: 1, spacing: -1, color: ink)),
                    const SizedBox(height: 4),
                    Text('${s.tier} · ${s.left} carte a Medioevo', style: AppText.body(size: 15, color: muted)),
                    const Spacer(),
                    Chunky('Continua da Roma', color: hue),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _PathNode extends StatelessWidget {
  final Stop st;
  final int state;
  final Color hue;
  final Offset at;
  final SubjectLevel s;
  final Color ink;
  final bool dark;
  const _PathNode(this.st, this.state, this.hue, this.at, this.s, this.ink, this.dark);

  @override
  Widget build(BuildContext context) {
    final double d = state == 2 ? 84 : 58;
    final bool right = at.dx < 200;
    final Widget disc;
    if (state == 0) {
      disc = Container(
        width: d,
        height: d,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: dark ? Colors.white.withValues(alpha: 0.07) : Colors.white.withValues(alpha: 0.7),
          boxShadow: [BoxShadow(color: dark ? Colors.black.withValues(alpha: 0.5) : const Color(0xFFE5D2AE), offset: const Offset(0, 5))],
        ),
        child: Icon(Icons.lock_rounded, size: 20, color: ink.withValues(alpha: 0.35)),
      );
    } else {
      disc = Container(
        width: d,
        height: d,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [mix(hue, Colors.white, 0.25), hue, mix(hue, Colors.red, 0.2)]),
          boxShadow: [
            BoxShadow(color: darker(hue, 0.35), offset: const Offset(0, 6)),
            if (state == 2) BoxShadow(color: hue.withValues(alpha: 0.6), blurRadius: 40, spreadRadius: 6),
          ],
        ),
        child: Icon(st.$3, size: state == 2 ? 38 : 26, color: Colors.white),
      );
    }
    final Widget node = state == 2
        ? fitRing(112, s.progress, [mix(hue, Colors.white, 0.3), hue], 7, hue.withValues(alpha: 0.18), child: disc)
        : disc;
    final double nd = state == 2 ? 112 : d;
    final Widget label = Column(
      crossAxisAlignment: right ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(st.$2, style: AppText.display(size: state == 2 ? 20 : 16, color: ink.withValues(alpha: state == 0 ? 0.45 : 1))),
        Text(
          state == 2 ? 'liv. ${st.$1} · ${s.done}/${s.need}' : 'liv. ${st.$1}',
          style: AppText.body(size: 12, weight: FontWeight.w600, color: ink.withValues(alpha: state == 0 ? 0.35 : 0.6)),
        ),
      ],
    );
    return Positioned(
      left: right ? at.dx - nd / 2 : null,
      right: right ? null : (MediaQuery.sizeOf(context).width - at.dx - nd / 2),
      top: at.dy - nd / 2,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: right ? TextDirection.ltr : TextDirection.rtl,
        children: [node, const SizedBox(width: 12), label],
      ),
    );
  }
}

class _Road extends CustomPainter {
  final List<Offset> pts;
  final Color hue;
  final bool dark;
  final int doneUntil;
  _Road(this.pts, this.hue, this.dark, this.doneUntil);

  @override
  void paint(Canvas canvas, Size size) {
    Path seg(Offset a, Offset b) {
      final double my = (a.dy + b.dy) / 2;
      return Path()
        ..moveTo(a.dx, a.dy)
        ..cubicTo(a.dx, my, b.dx, my, b.dx, b.dy);
    }

    for (int i = 0; i < pts.length - 1; i++) {
      final bool done = i < doneUntil;
      canvas.drawPath(
        seg(pts[i], pts[i + 1]),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 16
          ..strokeCap = StrokeCap.round
          ..color = done ? hue.withValues(alpha: 0.55) : (dark ? Colors.white.withValues(alpha: 0.07) : Colors.white.withValues(alpha: 0.7)),
      );
      if (!done) {
        // Dashes down the middle of the road still to walk.
        final Path p = seg(pts[i], pts[i + 1]);
        for (final m in p.computeMetrics()) {
          for (double d = 6; d < m.length; d += 16) {
            canvas.drawPath(
              m.extractPath(d, d + 6),
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 3
                ..strokeCap = StrokeCap.round
                ..color = dark ? Colors.white.withValues(alpha: 0.18) : const Color(0xFFE2C99A),
            );
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(_Road old) => false;
}

// ================================================ 1b. level on the card

/// A real, busy card: picture, symbols in the corners, and the level folded
/// into the subject line, the one place nothing else ever sits.
class CardLevelV2 extends StatelessWidget {
  const CardLevelV2({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final Color c = kScience;
    final Color ink = inkOn(c);
    final SubjectLevel s = SubjectLevel('Scienza', c, 3, 12);
    return Scene(
      children: [
        Row(children: [
          Text('Oggi', style: AppText.display(size: 22, color: p.ink)),
          const SizedBox(width: 10),
          for (int i = 0; i < 5; i++)
            Container(
              width: i == 1 ? 22 : 7,
              height: 7,
              margin: const EdgeInsets.only(right: 5),
              decoration: BoxDecoration(color: i <= 1 ? p.ink : p.lineStrong, borderRadius: BorderRadius.circular(4)),
            ),
        ]),
        const SizedBox(height: 14),
        Expanded(
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(34)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // The picture, with the card's own corner symbols on it.
                SizedBox(
                  height: 380,
                  child: Stack(
                    children: [
                      Positioned.fill(child: CustomPaint(painter: _IceArt(c))),
                      Positioned(top: 16, right: 16, child: _cornerIcon(Icons.bookmark_border_rounded)),
                      Positioned(top: 16, left: 16, child: _cornerIcon(Icons.volume_up_rounded)),
                      Positioned(bottom: 14, right: 16, child: _cornerChip('2 min')),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // The subject line carries the level as a suffix.
                        Row(children: [
                          Text('SCIENZA', style: AppText.label(size: 12, weight: FontWeight.w800, color: ink)),
                          Container(width: 3, height: 3, margin: const EdgeInsets.symmetric(horizontal: 8), decoration: BoxDecoration(color: ink.withValues(alpha: 0.5), shape: BoxShape.circle)),
                          Text('LIV. ${s.level}', style: AppText.label(size: 12, weight: FontWeight.w700, color: ink.withValues(alpha: 0.7))),
                          const SizedBox(width: 8),
                          for (int i = 0; i < 5; i++)
                            Container(
                              width: 5,
                              height: 5,
                              margin: const EdgeInsets.only(right: 3),
                              decoration: BoxDecoration(shape: BoxShape.circle, color: ink.withValues(alpha: i < (s.progress * 5).round() ? 0.85 : 0.22)),
                            ),
                        ]),
                        const SizedBox(height: 12),
                        Text('Perché il ghiaccio galleggia?', style: AppText.display(size: 32, height: 1.05, spacing: -0.6, color: ink)),
                        const SizedBox(height: 10),
                        Text("Gelando, l'acqua si allarga: le molecole si legano in un reticolo pieno di vuoti.", style: AppText.body(size: 16, height: 1.4, color: ink.withValues(alpha: 0.78))),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Center(child: Text('Il livello vive accanto alla materia: mai sopra i simboli della carta.', textAlign: TextAlign.center, style: AppText.body(size: 13, color: p.inkMuted))),
      ],
    );
  }

  Widget _cornerIcon(IconData i) => Container(
    width: 38,
    height: 38,
    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.22), shape: BoxShape.circle),
    child: Icon(i, size: 19, color: Colors.white),
  );

  Widget _cornerChip(String t) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(20)),
    child: Text(t, style: AppText.body(size: 12, weight: FontWeight.w700, color: Colors.white)),
  );
}

/// An illustration: ice floating on water, in the card's colour family.
class _IceArt extends CustomPainter {
  final Color c;
  _IceArt(this.c);

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width, h = size.height;
    final Rect all = Offset.zero & size;
    canvas.drawRect(all, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [mix(c, Colors.white, 0.35), mix(c, const Color(0xFF0060A0), 0.35)]).createShader(all));
    final double sea = h * 0.55;
    canvas.drawRect(Rect.fromLTWH(0, sea, w, h - sea), Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [mix(c, const Color(0xFF004E8A), 0.45), mix(c, const Color(0xFF00223F), 0.7)]).createShader(Rect.fromLTWH(0, sea, w, h - sea)));
    // The berg: a small tip above, the bulk below.
    final Path above = Path()
      ..moveTo(w * 0.38, sea)
      ..lineTo(w * 0.46, sea - 46)
      ..lineTo(w * 0.53, sea - 30)
      ..lineTo(w * 0.6, sea - 58)
      ..lineTo(w * 0.68, sea)
      ..close();
    canvas.drawPath(above, Paint()..color = Colors.white);
    final Path below = Path()
      ..moveTo(w * 0.36, sea)
      ..lineTo(w * 0.70, sea)
      ..lineTo(w * 0.78, sea + 60)
      ..lineTo(w * 0.62, sea + 112)
      ..lineTo(w * 0.40, sea + 100)
      ..lineTo(w * 0.28, sea + 50)
      ..close();
    canvas.drawPath(below, Paint()..color = Colors.white.withValues(alpha: 0.32));
    canvas.drawLine(Offset(0, sea), Offset(w, sea), Paint()..color = Colors.white.withValues(alpha: 0.5)..strokeWidth = 1.5);
    for (int i = 0; i < 9; i++) {
      canvas.drawCircle(Offset(w * (0.12 + i * 0.1), sea + 30 + (i % 3) * 30), 2 + (i % 3).toDouble(), Paint()..color = Colors.white.withValues(alpha: 0.25));
    }
  }

  @override
  bool shouldRepaint(_IceArt old) => false;
}

// =============================================== 1c. end of the day

class DayEndV2 extends StatelessWidget {
  const DayEndV2({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final List<(SubjectLevel, IconData)> subs = [
      (SubjectLevel('Storia', kHistory, 5, 29), Icons.account_balance_rounded),
      (SubjectLevel('Scienza', kScience, 3, 12), Icons.science_rounded),
      (SubjectLevel('Spazio', kSpace, 2, 7), Icons.rocket_launch_rounded),
    ];
    final Color track = p.isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.06);
    return Scene(
      layers: [
        Glow(const Alignment(0, -0.5), kHistory, radius: 0.7, alpha: p.isDark ? 0.18 : 0.2),
        Glow(const Alignment(-0.8, -0.2), kSpace, radius: 0.6, alpha: p.isDark ? 0.14 : 0.1),
      ],
      children: [
        const SizedBox(height: 18),
        Center(child: kicker('Giovedì · giornata finita', p.inkMuted)),
        const SizedBox(height: 8),
        Center(child: Text('Cinque su cinque.', style: AppText.display(size: 38, spacing: -1, color: p.ink))),
        const SizedBox(height: 22),
        Center(
          child: SizedBox(
            width: 236,
            height: 236,
            child: Stack(
              alignment: Alignment.center,
              children: [
                for (int i = 0; i < subs.length; i++)
                  fitRing(236 - i * 56.0, subs[i].$1.progress, [mix(subs[i].$1.color, Colors.white, 0.25), subs[i].$1.color], 22, track),
                Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('+3', style: AppText.display(size: 40, height: 1, color: p.ink)),
                  Text('livelli vicini', style: AppText.body(size: 12, color: p.inkMuted)),
                ]),
              ],
            ),
          ),
        ),
        const SizedBox(height: 26),
        for (final (s, icon) in subs) ...[
          Row(children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: s.color.withValues(alpha: 0.18), shape: BoxShape.circle),
              child: Icon(icon, size: 18, color: legibleOn(s.color, p.surface)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${s.name} · liv. ${s.level}', style: AppText.body(size: 16, weight: FontWeight.w700, color: p.ink)),
                Text(s.tier, style: AppText.body(size: 13, color: p.inkMuted)),
              ]),
            ),
            RichText(
              textAlign: TextAlign.right,
              text: TextSpan(children: [
                TextSpan(text: '${s.left}', style: AppText.display(size: 22, color: legibleOn(s.color, p.surface))),
                TextSpan(text: s.left == 1 ? ' carta\nal ${s.level + 1}' : ' carte\nal ${s.level + 1}', style: AppText.body(size: 12, height: 1.2, color: p.inkMuted)),
              ]),
            ),
          ]),
          const SizedBox(height: 14),
        ],
        const Spacer(),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: BoxDecoration(color: kHistory.withValues(alpha: p.isDark ? 0.16 : 0.14), borderRadius: BorderRadius.circular(18)),
          child: Row(children: [
            Icon(Icons.auto_awesome_rounded, size: 18, color: legibleOn(kHistory, p.surface)),
            const SizedBox(width: 10),
            Expanded(child: Text('Domani Storia sale al livello 6.', style: AppText.body(size: 15, weight: FontWeight.w600, color: p.ink))),
          ]),
        ),
        const SizedBox(height: 14),
        const Chunky('A domani'),
        const SizedBox(height: 6),
      ],
    );
  }
}

// ==================================================== 1d. level up

class LevelUpV2 extends StatelessWidget {
  const LevelUpV2({super.key});

  @override
  Widget build(BuildContext context) {
    final bool dark = context.p.isDark;
    final Color hue = kHistory;
    final Color ground = dark ? const Color(0xFF0C0703) : const Color(0xFFFFF6E6);
    final Color ink = dark ? Colors.white : const Color(0xFF2A1A05);
    final List<Color> confetti = [hue, const Color(0xFFFF3D7F), const Color(0xFF4C6FFF), const Color(0xFF00D9A3), const Color(0xFFFFE600), if (dark) Colors.white];
    return Scene(
      ground: ground,
      layers: [
        Positioned.fill(child: CustomPaint(painter: Rays(dark ? hue : const Color(0xFFFFB000), const Offset(0.5, 0.33)))),
        Glow(const Alignment(0, -0.35), hue, radius: 0.75, alpha: dark ? 0.55 : 0.4),
        Glow(const Alignment(0.9, 0.6), const Color(0xFFFF3D7F), radius: 0.7, alpha: dark ? 0.18 : 0.12),
        Glow(const Alignment(-0.9, 0.3), const Color(0xFF4C6FFF), radius: 0.7, alpha: dark ? 0.16 : 0.1),
        Positioned.fill(child: CustomPaint(painter: Confetti(confetti))),
      ],
      children: [
        const SizedBox(height: 10),
        Center(child: kicker('Storia · nuovo titolo', legibleOn(hue, ground))),
        const Spacer(flex: 2),
        Center(child: Medal(size: 168, hues: [mix(hue, Colors.white, 0.1), mix(hue, Colors.red, 0.35)], icon: Icons.account_balance_rounded, number: '6')),
        const Spacer(flex: 2),
        Center(child: Text('Esperto', style: AppText.display(size: 64, height: 1, spacing: -2, color: ink))),
        const SizedBox(height: 10),
        Center(child: Text('di Storia, al livello 6', style: AppText.display(size: 20, weight: FontWeight.w400, color: ink.withValues(alpha: 0.7)))),
        const SizedBox(height: 26),
        Container(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          decoration: BoxDecoration(
            color: dark ? Colors.white.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(children: [
            for (final (IconData i, String t) in const [
              (Icons.layers_rounded, 'Carte più a fondo: cause, non aneddoti'),
              (Icons.menu_book_rounded, 'Sbloccato: Il Medioevo in 12 carte'),
            ]) ...[
              Row(children: [
                Icon(i, size: 19, color: legibleOn(hue, ground)),
                const SizedBox(width: 12),
                Expanded(child: Text(t, style: AppText.body(size: 15, weight: FontWeight.w600, color: ink))),
              ]),
              if (t.startsWith('Carte')) const SizedBox(height: 12),
            ],
          ]),
        ),
        const Spacer(),
        Chunky('Avanti', color: hue),
        const SizedBox(height: 6),
      ],
    );
  }
}

// ============================================ 2. "Stai migliorando"

class ImprovingV2 extends StatelessWidget {
  const ImprovingV2({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final List<(String, Color, int, int, List<double>)> rows = [
      ('Storia', kHistory, 6, 8, [6, 6, 7, 6, 7, 8, 8]),
      ('Scienza', kScience, 5, 7, [5, 5, 6, 6, 6, 7, 7]),
      ('Psicologia', kPsych, 7, 8, [7, 6, 7, 7, 8, 8, 8]),
    ];
    return Scene(
      layers: [Glow(const Alignment(1, -0.8), kScience, radius: 0.8, alpha: p.isDark ? 0.2 : 0.22)],
      children: [
        const SizedBox(height: 16),
        kicker('Sette giorni dopo', legibleOn(kScience, p.surface)),
        const SizedBox(height: 10),
        Text('Stai\nmigliorando.', style: AppText.display(size: 46, height: 0.98, spacing: -1.4, color: p.ink)),
        const SizedBox(height: 20),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('+21%', style: AppText.display(size: 80, height: 0.9, spacing: -3, color: legibleOn(kScience, p.surface))),
          const SizedBox(width: 12),
          Expanded(child: Padding(padding: const EdgeInsets.only(bottom: 6), child: Text('risposte giuste rispetto al tuo primo giorno', style: AppText.body(size: 14, height: 1.3, color: p.inkMuted)))),
        ]),
        const SizedBox(height: 24),
        Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
            decoration: BoxDecoration(color: p.surfaceRaised, borderRadius: BorderRadius.circular(28)),
            child: Column(children: [
              Expanded(child: CustomPaint(size: Size.infinite, painter: _Lines([for (final r in rows) (r.$5, r.$2)], p))),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                for (final d in ['L', 'M', 'M', 'G', 'V', 'S', 'D']) Text(d, style: AppText.body(size: 12, color: p.inkFaint)),
              ]),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        Row(children: [
          for (int i = 0; i < rows.length; i++) ...[
            Expanded(
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                decoration: BoxDecoration(color: rows[i].$2.withValues(alpha: p.isDark ? 0.14 : 0.16), borderRadius: BorderRadius.circular(18)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(rows[i].$1, style: AppText.body(size: 13, weight: FontWeight.w700, color: p.ink)),
                  const SizedBox(height: 4),
                  RichText(text: TextSpan(children: [
                    TextSpan(text: '${rows[i].$3}', style: AppText.display(size: 18, color: p.inkFaint)),
                    TextSpan(text: ' → ', style: AppText.body(size: 14, color: p.inkFaint)),
                    TextSpan(text: '${rows[i].$4}', style: AppText.display(size: 26, color: legibleOn(rows[i].$2, p.surface))),
                  ])),
                ]),
              ),
            ),
            if (i < rows.length - 1) const SizedBox(width: 10),
          ],
        ]),
        const SizedBox(height: 14),
        const Chunky('Condividi'),
        const SizedBox(height: 6),
      ],
    );
  }
}

class _Lines extends CustomPainter {
  final List<(List<double>, Color)> series;
  final Palette p;
  _Lines(this.series, this.p);

  @override
  void paint(Canvas canvas, Size size) {
    double y(double v) => size.height - (v - 4) / 5 * size.height;
    for (final double v in [5, 7, 9]) {
      canvas.drawLine(Offset(0, y(v)), Offset(size.width, y(v)), Paint()..color = p.line..strokeWidth = 1);
    }
    for (final (vals, c0) in series) {
      final Color c = legibleOn(c0, p.surfaceRaised);
      final List<Offset> pts = [for (int i = 0; i < vals.length; i++) Offset(size.width * i / (vals.length - 1), y(vals[i]))];
      final Path line = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (int i = 1; i < pts.length; i++) {
        final Offset a = pts[i - 1], b = pts[i];
        line.cubicTo((a.dx + b.dx) / 2, a.dy, (a.dx + b.dx) / 2, b.dy, b.dx, b.dy);
      }
      final Path fill = Path.from(line)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(fill, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.withValues(alpha: 0.16), c.withValues(alpha: 0)]).createShader(Offset.zero & size));
      canvas.drawPath(line, Paint()..style = PaintingStyle.stroke..strokeWidth = 3.2..strokeCap = StrokeCap.round..color = c);
      canvas.drawCircle(pts.last, 6, Paint()..color = c);
      canvas.drawCircle(pts.last, 2.5, Paint()..color = p.surfaceRaised);
    }
  }

  @override
  bool shouldRepaint(_Lines old) => false;
}

// ================================================= 3. weekly goal

class WeeklyV2 extends StatelessWidget {
  const WeeklyV2({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    const Color a = Color(0xFFFF3D7F), b = Color(0xFFFF9F0A);
    final Color track = a.withValues(alpha: p.isDark ? 0.18 : 0.14);
    const List<int> week = [1, 1, 2, 1, 1, 3, 0];
    const List<String> days = ['L', 'M', 'M', 'G', 'V', 'S', 'D'];
    return Scene(
      layers: [
        Glow(const Alignment(0, -0.45), a, radius: 0.7, alpha: p.isDark ? 0.22 : 0.16),
      ],
      children: [
        const SizedBox(height: 10),
        Center(child: kicker('La tua settimana', p.inkMuted)),
        const SizedBox(height: 22),
        Center(
          child: fitRing(
            250,
            5 / 7,
            [b, a],
            30,
            track,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              RichText(text: TextSpan(children: [
                TextSpan(text: '5', style: AppText.display(size: 84, height: 1, spacing: -3, color: p.ink)),
                TextSpan(text: '/7', style: AppText.display(size: 32, color: p.inkFaint)),
              ])),
              Text('giorni', style: AppText.body(size: 14, weight: FontWeight.w600, color: p.inkMuted)),
            ]),
          ),
        ),
        const SizedBox(height: 22),
        Center(child: Text('Ancora 2 e la settimana è piena.', style: AppText.display(size: 22, color: p.ink))),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (int i = 0; i < 7; i++)
              Column(children: [
                _Pill(week[i], a, b),
                const SizedBox(height: 8),
                Text(days[i], style: AppText.body(size: 12, weight: week[i] == 3 ? FontWeight.w800 : FontWeight.w500, color: week[i] == 3 ? p.ink : p.inkMuted)),
              ]),
          ],
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(color: p.surfaceRaised, borderRadius: BorderRadius.circular(22)),
          child: Row(children: [
            const IceCube(size: 46),
            const SizedBox(width: 6),
            const IceCube(size: 46),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('2 jolly', style: AppText.display(size: 20, color: p.ink)),
                Text('Proteggono la serie se salti un giorno. +1 a ogni settimana piena.', style: AppText.body(size: 13, height: 1.3, color: p.inkMuted)),
              ]),
            ),
          ]),
        ),
        const Spacer(),
        // The notification the evening before, as the lock screen shows it.
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: p.isDark ? const Color(0xFF1C1C22) : Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: p.isDark ? 0.4 : 0.08), blurRadius: 24, offset: const Offset(0, 8))],
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: p.isDark ? Colors.white : Colors.black, borderRadius: BorderRadius.circular(10)),
              child: Text('A', style: AppText.display(size: 20, color: p.isDark ? Colors.black : Colors.white)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text('Astute', style: AppText.body(size: 13, weight: FontWeight.w700, color: p.ink))),
                  Text('sab 20:30', style: AppText.body(size: 12, color: p.inkMuted)),
                ]),
                const SizedBox(height: 2),
                Text('Domani si chiude la settimana', style: AppText.body(size: 15, weight: FontWeight.w600, color: p.ink)),
                Text('Cinque carte, tre minuti, e un jolly in più.', style: AppText.body(size: 14, color: p.inkMuted)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 6),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final int state;
  final Color a, b;
  const _Pill(this.state, this.a, this.b);

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    const double w = 40, h = 52;
    switch (state) {
      case 1:
        return Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [b, a]),
            boxShadow: [BoxShadow(color: darker(a, 0.3), offset: const Offset(0, 4))],
          ),
          child: const Icon(Icons.check_rounded, color: Colors.white, size: 22),
        );
      case 2:
        return const SizedBox(width: w, height: h, child: Center(child: IceCube(size: 40)));
      case 3:
        return Container(
          width: w,
          height: h,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: a.withValues(alpha: 0.14)),
          child: Center(child: Container(width: 10, height: 10, decoration: BoxDecoration(color: a, shape: BoxShape.circle))),
        );
      default:
        return Container(width: w, height: h, decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: p.isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.05)));
    }
  }
}

/// A jolly as a small object: an ice cube with light inside it.
class IceCube extends StatelessWidget {
  final double size;
  const IceCube({super.key, required this.size});

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: -0.12,
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFDCEBFF), Color(0xFF8FB2FF), Color(0xFF5C7CFF)]),
        boxShadow: [BoxShadow(color: kJolly.withValues(alpha: 0.5), blurRadius: 14, offset: const Offset(0, 5))],
      ),
      child: Stack(children: [
        Positioned(left: size * 0.14, top: size * 0.12, child: Container(width: size * 0.32, height: size * 0.12, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.75), borderRadius: BorderRadius.circular(size)))),
        Center(child: Icon(Icons.ac_unit_rounded, size: size * 0.46, color: Colors.white)),
      ]),
    ),
  );
}

// ============================================= 4. teaching "Meno così"

class _Card extends StatelessWidget {
  final Color color;
  final String subject;
  final String title;
  final IconData art;
  const _Card(this.color, this.subject, this.title, this.art);

  @override
  Widget build(BuildContext context) {
    final Color ink = inkOn(color);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(34),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 30, offset: const Offset(0, 16))],
      ),
      child: Stack(children: [
        Positioned(right: -40, top: 30, child: Icon(art, size: 260, color: ink.withValues(alpha: 0.1))),
        Glow(const Alignment(-1, -1), Colors.white, radius: 1.2, alpha: 0.25),
        Padding(
          padding: const EdgeInsets.all(26),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(subject.toUpperCase(), style: AppText.label(size: 12, weight: FontWeight.w800, color: ink)),
            const Spacer(),
            Text(title, style: AppText.display(size: 32, height: 1.06, spacing: -0.6, color: ink)),
          ]),
        ),
      ]),
    );
  }
}

class LessHintV2 extends StatelessWidget {
  const LessHintV2({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Scene(
      children: [
        Text('Oggi · 3 di 5', style: AppText.body(size: 14, weight: FontWeight.w600, color: p.inkMuted)),
        const SizedBox(height: 14),
        Expanded(
          child: Stack(clipBehavior: Clip.none, children: [
            // The next card waiting behind.
            Positioned.fill(top: 0, bottom: 70, left: 14, right: 14, child: Opacity(opacity: 0.5, child: _Card(kHistory, 'Storia', '', Icons.account_balance_rounded))),
            Positioned.fill(
              bottom: 0,
              top: 80,
              child: Transform.rotate(angle: 0.035, child: _Card(kSport, 'Sport', 'Perché le palline da golf hanno le fossette?', Icons.sports_golf_rounded)),
            ),
            // The gesture, drawn: a fingertip and its trail.
            Positioned(
              left: 0,
              right: 0,
              bottom: -26,
              child: Center(
                child: Column(children: [
                  Container(
                    width: 8,
                    height: 70,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.white.withValues(alpha: 0), Colors.white.withValues(alpha: 0.9)]),
                    ),
                  ),
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.9),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 16, offset: const Offset(0, 6))],
                    ),
                    child: const Icon(Icons.south_rounded, color: Colors.black, size: 22),
                  ),
                ]),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 44),
        Text('Non ti interessa?', textAlign: TextAlign.center, style: AppText.display(size: 28, spacing: -0.6, color: p.ink)),
        const SizedBox(height: 6),
        Text('Trascinala giù. Domani vedrai meno carte di Sport.', textAlign: TextAlign.center, style: AppText.body(size: 16, height: 1.4, color: p.inkMuted)),
        const SizedBox(height: 10),
      ],
    );
  }
}

class LessToastV2 extends StatelessWidget {
  const LessToastV2({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Scene(
      children: [
        Text('Oggi · 4 di 5', style: AppText.body(size: 14, weight: FontWeight.w600, color: p.inkMuted)),
        const SizedBox(height: 14),
        Expanded(child: _Card(kHistory, 'Storia', 'La città che ha cambiato nome sette volte in un secolo.', Icons.location_city_rounded)),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
          decoration: BoxDecoration(
            color: p.isDark ? const Color(0xFF1E1E24) : const Color(0xFF16161A),
            borderRadius: BorderRadius.circular(26),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: p.isDark ? 0.3 : 0.12), blurRadius: 20, offset: const Offset(0, 8))],
          ),
          child: Row(children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: kSport, borderRadius: BorderRadius.circular(14)),
              child: Icon(Icons.trending_down_rounded, color: inkOn(kSport), size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Meno Sport', style: AppText.body(size: 16, weight: FontWeight.w700, color: Colors.white)),
                Text('Da domani, una carta su dieci', style: AppText.body(size: 13, color: Colors.white.withValues(alpha: 0.6))),
              ]),
            ),
            // Undo, with the seconds it has left drawn round it.
            SizedBox(
              width: 92,
              height: 44,
              child: Stack(children: [
                Container(decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(22))),
                FractionallySizedBox(widthFactor: 0.62, child: Container(decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(22)))),
                Center(child: Text('Annulla', style: AppText.body(size: 15, weight: FontWeight.w700, color: Colors.white))),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 6),
      ],
    );
  }
}

class LessUnderstoodV2 extends StatelessWidget {
  const LessUnderstoodV2({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    Widget tile(String name, Color c, IconData icon, double h, String tag, bool up) => Container(
      height: h,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(26)),
      child: Stack(children: [
        Positioned(right: -24, bottom: -24, child: Icon(icon, size: h * 0.9, color: inkOn(c).withValues(alpha: 0.12))),
        Glow(const Alignment(-1, -1), Colors.white, radius: 1.2, alpha: 0.22),
        Padding(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(up ? Icons.north_rounded : Icons.south_rounded, size: 18, color: inkOn(c)),
              const SizedBox(width: 4),
              Text(tag, style: AppText.label(size: 12, weight: FontWeight.w800, color: inkOn(c))),
            ]),
            const Spacer(),
            Text(name, style: AppText.display(size: up ? 34 : 22, color: inkOn(c))),
          ]),
        ),
      ]),
    );
    return Scene(
      layers: [Glow(const Alignment(-0.6, 0.2), kHistory, radius: 0.8, alpha: p.isDark ? 0.18 : 0.14)],
      children: [
        const SizedBox(height: 16),
        kicker('Il tuo mix, aggiornato', p.inkMuted),
        const SizedBox(height: 10),
        Text('Abbiamo\ncapito.', style: AppText.display(size: 48, height: 0.98, spacing: -1.5, color: p.ink)),
        const SizedBox(height: 12),
        Text('Tre carte di Sport trascinate giù. Ogni Storia letta fino in fondo.', style: AppText.body(size: 16, height: 1.4, color: p.inkMuted)),
        const SizedBox(height: 26),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(flex: 3, child: tile('Storia', kHistory, Icons.account_balance_rounded, 250, 'PIÙ', true)),
          const SizedBox(width: 12),
          Expanded(flex: 2, child: tile('Sport', kSport, Icons.sports_soccer_rounded, 120, 'MENO', false)),
        ]),
        const SizedBox(height: 22),
        kicker('Le tue carte, da domani', p.inkMuted),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 16,
            child: Row(children: [
              for (final (Color c, int f) in [(kHistory, 34), (kScience, 22), (kPsych, 18), (kSpace, 16), (kSport, 6)]) ...[
                Expanded(flex: f, child: Container(color: c)),
                const SizedBox(width: 2),
              ],
            ]),
          ),
        ),
        const SizedBox(height: 8),
        Row(children: [
          for (final (String n, Color c) in [('Storia', kHistory), ('Scienza', kScience), ('Psicologia', kPsych), ('Spazio', kSpace), ('Sport', kSport)]) ...[
            Container(width: 8, height: 8, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
            const SizedBox(width: 4),
            Text(n, style: AppText.body(size: 12, color: p.inkMuted)),
            const SizedBox(width: 10),
          ],
        ]),
        const SizedBox(height: 16),
        Text('Sport non sparisce: torna ogni tanto, per non chiuderti fuori da niente.', style: AppText.body(size: 13, height: 1.4, color: p.inkMuted)),
        const Spacer(),
        const Chunky('Perfetto'),
        const SizedBox(height: 16),
        Center(child: Text('Rivedi il mix', style: AppText.body(size: 15, weight: FontWeight.w700, color: p.ink))),
        const SizedBox(height: 8),
      ],
    );
  }
}

// ==================================== 5. weekly suggestion as a card

class SuggestionV2 extends StatelessWidget {
  const SuggestionV2({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final Color hue = kHistory;
    final bool dark = p.isDark;
    return Scene(
      children: [
        Text('Fine giornata · 6 di 6', style: AppText.body(size: 14, weight: FontWeight.w600, color: p.inkMuted)),
        const SizedBox(height: 14),
        Expanded(
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(34),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: dark ? [const Color(0xFF2B1A06), const Color(0xFF120B03)] : [const Color(0xFFFFE9C2), const Color(0xFFFFF7EA)],
              ),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: dark ? 0.4 : 0.1), blurRadius: 30, offset: const Offset(0, 14))],
            ),
            child: Stack(children: [
              Glow(const Alignment(0, -0.6), hue, radius: 0.8, alpha: dark ? 0.45 : 0.4),
              // A temple at dusk: the subject, drawn.
              Positioned(left: 0, right: 0, top: 40, height: 230, child: CustomPaint(painter: _Temple(hue, dark))),
              Padding(
                padding: const EdgeInsets.fromLTRB(26, 22, 26, 24),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Icon(Icons.auto_awesome_rounded, size: 16, color: legibleOn(hue, dark ? kNight : Colors.white)),
                    const SizedBox(width: 6),
                    kicker('Una cosa su di te', legibleOn(hue, dark ? kNight : Colors.white)),
                  ]),
                  const Spacer(),
                  Text('Leggi sempre fino in fondo la storia antica.', style: AppText.display(size: 34, height: 1.05, spacing: -0.8, color: dark ? Colors.white : const Color(0xFF2A1A05))),
                  const SizedBox(height: 12),
                  Row(children: [
                    for (int i = 0; i < 6; i++)
                      Container(width: 18, height: 6, margin: const EdgeInsets.only(right: 4), decoration: BoxDecoration(color: hue, borderRadius: BorderRadius.circular(3))),
                    const SizedBox(width: 6),
                    Text('6 su 6 questa settimana', style: AppText.body(size: 13, weight: FontWeight.w600, color: (dark ? Colors.white : Colors.black).withValues(alpha: 0.6))),
                  ]),
                  const SizedBox(height: 22),
                  Text('Ne vuoi di più?', style: AppText.display(size: 20, color: dark ? Colors.white : const Color(0xFF2A1A05))),
                  const SizedBox(height: 12),
                  Chunky('Sì, più storia antica', color: hue),
                  const SizedBox(height: 14),
                  Center(child: Text('Va bene così', style: AppText.body(size: 15, weight: FontWeight.w700, color: (dark ? Colors.white : Colors.black).withValues(alpha: 0.55)))),
                ]),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        Center(child: Text('Un suggerimento a settimana, mai di più.', style: AppText.body(size: 13, color: p.inkMuted))),
      ],
    );
  }
}

class _Temple extends CustomPainter {
  final Color hue;
  final bool dark;
  _Temple(this.hue, this.dark);

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width, h = size.height;
    final Paint sun = Paint()..shader = RadialGradient(colors: [mix(hue, Colors.white, 0.5), hue.withValues(alpha: 0)]).createShader(Rect.fromCircle(center: Offset(w * 0.5, h * 0.5), radius: 90));
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), 90, sun);
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), 46, Paint()..color = mix(hue, Colors.white, 0.35));
    final Color stone = dark ? const Color(0xFF3A2609) : const Color(0xFFE2B66A);
    final Paint s = Paint()..color = stone;
    final double l = w * 0.2, r = w * 0.8, base = h * 0.92;
    // Pediment, architrave, columns, steps.
    canvas.drawPath(Path()..moveTo(l - 8, h * 0.36)..lineTo(w / 2, h * 0.16)..lineTo(r + 8, h * 0.36)..close(), s);
    canvas.drawRect(Rect.fromLTRB(l - 4, h * 0.36, r + 4, h * 0.44), s);
    for (int i = 0; i < 6; i++) {
      final double x = l + 6 + i * (r - l - 22) / 5;
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, h * 0.46, 12, base - h * 0.46 - 14), const Radius.circular(3)), s);
    }
    canvas.drawRect(Rect.fromLTRB(l - 10, base - 14, r + 10, base - 7), s);
    canvas.drawRect(Rect.fromLTRB(l - 20, base - 7, r + 20, base), s);
  }

  @override
  bool shouldRepaint(_Temple old) => false;
}
