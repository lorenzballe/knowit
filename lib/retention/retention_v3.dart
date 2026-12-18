// Design only, round three: restraint. One accent per screen (the subject's
// colour), type that leads, left alignment, data with labelled values, and
// drawings only where they show the subject. No glows, rays, confetti or
// faded clip-art. Not wired into the app yet.
import 'package:flutter/material.dart';

import '../data/topics.dart';
import '../theme.dart';
import 'fx.dart' show Hills, Medal, mix, fitRing;
import 'retention_screens.dart' show Chunky, kHistory, kScience, kSpace, kSport, kPsych, darker;
import 'subject_level.dart';

/// A screen: ground, optional layers, safe left-aligned column.
class Page3 extends StatelessWidget {
  final Color? ground;
  final List<Widget> layers;
  final List<Widget> children;
  const Page3({super.key, this.ground, this.layers = const [], required this.children});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: ground ?? context.p.surface,
    body: Stack(children: [
      ...layers,
      SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ),
      ),
    ]),
  );
}

Widget back(BuildContext c, [Color? ink]) => Align(
  alignment: Alignment.centerLeft,
  child: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: ink ?? c.p.ink),
);

// ================================================== 1. level path

typedef Stop = (int level, String era, IconData icon);

class PathV3 extends StatelessWidget {
  const PathV3({super.key});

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
    final bool dark = p.isDark;
    final Color hue = kHistory;
    final SubjectLevel s = SubjectLevel('Storia', hue, 5, 21);
    final Color ground = dark ? const Color(0xFF0E0C0A) : const Color(0xFFF6F2EA);
    final Color ink = p.ink;
    return Scaffold(
      backgroundColor: ground,
      body: LayoutBuilder(builder: (context, box) {
        final double W = box.maxWidth, H = box.maxHeight;
        const List<double> xs = [0.62, 0.30, 0.62, 0.34, 0.60];
        const List<double> ys = [0.80, 0.665, 0.545, 0.44, 0.35];
        Offset at(int i) => Offset(W * xs[i], H * ys[i]);
        return Stack(children: [
          // The land, drawn in the subject's hue: the one illustration.
          Positioned(left: 0, right: 0, bottom: 0, height: H * 0.7, child: CustomPaint(painter: Hills(hue, ground))),
          Positioned.fill(child: CustomPaint(painter: _Road3([for (int i = 0; i < stops.length; i++) at(i)], hue, dark, 1))),
          for (int i = 0; i < stops.length; i++)
            _Node3(stops[i], stops[i].$1 < s.level ? 1 : stops[i].$1 == s.level ? 2 : 0, hue, at(i), s, ink, dark),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                back(context),
                const SizedBox(height: 22),
                Text('Storia', style: AppText.body(size: 15, weight: FontWeight.w600, color: legibleOn(hue, ground))),
                Text('Livello 5', style: AppText.display(size: 44, height: 1.05, spacing: -1.2, color: ink)),
                const SizedBox(height: 4),
                Text('${s.left} carte al Medioevo', style: AppText.body(size: 16, color: p.inkMuted)),
                const Spacer(),
                Chunky('Continua con Roma', color: hue),
              ]),
            ),
          ),
        ]);
      }),
    );
  }
}

class _Node3 extends StatelessWidget {
  final Stop st;
  final int state;
  final Color hue;
  final Offset at;
  final SubjectLevel s;
  final Color ink;
  final bool dark;
  const _Node3(this.st, this.state, this.hue, this.at, this.s, this.ink, this.dark);

