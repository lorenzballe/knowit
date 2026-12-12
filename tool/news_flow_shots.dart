// The news flow, a prototype on phones (docs/explore/NEWS.md): drawn here,
// not yet in the app. Five screens of an iPhone 17 Pro, at night:
//
//   explore   Explore with a compact News row: story cards to swipe, the
//             next one peeking, dots, and "All of today" in glass.
//   story     A story opened: Overview / Explain simply / Two sides.
//   story2    The same story further down, on Two sides: how we got here,
//             the sources, Listen and Share, Less / More.
//   today     "Today's news": the date, desks as chips, the lead, then a
//             carousel per desk.
//   desk      One desk, "Economy today": all of the day's economy stories.
//
// No photographs: each story stands on its desk's colour field and a small
// drawing of its own (bars, orbits, contours...).
//
// Data: the fixture paper (tool/news/paper.json), plus a few more stories
// written below, FIXTURES, so the desks are full. None of it ships.
//
//   flutter test tool/news_flow_shots.dart --update-goldens
//   python3 tool/news_flow.py
//
// The screens land in tool/shots/newsflow/ (not kept); the picture at
// assets/brand/review/news-flow.png. A camera, not a check: CI never runs it.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const Size _screen = Size(402, 874);
const double _top = 62; // status bar and Dynamic Island
const double _bottom = 34;

const Color _bg = Color(0xFF000000);
const Color _raised = Color(0xFF111114);
const Color _ink = Color(0xFFF2F1EC);
const Color _muted = Color(0xFF9E9EA6);
const Color _faint = Color(0xFF6A6A72);
const Color _line = Color(0xFF232328);

/// The desks, each in a colour of the app's spectrum.
class Desk {
  const Desk(this.name, this.color);
  final String name;
  final Color color;
}

const Desk world = Desk('World', Color(0xFFFF7A1A));
const Desk economy = Desk('Economy', Color(0xFFFFE600));
const Desk tech = Desk('Tech', Color(0xFF00A6FF));
const Desk science = Desk('Science', Color(0xFF00E5A0));
const Desk italy = Desk('Italy', Color(0xFF00D451));
const Desk culture = Desk('Culture', Color(0xFFC13AFF));
const List<Desk> desks = [world, economy, tech, science, italy, culture];

enum Motif { bars, orbit, contour, grid, wave, rings }

class Story {
  Story({
    required this.desk,
    required this.headline,
    required this.summary,
    required this.ago,
    required this.outlets,
    required this.motif,
    this.keys = const [],
    this.points = const [],
    this.sides = const [],
    this.sources = const [],
  });
  final Desk desk;
  final String headline;
  final String summary;
  final String ago;
  final int outlets;
  final Motif motif;
  final List<String> keys;
  final List<String> points;
  final List<(String, String)> sides;
  final List<String> sources;
}

late List<Story> paper;

const Map<String, Desk> _deskOf = {
  'economics': economy,
  'technology': tech,
  'world': world,
  'space': science,
  'music': culture,
};
const List<String> _agos = ['2h', '3h', '4h', '5h', '1h', '6h', '7h', '8h'];
const List<List<String>> _keys = [
  ['China', 'the EU'],
  ['Nvidia'],
  ['Netanyahu'],
  ['NASA'],
  ['Cairo'],
  ['SpaceX'],
  ['Pakistan'],
  ['Andy Taylor'],
];
const List<Motif> _motifs = [
  Motif.bars,
  Motif.wave,
  Motif.contour,
  Motif.orbit,
  Motif.contour,
  Motif.orbit,
  Motif.rings,
  Motif.wave,
];

