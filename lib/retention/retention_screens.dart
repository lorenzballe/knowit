// Design only, not wired into the app yet. The retention screens the owner
// asked for, drawn with the app's own palette and type so they can be
// photographed (tool/retention_shots.dart) and judged before any logic.
// Brilliant lends the look of learning: a path of level nodes, chunky
// buttons with a raised lip, proportionate celebration. Astute keeps its
// fonts, its colours (the subject's) and no outlines.
//
//   1. subject levels: path, corner chip on a card, end-of-day line, level-up
//   2. "Stai migliorando": proof after a week, before and now per subject
//   3. weekly goal ring, earned jolly, the evening-before warning
//   4. teaching "Meno così": the day-two hint, the undo toast, the summary
//   5. the weekly suggestion as a card at the end of the day
//
// Italian copy is written in place: when these are wired, it moves to ARB.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/topics.dart';
import '../theme.dart';
import 'subject_level.dart';

// ---------------------------------------------------------------- shared

final Color kScience = kSpectrum[3];
final Color kHistory = kSpectrum[17];
final Color kSport = kSpectrum[1];
final Color kSpace = kSpectrum[6];
final Color kPsych = kSpectrum[9];
const Color kJolly = Color(0xFF7D93FF);

Color darker(Color c, [double t = 0.28]) => Color.lerp(c, Colors.black, t)!;

/// A raised pane: no outline, depth from tone and a soft shadow only.
class Pane extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  const Pane({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? p.surfaceRaised,
        borderRadius: BorderRadius.circular(28),
        boxShadow: p.isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 30,
                  offset: const Offset(0, 12),
                ),
              ],
      ),
      child: child,
    );
  }
}

Widget eyebrow(BuildContext c, String t, [Color? color]) => Text(
  t.toUpperCase(),
  style: AppText.label(size: 12, color: color ?? c.p.inkMuted),
);

/// A screen frame: the safe area, a gutter, a scroll-free column.
class Frame extends StatelessWidget {
  final List<Widget> children;
  final Color? background;
  const Frame({super.key, required this.children, this.background});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: background ?? context.p.surface,
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );
}

/// A capsule bar in a colour.
class LevelBar extends StatelessWidget {
  final double value;
  final Color color;
  final double height;
  const LevelBar({
    super.key,
    required this.value,
    required this.color,
    this.height = 6,
  });

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(height),
    child: SizedBox(
      height: height,
      child: Stack(
        children: [
          Container(color: context.p.line),
          FractionallySizedBox(
            widthFactor: value.clamp(0, 1),
            child: Container(color: legibleOn(color, context.p.surfaceRaised)),
          ),
        ],
      ),
    ),
  );
}

/// The chunky button: a solid face over a darker lip, as if it could be
/// pressed down. No outline: the lip is a hard shadow.
class Chunky extends StatelessWidget {
  final String text;
  final Color? color;
  const Chunky(this.text, {super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final Color bg = color ?? p.inverse;
    final Color fg = color == null ? p.onInverse : inkOn(bg);
    final Color lip = color == null && p.isDark
        ? const Color(0xFF8E8D88)
        : darker(bg, 0.35);
    return Container(
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: lip, offset: const Offset(0, 5))],
      ),
      child: Text(
        text,
        style: AppText.body(size: 17, weight: FontWeight.w700, color: fg),
      ),
    );
  }
}

/// A level node: done, current (ringed by its progress), or ahead.
class LevelNode extends StatelessWidget {
  final int level;
  final Color color;
  final int state; // 0 ahead, 1 done, 2 current
  final double progress;
  final IconData? icon;
  const LevelNode(
    this.level,
    this.color,
    this.state, {
    super.key,
    this.progress = 0,
    this.icon,
  });

