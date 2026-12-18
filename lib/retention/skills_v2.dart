// Design only, round two: skills (abilità) as a growth axis, at the level
// of a paid app. Not wired into the app yet.
import 'package:flutter/material.dart';

import '../data/skills.dart';
import '../theme.dart';
import 'fx.dart';
import 'retention_screens.dart' show Chunky, darker;
import 'retention_v2.dart' show Scene, kicker, roundBtn;
import 'subject_level.dart';

typedef SkillV = (Skill, IconData, String, int, int);

const List<SkillV> _mine = [
  (Skill.decisions, Icons.alt_route_rounded, 'Decidere meglio', 4, 18),
  (Skill.critical, Icons.psychology_alt_rounded, 'Pensiero critico', 3, 9),
  (Skill.people, Icons.diversity_3_rounded, 'Capire le persone', 2, 11),
  (Skill.fakes, Icons.fact_check_rounded, 'Smascherare i falsi', 1, 3),
];

class SkillsHubV2 extends StatelessWidget {
  const SkillsHubV2({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final SkillV top = _mine.first;
    final SubjectLevel ts = SubjectLevel(top.$3, top.$1.colour, top.$4, top.$5);
    final List<Color> hues = top.$1.hues;
    return Scene(
      children: [
        const SizedBox(height: 10),
        kicker('Il tuo viaggio', p.inkMuted),
        const SizedBox(height: 6),
        Text('Abilità', style: AppText.display(size: 44, height: 1, spacing: -1.2, color: p.ink)),
        const SizedBox(height: 6),
        Text('Non cosa sai: cosa sai fare.', style: AppText.body(size: 16, color: p.inkMuted)),
        const SizedBox(height: 20),
        // The skill you train most, as a hero.
        Container(
          height: 210,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [mix(hues.first, Colors.white, 0.05), mix(hues.last, Colors.black, 0.15)]),
            boxShadow: [BoxShadow(color: hues.last.withValues(alpha: 0.35), blurRadius: 30, offset: const Offset(0, 14))],
          ),
          child: Stack(children: [
            Glow(const Alignment(1, 1), hues.last, radius: 1.0, alpha: 0.6),
            Glow(const Alignment(-1, -1), Colors.white, radius: 1.1, alpha: 0.25),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    kicker('La più allenata', Colors.white.withValues(alpha: 0.8)),
                    const Spacer(),
                    Text(top.$3, style: AppText.display(size: 30, height: 1.02, spacing: -0.6, color: Colors.white)),
                    const SizedBox(height: 6),
                    Text('Liv. ${ts.level} · ${ts.tier}', style: AppText.body(size: 14, weight: FontWeight.w700, color: Colors.white.withValues(alpha: 0.85))),
                    const SizedBox(height: 2),
                    Text('+6 carte questa settimana', style: AppText.body(size: 13, color: Colors.white.withValues(alpha: 0.7))),
                  ]),
                ),
                fitRing(96, ts.progress, [Colors.white.withValues(alpha: 0.7), Colors.white], 10, Colors.white.withValues(alpha: 0.2),
                    child: Text('${ts.level}', style: AppText.display(size: 36, color: Colors.white))),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: GridView.count(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.08,
            children: [
              for (final d in _mine.skip(1)) _Tile(d),
              const _AddTile(),
            ],
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  final SkillV d;
  const _Tile(this.d);

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final SubjectLevel s = SubjectLevel(d.$3, d.$1.colour, d.$4, d.$5);
    final Color tone = d.$1.mark(p.isDark);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: p.surfaceRaised, borderRadius: BorderRadius.circular(24)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          fitRing(50, s.progress, d.$1.hues, 6, tone.withValues(alpha: 0.16),
              child: Icon(d.$2, size: 22, color: tone)),
          const Spacer(),
          Text('${s.level}', style: AppText.display(size: 28, color: p.ink)),
        ]),
        const Spacer(),
        Text(d.$3, maxLines: 2, style: AppText.display(size: 18, height: 1.08, color: p.ink)),
        const SizedBox(height: 4),
        Text(s.tier, style: AppText.body(size: 13, weight: FontWeight.w600, color: tone)),
      ]),
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile();

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: p.isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.035), borderRadius: BorderRadius.circular(24)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 50, height: 50, decoration: BoxDecoration(color: p.surfaceRaised, shape: BoxShape.circle), child: Icon(Icons.add_rounded, color: p.ink)),
        const Spacer(),
        Text('Altre 7 abilità', style: AppText.display(size: 18, color: p.ink)),
        const SizedBox(height: 4),
        Text('Ragionare coi numeri, Persuadere…', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 13, color: p.inkMuted)),
      ]),
    );
  }
}

// ------------------------------------------------------ one skill

