// Design only, not wired into the app yet. Skills (abilità) as a growth axis
// of their own, beside the subjects: what you can do, not only what you know.
//
//   6. the skills hub: each skill with its level, its bar, what trains it
//   7. one skill: its path, the moves it trains, the books chosen for it
//   8. "Utile per" redesigned (lib/screens/area_screen.dart today)
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/skills.dart';
import '../data/topics.dart';
import '../theme.dart';
import 'retention_screens.dart';
import 'subject_level.dart';

/// A skill's badge: its two hues as a gradient disc with a lip, its mark.
class SkillBadge extends StatelessWidget {
  final List<Color> hues;
  final IconData icon;
  final double size;
  const SkillBadge(this.hues, this.icon, {super.key, this.size = 48});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: hues,
      ),
      boxShadow: [
        BoxShadow(color: darker(hues.last, 0.35), offset: Offset(0, size / 12)),
      ],
    ),
    child: Icon(icon, color: Colors.white, size: size * 0.46),
  );
}

typedef SkillRowData = (Skill, IconData, String, int, int, String);

const List<SkillRowData> kMySkills = [
  (Skill.decisions, Icons.alt_route_rounded, 'Decidere meglio', 4, 18,
      'Bias, probabilità, scelte'),
  (Skill.critical, Icons.psychology_alt_rounded, 'Pensiero critico', 3, 9,
      'Argomenti, fallacie, prove'),
  (Skill.people, Icons.diversity_3_rounded, 'Capire le persone', 2, 11,
      'Emozioni, motivazioni, gruppi'),
];

const List<SkillRowData> kOtherSkills = [
  (Skill.fakes, Icons.fact_check_rounded, 'Smascherare i falsi', 1, 3,
      'Fonti, numeri truccati'),
  (Skill.numbers, Icons.functions_rounded, 'Ragionare coi numeri', 1, 0,
      'Stime, percentuali, rischio'),
];

// ---------------------------------------------------- 6. skills hub

class SkillsHub extends StatelessWidget {
  const SkillsHub({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    Widget row(SkillRowData d, {bool dim = false}) {
      final SubjectLevel s = SubjectLevel(d.$3, d.$1.colour, d.$4, d.$5);
      return Row(
        children: [
          Opacity(opacity: dim ? 0.5 : 1, child: SkillBadge(d.$1.hues, d.$2)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text(
                        d.$3,
                        style: AppText.display(size: 19, color: p.ink),
                      ),
                    ),
                    Text(
                      dim ? 'Inizia' : 'liv. ${d.$4}',
                      style: AppText.body(
                        size: 13,
                        weight: FontWeight.w700,
                        color: dim
                            ? p.inkMuted
                            : legibleOn(d.$1.colour, p.surfaceRaised),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(dim ? d.$6 : '${s.tier} · ${d.$6}', style: AppText.body(size: 13, color: p.inkMuted)),
                if (!dim) ...[
                  const SizedBox(height: 9),
                  LevelBar(value: s.progress, color: d.$1.colour),
                ],
              ],
            ),
          ),
        ],
      );
    }

    return Frame(
      children: [
        const SizedBox(height: 16),
        eyebrow(context, 'Il tuo viaggio'),
        const SizedBox(height: 8),
        Text('Abilità', style: AppText.display(size: 40, height: 1, color: p.ink)),
        const SizedBox(height: 10),
        Text(
          'Non cosa sai: cosa sai fare. Ogni carta che le allena le fa salire.',
          style: AppText.body(size: 16, height: 1.4, color: p.inkMuted),
        ),
        const SizedBox(height: 22),
        Pane(
          child: Column(
            children: [
              for (final d in kMySkills) ...[
                row(d),
                if (d != kMySkills.last) const SizedBox(height: 22),
              ],
            ],
          ),
        ),
        const SizedBox(height: 22),
        eyebrow(context, 'Le altre'),
        const SizedBox(height: 10),
        Pane(
          child: Column(
            children: [
              for (final d in kOtherSkills) ...[
                row(d, dim: true),
                if (d != kOtherSkills.last) const SizedBox(height: 20),
              ],
            ],
          ),
        ),
        const Spacer(),
        Center(
          child: Text(
            'Questa settimana: +6 carte di Decidere meglio',
            style: AppText.body(size: 13, weight: FontWeight.w600, color: p.inkMuted),
          ),
        ),
        const SizedBox(height: 6),
      ],
    );
  }
}

// ---------------------------------------------------- 7. one skill