  static double sizeOf(int state) => state == 2 ? 100 : 62;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final double d = state == 2 ? 78 : 62;
    final Color face = state == 0 ? p.line : color;
    final Color lip = state == 0 ? p.lineStrong : darker(color, 0.3);
    final Widget disc = Container(
      width: d,
      height: d,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: face,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: lip, offset: const Offset(0, 6))],
      ),
      child: state == 1
          ? Icon(icon ?? Icons.check_rounded, size: 28, color: inkOn(color))
          : (icon != null && state == 2)
          ? Icon(icon, size: 32, color: inkOn(color))
          : Text(
              '$level',
              style: AppText.display(
                size: state == 2 ? 30 : 24,
                color: state == 0 ? p.inkFaint : inkOn(color),
              ),
            ),
    );
    if (state != 2) return disc;
    return SizedBox(
      width: 100,
      height: 100,
      child: CustomPaint(
        painter: Ring(progress, color.withValues(alpha: 0.22), color, 6),
        child: Center(child: disc),
      ),
    );
  }
}

class Ring extends CustomPainter {
  final double value;
  final Color track;
  final Color fill;
  final double w;
  Ring(this.value, this.track, this.fill, this.w);

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = (Offset.zero & size).deflate(w / 2);
    final Paint base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(r, 0, math.pi * 2, false, base..color = track);
    canvas.drawArc(
      r,
      -math.pi / 2,
      math.pi * 2 * value,
      false,
      base..color = fill,
    );
  }

  @override
  bool shouldRepaint(Ring old) => old.value != value;
}

/// The winding trail between nodes, laid behind them.
class Trail extends CustomPainter {
  final List<Offset> pts;
  final Color ahead;
  final Color done;
  final int doneUntil;
  Trail(this.pts, this.ahead, this.done, this.doneUntil);

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < pts.length - 1; i++) {
      final Offset a = pts[i], b = pts[i + 1];
      final double my = (a.dy + b.dy) / 2;
      final Path path = Path()
        ..moveTo(a.dx, a.dy)
        ..cubicTo(a.dx, my, b.dx, my, b.dx, b.dy);
      paint.color = i < doneUntil ? done.withValues(alpha: 0.5) : ahead;
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(Trail old) => false;
}

/// A path of [count] nodes from [first], bottom to top, winding.
class NodePath extends StatelessWidget {
  final int first;
  final int count;
  final int current;
  final double progress;
  final Color color;
  final String? markerText;
  final int? markerAt;
  const NodePath({
    super.key,
    required this.first,
    required this.count,
    required this.current,
    required this.progress,
    required this.color,
    this.markerText,
    this.markerAt,
  });

  static const List<double> _xs = [0.5, 0.28, 0.6, 0.38, 0.68, 0.46, 0.3];

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return LayoutBuilder(
      builder: (_, box) {
        final double step = box.maxHeight / (count + 0.2);
        Offset at(int i) => Offset(
          box.maxWidth * _xs[i % _xs.length],
          box.maxHeight - step * (i + 0.6),
        );
        final List<Widget> kids = [
          CustomPaint(
            size: box.biggest,
            painter: Trail(
              [for (int i = 0; i < count; i++) at(i)],
              p.line,
              color,
              current - first,
            ),
          ),
        ];
        for (int i = 0; i < count; i++) {
          final int lv = first + i;
          final int st = lv < current ? 1 : (lv == current ? 2 : 0);
          final double half = LevelNode.sizeOf(st) / 2;
          kids.add(
            Positioned(
              left: at(i).dx - half,
              top: at(i).dy - half,
              child: LevelNode(lv, color, st, progress: progress),
            ),
          );
        }
        if (markerText != null && markerAt != null) {
          final int i = markerAt! - first;
          kids.add(
            Positioned(
              left: at(i).dx + 44,
              top: at(i).dy - 16,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: p.surfaceRaised,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  markerText!,
                  style: AppText.body(
                    size: 13,
                    weight: FontWeight.w600,
                    color: p.inkMuted,
                  ),
                ),
              ),
            ),
          );
        }
        return Stack(clipBehavior: Clip.none, children: kids);
      },
    );
  }
}

Widget backRow(BuildContext context, String title) {
  final p = context.p;
  return SizedBox(
    height: 40,
    child: Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: p.surfaceRaised, shape: BoxShape.circle),
          child: Icon(Icons.arrow_back_ios_new_rounded, size: 17, color: p.ink),
        ),
        const Spacer(),
        eyebrow(context, title),
        const Spacer(),
        const SizedBox(width: 40),
      ],
    ),
  );
}