void _readPaper() {
  final Map<String, Object?> doc = jsonDecode(
    File('tool/news/paper.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final cards = doc['cards']! as List<Object?>;
  paper = [];
  for (int i = 0; i < cards.length; i++) {
    final c = cards[i]! as Map<String, Object?>;
    final s = c['scene']! as Map<String, Object?>;
    paper.add(
      Story(
        desk: _deskOf[c['topic']] ?? world,
        headline: s['headline']! as String,
        summary: s['summary']! as String,
        ago: _agos[i],
        outlets: (s['reported']! as List).length,
        motif: _motifs[i],
        keys: _keys[i],
        points: [for (final p in s['points']! as List) p as String],
        sides: [
          for (final x in (s['sides'] as List?) ?? const [])
            ((x as Map)['who'] as String, x['view'] as String),
        ],
        sources: [for (final x in s['reported']! as List) x as String],
      ),
    );
  }
  paper.addAll(_fixtures);
}

// FIXTURES: plausible stories, written for this picture only, so every desk
// has a row. Not reported by anyone.
final List<Story> _fixtures = [
  Story(
    desk: economy,
    headline: 'ECB holds rates at 2% and signals a long pause',
    keys: ['ECB'],
    summary: 'Inflation is back near target; Lagarde says the bar for a cut is high.',
    ago: '3h',
    outlets: 9,
    motif: Motif.wave,
  ),
  Story(
    desk: economy,
    headline: 'Oil slips below \$60 as OPEC+ weighs more supply',
    keys: ['OPEC+'],
    summary: 'Saudi Arabia wants market share back; cheaper fuel cools prices.',
    ago: '5h',
    outlets: 6,
    motif: Motif.bars,
  ),
  Story(
    desk: economy,
    headline: 'Eurozone factories grow for a third month in a row',
    keys: ['Eurozone'],
    summary: 'Germany leads the rebound as orders from abroad pick up.',
    ago: '6h',
    outlets: 4,
    motif: Motif.grid,
  ),
  Story(
    desk: italy,
    headline:
        'Italy\'s budget clears the Senate with a tax cut for middle incomes',
    keys: ['Senate'],
    summary: 'The second bracket drops from 35% to 33%; the Chamber votes next week.',
    ago: '2h',
    outlets: 5,
    motif: Motif.bars,
  ),
  Story(
    desk: italy,
    headline: 'Venice raises MOSE for the 100th time as a high tide hits',
    keys: ['MOSE'],
    summary: 'The barriers kept St Mark\'s dry; the cost of each raising is questioned.',
    ago: '4h',
    outlets: 4,
    motif: Motif.wave,
  ),
  Story(
    desk: science,
    headline: 'A new antibiotic clears drug-resistant gonorrhoea in trial',
    keys: ['antibiotic'],
    summary:
        'The first new class against it in decades, taken as a single dose.',
    ago: '5h',
    outlets: 5,
    motif: Motif.rings,
  ),
];

List<Story> deskStories(Desk d) => [
  for (final s in paper)
    if (s.desk == d) s,
];

// ----------------------------------------------------------------- type

TextStyle serif(
  double size, {
  double w = 560,
  Color c = _ink,
  double h = 1.12,
}) => TextStyle(
  fontFamily: 'Fraunces',
  fontSize: size,
  height: h,
  color: c,
  letterSpacing: -0.2,
  fontVariations: [
    ui.FontVariation('wght', w),
    const ui.FontVariation('opsz', 48),
  ],
);

TextStyle sans(
  double size, {
  double w = 450,
  Color c = _ink,
  double h = 1.3,
  double ls = 0,
}) => TextStyle(
  fontFamily: 'Figtree',
  fontSize: size,
  height: h,
  color: c,
  letterSpacing: ls,
  fontVariations: [ui.FontVariation('wght', w)],
);

/// The headline, its key names in the desk's colour.
Widget headline(Story s, TextStyle style, {int? lines}) {
  final spans = <TextSpan>[];
  String rest = s.headline;
  while (rest.isNotEmpty) {
    int at = -1;
    String key = '';
    for (final k in s.keys) {
      final i = rest.indexOf(k);
      if (i >= 0 && (at < 0 || i < at)) {
        at = i;
        key = k;
      }
    }
    if (at < 0) {
      spans.add(TextSpan(text: rest));
      break;
    }
    if (at > 0) spans.add(TextSpan(text: rest.substring(0, at)));
    spans.add(
      TextSpan(
        text: key,
        style: TextStyle(color: s.desk.color),
      ),
    );
    rest = rest.substring(at + key.length);
  }
  return Text.rich(
    TextSpan(children: spans, style: style),
    maxLines: lines,
    overflow: lines == null ? null : TextOverflow.ellipsis,
  );
}

Widget meta(Story s, {double size = 11.5}) => Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    Icon(Icons.bolt_rounded, size: size + 3, color: s.desk.color),
    const SizedBox(width: 3),
    Text(
      '${s.ago} ago  ·  ${s.outlets} outlets'.toUpperCase(),
      style: sans(size, w: 600, c: _muted, ls: 0.6),
    ),
  ],
);