/// A book cover drawn, not photographed. Real covers replace it when wired.
class BookCover extends StatelessWidget {
  final String title;
  final String author;
  final List<Color> hues;
  final double width;
  const BookCover(this.title, this.author, this.hues,
      {super.key, this.width = 96});

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: width * 1.45,
    padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: hues,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.22),
          blurRadius: 14,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: AppText.display(size: 15, height: 1.1, color: Colors.white)),
        const Spacer(),
        Text(author,
            style: AppText.body(
                size: 12, color: Colors.white.withValues(alpha: 0.8))),
      ],
    ),
  );
}

class SkillDetail extends StatelessWidget {
  const SkillDetail({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    const Skill sk = Skill.decisions;
    final SubjectLevel s = SubjectLevel('Decidere meglio', sk.colour, 4, 18);
    final Color c = legibleOn(sk.colour, p.surface);
    final List<(String, String, List<Color>)> books = [
      ('Pensieri lenti e veloci', 'D. Kahneman', sk.hues),
      ('Decisive', 'C. e D. Heath',
          [const Color(0xFF2B5CFF), const Color(0xFF1A2E8A)]),
      ('Superforecasting', 'P. Tetlock',
          [const Color(0xFF3A3A44), const Color(0xFF15151A)]),
    ];
    return Frame(
      children: [
        backRow(context, 'Abilità'),
        const SizedBox(height: 18),
        Row(
          children: [
            SkillBadge(sk.hues, Icons.alt_route_rounded, size: 56),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.name,
                      style: AppText.display(size: 28, height: 1.05, color: p.ink)),
                  const SizedBox(height: 4),
                  Text('Livello ${s.level} · ${s.tier}',
                      style: AppText.body(
                          size: 14, weight: FontWeight.w700, color: c)),
                ],
              ),
            ),
          ],
        ),
        Expanded(
          child: NodePath(
            first: 3,
            count: 4,
            current: s.level,
            progress: s.progress,
            color: sk.colour,
            markerText: '${s.left} carte al ${s.level + 1}',
            markerAt: 4,
          ),
        ),
        eyebrow(context, 'La allenano'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final t in const [
              'Ancoraggio',
              'Costo sommerso',
              'Tasso di base',
              'Pre-mortem',
            ])
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: p.surfaceRaised,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(t,
                    style: AppText.body(
                        size: 14, weight: FontWeight.w600, color: p.ink)),
              ),
          ],
        ),
        const SizedBox(height: 22),
        eyebrow(context, 'I libri per questa abilità'),
        const SizedBox(height: 12),
        Row(
          children: [
            for (int i = 0; i < books.length; i++) ...[
              BookCover(books[i].$1, books[i].$2, books[i].$3),
              if (i < books.length - 1) const SizedBox(width: 14),
            ],
          ],
        ),
        const SizedBox(height: 22),
        Chunky('Allena Decidere meglio', color: sk.colour),
        const SizedBox(height: 6),
      ],
    );
  }
}

// ------------------------------------------ 8. "Utile per", redesigned