// ------------------------------------------------- 1. subject levels

/// One subject's level path, Brilliant-style.
class SubjectPath extends StatelessWidget {
  const SubjectPath({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final SubjectLevel s = SubjectLevel('Storia', kHistory, 5, 21);
    final Color c = legibleOn(s.color, p.surface);
    return Frame(
      children: [
        backRow(context, 'Il tuo viaggio'),
        const SizedBox(height: 22),
        Text('Storia', style: AppText.display(size: 40, height: 1, color: p.ink)),
        const SizedBox(height: 8),
        Text(
          'Livello ${s.level} · ${s.tier} · ${s.left} carte al ${s.level + 1}',
          style: AppText.body(size: 15, weight: FontWeight.w600, color: c),
        ),
        Expanded(
          child: NodePath(
            first: 3,
            count: 6,
            current: s.level,
            progress: s.progress,
            color: s.color,
            markerText: 'Da qui: ${tierOf(6)}',
            markerAt: 6,
          ),
        ),
        Chunky('Continua Storia', color: s.color),
        const SizedBox(height: 6),
      ],
    );
  }
}

/// The chip a card wears in its top corner: level, a sliver of bar.
class LevelChip extends StatelessWidget {
  final SubjectLevel s;
  const LevelChip(this.s, {super.key});

  @override
  Widget build(BuildContext context) {
    final Color ink = inkOn(s.color);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 7, 12, 8),
      decoration: BoxDecoration(
        color: ink.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'liv. ${s.level}',
            style: AppText.label(size: 12, spacing: 0.6, color: ink),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 28,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: s.progress,
                minHeight: 3,
                backgroundColor: ink.withValues(alpha: 0.2),
                color: ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A card as read, with the level chip in its corner.
class CardWithLevel extends StatelessWidget {
  const CardWithLevel({super.key});

  @override
  Widget build(BuildContext context) {
    final SubjectLevel s = SubjectLevel('Scienza', kScience, 3, 12);
    final Color ink = inkOn(s.color);
    return Frame(
      children: [
        eyebrow(context, 'Oggi · 2 di 5'),
        const SizedBox(height: 14),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              color: s.color,
              borderRadius: BorderRadius.circular(34),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('SCIENZA', style: AppText.label(size: 12, color: ink)),
                    const Spacer(),
                    LevelChip(s),
                  ],
                ),
                const Spacer(),
                Text(
                  'Perché il ghiaccio galleggia, quando quasi ogni solido affonda nel suo liquido?',
                  style: AppText.display(size: 34, height: 1.08, color: ink),
                ),
                const SizedBox(height: 18),
                Text(
                  "L'acqua, gelando, si allarga: le molecole si legano in un reticolo pieno di vuoti.",
                  style: AppText.body(
                    size: 16,
                    height: 1.4,
                    color: ink.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            'Il livello sale con ogni carta letta fino in fondo.',
            style: AppText.body(size: 13, color: context.p.inkMuted),
          ),
        ),
      ],
    );
  }
}

/// End of the day: where each subject stands, one line each.
class DayEndLevels extends StatelessWidget {
  const DayEndLevels({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final List<SubjectLevel> levels = [
      SubjectLevel('Scienza', kScience, 3, 10),
      SubjectLevel('Storia', kHistory, 5, 29),
      SubjectLevel('Spazio', kSpace, 2, 4),
    ];
    return Frame(
      children: [
        const SizedBox(height: 28),
        eyebrow(context, 'Giornata finita'),
        const SizedBox(height: 10),
        Text(
          'Cinque su cinque.\nE tre materie più avanti.',
          style: AppText.display(size: 34, height: 1.08, color: p.ink),
        ),
        const SizedBox(height: 30),
        Pane(
          child: Column(
            children: [
              for (final s in levels) ...[
                LevelRow(s),
                if (s != levels.last) const SizedBox(height: 22),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        Pane(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
          child: Row(
            children: [
              Icon(Icons.north_east_rounded, color: p.inkMuted, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Storia è a 1 carta dal livello 6. Domani ne trovi una.',
                  style: AppText.body(size: 15, height: 1.35, color: p.ink),
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        const Chunky('Fatto'),
        const SizedBox(height: 6),
      ],
    );
  }
}

/// A subject or skill: badge with its level, name, tier, bar.
class LevelRow extends StatelessWidget {
  final SubjectLevel s;
  final String? caption;
  const LevelRow(this.s, {super.key, this.caption});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final Color c = legibleOn(s.color, p.surfaceRaised);
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: s.color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: darker(s.color, 0.3), offset: const Offset(0, 4)),
            ],
          ),
          child: Text(
            '${s.level}',
            style: AppText.display(size: 20, color: inkOn(s.color)),
          ),
        ),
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
                      s.name,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.display(size: 19, color: p.ink),
                    ),
                  ),
                  Text(
                    caption ?? '${s.left} carte al ${s.level + 1}',
                    style: AppText.body(size: 13, color: p.inkMuted),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                s.tier,
                style: AppText.body(size: 13, color: c, weight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              LevelBar(value: s.progress, color: s.color),
            ],
          ),
        ),
      ],
    );
  }
}

