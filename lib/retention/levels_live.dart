/// Subject levels, live: the path a subject's levels make, and the
/// full-screen moment when the reader crosses one. Levels come from the
/// reader's own cards and answers ([subjectLevels]); the moment is shown
/// once per level, remembered on the device.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/topics.dart';
import '../explore/blocks/core/subject_levels_block.dart' show SubjectLevel, subjectLevels;
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/subject_icon.dart';
import 'fx.dart' show fitRing;
import 'retention_screens.dart' show Chunky, darker;
import 'retention_v4.dart' show FallingConfetti;

/// The tier name for a level 1 to 10: two levels to a tier.
String tierName(BuildContext context, int level) {
  final l = context.l10n;
  return switch (((level - 1) ~/ 2).clamp(0, 4)) {
    0 => l.subjTier1,
    1 => l.subjTier2,
    2 => l.subjTier3,
    3 => l.subjTier4,
    _ => l.subjTier5,
  };
}

/// The levels the reader has already been shown, per subject.
class SeenLevels {
  static const String _key = 'subject_levels_seen_v1';

  /// The first subject whose level is above the one last shown, or null.
  /// On the first call ever nothing is shown: the current levels become
  /// the ones seen, so a reader updating the app is not greeted by a
  /// level-up for reading they did months ago.
  static Future<SubjectLevel?> crossed(AppState app) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<SubjectLevel> now = subjectLevels(app);
    final String? raw = prefs.getString(_key);
    if (raw == null) {
      await prefs.setString(_key, jsonEncode({for (final s in now) s.key: s.level}));
      return null;
    }
    final Map<String, dynamic> seen = jsonDecode(raw) as Map<String, dynamic>;
    for (final SubjectLevel s in now) {
      final int was = (seen[s.key] as int?) ?? 1;
      if (s.level > was) return s;
    }
    return null;
  }

  static Future<void> mark(SubjectLevel s) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> seen = jsonDecode(prefs.getString(_key) ?? '{}') as Map<String, dynamic>;
    seen[s.key] = s.level;
    await prefs.setString(_key, jsonEncode(seen));
  }

  /// Shows the moment if a level was crossed. Call after the day's cards.
  static Future<void> showIfCrossed(BuildContext context, AppState app) async {
    final SubjectLevel? s = await crossed(app);
    if (s == null || !context.mounted) return;
    await mark(s);
    if (!context.mounted) return;
    await Navigator.of(context).push(PageRouteBuilder<void>(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 420),
      pageBuilder: (_, _, _) => LevelUpScreen(level: s),
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: CurvedAnimation(parent: a, curve: Curves.easeOut), child: child),
    ));
  }
}

/// A subject's mark on a disc of its colour, with the button lip.
Widget _disc(String subject, Color c, double d) => Container(
  width: d,
  height: d,
  alignment: Alignment.center,
  decoration: BoxDecoration(
    shape: BoxShape.circle,
    color: c,
    boxShadow: [BoxShadow(color: darker(c, 0.3), offset: Offset(0, d * 0.07))],
  ),
  child: SubjectIcon(subject: subject, size: d * 0.5, ink: inkOn(c)),
);

// ================================================================ level up

class LevelUpScreen extends StatelessWidget {
  const LevelUpScreen({super.key, required this.level});
  final SubjectLevel level;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final TopicStyle t = kTopics[level.key]!;
    final Color hue = t.color;
    final int tier = ((level.level - 1) ~/ 2).clamp(0, 4);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: FallingConfetti(hue))),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Spacer(flex: 3),
              Center(child: SubjectIcon(subject: t.name, size: 150, ink: hue, stroke: 1.5)),
              const SizedBox(height: 40),
              Text(l.subjLevelUpLine(l.subjectName(level.key), level.level), textAlign: TextAlign.center, style: AppText.body(size: 16, weight: FontWeight.w600, color: hue)),
              const SizedBox(height: 8),
              Text(l.subjLevelUpTitle(tierName(context, level.level)), textAlign: TextAlign.center, style: AppText.display(size: 52, height: 1.02, spacing: -2, color: Colors.white)),
              const SizedBox(height: 30),
              Row(children: [
                for (int i = 0; i < 5; i++)
                  Expanded(
                    child: Container(
                      height: 8,
                      margin: EdgeInsets.only(right: i == 4 ? 0 : 5),
                      decoration: BoxDecoration(color: i <= tier ? hue : Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(4)),
                    ),
                  ),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Text(l.subjTier1, style: AppText.body(size: 12, color: Colors.white.withValues(alpha: 0.5))),
                const Spacer(),
                Text(l.subjTier5, style: AppText.body(size: 12, color: Colors.white.withValues(alpha: 0.5))),
              ]),
              const Spacer(flex: 4),
              GestureDetector(
                key: const ValueKey('level-up-continue'),
                onTap: () => Navigator.of(context).maybePop(),
                child: Chunky(l.subjLevelUpGo, color: hue),
              ),
              const SizedBox(height: 6),
            ]),
          ),
        ),
      ]),
    );
  }
}