/// The area's page reborn: a lit hero with an orbit, what you will be able
/// to do, the path of its themes as nodes, one clear way on.
class UsefulForRedesign extends StatelessWidget {
  const UsefulForRedesign({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    const Skill sk = Skill.decisions;
    final Color hue = sk.colour;
    final Color tone = legibleOn(hue, p.surface);
    final double top = MediaQuery.paddingOf(context).top;
    const List<(String, int, String)> steps = [
      ('Come il cervello sceglie', 1, '6 carte · fatto'),
      ('Le trappole dei numeri', 2, '3 di 7 carte'),
      ("Decidere nell'incertezza", 0, '8 carte'),
    ];
    return Scaffold(
      backgroundColor: p.surface,
      body: Stack(
        children: [
          Positioned(
            top: -180,
            left: -120,
            right: -120,
            child: Container(
              height: 560,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    hue.withValues(alpha: p.isDark ? 0.40 : 0.28),
                    sk.hues.last.withValues(alpha: p.isDark ? 0.10 : 0.06),
                    p.surface.withValues(alpha: 0),
                  ],
                  stops: const [0, 0.55, 1],
                ),
              ),
            ),
          ),
          ListView(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(20, top + 4, 20, 20),
            children: [
              backRow(context, ''),
              Center(
                child: SizedBox(
                  width: 240,
                  height: 124,
                  child: CustomPaint(
                    painter: _Orbit(sk.hues, p.isDark),
                    child: Center(
                      child: SkillBadge(sk.hues, Icons.alt_route_rounded,
                          size: 70),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(child: eyebrow(context, 'Utile per', tone)),
              const SizedBox(height: 8),
              Text('Decidere meglio',
                  textAlign: TextAlign.center,
                  style: AppText.display(
                      size: 38, height: 1.02, spacing: -0.8, color: p.ink)),
              const SizedBox(height: 10),
              Text(
                'Scegliere quando conta: lavoro, soldi, salute. Senza farsi fregare dal proprio cervello.',
                textAlign: TextAlign.center,
                style: AppText.body(size: 16, height: 1.45, color: p.inkMuted),
              ),
              const SizedBox(height: 18),
              Pane(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    eyebrow(context, 'Alla fine saprai'),
                    const SizedBox(height: 12),
                    for (final t in const [
                      'Accorgerti quando un numero ti sta ancorando',
                      'Lasciare un progetto che non va, senza rimpianti',
                      'Stimare i rischi meglio di chi tira a indovinare',
                    ])
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 22,
                              height: 22,
                              margin: const EdgeInsets.only(top: 1),
                              decoration: BoxDecoration(
                                color: hue.withValues(alpha: 0.18),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.check_rounded,
                                  size: 14,
                                  color: legibleOn(hue, p.surfaceRaised)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(t,
                                  style: AppText.body(
                                      size: 15, height: 1.35, color: p.ink)),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Pane(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    eyebrow(context, 'Il percorso · 3 tappe'),
                    const SizedBox(height: 14),
                    for (int i = 0; i < steps.length; i++)
                      _Step(steps[i].$1, steps[i].$2, hue,
                          last: i == steps.length - 1, caption: steps[i].$3),
                  ],
                ),
              ),
              const SizedBox(height: 110),
            ],
          ),
          // The way on stays put; the page passes under it into a fade.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(20, 34, 20, MediaQuery.paddingOf(context).bottom + 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [p.surface.withValues(alpha: 0), p.surface, p.surface],
                  stops: const [0, 0.45, 1],
                ),
              ),
              child: Chunky('Continua il percorso', color: hue),
            ),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final String title;
  final int state; // 0 ahead, 1 done, 2 now
  final Color hue;
  final bool last;
  final String caption;
  const _Step(this.title, this.state, this.hue,
      {required this.last, required this.caption});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    const double d = 38;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: d,
            child: Column(
              children: [
                Container(
                  width: d,
                  height: d,
                  decoration: BoxDecoration(
                    color: state == 0 ? p.line : hue,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: state == 0 ? p.lineStrong : darker(hue, 0.3),
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    state == 1
                        ? Icons.check_rounded
                        : state == 2
                        ? Icons.play_arrow_rounded
                        : Icons.lock_rounded,
                    size: 19,
                    color: state == 0 ? p.inkFaint : inkOn(hue),
                  ),
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 6,
                      margin: const EdgeInsets.symmetric(vertical: 7),
                      decoration: BoxDecoration(
                        color: state == 1 ? hue.withValues(alpha: 0.5) : p.line,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 2, bottom: last ? 8 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: AppText.body(
                          size: 16,
                          weight: FontWeight.w600,
                          color: state == 0 ? p.inkMuted : p.ink)),
                  const SizedBox(height: 2),
                  Text(caption, style: AppText.body(size: 13, color: p.inkMuted)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Faint orbits round a badge, with small planets in its hues.
class _Orbit extends CustomPainter {
  final List<Color> hues;
  final bool dark;
  _Orbit(this.hues, this.dark);

  @override
  void paint(Canvas canvas, Size size) {
    final Offset o = size.center(Offset.zero);
    final Paint ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = (dark ? Colors.white : Colors.black).withValues(alpha: 0.09);
    for (final double r in [56, 72]) {
      canvas.drawOval(
          Rect.fromCenter(center: o, width: r * 3, height: r * 1.9), ring);
    }
    final List<(double, double, double, Color)> planets = [
      (0.35, 72, 7, hues.first),
      (2.5, 72, 5, hues.last),
      (4.0, 56, 6, hues.last),
      (5.5, 72, 4, hues.first),
    ];
    for (final (a, r, s, c) in planets) {
      canvas.drawCircle(
          o + Offset(math.cos(a) * r * 1.5, math.sin(a) * r * 0.95), s,
          Paint()..color = c);
    }
  }

  @override
  bool shouldRepaint(_Orbit old) => false;
}
