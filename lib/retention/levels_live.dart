/// Subject levels, live: the path a subject's levels make, and the
/// full-screen moment when the reader crosses one. Levels come from the
/// reader's own cards and answers ([subjectLevels]); the moment is shown
/// once per level, remembered on the device.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:shared_preferences/shared_preferences.dart';

import '../data/pill_bank.dart';
import '../data/topics.dart';
import '../models/pill.dart';
import '../widgets/explore/card_tiles.dart' show BoxTile;
import '../explore/blocks/core/subject_levels_block.dart' show SubjectLevel, subjectLevels;
import '../l10n/l10n.dart';
import '../remote/knobs.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/confetti.dart';
import 'title_emblem.dart';
import '../widgets/press_scale.dart';
import '../widgets/subject_icon.dart';
import 'fx.dart' show fitRing;
import 'retention_screens.dart' show Chunky, darker;

/// The title a level 1 to 10 falls in, 0 to 4: two levels to a title.
int tierOf(int level) => ((level - 1) ~/ 2).clamp(0, 4);

/// Its name. A subject has a title and no number of its own: the one number
/// in the app is the reader's level (22 December 2026).
String tierName(BuildContext context, int level) {
  final l = context.l10n;
  return switch (tierOf(level)) {
    0 => l.subjTier1,
    1 => l.subjTier2,
    2 => l.subjTier3,
    3 => l.subjTier4,
    _ => l.subjTier5,
  };
}

/// How far the reader is from their title to the next, 0 to 1.
double titleShare(SubjectLevel s) {
  final int tier = tierOf(s.level);
  if (tier >= 4) return 1;
  final int from = SubjectLevel.pointsFor(tier * 2 + 1);
  final int to = SubjectLevel.pointsFor(tier * 2 + 3);
  return ((s.points - from) / (to - from)).clamp(0.0, 1.0);
}

/// The levels the reader has already been shown, per subject.
class SeenLevels {
  static const String _key = 'subject_levels_seen_v1';

