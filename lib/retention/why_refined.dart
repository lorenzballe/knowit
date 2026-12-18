// Design only: a light refinement of the onboarding's "Perché vuoi
// imparare?" (lib/screens/personalize_screen.dart, _WhyCard). Same three
// cards, same colours, same words; what changes is depth: a soft top light
// on each card, the subject's mark large and faint in the corner like an
// illustration, a hard lip under the picked card (Brilliant's press), and
// a quieter tick.
import 'package:flutter/material.dart';

import '../data/topics.dart';
import '../theme.dart';
import '../widgets/subject_icon.dart';
import 'retention_screens.dart';

class WhyRefined extends StatelessWidget {
  const WhyRefined({super.key, this.picked = 1});

  /// Which card is picked, or -1 for none.
  final int picked;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    const List<(String, String, String, String)> rows = [
      ('economics', 'ECONOMIA', 'Per lavoro', 'Più acuto in quello che faccio'),
      ('science', 'SCIENZA', 'Per curiosità',
          'Mi piace sapere come funzionano le cose'),
      ('pop_culture', 'CULTURA POP', 'Per fare colpo',
          'Qualcosa di bello da dire a cena'),
    ];
    final Widget page = Frame(
      background: Colors.transparent,
      children: [
        Row(
          children: [
            for (int i = 0; i < 4; i++)
              Container(
                width: i == 0 ? 22 : 6,
                height: 6,
                margin: const EdgeInsets.only(right: 6),
                decoration: BoxDecoration(
                  color: i == 0 ? p.ink : p.lineStrong,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            const Spacer(),
            Text('Salta',
                style: AppText.body(size: 14, weight: FontWeight.w600,
                    color: p.inkMuted)),
          ],
        ),
        const SizedBox(height: 26),
        Text('Perché vuoi imparare?',
            style: AppText.display(size: 34, height: 1.05, spacing: -0.8,
                color: p.ink)),
        const SizedBox(height: 8),
        Text('Scegline uno. Le tue carte prenderanno forma da qui.',
            style: AppText.body(size: 16, height: 1.4, color: p.inkMuted)),
        const SizedBox(height: 24),
        for (int i = 0; i < rows.length; i++) ...[
          Expanded(
            child: _Card(
              subject: rows[i].$1,
              eyebrowText: rows[i].$2,
              title: rows[i].$3,
              line: rows[i].$4,
              picked: picked == i,
              dimmed: picked >= 0 && picked != i,
            ),
          ),
          if (i < rows.length - 1) const SizedBox(height: 14),
        ],
        const SizedBox(height: 8),
      ],
    );
    // The page's own glow, as today: the three hues, very faint.
    Widget glow(Alignment a, Color c) => Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: a,
            radius: 0.9,
            colors: [
              c.withValues(alpha: p.isDark ? 0.16 : 0.12),
              c.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
    return ColoredBox(
      color: p.surface,
      child: Stack(
        children: [
          glow(const Alignment(-1, -0.9), const Color(0xFF2B4BFF)),
          glow(const Alignment(1.1, -0.4), kTopics['economics']!.color),
          page,
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.subject,
    required this.eyebrowText,
    required this.title,
    required this.line,
    required this.picked,
    required this.dimmed,
  });

  final String subject;
  final String eyebrowText;
  final String title;
  final String line;
  final bool picked;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final TopicStyle s = kTopics[subject]!;
    final Color ink = s.ink;
    return Opacity(
      opacity: dimmed ? 0.55 : 1,
      child: Transform.translate(
        offset: Offset(0, picked ? -3 : 0),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            color: s.color,
            boxShadow: [
              // The lip, Brilliant's press: hard, a shade deeper.
              BoxShadow(
                color: darker(s.color, 0.22),
                offset: Offset(0, picked ? 6 : 4),
              ),
              if (picked)
                BoxShadow(
                  color: s.color.withValues(alpha: 0.35),
                  blurRadius: 30,
                  offset: const Offset(0, 14),
                ),
            ],
          ),
          child: Stack(
            children: [
              // Soft light from the top-left: depth without a border.
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(-0.9, -1.2),
                      radius: 1.3,
                      colors: [
                        Colors.white.withValues(alpha: 0.22),
                        Colors.white.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
              // The subject's mark, large and faint: an illustration.
              Positioned(
                right: -18,
                bottom: -22,
                child: Opacity(
                  opacity: 0.13,
                  child: SubjectIcon(subject: s.name, size: 120, ink: ink),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SubjectIcon(subject: s.name, size: 16, ink: ink),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(eyebrowText,
                              style: AppText.label(size: 12,
                                  weight: FontWeight.w700, spacing: 1.4,
                                  color: ink.withValues(alpha: 0.72))),
                        ),
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: picked
                                ? ink
                                : ink.withValues(alpha: 0.14),
                          ),
                          child: picked
                              ? Icon(Icons.check_rounded,
                                  size: 17, color: s.color)
                              : null,
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(title,
                            style: AppText.display(size: 27, height: 1.08,
                                spacing: -0.6, color: ink)),
                        const SizedBox(height: 4),
                        Text(line,
                            maxLines: 2,
                            style: AppText.body(size: 15, height: 1.35,
                                color: ink.withValues(alpha: 0.74))),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