  @override
  Widget build(BuildContext context) {
    final double d = state == 2 ? 76 : 54;
    final bool right = at.dx < 200;
    final Color off = dark ? const Color(0xFF26221D) : Colors.white;
    final Widget disc = Container(
      width: d,
      height: d,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: state == 0 ? off : hue,
        boxShadow: [BoxShadow(color: state == 0 ? (dark ? Colors.black : const Color(0xFFE2D8C6)) : darker(hue, 0.3), offset: const Offset(0, 5))],
      ),
      child: Icon(state == 1 ? Icons.check_rounded : st.$3, size: state == 2 ? 34 : 24, color: state == 0 ? ink.withValues(alpha: 0.3) : inkOn(hue)),
    );
    final double nd = state == 2 ? 100 : d;
    final Widget node = state == 2 ? fitRing(100, s.progress, [hue, hue], 6, hue.withValues(alpha: 0.2), child: disc) : disc;
    final Widget label = Column(
      crossAxisAlignment: right ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(st.$2, style: AppText.display(size: state == 2 ? 20 : 16, color: ink.withValues(alpha: state == 0 ? 0.45 : 1))),
        Text(state == 2 ? '${s.done} di ${s.need} carte' : 'Livello ${st.$1}', style: AppText.body(size: 12, color: ink.withValues(alpha: state == 0 ? 0.4 : 0.6))),
      ],
    );
    return Positioned(
      left: right ? at.dx - nd / 2 : null,
      right: right ? null : MediaQuery.sizeOf(context).width - at.dx - nd / 2,
      top: at.dy - nd / 2,
      child: Row(mainAxisSize: MainAxisSize.min, textDirection: right ? TextDirection.ltr : TextDirection.rtl, children: [node, const SizedBox(width: 12), label]),
    );
  }
}

class _Road3 extends CustomPainter {
  final List<Offset> pts;
  final Color hue;
  final bool dark;
  final int doneUntil;
  _Road3(this.pts, this.hue, this.dark, this.doneUntil);

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < pts.length - 1; i++) {
      final Offset a = pts[i], b = pts[i + 1];
      final double my = (a.dy + b.dy) / 2;
      final Path path = Path()..moveTo(a.dx, a.dy)..cubicTo(a.dx, my, b.dx, my, b.dx, b.dy);
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12
          ..strokeCap = StrokeCap.round
          ..color = i < doneUntil ? hue : (dark ? const Color(0xFF26221D) : Colors.white),
      );
    }
  }

  @override
  bool shouldRepaint(_Road3 old) => false;
}

// ================================================ 1c. end of day

class DayEndV3 extends StatelessWidget {
  const DayEndV3({super.key});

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
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(child: Text('Hai letto\ntutte e cinque.', style: AppText.display(size: 36, height: 1.05, spacing: -1, color: p.ink))),
        Text('5/5', style: AppText.display(size: 56, height: 0.9, spacing: -2, color: p.inkFaint)),
      ]),
      const SizedBox(height: 40),
      Text('Dove sei arrivato', style: AppText.display(size: 20, color: p.ink)),
      const SizedBox(height: 18),
      for (final s in subs) ...[
        _Segments(s),
        const SizedBox(height: 22),
      ],
      const Spacer(),
      Text('Storia sale al livello 6 con la prossima carta.', style: AppText.body(size: 15, height: 1.4, color: p.ink)),
      const SizedBox(height: 16),
      const Chunky('A domani'),
      const SizedBox(height: 6),
    ]);
  }
}

/// A level as the cards inside it: one tick per card, the read ones filled.
class _Segments extends StatelessWidget {
  final SubjectLevel s;
  const _Segments(this.s);

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final bool lead = s.name == 'Storia';
    final Color c = lead ? legibleOn(s.color, p.surface) : p.ink;
    const int ticks = 20;
    final int on = (s.progress * ticks).round();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
        Text(s.name, style: AppText.body(size: 16, weight: FontWeight.w700, color: p.ink)),
        const SizedBox(width: 8),
        Text('livello ${s.level}, ${s.tier.toLowerCase()}', style: AppText.body(size: 14, color: p.inkMuted)),
        const Spacer(),
        Text(s.left == 1 ? 'manca 1' : 'mancano ${s.left}', style: AppText.body(size: 13, weight: FontWeight.w600, color: lead ? c : p.inkMuted)),
      ]),
      const SizedBox(height: 10),
      Row(children: [
        for (int i = 0; i < ticks; i++)
          Expanded(
            child: Container(
              height: 14,
              margin: EdgeInsets.only(right: i == ticks - 1 ? 0 : 3),
              decoration: BoxDecoration(color: i < on ? c : p.line, borderRadius: BorderRadius.circular(2)),
            ),
          ),
      ]),
    ]);
  }
}