// ================================================================ the path

/// A subject's levels as a road: the passed ones ticked, the current one
/// with its ring, the next three ahead. Over a survey-map ground.
class SubjectPathScreen extends StatelessWidget {
  const SubjectPathScreen({super.key, required this.app, required this.subject, this.onRead});
  final AppState app;
  final String subject;
  final VoidCallback? onRead;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.p;
    final bool dark = p.isDark;
    final TopicStyle t = kTopics[subject]!;
    final Color hue = t.color;
    final SubjectLevel s = subjectLevels(app).firstWhere((x) => x.key == subject, orElse: () => SubjectLevel(key: subject, read: 0, right: 0));
    final int cur = s.level;
    final int first = math.max(1, math.min(cur - 1, 6));
    final List<int> stops = [for (int n = first; n < first + 5 && n <= 10; n++) n];
    final Color ground = Color.alphaBlend(hue.withValues(alpha: dark ? 0.04 : 0.06), p.surface);
    final Color top = Color.alphaBlend(hue.withValues(alpha: dark ? 0.14 : 0.22), p.surface);
    final Color off = dark ? Color.alphaBlend(Colors.white.withValues(alpha: 0.1), ground) : Colors.white;
    final int toNext = cur >= 10 ? 0 : SubjectLevel.pointsFor(cur + 1) - s.points;
    final String name = l.subjectName(subject);
    return Scaffold(
      backgroundColor: ground,
      body: LayoutBuilder(builder: (context, box) {
        final double W = box.maxWidth, H = box.maxHeight;
        const List<double> xs = [0.64, 0.32, 0.64, 0.34, 0.62];
        const List<double> ys = [0.80, 0.68, 0.565, 0.455, 0.355];
        Offset at(int i) => Offset(W * xs[i], H * ys[i]);
        final int doneUntil = stops.indexOf(cur).clamp(0, stops.length - 1);
        return Stack(children: [
          Positioned.fill(
            child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [top, ground, ground], stops: const [0, 0.35, 1]))),
          ),
          Positioned.fill(child: CustomPaint(painter: AtlasGround(darker(hue, dark ? 0 : 0.25), dark ? 0.16 : 0.2))),
          Positioned.fill(child: CustomPaint(painter: _Road([for (int i = 0; i < stops.length; i++) at(i)], hue, off, doneUntil, dark))),
          for (int i = 0; i < stops.length; i++) _node(context, at(i), stops[i], s, t, off, W),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).maybePop(),
                  child: Padding(padding: const EdgeInsets.all(4), child: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: p.ink)),
                ),
                const SizedBox(height: 18),
                Row(children: [
                  SubjectIcon(subject: t.name, size: 18, ink: legibleOn(hue, top)),
                  const SizedBox(width: 8),
                  Text(name, style: AppText.body(size: 15, weight: FontWeight.w700, color: legibleOn(hue, top))),
                ]),
                const SizedBox(height: 2),
                Text(l.subjLevelNode(cur), style: AppText.display(size: 44, height: 1.05, spacing: -1.2, color: p.ink)),
                const SizedBox(height: 4),
                Text(cur >= 10 ? tierName(context, cur) : '${tierName(context, cur)} · ${l.subjLevelToNext(toNext, cur + 1)}', style: AppText.body(size: 15, color: p.inkMuted)),
                const Spacer(),
                if (onRead != null)
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).maybePop();
                      onRead!();
                    },
                    child: Chunky(l.subjLevelRead(name), color: hue),
                  ),
              ]),
            ),
          ),
        ]);
      }),
    );
  }

  Widget _node(BuildContext context, Offset at, int lv, SubjectLevel s, TopicStyle t, Color off, double W) {
    final p = context.p;
    final l = context.l10n;
    final Color hue = t.color;
    final int state = lv < s.level ? 1 : lv == s.level ? 2 : 0;
    final double d = state == 2 ? 76 : 52;
    final bool right = at.dx < W / 2;
    final Widget disc = state == 2
        ? _disc(t.name, hue, d)
        : Container(
            width: d,
            height: d,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: state == 0 ? off : hue,
              boxShadow: [BoxShadow(color: state == 0 ? Colors.black.withValues(alpha: p.isDark ? 0.6 : 0.1) : darker(hue, 0.3), offset: const Offset(0, 4))],
            ),
            child: state == 1 ? Icon(Icons.check_rounded, size: 26, color: inkOn(hue)) : Text('$lv', style: AppText.display(size: 22, color: p.inkFaint)),
          );
    final double nd = state == 2 ? 100 : d;
    final Widget node = state == 2 ? fitRing(100, s.toNext, [hue, hue], 6, hue.withValues(alpha: 0.2), child: disc) : disc;
    return Positioned(
      left: right ? at.dx - nd / 2 : null,
      right: right ? null : W - at.dx - nd / 2,
      top: at.dy - nd / 2,
      child: Row(mainAxisSize: MainAxisSize.min, textDirection: right ? TextDirection.ltr : TextDirection.rtl, children: [
        node,
        const SizedBox(width: 12),
        Column(crossAxisAlignment: right ? CrossAxisAlignment.start : CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
          Text(l.subjLevelNode(lv), style: AppText.display(size: state == 2 ? 22 : 17, color: state == 0 ? p.inkMuted : p.ink)),
          Text(state == 1 ? l.subjLevelDone : tierName(context, lv), style: AppText.body(size: 13, color: p.inkMuted)),
        ]),
      ]),
    );
  }
}