  /// The first subject with a title above the one last shown, or null.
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
      if (tierOf(s.level) > tierOf(was)) return s;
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
    await Navigator.of(context).push(AstuteRouteBuilder<void>(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 420),
      pageBuilder: (_, _, _) => LevelUpScreen(
        level: s,
        cards: lastReadOf(app, s.key, kTitleCards.value),
      ),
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

/// How many papers fall as the title is struck, and how fast the whole
/// scene plays, in percent of its own pace.
const RemoteNumber kTitleConfetti = RemoteNumber(
  'title.confetti',
  fallback: 170,
  min: 0,
  max: 240,
);
/// How many of the reader's own cards come out on the fan.
const RemoteNumber kTitleCards = RemoteNumber(
  'title.cards',
  fallback: 0,
  min: 0,
  max: 3,
);
const RemoteNumber kTitlePace = RemoteNumber(
  'title.pace',
  fallback: 100,
  min: 50,
  max: 200,
);

/// The cards of [subject] the reader read last, those with a picture of
/// their front before those in words, the latest first.
List<Pill> lastReadOf(AppState app, String subject, int most) {
  final String name = kTopics[subject]!.name;
  final List<String> days = app.readDays.keys.toList()
    ..sort((a, b) => b.compareTo(a));
  final Set<String> ids = {
    for (final String d in days) ...app.readDays[d]!.toList().reversed,
    ...app.seenIds,
  };
  final List<Pill> read = [
    for (final String id in ids)
      if (PillBank.byId(id) case final Pill p when p.topic == name) p,
  ];
  return [
    ...read.where((p) => p.web != null),
    ...read.where((p) => p.web == null),
  ].take(most).toList();
}

/// A subject's new title: its emblem made before the reader's eyes
/// ([TitleEmblem]), the paper thrown as it is struck and falling the whole
/// height of the screen, once, and the title lit from left to right.
/// A tap takes it straight to the strike. Redrawn on 22 December 2026: the
/// papers were a painting that never moved, and the screen rose for every
/// small level.
class LevelUpScreen extends StatefulWidget implements NamedScreen {
  const LevelUpScreen({super.key, required this.level, this.cards = const []});
  final SubjectLevel level;

  /// The reader's cards of it, the latest first.
  final List<Pill> cards;

  @override
  String get screenName => 'level up';

  @override
  State<LevelUpScreen> createState() => _LevelUpScreenState();
}

class _LevelUpScreenState extends State<LevelUpScreen>
    with SingleTickerProviderStateMixin {
  /// The making takes four, the paper has gone by nine; the fan goes on
  /// breathing for as long as anyone looks at it.
  static const double _seconds = 60;
  static const double _strikes = EmblemTime.strikes;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(
      milliseconds: (_seconds * 100000 / kTitlePace.value).round(),
    ),
  )..addListener(_feel);

  Size? _thrownFor;
  List<ConfettiPiece> _paper = const [];
  bool _started = false;
  bool _struck = false;

  double get _t => _c.value * _seconds;

  /// The strike, in the hand.
  void _feel() {
    if (_struck || _t < _strikes) return;
    _struck = true;
    if (!_c.isCompleted) HapticFeedback.mediumImpact();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _skip() {
    if (_t < _strikes - 0.1) _c.forward(from: (_strikes - 0.1) / _seconds);
  }

  /// How far a part that starts at [from] and takes [take] seconds is.
  double _at(double from, double take, [Curve curve = Curves.easeOutCubic]) =>
      curve.transform(((_t - from) / take).clamp(0.0, 1.0));

  void _throw(Size size, Offset centre, double radius, Color hue) {
    if (_thrownFor == size) return;
    _thrownFor = size;
    final int n = kTitleConfetti.value;
    final List<Color> colours = [
      hue,
      Color.lerp(hue, Colors.white, 0.45)!,
      Colors.white,
      Color.lerp(hue, Colors.black, 0.25)!,
      hue,
    ];
    _paper = [
      ...ConfettiBurst.fromRing(
        centre: centre,
        radius: radius,
        colours: colours,
        seed: 5,
        count: (n * 0.5).round(),
        spare: 1.2,
        lift: 260,
      ),
      ...ConfettiBurst.rain(
        size: size,
        colours: colours,
        seed: 9,
        count: (n * 0.5).round(),
        from: 0.5,
      ),
    ];
  }

  Widget _rising(double from, Widget child) {
    final double v = _at(from, 0.7);
    return Opacity(
      opacity: v,
      child: Transform.translate(offset: Offset(0, 16 * (1 - v)), child: child),
    );
  }

  /// [child], lit from left to right, the edge of the light in [hue].
  Widget _lit(double from, Color hue, Widget child) {
    final double v = _at(from, 0.9, Curves.easeInOutCubic);
    if (v >= 1) return child;
    final double x = -0.35 + 1.7 * v;
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (box) => LinearGradient(
        colors: [Colors.white, hue, hue.withValues(alpha: 0)],
        stops: [
          (x - 0.3).clamp(0.0, 1.0),
          x.clamp(0.0, 1.0),
          (x + 0.12).clamp(0.0, 1.0),
        ],
      ).createShader(box),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final TopicStyle t = kTopics[widget.level.key]!;
    final Color hue = t.color;
    final int tier = tierOf(widget.level.level);
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, box) {
          final Size size = box.biggest;
          final double tall = size.height - safe.vertical;
          final double radius = math.min(size.width / 2 - 8, tall * 0.25);
          final Size card = Size(
            radius * 0.74,
            radius * 0.74 / WebThumbs.aspect,
          );
          final Offset at = Offset(0, radius * 0.06);
          final Offset centre = Offset(
            size.width / 2,
            safe.top + tall * 0.07 + radius,
          );
          _throw(size, centre + at, radius * 0.45, hue);
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _skip,
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) => Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: ConfettiPainter(
                        pieces: _paper,
                        t: _t - _strikes,
                      ),
                      foregroundPainter: TitleEmblem(
                          front: false,
                          card: card,
                          turnsOver: widget.cards.isNotEmpty,
                          t: _t,
                          subject: t.name,
                          colour: hue,
                          ink: t.ink,
                          centre: centre,
                          radius: radius,
                        ),
                    ),
                  ),
                  // The reader's own: two from behind, then the front one.
                  for (int i = widget.cards.length - 1; i >= 0; i--)
                    Positioned(
                      left: centre.dx + at.dx - card.width / 2,
                      top: centre.dy + at.dy - card.height / 2,
                      child: _own(i, card),
                    ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: TitleEmblem(
                          front: true,
                          card: card,
                          turnsOver: widget.cards.isNotEmpty,
                          t: _t,
                          subject: t.name,
                          colour: hue,
                          ink: t.ink,
                          centre: centre + at,
                          radius: radius,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: centre.dy + at.dy + card.height / 2 + 14,
                    left: 24,
                    right: 24,
                    bottom: safe.bottom + 18,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Spacer(flex: 2),
                        _rising(
                          _strikes,
                          Text(
                            l.subjectName(widget.level.key),
                            textAlign: TextAlign.center,
                            style: AppText.body(
                              size: 17,
                              weight: FontWeight.w700,
                              color: hue,
                            ),
                          ),
                        ),
                        const Gap(2),
                        _lit(
                          _strikes + 0.1,
                          hue,
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Pad(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              child: Text(
                                tierName(context, widget.level.level),
                                style: AppText.display(
                                  size: 68,
                                  height: 1.1,
                                  spacing: -2.2,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const Gap(6),
                        _rising(
                          _strikes + 0.45,
                          Text(
                            l.nPillsRead(widget.level.read),
                            textAlign: TextAlign.center,
                            style: AppText.body(
                              size: 16,
                              color: Colors.white.withValues(alpha: 0.66),
                            ),
                          ),
                        ),
                        const Spacer(flex: 3),
                        _rising(_strikes + 0.65, _ladder(context, hue, tier)),
                        const Spacer(flex: 2),
                        _rising(
                          _strikes + 0.85,
                          GestureDetector(
                            key: const ValueKey('level-up-continue'),
                            onTap: () => Navigator.of(context).maybePop(),
                            child: PressScale(
                              live: true,
                              child: Chunky(l.subjLevelUpGo, color: hue),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// The reader's card [i]: the first turns up as the emblem turns over,
  /// the other two slide out from behind it, one to each side.
  Widget _own(int i, Size card) {
    final Widget face = RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: rounded(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x80000000),
              blurRadius: 18,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: BoxTile(pill: widget.cards[i], box: card, picture: true),
      ),
    );
    final Matrix4 m = Matrix4.identity();
    final bool shown;
    if (i == 0) {
      final double over =
          ((_t - EmblemTime.flips) / EmblemTime.flipTakes).clamp(0.0, 1.0);
      final double back = 1 - Curves.easeOutBack.transform(
        ((over - 0.5) * 2).clamp(0.0, 1.0),
      );
      shown = over >= 0.5;
      m
        ..setEntry(3, 2, 0.0016)
        ..rotateY(
          back * math.pi / 2 + math.sin(_t * 1.3) * 0.05 * (1 - back),
        );
    } else {
      final double side = i == 1 ? -1 : 1;
      final double out = _at(
        EmblemTime.flips + 0.5 + 0.1 * i,
        0.7,
        Curves.easeOutBack,
      );
      shown = out > 0;
      final double sway = math.sin(_t * 1.1 + i * 2) * 0.012;
      m
        ..translateByDouble(
          side * card.width * 0.76 * out,
          card.height * 0.05 * out,
          0,
          1,
        )
        ..rotateZ(side * 0.17 * out + sway)
        ..scaleByDouble(0.88, 0.88, 1, 1);
    }
    return Opacity(
      opacity: shown ? 1 : 0,
      child: Transform(alignment: Alignment.center, transform: m, child: face),
    );
  }

  /// The five titles, those won lit and the new one filling.
  Widget _ladder(BuildContext context, Color hue, int tier) {
    final double fill = _at(_strikes + 1.0, 0.8, Curves.easeInOutCubic);
    return Row(
      children: [
        for (int i = 0; i < 5; i++) ...[
          if (i > 0) const Gap.across(6),
          Expanded(
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: rounded(3),
                  child: SizedBox(
                    height: 6,
                    child: LinearProgressIndicator(
                      value: i < tier ? 1 : (i == tier ? fill : 0),
                      backgroundColor: Colors.white.withValues(alpha: 0.14),
                      valueColor: AlwaysStoppedAnimation(hue),
                    ),
                  ),
                ),
                const Gap(8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    tierName(context, i * 2 + 1),
                    style: AppText.body(
                      size: 13,
                      weight: i == tier ? FontWeight.w700 : FontWeight.w500,
                      color: Colors.white.withValues(
                        alpha: i == tier ? 1 : 0.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// ================================================================ the path

/// A subject's levels as a road: the passed ones ticked, the current one
/// with its ring, the next three ahead. Over a survey-map ground.
class SubjectPathScreen extends StatelessWidget implements NamedScreen {
  const SubjectPathScreen({super.key, required this.app, required this.subject, this.onRead});
  final AppState app;
  final String subject;
  final VoidCallback? onRead;

  @override
  String get screenName => 'subject levels';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.p;
    final bool dark = p.isDark;
    final TopicStyle t = kTopics[subject]!;
    final Color hue = t.color;
    final SubjectLevel s = subjectLevels(app).firstWhere((x) => x.key == subject, orElse: () => SubjectLevel(key: subject, read: 0, right: 0));
    final int cur = s.level;
    // The five titles, each by the level it starts at.
    const List<int> stops = [1, 3, 5, 7, 9];
    final Color ground = Color.alphaBlend(hue.withValues(alpha: dark ? 0.04 : 0.06), p.surface);
    final Color top = Color.alphaBlend(hue.withValues(alpha: dark ? 0.14 : 0.22), p.surface);
    final Color off = dark ? Color.alphaBlend(Colors.white.withValues(alpha: 0.1), ground) : Colors.white;
    final String name = l.subjectName(subject);
    return Scaffold(
      backgroundColor: ground,
      body: LayoutBuilder(builder: (context, box) {
        final double W = box.maxWidth, H = box.maxHeight;
        const List<double> xs = [0.64, 0.32, 0.64, 0.34, 0.62];
        const List<double> ys = [0.80, 0.68, 0.565, 0.455, 0.355];
        Offset at(int i) => Offset(W * xs[i], H * ys[i]);
        final int doneUntil = tierOf(cur);
        return Stack(children: [
          Positioned.fill(
            child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [top, ground, ground], stops: const [0, 0.35, 1]))),
          ),
          Positioned.fill(child: CustomPaint(painter: AtlasGround(darker(hue, dark ? 0 : 0.25), dark ? 0.16 : 0.2))),
          Positioned.fill(child: CustomPaint(painter: _Road([for (int i = 0; i < stops.length; i++) at(i)], hue, off, doneUntil, dark))),
          for (int i = 0; i < stops.length; i++) _node(context, at(i), stops[i], s, t, off, W),
          SafeArea(
            child: Pad(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).maybePop(),
                  child: Pad(padding: const EdgeInsets.all(4), child: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: p.ink)),
                ),
                const Gap(18),
                Row(children: [
                  SubjectIcon(subject: t.name, size: 18, ink: legibleOn(hue, top)),
                  const Gap.across(8),
                  Text(name, style: AppText.body(size: 15, weight: FontWeight.w700, color: legibleOn(hue, top))),
                ]),
                const Gap(2),
                Text(tierName(context, cur), style: AppText.display(size: 44, height: 1.05, spacing: -1.2, color: p.ink)),
                const Gap(4),
                Text(l.nPillsRead(s.read), style: AppText.body(size: 15, color: p.inkMuted)),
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
    final int state = tierOf(lv) < tierOf(s.level) ? 1 : tierOf(lv) == tierOf(s.level) ? 2 : 0;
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
            child: state == 1 ? Icon(Icons.check_rounded, size: 26, color: inkOn(hue)) : Icon(Icons.lock_rounded, size: 20, color: p.inkFaint),
          );
    final double nd = state == 2 ? 100 : d;
    final Widget node = state == 2 ? fitRing(100, titleShare(s), [hue, hue], 6, hue.withValues(alpha: 0.2), child: disc) : disc;
    return Positioned(
      left: right ? at.dx - nd / 2 : null,
      right: right ? null : W - at.dx - nd / 2,
      top: at.dy - nd / 2,
      child: Row(mainAxisSize: MainAxisSize.min, textDirection: right ? TextDirection.ltr : TextDirection.rtl, children: [
        node,
        const Gap.across(12),
        Column(crossAxisAlignment: right ? CrossAxisAlignment.start : CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
          Text(tierName(context, lv), style: AppText.display(size: state == 2 ? 22 : 17, color: state == 0 ? p.inkMuted : p.ink)),
          if (state == 1) Text(l.subjLevelDone, style: AppText.body(size: 13, color: p.inkMuted)),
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