// =================================================== 1d. level up

class LevelUpV3 extends StatelessWidget {
  const LevelUpV3({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final Color hue = kHistory;
    final Color ground = p.isDark ? const Color(0xFF14100A) : const Color(0xFFFFF4E0);
    return Page3(ground: ground, children: [
      const SizedBox(height: 26),
      Medal(size: 132, hues: [mix(hue, Colors.white, 0.08), mix(hue, Colors.red, 0.3)], icon: Icons.account_balance_rounded, number: '6'),
      const SizedBox(height: 28),
      Text('Storia, livello 6', style: AppText.body(size: 16, weight: FontWeight.w600, color: legibleOn(hue, ground))),
      const SizedBox(height: 6),
      Text('Sei Esperto.', style: AppText.display(size: 58, height: 1, spacing: -2, color: p.ink)),
      const SizedBox(height: 14),
      Text('Da qui le carte di Storia vanno più a fondo: meno aneddoti, più cause.', style: AppText.body(size: 17, height: 1.45, color: p.inkMuted)),
      const SizedBox(height: 34),
      // The ladder of titles, so the step has a place on it.
      _Ladder(hue: hue, ground: ground, at: 2),
      const Spacer(),
      Chunky('Continua', color: hue),
      const SizedBox(height: 6),
    ]);
  }
}

class _Ladder extends StatelessWidget {
  final Color hue;
  final Color ground;
  final int at;
  const _Ladder({required this.hue, required this.ground, required this.at});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final Color c = legibleOn(hue, ground);
    return Column(children: [
      Row(children: [
        for (int i = 0; i < kTiers.length; i++)
          Expanded(
            child: Container(
              height: 6,
              margin: EdgeInsets.only(right: i == kTiers.length - 1 ? 0 : 4),
              decoration: BoxDecoration(color: i <= at ? c : p.ink.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(3)),
            ),
          ),
      ]),
      const SizedBox(height: 8),
      Row(children: [
        for (int i = 0; i < kTiers.length; i++)
          Expanded(
            child: (i != at && i != 0 && i != kTiers.length - 1) ? const SizedBox() : Text(kTiers[i], maxLines: 1, softWrap: false, overflow: TextOverflow.visible, style: AppText.body(size: 12, weight: i == at ? FontWeight.w700 : FontWeight.w400, color: i == at ? p.ink : p.inkMuted)),
          ),
      ]),
    ]);
  }
}

// ============================================ 2. "Stai migliorando"

class ImprovingV3 extends StatelessWidget {
  const ImprovingV3({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final Color hue = kHistory;
    final Color c = legibleOn(hue, p.surface);
    const List<int> days = [6, 6, 7, 6, 7, 8, 8];
    return Page3(children: [
      const SizedBox(height: 30),
      Text('La tua prima settimana', style: AppText.body(size: 15, weight: FontWeight.w600, color: p.inkMuted)),
      const SizedBox(height: 4),
      Text('In Storia rispondi meglio.', style: AppText.display(size: 36, height: 1.05, spacing: -1, color: p.ink)),
      const SizedBox(height: 28),
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text('6', style: AppText.display(size: 64, height: 0.9, color: p.inkFaint)),
        Padding(padding: const EdgeInsets.fromLTRB(10, 0, 10, 12), child: Icon(Icons.arrow_forward_rounded, color: p.inkFaint, size: 26)),
        Text('8', style: AppText.display(size: 64, height: 0.9, color: c)),
        const SizedBox(width: 12),
        Expanded(child: Padding(padding: const EdgeInsets.only(bottom: 8), child: Text('risposte giuste su 10, lunedì e oggi', style: AppText.body(size: 14, height: 1.3, color: p.inkMuted)))),
      ]),
      const SizedBox(height: 26),
      SizedBox(height: 190, child: _Bars(days, c)),
      const SizedBox(height: 30),
      Text('Le altre', style: AppText.display(size: 20, color: p.ink)),
      const SizedBox(height: 12),
      for (final (String n, Color col, int a, int b) in [('Scienza', kScience, 5, 7), ('Psicologia', kPsych, 7, 8)]) ...[
        Row(children: [
          Expanded(child: Text(n, style: AppText.body(size: 16, color: p.ink))),
          Text('$a', style: AppText.body(size: 16, color: p.inkFaint)),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: Icon(Icons.arrow_forward_rounded, size: 14, color: p.inkFaint)),
          Text('$b su 10', style: AppText.body(size: 16, weight: FontWeight.w700, color: p.ink)),
        ]),
        const SizedBox(height: 12),
      ],
      const Spacer(),
      const Chunky('Continua'),
      const SizedBox(height: 6),
    ]);
  }
}