class _Road extends CustomPainter {
  final List<Offset> pts;
  final Color hue, off;
  final int doneUntil;
  final bool dark;
  _Road(this.pts, this.hue, this.off, this.doneUntil, this.dark);

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < pts.length - 1; i++) {
      final Offset a = pts[i], b = pts[i + 1];
      final double my = (a.dy + b.dy) / 2;
      final Path path = Path()..moveTo(a.dx, a.dy)..cubicTo(a.dx, my, b.dx, my, b.dx, b.dy);
      canvas.drawPath(path.shift(const Offset(0, 3)), Paint()..style = PaintingStyle.stroke..strokeWidth = 14..strokeCap = StrokeCap.round..color = Colors.black.withValues(alpha: dark ? 0.35 : 0.06));
      canvas.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 14..strokeCap = StrokeCap.round..color = i < doneUntil ? hue : off);
    }
  }

  @override
  bool shouldRepaint(_Road old) => old.doneUntil != doneUntil || old.hue != hue;
}

/// The ground under the road: contour lines like an old atlas, every fifth
/// heavier, fading out under the title.
class AtlasGround extends CustomPainter {
  final Color line;
  final double alpha;
  AtlasGround(this.line, this.alpha);

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width, h = size.height;
    const List<(double, double, double)> peaks = [(0.18, 0.80, 1.0), (0.86, 0.47, 0.8)];
    double field(double x, double y) {
      double v = 0;
      for (final (px, py, k) in peaks) {
        final double dx = (x - px) / 0.55, dy = (y - py) / 0.3;
        v += k * math.exp(-(dx * dx + dy * dy));
      }
      return v + 0.05 * math.sin(x * 9 + y * 4) + 0.04 * math.sin(y * 13 - x * 3);
    }

    const int nx = 60, ny = 120;
    final List<List<double>> g = [
      for (int j = 0; j <= ny; j++) [for (int i = 0; i <= nx; i++) field(i / nx, j / ny)],
    ];
    for (int lv = 1; lv <= 22; lv++) {
      final double iso = lv * 0.045;
      final Paint p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = lv % 5 == 0 ? 1.4 : 0.8
        ..strokeCap = StrokeCap.round;
      for (int j = 0; j < ny; j++) {
        final double y0 = j / ny, y1 = (j + 1) / ny;
        final double fade = ((y0 - 0.2) / 0.2).clamp(0.0, 1.0);
        if (fade == 0) continue;
        p.color = line.withValues(alpha: alpha * fade * (lv % 5 == 0 ? 1.6 : 1));
        for (int i = 0; i < nx; i++) {
          final double x0 = i / nx, x1 = (i + 1) / nx;
          final double a = g[j][i], b = g[j][i + 1], c = g[j + 1][i + 1], d = g[j + 1][i];
          final List<Offset> pts = [];
          void edge(double va, double vb, Offset pa, Offset pb) {
            if ((va - iso) * (vb - iso) < 0) pts.add(Offset.lerp(pa, pb, (iso - va) / (vb - va))!);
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
  bool shouldRepaint(AtlasGround old) => old.line != line || old.alpha != alpha;
}