// ----------------------------------------------------------------- glass

/// Liquid Glass as the camera can draw it: the world behind blurred, a pale
/// body, a bright rim on top and a soft one below.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.radius = 999,
    this.padding = EdgeInsets.zero,
    this.strength = 1,
  });
  final Widget child;
  final double radius;
  final EdgeInsets padding;
  final double strength;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: r,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: r,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: 0.16 * strength),
                Colors.white.withValues(alpha: 0.07 * strength),
              ],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.18 * strength),
              width: 0.8,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

Widget glassRound(IconData icon, {double size = 44}) => Glass(
  child: SizedBox.square(
    dimension: size,
    child: Icon(icon, size: size * 0.46, color: _ink),
  ),
);

Widget glassPill(
  String label, {
  IconData? icon,
  IconData? trailing,
  double h = 34,
  double fs = 13.5,
}) => Glass(
  padding: EdgeInsets.symmetric(horizontal: h * 0.42),
  child: SizedBox(
    height: h,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: fs + 4, color: _ink),
          const SizedBox(width: 5),
        ],
        Text(label, style: sans(fs, w: 600)),
        if (trailing != null) ...[
          const SizedBox(width: 3),
          Icon(trailing, size: fs + 2, color: _muted),
        ],
      ],
    ),
  ),
);

// ----------------------------------------------------------------- fields

/// A story's colour field: the desk's light from a corner, and a drawing
/// faint over it, chosen by the story.
class Field extends CustomPainter {
  Field(this.color, this.motif, {this.strength = 1, this.seed = 0});
  final Color color;
  final Motif motif;
  final double strength;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = _raised);
    final c = Offset(size.width * 0.92, size.height * 0.02);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: 0.42 * strength),
            color.withValues(alpha: 0.10 * strength),
            color.withValues(alpha: 0),
          ],
          stops: const [0, 0.45, 1],
        ).createShader(Rect.fromCircle(center: c, radius: size.width * 0.95)),
    );
    final line = Paint()
      ..color = color.withValues(alpha: 0.30 * strength)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    final rnd = math.Random(seed + motif.index * 7);
    final w = size.width, h = size.height;
    switch (motif) {
      case Motif.bars:
        final n = 7;
        final bw = w * 0.045;
        for (int i = 0; i < n; i++) {
          final bh = h * (0.12 + 0.05 * i + rnd.nextDouble() * 0.05);
          final x = w * 0.60 + i * bw * 1.6;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x, h * 0.04, bw, bh),
              Radius.circular(bw / 2),
            ),
            Paint()
              ..color = color.withValues(alpha: (0.10 + i * 0.03) * strength),
          );
        }
      case Motif.orbit:
        final o = Offset(w * 0.86, h * 0.12);
        for (int i = 1; i <= 4; i++) {
          canvas.drawOval(
            Rect.fromCenter(
              center: o,
              width: w * 0.22 * i,
              height: w * 0.11 * i,
            ),
            line,
          );
        }
        canvas.drawCircle(
          o,
          6,
          Paint()..color = color.withValues(alpha: 0.8 * strength),
        );
        canvas.drawCircle(
          o + Offset(w * 0.22, h * 0.035),
          3,
          Paint()..color = color.withValues(alpha: 0.7 * strength),
        );
      case Motif.contour:
        final o = Offset(w * 0.95, h * 0.0);
        for (int i = 1; i <= 7; i++) {
          final p = Path();
          for (int a = 0; a <= 40; a++) {
            final t = math.pi * 0.5 + a / 40 * math.pi * 0.5;
            final r = w * 0.07 * i * (1 + 0.08 * math.sin(a * 0.6 + i));
            final pt = o + Offset(math.cos(t) * r * 1.3, math.sin(t).abs() * r);
            a == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
          }
          canvas.drawPath(p, line);
        }
      case Motif.grid:
        for (double x = w * 0.55; x < w; x += 14) {
          for (double y = 10; y < h * 0.4; y += 14) {
            final d = (Offset(x, y) - Offset(w, 0)).distance / w;
            canvas.drawCircle(
              Offset(x, y),
              1.3,
              Paint()
                ..color = color.withValues(
                  alpha: (0.5 - d * 0.6).clamp(0, 1) * strength,
                ),
            );
          }
        }
      case Motif.wave:
        for (int i = 0; i < 6; i++) {
          final p = Path();
          for (int a = 0; a <= 60; a++) {
            final x = w * 0.45 + a / 60 * w * 0.6;
            final y =
                h * (0.06 + i * 0.035) +
                math.sin(a / 60 * math.pi * 2 + i * 0.5) * h * 0.04;
            a == 0 ? p.moveTo(x, y) : p.lineTo(x, y);
          }
          canvas.drawPath(p, line);
        }
      case Motif.rings:
        final o = Offset(w * 0.88, h * 0.1);
        for (int i = 1; i <= 6; i++) {
          canvas.drawCircle(o, i * w * 0.05, line);
        }
    }
    // a hairline of light along the top edge
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white.withValues(alpha: 0.03), Colors.transparent],
          stops: const [0, 0.4],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