/// A day per bar, its score written on it: the data, not a decoration.
class _Bars extends StatelessWidget {
  final List<int> v;
  final Color c;
  const _Bars(this.v, this.c);

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    const List<String> d = ['Lun', 'Mar', 'Mer', 'Gio', 'Ven', 'Sab', 'Oggi'];
    return LayoutBuilder(builder: (_, box) {
      final double maxH = box.maxHeight - 40;
      return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        for (int i = 0; i < v.length; i++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i == v.length - 1 ? 0 : 8),
              child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                Text('${v[i]}', style: AppText.body(size: 13, weight: FontWeight.w700, color: i == v.length - 1 ? c : p.inkMuted)),
                const SizedBox(height: 4),
                Container(
                  height: maxH * v[i] / 10,
                  decoration: BoxDecoration(color: i == v.length - 1 ? c : c.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(6)),
                ),
                const SizedBox(height: 6),
                Text(d[i], style: AppText.body(size: 12, color: p.inkMuted)),
              ]),
            ),
          ),
      ]);
    });
  }
}

// ================================================== 3. weekly goal

class WeeklyV3 extends StatelessWidget {
  const WeeklyV3({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    const List<int> week = [1, 1, 2, 1, 1, 3, 0];
    const List<String> days = ['L', 'M', 'M', 'G', 'V', 'S', 'D'];
    return Page3(children: [
      const SizedBox(height: 30),
      Text('Questa settimana', style: AppText.body(size: 15, weight: FontWeight.w600, color: p.inkMuted)),
      const SizedBox(height: 4),
      Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Expanded(child: Text('Cinque giorni su sette.', style: AppText.display(size: 36, height: 1.05, spacing: -1, color: p.ink))),
        const SizedBox(width: 12),
        fitRing(96, 5 / 7, [p.ink, p.ink], 12, p.line,
            child: Text('5', style: AppText.display(size: 34, color: p.ink))),
      ]),
      const SizedBox(height: 12),
      Text('Domenica chiude la settimana piena.', style: AppText.body(size: 16, color: p.inkMuted)),
      const SizedBox(height: 30),
      Row(children: [
        for (int i = 0; i < 7; i++)
          Expanded(
            child: Column(children: [
              Container(
                height: 48,
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: week[i] == 1 ? p.ink : week[i] == 2 ? p.ink.withValues(alpha: 0.18) : p.line,
                  borderRadius: BorderRadius.circular(12),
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
              Text(days[i], style: AppText.body(size: 12, color: p.inkMuted)),
            ]),
          ),
      ]),
      const SizedBox(height: 30),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.ac_unit_rounded, size: 22, color: p.ink),
        const SizedBox(width: 12),
        Expanded(
          child: Text.rich(TextSpan(children: [
            TextSpan(text: 'Hai 2 jolly. ', style: AppText.body(size: 16, weight: FontWeight.w700, color: p.ink)),
            TextSpan(text: 'Mercoledì ne hai usato uno. Ne guadagni un altro a ogni settimana piena.', style: AppText.body(size: 16, height: 1.4, color: p.inkMuted)),
          ])),
        ),
      ]),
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
              Text('Manca un giorno alla settimana piena', style: AppText.body(size: 15, weight: FontWeight.w600, color: p.ink)),
              Text('Cinque carte, tre minuti.', style: AppText.body(size: 14, color: p.inkMuted)),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 6),
    ]);
  }
}