class SkillDetailV2 extends StatelessWidget {
  const SkillDetailV2({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    const Skill sk = Skill.decisions;
    final List<Color> hues = sk.hues;
    final SubjectLevel s = SubjectLevel('Decidere meglio', sk.colour, 4, 18);
    final Color tone = sk.mark(p.isDark);
    const List<(String, int)> steps = [
      ('Le scorciatoie della mente', 1),
      ('Ancore e costi sommersi', 2),
      ('Probabilità per la vita vera', 0),
    ];
    final List<(String, String, List<Color>)> books = [
      ('Pensieri lenti e veloci', 'Kahneman', [const Color(0xFFFF8A00), const Color(0xFFD9381E)]),
      ('Decisive', 'Heath', [const Color(0xFF2B5CFF), const Color(0xFF14246E)]),
      ('Il cigno nero', 'Taleb', [const Color(0xFF3A3A44), const Color(0xFF111115)]),
    ];
    return Scene(
      pad: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      layers: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 380,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [hues.first.withValues(alpha: p.isDark ? 0.45 : 0.35), hues.last.withValues(alpha: p.isDark ? 0.15 : 0.1), p.surface.withValues(alpha: 0)],
              ),
            ),
          ),
        ),
      ],
      children: [
        Row(children: [roundBtn(context, Icons.arrow_back_ios_new_rounded), const Spacer(), roundBtn(context, Icons.ios_share_rounded)]),
        const SizedBox(height: 10),
        Center(
          child: fitRing(150, s.progress, hues, 12, Colors.white.withValues(alpha: p.isDark ? 0.12 : 0.5),
              child: Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: hues),
                  boxShadow: [BoxShadow(color: darker(hues.last, 0.35), offset: const Offset(0, 7)), BoxShadow(color: hues.first.withValues(alpha: 0.5), blurRadius: 30)],
                ),
                child: const Icon(Icons.alt_route_rounded, size: 48, color: Colors.white),
              )),
        ),
        const SizedBox(height: 14),
        Center(child: Text(s.name, style: AppText.display(size: 32, spacing: -0.8, color: p.ink))),
        const SizedBox(height: 4),
        Center(child: Text('Livello ${s.level} · ${s.tier} · ${s.left} carte al ${s.level + 1}', style: AppText.body(size: 14, weight: FontWeight.w600, color: tone))),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
          decoration: BoxDecoration(color: p.surfaceRaised, borderRadius: BorderRadius.circular(24)),
          child: Column(children: [
            for (int i = 0; i < steps.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: steps[i].$2 == 0 ? null : LinearGradient(colors: hues),
                      color: steps[i].$2 == 0 ? p.line : null,
                    ),
                    child: Icon(steps[i].$2 == 1 ? Icons.check_rounded : steps[i].$2 == 2 ? Icons.play_arrow_rounded : Icons.lock_rounded, size: 18, color: steps[i].$2 == 0 ? p.inkFaint : Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(steps[i].$1, style: AppText.body(size: 15, weight: FontWeight.w600, color: steps[i].$2 == 0 ? p.inkMuted : p.ink))),
                  Text(steps[i].$2 == 1 ? 'fatto' : steps[i].$2 == 2 ? '3/7' : '8 carte', style: AppText.body(size: 13, color: p.inkMuted)),
                ]),
              ),
          ]),
        ),
        const SizedBox(height: 18),
        Row(children: [
          kicker('I libri per questa abilità', p.inkMuted),
          const Spacer(),
          Text('Vedi tutti', style: AppText.body(size: 13, weight: FontWeight.w700, color: p.ink)),
        ]),
        const SizedBox(height: 12),
        Expanded(
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (int i = 0; i < books.length; i++) ...[
              Expanded(child: _Book(books[i].$1, books[i].$2, books[i].$3, i == 0)),
              if (i < books.length - 1) const SizedBox(width: 12),
            ],
          ]),
        ),
        const SizedBox(height: 16),
        Chunky('Allena 5 minuti', color: sk.colour),
        const SizedBox(height: 6),
      ],
    );
  }
}

class _Book extends StatelessWidget {
  final String title;
  final String author;
  final List<Color> hues;
  final bool pick;
  const _Book(this.title, this.author, this.hues, this.pick);

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 0.68,
    child: Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(4), bottomLeft: Radius.circular(4), topRight: Radius.circular(10), bottomRight: Radius.circular(10)),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: hues),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(4, 10))],
      ),
      child: Stack(children: [
        // The spine's fold.
        Positioned(left: 6, top: 0, bottom: 0, child: Container(width: 2, color: Colors.black.withValues(alpha: 0.18))),
        Positioned(left: 0, top: 0, bottom: 0, child: Container(width: 6, color: Colors.white.withValues(alpha: 0.12))),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (pick)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                margin: const EdgeInsets.only(bottom: 6),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)),
                child: Text('INIZIA QUI', style: AppText.label(size: 12, spacing: 0.5, weight: FontWeight.w800, color: hues.last)),
              ),
            Text(title, style: AppText.display(size: 15, height: 1.08, color: Colors.white)),
            const Spacer(),
            Text(author, style: AppText.body(size: 12, weight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.8))),
          ]),
        ),
      ]),
    ),
  );
}