Widget fieldCard({
  required Story s,
  required Widget child,
  double radius = 24,
  double strength = 1,
  int seed = 0,
}) => ClipRRect(
  borderRadius: BorderRadius.circular(radius),
  child: CustomPaint(
    painter: Field(s.desk.color, s.motif, strength: strength, seed: seed),
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: child,
    ),
  ),
);

Widget listenButton({double size = 32}) => Glass(
  child: SizedBox.square(
    dimension: size,
    child: Icon(Icons.play_arrow_rounded, size: size * 0.6, color: _ink),
  ),
);

Widget deskTag(Desk d, {double fs = 11}) => Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(color: d.color, shape: BoxShape.circle),
    ),
    const SizedBox(width: 6),
    Text(d.name.toUpperCase(), style: sans(fs, w: 700, c: d.color, ls: 1.1)),
  ],
);

/// The news card of the row: compact.
Widget storyCard(
  Story s, {
  bool tag = true,
  double width = 318,
  double height = 214,
  int seed = 0,
  double title = 20,
}) => SizedBox(
  width: width,
  height: height,
  child: fieldCard(
    s: s,
    seed: seed,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (tag) deskTag(s.desk),
          const Spacer(),
          meta(s),
          const SizedBox(height: 7),
          headline(s, serif(title, h: 1.14), lines: 3),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  s.summary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: sans(13.5, c: _muted),
                ),
              ),
              const SizedBox(width: 10),
              listenButton(),
            ],
          ),
        ],
      ),
    ),
  ),
);

Widget dots(int n, int at, {Color? on}) => Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    for (int i = 0; i < n; i++)
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        width: i == at ? 16 : 6,
        height: 6,
        decoration: BoxDecoration(
          color: i == at ? (on ?? _ink) : Colors.white.withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(3),
        ),
      ),
  ],
);

/// A carousel frozen at rest: the cards in a row, clipped by the screen.
Widget carousel(
  List<Widget> cards, {
  double gap = 10,
  double left = 20,
  double height = 214,
}) => SizedBox(
  height: height,
  child: OverflowBox(
    alignment: Alignment.centerLeft,
    maxWidth: double.infinity,
    child: Padding(
      padding: EdgeInsets.only(left: left),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final c in cards) ...[c, SizedBox(width: gap)],
        ],
      ),
    ),
  ),
);