/// The moment a subject climbs: the new number, the tier, what comes next.
class SubjectLevelUp extends StatelessWidget {
  const SubjectLevelUp({super.key});

  @override
  Widget build(BuildContext context) {
    final Color c = kHistory;
    const int level = 6;
    final String tier = tierOf(level);
    final bool newTier = tierOf(level - 1) != tier;
    return Frame(
      background: tintOf(c),
      children: [
        const Spacer(flex: 3),
        Center(
          child: SizedBox(
            width: 240,
            height: 240,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(size: const Size(240, 240), painter: Burst(c)),
                Container(
                  width: 128,
                  height: 128,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: darker(c, 0.3), offset: const Offset(0, 9)),
                    ],
                  ),
                  child: Text(
                    '$level',
                    style: AppText.display(size: 68, color: inkOn(c)),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Center(child: eyebrow(context, 'Storia · livello $level', c)),
        const SizedBox(height: 10),
        Text(
          newTier ? 'Ora sei $tier.' : 'Un livello più su.',
          textAlign: TextAlign.center,
          style: AppText.display(size: 36, color: Colors.white),
        ),
        const SizedBox(height: 14),
        Text(
          "Da qui le carte di Storia vanno un po' più a fondo: più cause, meno aneddoti.",
          textAlign: TextAlign.center,
          style: AppText.body(
            size: 16,
            height: 1.45,
            color: Colors.white.withValues(alpha: 0.75),
          ),
        ),
        const Spacer(flex: 4),
        Text(
          '${cardsFor(level)} carte al livello ${level + 1}',
          textAlign: TextAlign.center,
          style: AppText.body(
            size: 13,
            color: Colors.white.withValues(alpha: 0.55),
          ),
        ),
        const SizedBox(height: 14),
        Chunky('Continua', color: c),
        const SizedBox(height: 6),
      ],
    );
  }
}

/// Confetti caught mid-burst; the motion would throw them outward.
class Burst extends CustomPainter {
  final Color c;
  Burst(this.c);

  @override
  void paint(Canvas canvas, Size size) {
    final Offset o = size.center(Offset.zero);
    final List<Color> cols = [c, Colors.white, kSpectrum[0], kSpectrum[13]];
    for (int i = 0; i < 18; i++) {
      final double a = i * math.pi / 9 + 0.2;
      final double r = 88 + (i % 3) * 13;
      final Paint paint = Paint()..color = cols[i % cols.length];
      final Offset at = o + Offset(math.cos(a), math.sin(a)) * r;
      if (i % 3 == 0) {
        canvas.save();
        canvas.translate(at.dx, at.dy);
        canvas.rotate(a);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-6, -2.5, 12, 5),
            const Radius.circular(2),
          ),
          paint,
        );
        canvas.restore();
      } else {
        canvas.drawCircle(at, i.isEven ? 5 : 3.5, paint);
      }
    }
  }

  @override
  bool shouldRepaint(Burst old) => false;
}

// --------------------------------------------- 2. "Stai migliorando"