// ============================================ 4. teaching "Meno così"

/// A card as the reader sees it: colour, subject, question. Nothing faded.
class _Card3 extends StatelessWidget {
  final Color color;
  final String subject;
  final String title;
  final String line;
  const _Card3(this.color, this.subject, this.title, this.line);

  @override
  Widget build(BuildContext context) {
    final Color ink = inkOn(color);
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(32)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(subject, style: AppText.body(size: 14, weight: FontWeight.w700, color: ink)),
        const Spacer(),
        Text(title, style: AppText.display(size: 32, height: 1.06, spacing: -0.6, color: ink)),
        const SizedBox(height: 12),
        Text(line, style: AppText.body(size: 16, height: 1.4, color: ink.withValues(alpha: 0.75))),
      ]),
    );
  }
}

class LessHintV3 extends StatelessWidget {
  const LessHintV3({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Page3(children: [
      Text('3 di 5', style: AppText.body(size: 14, weight: FontWeight.w600, color: p.inkMuted)),
      const SizedBox(height: 14),
      Expanded(
        child: Transform.translate(
          offset: const Offset(0, 36),
          child: _Card3(kSport, 'Sport', 'Perché le palline da golf hanno le fossette?', 'Un velo d\'aria resta attaccato alla pallina e la fa volare il doppio.'),
        ),
      ),
      const SizedBox(height: 60),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: p.inverse, shape: BoxShape.circle),
          child: Icon(Icons.south_rounded, color: p.onInverse, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Lo Sport non fa per te?', style: AppText.display(size: 22, color: p.ink)),
            const SizedBox(height: 4),
            Text('Trascina la carta in basso e domani ne vedrai meno.', style: AppText.body(size: 15, height: 1.4, color: p.inkMuted)),
          ]),
        ),
      ]),
      const SizedBox(height: 10),
    ]);
  }
}

class LessToastV3 extends StatelessWidget {
  const LessToastV3({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Page3(children: [
      Text('4 di 5', style: AppText.body(size: 14, weight: FontWeight.w600, color: p.inkMuted)),
      const SizedBox(height: 14),
      Expanded(child: _Card3(kHistory, 'Storia', 'La città che ha cambiato nome sette volte in un secolo.', 'Da Costantinopoli a Istanbul, passando per nomi che nessuno ricorda.')),
      const SizedBox(height: 18),
      Container(
        padding: const EdgeInsets.fromLTRB(20, 10, 8, 10),
        decoration: BoxDecoration(color: p.inverse, borderRadius: BorderRadius.circular(22)),
        child: Row(children: [
          Expanded(child: Text('Meno carte di Sport', style: AppText.body(size: 16, weight: FontWeight.w600, color: p.onInverse))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(color: p.onInverse.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(16)),
            child: Text('Annulla', style: AppText.body(size: 15, weight: FontWeight.w700, color: p.onInverse)),
          ),
        ]),
      ),
      const SizedBox(height: 6),
    ]);
  }
}

class LessUnderstoodV3 extends StatelessWidget {
  const LessUnderstoodV3({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final List<(String, Color, int, int)> mix5 = [
      ('Storia', kHistory, 22, 34),
      ('Scienza', kScience, 22, 24),
      ('Psicologia', kPsych, 18, 20),
      ('Spazio', kSpace, 18, 18),
      ('Sport', kSport, 20, 4),
    ];
    Widget bar(bool after) => ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        height: 28,
        child: Row(children: [
          for (final m in mix5) Expanded(flex: after ? m.$4 : m.$3, child: Container(margin: const EdgeInsets.only(right: 2), color: m.$2)),
        ]),
      ),
    );
    return Page3(children: [
      const SizedBox(height: 30),
      Text('Il tuo mix', style: AppText.body(size: 15, weight: FontWeight.w600, color: p.inkMuted)),
      const SizedBox(height: 4),
      Text('Meno Sport,\npiù Storia.', style: AppText.display(size: 44, height: 1.02, spacing: -1.4, color: p.ink)),
      const SizedBox(height: 14),
      Text('Hai trascinato giù tre carte di Sport e letto fino in fondo ogni carta di Storia.', style: AppText.body(size: 16, height: 1.45, color: p.inkMuted)),
      const SizedBox(height: 34),
      Text('Finora', style: AppText.body(size: 13, weight: FontWeight.w600, color: p.inkMuted)),
      const SizedBox(height: 8),
      bar(false),
      const SizedBox(height: 18),
      Text('Da domani', style: AppText.body(size: 13, weight: FontWeight.w600, color: p.ink)),
      const SizedBox(height: 8),
      bar(true),
      const SizedBox(height: 14),
      Wrap(spacing: 14, runSpacing: 6, children: [
        for (final m in mix5)
          Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: m.$2, borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 6),
            Text('${m.$1} ${m.$4}%', style: AppText.body(size: 13, color: p.inkMuted)),
          ]),
      ]),
      const Spacer(),
      const Chunky('Va bene'),
      const SizedBox(height: 16),
      Center(child: Text('Cambia il mix', style: AppText.body(size: 15, weight: FontWeight.w700, color: p.ink))),
      const SizedBox(height: 8),
    ]);
  }
}