/// The floating tab bar, in glass.
Widget tabBar(int at) {
  const items = [
    (Icons.wb_sunny_outlined, 'Today'),
    (Icons.explore_outlined, 'Explore'),
    (Icons.person_outline_rounded, 'You'),
  ];
  return Positioned(
    left: 22,
    right: 22,
    bottom: _bottom - 6,
    child: Row(
      children: [
        Expanded(
          child: Glass(
            padding: const EdgeInsets.all(4),
            child: Row(
              children: [
                for (int i = 0; i < items.length; i++)
                  Expanded(
                    child: Container(
                      height: 54,
                      decoration: i == at
                          ? BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(999),
                            )
                          : null,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            items[i].$1,
                            size: 23,
                            color: i == at ? _ink : _muted,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            items[i].$2,
                            style: sans(
                              10.5,
                              w: 600,
                              c: i == at ? _ink : _muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        glassRound(Icons.search_rounded, size: 62),
      ],
    ),
  );
}

/// What the screen fades into under the glass at its foot.
Widget footFade() => Positioned(
  left: 0,
  right: 0,
  bottom: 0,
  height: 150,
  child: IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_bg.withValues(alpha: 0), _bg.withValues(alpha: 0.85)],
        ),
      ),
    ),
  ),
);

// ----------------------------------------------------------------- 1 explore

Widget exploreScreen() {
  final front = paper.take(5).toList();
  return Stack(
    children: [
      ListView(
        padding: const EdgeInsets.only(top: _top + 6),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text('Explore', style: serif(34, w: 600)),
                const Spacer(),
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Color(0xFF4C6FFF), Color(0xFFC13AFF)],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text('M', style: sans(15, w: 700)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          // the shelf before, cut by the top, to show the row among others
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('News', style: serif(25, w: 600)),
                      const SizedBox(height: 2),
                      Text(
                        'Thursday 26 Nov  ·  8 stories, explained',
                        style: sans(13, c: _muted),
                      ),
                    ],
                  ),
                ),
                glassPill(
                  'All of today',
                  trailing: Icons.chevron_right_rounded,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          carousel([
            for (int i = 0; i < front.length; i++) storyCard(front[i], seed: i),
          ]),
          const SizedBox(height: 14),
          dots(front.length, 0),
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text('Picked for you', style: serif(25, w: 600)),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'From the subjects you follow',
              style: sans(13, c: _muted),
            ),
          ),
          const SizedBox(height: 14),
          carousel([
            _tile('Why the sky is dark at night', science, Motif.rings),
            _tile('The coin that ended an empire', economy, Motif.bars),
            _tile('How a fugue is built', culture, Motif.wave),
          ], height: 200),
        ],
      ),
      footFade(),
      tabBar(1),
    ],
  );
}

Widget _tile(String t, Desk d, Motif m) => SizedBox(
  width: 160,
  height: 200,
  child: fieldCard(
    s: Story(desk: d, headline: t, summary: '', ago: '', outlets: 0, motif: m),
    strength: 1.3,
    radius: 20,
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          deskTag(d, fs: 10),
          const Spacer(),
          Text(t, style: serif(17, h: 1.15)),
        ],
      ),
    ),
  ),
);

// ----------------------------------------------------------------- 2 story

const List<(String, String)> _timeline = [
  ('2018', 'First Section 301 tariffs on Chinese goods; China hits back.'),
  ('Apr 2025', '"Liberation Day": duties on almost every partner.'),
  ('2026', 'The Supreme Court strikes those tariffs down.'),
  ('25 Nov', 'New duties proposed on 14 partners, under Section 301.'),
];

const String _simply =
    'America wants to add a fee to things it buys from 14 countries. '
    'American shops pay that fee first, so the price in the shop often goes up. '
    'America says the countries cheat; they say it is America that is breaking the rules.';