class ImprovingScreen extends StatelessWidget {
  const ImprovingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final List<(String, Color, int, int)> rows = [
      ('Storia', kHistory, 6, 8),
      ('Scienza', kScience, 5, 7),
      ('Psicologia', kPsych, 7, 8),
    ];
    return Frame(
      children: [
        const SizedBox(height: 28),
        eyebrow(context, 'La tua prima settimana'),
        const SizedBox(height: 10),
        Text(
          'Stai migliorando.',
          style: AppText.display(size: 40, height: 1.05, color: p.ink),
        ),
        const SizedBox(height: 10),
        Text(
          'Risposte giuste su dieci, il primo giorno e oggi.',
          style: AppText.body(size: 16, height: 1.4, color: p.inkMuted),
        ),
        const SizedBox(height: 28),
        Pane(
          child: Column(
            children: [
              for (final r in rows) ...[
                _BeforeNow(r.$1, r.$2, r.$3, r.$4),
                if (r != rows.last) const SizedBox(height: 26),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        Pane(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
          child: Text(
            'Storia è la tua materia più cresciuta: +2 in sette giorni.',
            style: AppText.body(size: 15, height: 1.35, color: p.ink),
          ),
        ),
        const Spacer(),
        const Chunky('Condividi i progressi'),
        const SizedBox(height: 6),
      ],
    );
  }
}

class _BeforeNow extends StatelessWidget {
  final String name;
  final Color color;
  final int before;
  final int now;
  const _BeforeNow(this.name, this.color, this.before, this.now);

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final Color c = legibleOn(color, p.surfaceRaised);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(name, style: AppText.display(size: 21, color: p.ink)),
            const Spacer(),
            Text('$before', style: AppText.display(size: 20, color: p.inkFaint)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: p.inkFaint,
              ),
            ),
            Text('$now', style: AppText.display(size: 28, color: c)),
            Text('/10', style: AppText.body(size: 13, color: p.inkMuted)),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 10,
          child: LayoutBuilder(
            builder: (_, box) => Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: p.line,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                Container(
                  width: box.maxWidth * now / 10,
                  decoration: BoxDecoration(
                    color: c.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                Container(
                  width: box.maxWidth * before / 10,
                  decoration: BoxDecoration(
                    color: c,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------ 3. weekly goal

class WeeklyGoalScreen extends StatelessWidget {
  const WeeklyGoalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    // L M M G V S D: done, done, jolly, done, done, today, future.
    const List<int> week = [1, 1, 2, 1, 1, 3, 0];
    const List<String> days = ['L', 'M', 'M', 'G', 'V', 'S', 'D'];
    return Frame(
      children: [
        const SizedBox(height: 20),
        eyebrow(context, 'Questa settimana'),
        const SizedBox(height: 22),
        Center(
          child: SizedBox(
            width: 200,
            height: 200,
            child: CustomPaint(
              painter: Ring(5 / 7, p.line, p.ink, 14),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '5/7',
                      style: AppText.display(size: 56, height: 1, color: p.ink),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'giorni',
                      style: AppText.body(size: 14, color: p.inkMuted),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Pane(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (int i = 0; i < 7; i++)
                Column(
                  children: [
                    _Day(week[i]),
                    const SizedBox(height: 8),
                    Text(
                      days[i],
                      style: AppText.body(
                        size: 12,
                        weight: week[i] == 3
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: week[i] == 3 ? p.ink : p.inkMuted,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Pane(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Row(
            children: [
              const _Jolly(),
              const SizedBox(width: 6),
              const _Jolly(),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '2 jolly da parte',
                      style: AppText.body(
                        size: 16,
                        weight: FontWeight.w600,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Ne guadagni uno a ogni settimana piena. Salvano la serie in un giorno saltato.',
                      style: AppText.body(
                        size: 13,
                        height: 1.35,
                        color: p.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        eyebrow(context, 'La sera prima, alle 20:30'),
        const SizedBox(height: 10),
        const _Notification(
          title: 'Ti manca un giorno per la settimana piena',
          body: 'Cinque carte, tre minuti. Domenica ti regala un jolly.',
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// One day: 0 future, 1 done, 2 saved by a jolly, 3 today.
class _Day extends StatelessWidget {
  final int state;
  const _Day(this.state);

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    const double d = 34;
    BoxDecoration disc(Color c) =>
        BoxDecoration(color: c, shape: BoxShape.circle);
    switch (state) {
      case 1:
        return Container(
          width: d,
          height: d,
          decoration: disc(p.ink),
          child: Icon(Icons.check_rounded, size: 18, color: p.surfaceRaised),
        );
      case 2:
        return Container(
          width: d,
          height: d,
          decoration: disc(kJolly.withValues(alpha: 0.22)),
          child: Icon(
            Icons.ac_unit_rounded,
            size: 17,
            color: legibleOn(kJolly, p.surfaceRaised),
          ),
        );
      case 3:
        return Container(
          width: d,
          height: d,
          decoration: disc(p.ink.withValues(alpha: 0.12)),
          child: Center(
            child: Container(width: 8, height: 8, decoration: disc(p.ink)),
          ),
        );
      default:
        return Container(width: d, height: d, decoration: disc(p.line));
    }
  }
}

class _Jolly extends StatelessWidget {
  const _Jolly();

  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 38,
    decoration: BoxDecoration(
      color: kJolly.withValues(alpha: 0.2),
      shape: BoxShape.circle,
    ),
    child: Icon(
      Icons.ac_unit_rounded,
      size: 20,
      color: legibleOn(kJolly, context.p.surfaceRaised),
    ),
  );
}

/// A lock-screen notification, in the app's own glass.
class _Notification extends StatelessWidget {
  final String title;
  final String body;
  const _Notification({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
      decoration: BoxDecoration(
        color: p.isDark ? const Color(0xFF1C1C21) : const Color(0xFFEAE7E0),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: p.inverse,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'A',
              style: AppText.display(size: 20, color: p.onInverse),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: AppText.body(
                          size: 15,
                          weight: FontWeight.w600,
                          color: p.ink,
                        ),
                      ),
                    ),
                    Text(
                      'ora',
                      style: AppText.body(size: 12, color: p.inkMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: AppText.body(size: 14, height: 1.3, color: p.ink),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------- 4. teaching "Meno così"

class _MiniCard extends StatelessWidget {
  final Color color;
  final String subject;
  final String title;
  final double offset;
  const _MiniCard(this.color, this.subject, this.title, {this.offset = 0});

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: Offset(0, offset),
    child: Transform.rotate(
      angle: offset / 2400,
      child: Container(
        padding: const EdgeInsets.all(26),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(34),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              subject.toUpperCase(),
              style: AppText.label(size: 12, color: inkOn(color)),
            ),
            const Spacer(),
            Text(
              title,
              style: AppText.display(
                size: 32,
                height: 1.1,
                color: inkOn(color),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Day two, once: the card nudges itself down and back, and a line says what
/// that gesture means. It fades after the first swipe.
class LessHint extends StatelessWidget {
  const LessHint({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Frame(
      children: [
        eyebrow(context, 'Oggi · 3 di 5'),
        const SizedBox(height: 14),
        Expanded(
          child: _MiniCard(
            kSport,
            'Sport',
            'Perché le palline da golf hanno le fossette?',
            offset: 40,
          ),
        ),
        const SizedBox(height: 46),
        Pane(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
          child: Column(
            children: [
              Icon(
                Icons.keyboard_double_arrow_down_rounded,
                color: p.ink,
                size: 26,
              ),
              const SizedBox(height: 6),
              Text(
                'Una materia non fa per te?',
                textAlign: TextAlign.center,
                style: AppText.display(size: 22, color: p.ink),
              ),
              const SizedBox(height: 6),
              Text(
                'Trascina la carta in basso: domani ne vedrai meno così.',
                textAlign: TextAlign.center,
                style: AppText.body(size: 15, height: 1.4, color: p.inkMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Right after the swipe down: the next card, and a toast with undo.
class LessToast extends StatelessWidget {
  const LessToast({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Frame(
      children: [
        eyebrow(context, 'Oggi · 4 di 5'),
        const SizedBox(height: 14),
        Expanded(
          child: _MiniCard(
            kHistory,
            'Storia',
            'La città che ha cambiato nome sette volte in un secolo.',
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 10, 12),
          decoration: BoxDecoration(
            color: p.inverse,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: kSport,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Meno carte di Sport',
                  style: AppText.body(
                    size: 15,
                    weight: FontWeight.w600,
                    color: p.onInverse,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: p.onInverse.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Annulla',
                  style: AppText.body(
                    size: 15,
                    weight: FontWeight.w700,
                    color: p.onInverse,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// After three signals, at the end of the day: the app says what it heard.
class LessUnderstood extends StatelessWidget {
  const LessUnderstood({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    Widget mixRow(String name, Color c, bool up, double to) {
      final Color cl = legibleOn(c, p.surfaceRaised);
      return Row(
        children: [
          SizedBox(
            width: 82,
            child: Text(
              name,
              style: AppText.body(
                size: 15,
                weight: FontWeight.w600,
                color: p.ink,
              ),
            ),
          ),
          Expanded(child: LevelBar(value: to, color: c, height: 10)),
          const SizedBox(width: 12),
          SizedBox(
            width: 44,
            child: Text(
              up ? 'più' : 'meno',
              textAlign: TextAlign.right,
              style: AppText.body(size: 13, weight: FontWeight.w600, color: cl),
            ),
          ),
        ],
      );
    }

    return Frame(
      children: [
        const SizedBox(height: 28),
        eyebrow(context, 'Il tuo mix'),
        const SizedBox(height: 10),
        Text(
          'Abbiamo capito:\nmeno Sport, più Storia.',
          style: AppText.display(size: 34, height: 1.08, color: p.ink),
        ),
        const SizedBox(height: 10),
        Text(
          'Hai trascinato giù tre carte di Sport, e letto ogni Storia fino in fondo.',
          style: AppText.body(size: 15, height: 1.4, color: p.inkMuted),
        ),
        const SizedBox(height: 26),
        Pane(
          child: Column(
            children: [
              mixRow('Storia', kHistory, true, 0.78),
              const SizedBox(height: 18),
              mixRow('Sport', kSport, false, 0.18),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            'Sport non sparisce: torna ogni tanto, per non chiuderti fuori.',
            textAlign: TextAlign.center,
            style: AppText.body(size: 13, height: 1.4, color: p.inkMuted),
          ),
        ),
        const Spacer(),
        const Chunky('Va bene così'),
        const SizedBox(height: 18),
        Center(
          child: Text(
            'Cambia il mix',
            style: AppText.body(
              size: 15,
              weight: FontWeight.w600,
              color: p.ink,
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

// ------------------------------------- 5. weekly suggestion card

class WeeklySuggestion extends StatelessWidget {
  const WeeklySuggestion({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final Color c = kHistory;
    final Color cl = legibleOn(c, p.surfaceRaised);
    return Frame(
      children: [
        eyebrow(context, 'Fine giornata · una cosa su di te'),
        const SizedBox(height: 14),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              color: p.isDark
                  ? tintOf(c)
                  : Color.alphaBlend(
                      c.withValues(alpha: 0.12),
                      p.surfaceRaised,
                    ),
              borderRadius: BorderRadius.circular(34),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                eyebrow(context, 'Questa settimana', cl),
                const Spacer(),
                Text(
                  'Leggi sempre fino in fondo la storia antica.',
                  style: AppText.display(size: 36, height: 1.08, color: p.ink),
                ),
                const SizedBox(height: 14),
                Text(
                  'Sei carte su sei, Roma ed Egitto, senza saltarne una. Ne vuoi di più?',
                  style: AppText.body(size: 17, height: 1.4, color: p.inkMuted),
                ),
                const SizedBox(height: 26),
                Chunky('Sì, più storia antica', color: c),
                const SizedBox(height: 18),
                Center(
                  child: Text(
                    'Va bene così',
                    style: AppText.body(
                      size: 15,
                      weight: FontWeight.w600,
                      color: p.inkMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: Text(
            'Un suggerimento a settimana, mai di più.',
            style: AppText.body(size: 13, color: p.inkMuted),
          ),
        ),
      ],
    );
  }
}