// ============================================ 5. weekly suggestion

class SuggestionV3 extends StatelessWidget {
  const SuggestionV3({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final Color hue = kHistory;
    final Color ink = inkOn(hue);
    return Page3(children: [
      Text('Dopo le cinque di oggi', style: AppText.body(size: 14, weight: FontWeight.w600, color: p.inkMuted)),
      const SizedBox(height: 14),
      Expanded(
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: hue, borderRadius: BorderRadius.circular(32)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(height: 210, child: CustomPaint(painter: _Temple3(ink))),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(26, 6, 26, 24),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Questa settimana', style: AppText.body(size: 14, weight: FontWeight.w700, color: ink)),
                  const SizedBox(height: 10),
                  Text('Hai letto fino in fondo tutte e sei le carte sull\'antica Roma.', style: AppText.display(size: 28, height: 1.1, spacing: -0.5, color: ink)),
                  const Spacer(),
                  Text('Ne vuoi di più?', style: AppText.body(size: 16, color: ink.withValues(alpha: 0.75))),
                  const SizedBox(height: 12),
                  Container(
                    height: 54,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(18)),
                    child: Text('Sì, più storia antica', style: AppText.body(size: 17, weight: FontWeight.w700, color: hue)),
                  ),
                  const SizedBox(height: 14),
                  Center(child: Text('No, va bene così', style: AppText.body(size: 15, weight: FontWeight.w600, color: ink.withValues(alpha: 0.7)))),
                ]),
              ),
            ),
          ]),
        ),
      ),
    ]);
  }
}

/// A temple front in line, the card's own ink on its colour.
class _Temple3 extends CustomPainter {
  final Color ink;
  _Temple3(this.ink);

  @override
  void paint(Canvas canvas, Size size) {
    final Paint s = Paint()
      ..color = ink.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeJoin = StrokeJoin.round;
    final double l = 26, r = size.width * 0.62, base = size.height - 16, top = 46;
    canvas.drawPath(Path()..moveTo(l, top + 28)..lineTo((l + r) / 2, top)..lineTo(r, top + 28)..close(), s);
    canvas.drawRect(Rect.fromLTRB(l, top + 28, r, top + 42), s);
    for (int i = 0; i < 6; i++) {
      final double x = l + 8 + i * (r - l - 26) / 5;
      canvas.drawRect(Rect.fromLTWH(x, top + 48, 10, base - top - 60), s);
    }
    canvas.drawRect(Rect.fromLTRB(l - 6, base - 10, r + 6, base), s);
  }

  @override
  bool shouldRepaint(_Temple3 old) => false;
}