Widget segmented(int at, {bool compact = false}) {
  final tabs = compact
      ? ['Overview', 'Simply', 'Two sides']
      : ['Overview', 'Explain simply', 'Two sides'];
  return Glass(
    padding: const EdgeInsets.all(3),
    child: Row(
      children: [
        for (int i = 0; i < tabs.length; i++)
          Expanded(
            child: Container(
              height: compact ? 38 : 34,
              alignment: Alignment.center,
              decoration: i == at
                  ? BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.14),
                        width: 0.6,
                      ),
                    )
                  : null,
              child: Text(
                tabs[i],
                style: sans(
                  13,
                  w: i == at ? 650 : 500,
                  c: i == at ? _ink : _muted,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

Widget sectionTitle(String t) =>
    Text(t.toUpperCase(), style: sans(11.5, w: 700, c: _faint, ls: 1.3));

Widget storyScreen(Story s, {int tab = 0, double scroll = 0}) {
  final body = <Widget>[
    // the header: the colour field running under the status bar
    SizedBox(
      height: 380,
      child: CustomPaint(
        foregroundPainter: _Fade(),
        painter: Field(s.desk.color, s.motif, strength: 1.2),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, _top + 64, 22, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              deskTag(s.desk, fs: 12),
              const SizedBox(height: 12),
              meta(s, size: 12),
              const SizedBox(height: 10),
              headline(s, serif(29, h: 1.1)),
              const SizedBox(height: 12),
              Text(
                s.summary,
                style: sans(16, c: const Color(0xFFC9C8C2), h: 1.4),
              ),
            ],
          ),
        ),
      ),
    ),
    Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
      child: segmented(tab),
    ),
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: switch (tab) {
        0 => Column(
          children: [
            for (final p in s.points)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 8, right: 12),
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: s.desk.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Expanded(child: Text(p, style: sans(15.5, h: 1.42))),
                  ],
                ),
              ),
          ],
        ),
        1 => Text(_simply, style: serif(20, w: 420, h: 1.38)),
        _ => IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int k = 0; k < s.sides.length; k++) ...[
                if (k > 0) const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(14, 13, 14, 15),
                    decoration: BoxDecoration(
                      color: _raised,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.07),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.sides[k].$1,
                          style: sans(
                            12.5,
                            w: 700,
                            c: k == 0 ? s.desk.color : _muted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(s.sides[k].$2, style: serif(15, w: 420, h: 1.3)),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      },
    ),
    const SizedBox(height: 22),
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle('How we got here'),
          const SizedBox(height: 14),
          for (int i = 0; i < _timeline.length; i++)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 64,
                    child: Text(
                      _timeline[i].$1,
                      style: sans(
                        13,
                        w: 650,
                        c: i == 3 ? s.desk.color : _muted,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 22,
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        Positioned(
                          top: i == 0 ? 6 : 0,
                          bottom: i == _timeline.length - 1 ? null : 0,
                          height: i == _timeline.length - 1 ? 6 : null,
                          child: Container(width: 1.2, color: _line),
                        ),
                        Positioned(
                          top: 3,
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i == 3 ? s.desk.color : _bg,
                              border: Border.all(
                                color: s.desk.color,
                                width: 1.4,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Text(
                        _timeline[i].$2,
                        style: sans(14.5, c: _ink, h: 1.35),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 18),
          Row(
            children: [
              sectionTitle('Sources'),
              const Spacer(),
              Text(
                'Every claim checked against them',
                style: sans(12, c: _faint),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final o in s.sources)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: _raised,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.07),
                    ),
                  ),
                  child: Text(
                    o,
                    style: sans(12.5, w: 550, c: const Color(0xFFC9C8C2)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 28),
          Center(
            child: Text('More stories like this?', style: sans(13, c: _faint)),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _tune(Icons.remove_rounded, 'Less'),
              const SizedBox(width: 8),
              _tune(Icons.add_rounded, 'More'),
            ],
          ),
          const SizedBox(height: 120),
        ],
      ),
    ),
  ];
  return Stack(
    children: [
      SingleChildScrollView(
        controller: ScrollController(initialScrollOffset: scroll),
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: body,
        ),
      ),
      // a veil under the status bar once the page has moved
      if (scroll > 0)
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: _top + 90,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [_bg, _bg, _bg.withValues(alpha: 0)],
                stops: const [0, 0.6, 1],
              ),
            ),
          ),
        ),
      Positioned(
        left: 16,
        right: 16,
        top: _top + 2,
        child: Row(
          children: [
            glassRound(Icons.chevron_left_rounded),
            if (scroll > 0)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: segmented(tab, compact: true),
                ),
              )
            else
              const Spacer(),
            glassRound(Icons.more_horiz_rounded),
          ],
        ),
      ),
      footFade(),
      Positioned(
        left: 0,
        right: 0,
        bottom: _bottom - 4,
        child: Center(
          child: Glass(
            padding: const EdgeInsets.all(5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: _ink,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.play_arrow_rounded,
                        size: 24,
                        color: _bg,
                      ),
                      const SizedBox(width: 4),
                      Text('Listen  ·  2 min', style: sans(15, w: 650, c: _bg)),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                SizedBox(
                  width: 50,
                  height: 46,
                  child: const Icon(
                    Icons.ios_share_rounded,
                    size: 21,
                    color: _ink,
                  ),
                ),
                SizedBox(
                  width: 46,
                  height: 46,
                  child: const Icon(
                    Icons.forum_outlined,
                    size: 21,
                    color: _ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

Widget _tune(IconData icon, String label) => Container(
  height: 38,
  padding: const EdgeInsets.symmetric(horizontal: 16),
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(999),
    border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
  ),
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 17, color: _muted),
      const SizedBox(width: 6),
      Text(label, style: sans(13.5, w: 600, c: _muted)),
    ],
  ),
);

// ----------------------------------------------------------------- 3 today

Widget chips(int at) {
  final names = ['All', for (final d in desks) d.name];
  return SizedBox(
    height: 36,
    child: OverflowBox(
      alignment: Alignment.centerLeft,
      maxWidth: double.infinity,
      child: Padding(
        padding: const EdgeInsets.only(left: 20),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < names.length; i++) ...[
              i == at
                  ? Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _ink,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(names[i], style: sans(14, w: 650, c: _bg)),
                    )
                  : Glass(
                      strength: 0.8,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: SizedBox(
                        height: 36,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (i > 0)
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: desks[i - 1].color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            if (i > 0) const SizedBox(width: 7),
                            Text(names[i], style: sans(14, w: 550)),
                          ],
                        ),
                      ),
                    ),
              const SizedBox(width: 8),
            ],
          ],
        ),
      ),
    ),
  );
}

Widget deskHeader(Desk d, int n) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: 20),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Text(d.name, style: serif(24, w: 600)),
      const SizedBox(width: 8),
      Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text('$n stories', style: sans(13, c: _muted)),
      ),
      const Spacer(),
      Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Row(
          children: [
            Text('See all', style: sans(14, w: 600, c: d.color)),
            Icon(Icons.chevron_right_rounded, size: 19, color: d.color),
          ],
        ),
      ),
    ],
  ),
);

Widget todayScreen() {
  final lead = paper.first;
  Widget row(Desk d) {
    final st = deskStories(d);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        deskHeader(d, st.length),
        const SizedBox(height: 12),
        carousel([
          for (int i = 0; i < st.length; i++)
            storyCard(st[i], width: 268, height: 196, title: 18, seed: i + 3),
        ], height: 196),
        const SizedBox(height: 28),
      ],
    );
  }

  return Stack(
    children: [
      ListView(
        padding: const EdgeInsets.only(top: _top + 58),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'THURSDAY 26 NOVEMBER',
                  style: sans(12, w: 700, c: _muted, ls: 1.4),
                ),
                const SizedBox(height: 4),
                Text("Today's news", style: serif(38, w: 600)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          chips(0),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              height: 300,
              child: fieldCard(
                s: lead,
                strength: 1.5,
                radius: 28,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Glass(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            child: Text(
                              'LEAD',
                              style: sans(10.5, w: 750, ls: 1.2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          deskTag(lead.desk),
                        ],
                      ),
                      const Spacer(),
                      meta(lead),
                      const SizedBox(height: 8),
                      headline(lead, serif(27, h: 1.1)),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Text(
                              lead.summary,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: sans(14, c: _muted, h: 1.35),
                            ),
                          ),
                          const SizedBox(width: 12),
                          listenButton(size: 40),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 30),
          row(world),
          row(economy),
          row(tech),
        ],
      ),
      // the header bar, in glass over the page
      Positioned(
        left: 0,
        right: 0,
        top: 0,
        height: _top + 54,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_bg, _bg.withValues(alpha: 0)],
            ),
          ),
        ),
      ),
      Positioned(
        left: 16,
        right: 16,
        top: _top + 2,
        child: Row(
          children: [
            glassRound(Icons.chevron_left_rounded),
            const Spacer(),
            glassPill(
              'Listen to all  ·  9 min',
              icon: Icons.headphones_rounded,
              h: 44,
              fs: 14,
            ),
          ],
        ),
      ),
      footFade(),
    ],
  );
}

// ----------------------------------------------------------------- 4 desk

Widget deskScreen(Desk d) {
  final st = deskStories(d);
  return Stack(
    children: [
      Positioned.fill(child: CustomPaint(painter: _DeskGlow(d.color))),
      ListView(
        padding: const EdgeInsets.only(top: _top + 58),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                deskTag(d, fs: 12),
                const SizedBox(height: 6),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: d.name,
                        style: TextStyle(color: d.color),
                      ),
                      const TextSpan(text: ' today'),
                    ],
                  ),
                  style: serif(38, w: 600),
                ),
                const SizedBox(height: 4),
                Text(
                  '${st.length} stories  ·  updated 7:30',
                  style: sans(14, c: _muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          chips(2),
          const SizedBox(height: 20),
          for (int i = 0; i < st.length; i++)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: storyCard(
                st[i],
                tag: false,
                width: 362,
                height: i == 0 ? 236 : 188,
                title: i == 0 ? 23 : 19,
                seed: i,
              ),
            ),
        ],
      ),
      Positioned(
        left: 16,
        right: 16,
        top: _top + 2,
        child: Row(
          children: [
            glassRound(Icons.chevron_left_rounded),
            const Spacer(),
            glassPill(
              'Listen  ·  4 min',
              icon: Icons.headphones_rounded,
              h: 44,
              fs: 14,
            ),
          ],
        ),
      ),
      footFade(),
    ],
  );
}

class _Fade extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(0, size.height - 90, size.width, 90);
    canvas.drawRect(
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_bg.withValues(alpha: 0), _bg],
        ).createShader(r),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _DeskGlow extends CustomPainter {
  _DeskGlow(this.c);
  final Color c;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader =
            RadialGradient(
              colors: [c.withValues(alpha: 0.22), c.withValues(alpha: 0)],
            ).createShader(
              Rect.fromCircle(
                center: Offset(size.width * 0.9, 40),
                radius: 360,
              ),
            ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ----------------------------------------------------------------- camera

Future<void> _loadFonts() async {
  final fonts = {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
    'MaterialIcons':
        '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  };
  for (final e in fonts.entries) {
    final loader = FontLoader(e.key);
    final bytes = await File(e.value).readAsBytes();
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
    await loader.load();
  }
}

void main() {
  setUpAll(() async {
    await _loadFonts();
    _readPaper();
  });

  final shots = <String, Widget Function()>{
    'explore': exploreScreen,
    'story': () => storyScreen(paper.first),
    'story2': () => storyScreen(paper.first, tab: 2, scroll: 334),
    'today': todayScreen,
    'desk': () => deskScreen(economy),
  };

  for (final e in shots.entries) {
    testWidgets('news flow ${e.key}', (tester) async {
      tester.view.physicalSize = _screen * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: _bg),
          home: MediaQuery(
            data: const MediaQueryData(
              size: _screen,
              devicePixelRatio: 3,
              padding: EdgeInsets.only(top: _top, bottom: _bottom),
            ),
            child: RepaintBoundary(
              key: const ValueKey('screen'),
              child: Material(color: _bg, child: e.value()),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await expectLater(
        find.byKey(const ValueKey('screen')),
        matchesGoldenFile('shots/newsflow/${e.key}.png'),
      );
    });
  }
}
