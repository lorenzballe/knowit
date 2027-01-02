/// The welcome: five pages a finger turns, and none that turns by itself.
///
/// The first opens on the twenty subjects as a ring round the A. The ring
/// lets go, and its twenty are a wall of real cards in the order of the
/// rainbow, drifting up and down behind the words for as long as the page is
/// up. Turn it, and the wall gathers into a ribbon under the finger, and the
/// ribbon settles into the twenty subjects by name. The others are the
/// opening's own scenes, as they were (lib/screens/intro_scenes.dart): how
/// sure, the source every card names, tomorrow.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../data/pill_bank.dart';
import '../data/topics.dart' show inkOn;
import '../l10n/l10n.dart';
import '../screens/how_screen.dart';
import '../screens/intro_more_scenes.dart' show IntroCardRain;
import '../screens/intro_scenes.dart'
    show introScene, kIntroBandHeight, kIntroBandWidth;
import '../screens/intro_screen.dart' show TermsLine, kIntroParts;
import '../screens/mix_screen.dart' show MixSubject, kMixSubjects;
import '../state/app_state.dart';
import '../state/debug_looks.dart';
import '../theme.dart';
import '../widgets/ambient.dart';
import '../widgets/dress.dart' show AstuteRoute;
import '../widgets/launch_intro.dart'
    show LaunchIntro, kLaunchSquare, kWheelGap, kWheelRadius, paintWheelArc;
import '../widgets/subject_icon.dart';
import 'start_look.dart';
import 'start_pass.dart' show StartMark;
import 'start_remote.dart';
import 'start_tastes.dart' show StartCardFace;

/// The scenes by their number as the opening built them: the first, the
/// subjects, and the one that says the cards are written with AI.
const int _kSubjects = 1;
const int _kSource = 3;

/// On the way from the first page to the second: where the wall has become
/// the ribbon, and where the ribbon starts to settle into the names.
const double _kRibbon = 0.46;
const double _kSettle = 0.54;

class StartWelcome extends StatefulWidget {
  const StartWelcome({
    super.key,
    required this.app,
    required this.onStart,
    required this.onSignIn,
    required this.leaving,
  });

  final AppState app;
  final VoidCallback onStart;

  /// Null on a build no account can be made on.
  final VoidCallback? onSignIn;
  final bool leaving;

  @override
  State<StartWelcome> createState() => StartWelcomeState();
}

class StartWelcomeState extends State<StartWelcome>
    with TickerProviderStateMixin {
  /// The pages, each by its scene: the first, then those the server names in
  /// its order (`intro.scenes`), the subjects always next to the first, whose
  /// cards they are.
  late final List<int> scenes = () {
    final List<int> named = [
      for (final String n in kIntroParts.value)
        1 + kIntroParts.fallback.indexOf(n),
    ];
    return [
      0,
      if (named.contains(_kSubjects)) _kSubjects,
      for (final int s in named)
        if (s != _kSubjects) s,
    ];
  }();

  /// The opening: the A the phone's launch screen drew, held, then set down
  /// in the middle of the ring while the ring draws itself round. Once a run.
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2100),
  );

  /// The ring letting go: 0 the ring, 1 the wall.
  late final AnimationController lay = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2500),
  );

  /// The page, and every moment between one and the next.
  late final AnimationController at = AnimationController(
    vsync: this,
    upperBound: math.max(1, scenes.length - 1).toDouble(),
  )..addListener(_clock);

  /// The time everything that flows goes by.
  late final AnimationController _time = AnimationController(
    vsync: this,
    duration: const Duration(minutes: 20),
  )..addListener(_flow);
  final _Flowing _flowing = _Flowing();

  Timer? _hold;
  bool _set = false;
  bool _still = false;
  double _began = 0;
  int _run = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_set) return;
    _set = true;
    for (final String? id in _faces) {
      if (id != null && StartCardFace.bundled.contains(id)) {
        unawaited(
          precacheImage(
            AssetImage('assets/welcome/wall/$id.webp'),
            context,
            onError: (_, _) {},
          ),
        );
      }
    }
    if (_still || LaunchIntro.played) {
      _open.value = 1;
      lay.value = 1;
    } else {
      LaunchIntro.played = true;
      _open.forward().whenComplete(() {
        if (!mounted || lay.value > 0) return;
        _hold = Timer(Duration(milliseconds: kStartOpenMs.value), () {
          if (mounted && !lay.isAnimating) lay.forward();
        });
      });
    }
    _clock();
  }

  @override
  void dispose() {
    _hold?.cancel();
    _open.dispose();
    lay.dispose();
    at.dispose();
    _time.dispose();
    super.dispose();
  }

  /// The real card each subject turns over to, in the order of the wheel.
  late final List<String?> _faces = () {
    final List<String> ids = kStartWall.value;
    return [
      for (int i = 0; i < kMixSubjects.length; i++)
        if (i < ids.length &&
            (PillBank.byId(ids[i]) != null ||
                StartCardFace.bundled.contains(ids[i])))
          ids[i]
        else
          null,
    ];
  }();

  /// The time runs while the wall or the ribbon is up, and stops past them.
  void _clock() {
    final bool moves = !_still && at.value < 1;
    if (moves && !_time.isAnimating) _time.repeat();
    if (!moves && _time.isAnimating) _time.stop();
  }

  /// The ribbon and the wall each move only while they are what is looked at:
  /// a card on its way from one to the other then flies to a place that
  /// stays where it is.
  void _flow() {
    final double wall = _wallOf(at.value);
    _flowing.step(
      _time.value * 1200,
      1 - (wall * 5).clamp(0.0, 1.0),
      math.min(
        ((wall - 0.72) / 0.28).clamp(0, 1),
        ((lay.value - 0.74) / 0.26).clamp(0, 1),
      ),
    );
  }

  /// A hand on the page: whatever the opening was still doing is done.
  void _hurry() {
    _hold?.cancel();
    if (_open.value < 1) {
      _open.animateTo(1, duration: const Duration(milliseconds: 260));
    }
    if (lay.value < 1) {
      lay.animateTo(
        1,
        duration: Duration(milliseconds: 300 + (900 * (1 - lay.value)).round()),
      );
    }
  }

  void _take(DragStartDetails d) {
    _run++;
    _began = at.value;
    at.stop();
    _hurry();
  }

  void _drag(DragUpdateDetails d) {
    final double w = MediaQuery.sizeOf(context).width;
    // Between the wall and the names there is much to see on the way: the
    // finger sets it going, and a quick one does not rush it.
    final double far = math.min(_began, at.value) < 1 ? 2.3 : 0.9;
    at.value = (at.value - (d.primaryDelta ?? 0) / (w * far)).clamp(
      math.max(0.0, _began.ceil() - 1.0),
      math.min(at.upperBound, _began.floor() + 1.0),
    );
  }

  void _let(DragEndDetails d) {
    final double v = d.primaryVelocity ?? 0;
    final double moved = at.value - _began;
    final int way = v < -240
        ? 1
        : v > 240
        ? -1
        : moved.abs() > 0.1
        ? moved.sign.toInt()
        : 0;
    // The ribbon is already the second page: one more swipe is on the third.
    final bool ribbon = _began >= _kRibbon && _began < 1;
    go(
      way > 0
          ? (ribbon ? 2 : math.max(at.value.ceil(), _began.floor() + 1))
          : way < 0
          ? (ribbon ? 0 : math.min(at.value.floor(), _began.ceil() - 1))
          : ribbon
          ? 1
          : _began.round(),
    );
  }

  /// To page [to], by way of every one between.
  Future<void> go(int to) async {
    final int run = ++_run;
    final double end = to.toDouble().clamp(0, scenes.length - 1);
    _hurry();
    if (_still) {
      at.value = end;
      return;
    }
    while (mounted && run == _run && at.value != end) {
      final double from = at.value;
      final bool on = end > from;
      double next = on
          ? math.min(end, (from + 1e-6).floor() + 1)
          : math.max(end, (from - 1e-6).ceil() - 1);
      // The wall into the ribbon, and the ribbon, looked at for a moment, into
      // the names; a page that only gives way to another goes at once.
      final bool rich = math.min(from, next) < 1 && scenes.contains(_kSubjects);
      final bool strings = rich && on && from < 0.5;
      if (strings) next = 0.5;
      final int whole = rich ? (on ? 2800 : 1700) : 560;
      await at.animateTo(
        next,
        duration: Duration(
          milliseconds: math.max(240, ((next - from).abs() * whole).round()),
        ),
        curve: Curves.easeInOut,
      );
      if (strings && mounted && run == _run) {
        await Future<void>.delayed(
          Duration(milliseconds: kStartRibbonMs.value),
        );
      }
    }
  }

  void _how() =>
      Navigator.of(context)
          .push(AstuteRoute<void>(builder: (_) => const HowScreen()));

  double _span(double from, double to, [Curve curve = Curves.linear]) =>
      curve.transform(((_open.value * 2100 - from) / (to - from)).clamp(0, 1));

  _Said _say(AppLocalizations l, StartGeo geo, int scene) {
    final double size = geo.pick(30, small: 27);
    return switch (scene) {
      0 => (l.startOpenTitle, geo.pick(36, small: 31), 2, l.startOpenLine, 1),
      1 => (l.introTopicsTitle, size, 1, l.startOpenTwentyLine, 2),
      2 => (l.introSureTitle, size, 1, l.introSureLine, 2),
      3 => (l.introSourceTitle, size, 1, l.introSourceLine, 2),
      _ => (l.introThirtyTitle, size, 1, l.introThirtyLine, 2),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    // What stands under the picture, one after another once the A has landed.
    Widget up(int i, Widget child) => AnimatedBuilder(
      animation: _open,
      child: child,
      builder: (context, child) {
        final double from = 1180 + i * 70.0;
        return Opacity(
          opacity: _span(from, from + 420, Curves.ease),
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - _span(from, from + 620, kStartEase))),
            child: child,
          ),
        );
      },
    );
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: _take,
      onHorizontalDragUpdate: _drag,
      onHorizontalDragEnd: _let,
      child: Padding(
        padding: EdgeInsets.only(bottom: geo.foot),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => _Picture(
                  room: box.maxHeight,
                  open: _open,
                  lay: lay,
                  at: at,
                  time: _time,
                  flowing: _flowing,
                  faces: _faces,
                  scenes: scenes,
                ),
              ),
            ),
            SizedBox(height: geo.pick(18, small: 14)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: geo.side),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  up(
                    0,
                    _Words(
                      at: at,
                      pages: [for (final int s in scenes) _say(l, geo, s)],
                    ),
                  ),
                  SizedBox(height: geo.pick(16, small: 10)),
                  up(1, _Dots(at: at, count: scenes.length, onPick: go)),
                  up(
                    1,
                    _Under(
                      at: at,
                      lay: lay,
                      source: scenes.indexOf(_kSource),
                      onHow: _how,
                    ),
                  ),
                  up(
                    2,
                    StartButton(
                      key: const ValueKey('intro-start'),
                      label: l.startReading,
                      onTap: widget.onStart,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (widget.onSignIn != null)
                    up(
                      3,
                      Semantics(
                        button: true,
                        label: '${l.haveAnAccount} ${l.signInLink}',
                        excludeSemantics: true,
                        onTap: widget.onSignIn,
                        child: GestureDetector(
                          key: const ValueKey('intro-sign-in'),
                          behavior: HitTestBehavior.opaque,
                          onTap: widget.onSignIn,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 44),
                            child: Center(
                              heightFactor: 1,
                              child: StartRich(
                                '${l.haveAnAccount} *${l.signInLink}*',
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 2),
                  up(4, const TermsLine()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The page whose words are up at [p]: the second's come with the ribbon, and
/// stay while it settles into the names.
double _pageOf(double p) => p >= 1 ? p : (p / _kRibbon).clamp(0.0, 1.0);

/// How much of the wall is up at [p]: all of it on the first page, none of
/// it once the ribbon is there.
double _wallOf(double p) => 1 - (p / _kRibbon).clamp(0.0, 1.0);

/// How far the ribbon and the wall have moved, each while it was up.
class _Flowing {
  double ribbon = -0.24;
  double wall = 0;
  double? _last;

  void step(double now, double alongRibbon, double alongWall) {
    final double dt = (now - (_last ?? now)).clamp(0, 0.1);
    _last = now;
    ribbon += dt / 28 * alongRibbon;
    wall += dt * alongWall;
  }
}

/// A page's title, its size and its lines, the line under it and its lines.
typedef _Said = (String, double, int, String, int);

/// The pages' words in one place, each giving way to the next. Those after
/// the first hang from one line, a little under the first's, whose title is
/// larger and takes two: the room that leaves is shared above and below.
class _Words extends StatelessWidget {
  const _Words({required this.at, required this.pages});

  final Animation<double> at;
  final List<_Said> pages;

  @override
  Widget build(BuildContext context) {
    final StartGeo geo = StartGeo.of(context);
    return AnimatedBuilder(
      animation: at,
      builder: (context, _) => Stack(
        alignment: Alignment.topCenter,
        children: [
          for (final (int i, _Said p) in pages.indexed)
            Opacity(
              opacity: (1 - (_pageOf(at.value) - i).abs() * 2.3).clamp(0, 1),
              child: Transform.translate(
                offset: Offset((i - _pageOf(at.value)) * 54, 0),
                child: ExcludeSemantics(
                  excluding: _pageOf(at.value).round() != i,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (i > 0) const SizedBox(height: 14),
                      StartTitle(p.$1, size: p.$2, lines: p.$3),
                      SizedBox(height: geo.pick(11, small: 8)),
                      StartSub(
                        p.$4,
                        size: geo.pick(17, small: 16),
                        lines: p.$5,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.at, required this.count, required this.onPick});

  final Animation<double> at;
  final int count;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AnimatedBuilder(
      animation: at,
      builder: (context, _) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (int i = 0; i < count; i++)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onPick(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Builder(
                  builder: (context) {
                    final double k = (1 - (_pageOf(at.value) - i).abs()).clamp(
                      0,
                      1,
                    );
                    return Container(
                      width: 7 + 13 * k,
                      height: 7,
                      decoration: BoxDecoration(
                        color: kStartInk.withValues(alpha: 0.28 + 0.72 * k),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// The line under the dots: on the first page, that there is more to see; on
/// the source's, the way to how the cards are written.
class _Under extends StatelessWidget {
  const _Under({
    required this.at,
    required this.lay,
    required this.source,
    required this.onHow,
  });

  final Animation<double> at;
  final Animation<double> lay;

  /// The page that says the cards are written with AI; -1 where none does.
  final int source;
  final VoidCallback onHow;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final TextStyle style = AppText.body(
      size: 13,
      height: 18 / 13,
      color: kStartMuted,
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: StartGeo.of(context).pick(42, small: 34),
      ),
      child: AnimatedBuilder(
        animation: Listenable.merge([at, lay]),
        builder: (context, _) {
          final double p = at.value;
          final double first =
              (1 - p * 5).clamp(0.0, 1.0) *
              ((lay.value - 0.8) / 0.2).clamp(0.0, 1.0);
          final double how = source < 0
              ? 0
              : (1 - (p - source).abs() * 2.3).clamp(0.0, 1.0);
          return Center(
            heightFactor: 1,
            child: how > 0
                ? Opacity(
                    opacity: how,
                    child: Semantics(
                      button: true,
                      child: GestureDetector(
                        key: const ValueKey('intro-how'),
                        behavior: HitTestBehavior.opaque,
                        onTap: onHow,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Text(
                            l.howPillsAreWritten,
                            textAlign: TextAlign.center,
                            style: style.copyWith(
                              color: kStartInk,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                              decorationColor: const Color(0x59FFFFFF),
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                : Opacity(
                    opacity: first,
                    child: ExcludeSemantics(
                      child: Text(
                        l.swipeToSeeMore,
                        textAlign: TextAlign.center,
                        style: style,
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

double _lerp(double a, double b, double t) => a + (b - a) * t;

/// Where the twenty are, in each of their shapes.
class _Places {
  const _Places({
    required this.size,
    required this.middle,
    required this.ring,
    required this.band,
  });

  final Size size;

  /// The middle of the ring, and its radius.
  final Offset middle;
  final double ring;

  /// The height the ribbon flows at.
  final double band;

  static const int count = 20;
  static const double cardWidth = 101;
  static const double cardHeight = cardWidth / StartCardFace.ratio;
  static const double _gap = 9;
  static const double slant = -8 * math.pi / 180;

  /// Everything a little larger on a screen wider than a phone's.
  double get wide => math.max(1, size.width / 430);

  /// A card's size on the ribbon, to what it is on the wall.
  double get _small => 0.56 * math.min(1.15, size.width / 390) * wide;

  /// How far the ring has turned, in radians.
  static double turn(double time) => time * 1200 / 90 * 2 * math.pi;

  /// The angle [i] stands at on the ring. The wheel runs against the clock,
  /// yellow and green on the left and red and orange on the right, as the
  /// wall's columns do: what lets go of the ring is already on its side.
  static double angle(double i, double turned) =>
      -math.pi / 2 - i / count * 2 * math.pi + turned;

  (Offset, double, double) onRing(int i, double turned) {
    final double a = angle(i + 0.5, turned);
    final double tip = a + math.pi / 2;
    return (
      middle + Offset.fromDirection(a, ring),
      tip - 2 * math.pi * ((tip + math.pi) / (2 * math.pi)).floor(),
      _small * 0.26,
    );
  }

  /// Along the ribbon, [u] 0 to 1, off both sides of the phone: it twists,
  /// its near half larger.
  (Offset, double, double) along(double u) {
    final double phase = u * math.pi * 4;
    final double near = (math.cos(phase * 0.8) + 1) / 2;
    return (
      Offset(
        (-0.5 + u * 2) * size.width,
        band + math.sin(phase) * math.min(64 * wide, ring * 0.62),
      ),
      math.cos(phase) * 0.3,
      _small * (0.78 + 0.38 * near),
    );
  }

  /// Where each of a column's five stands in it: neighbours in the column are
  /// neighbours in the rainbow, and so are its last and its first.
  static const List<int> _row = [0, 4, 1, 3, 2];

  /// The rainbow on the wall is one line that runs down the first column, up
  /// the second, down the third and up the last: whatever a card stands
  /// beside is near it on the wheel.
  static const List<bool> _down = [true, false, true, false];

  /// How far off its row each column is as the wall comes up, and how fast
  /// it goes, up or down.
  static const List<double> _off = [-30, 26, -52, 8];
  static const List<double> _speed = [-11.5, 9.8, -10.6, 9.2];

  /// The middle of [i]'s place on the wall, once its columns have moved for
  /// [flowed] seconds.
  Offset onWall(int i, double flowed) {
    const double pitch = cardHeight + _gap;
    const double round = pitch * 5;
    const double top = -pitch * 2.3;
    final int column = i ~/ 5, row = _row[i % 5];
    final double y =
        (((_down[column] ? row - 1 : 1 - row) * pitch +
                _off[column] +
                _speed[column] * flowed -
                top) %
            round) +
        top;
    final double x = (column - 1.5) * (cardWidth + _gap);
    final double cos = math.cos(slant), sin = math.sin(slant);
    return Offset(
      size.width / 2 + (x * cos - y * sin) * wide,
      size.height * 0.3 + (x * sin + y * cos) * wide,
    );
  }

  /// How late [i] is, 0 to 1, when the wall turns over card by card.
  static double late(int i) => ((i ~/ 5 * 5 + _row[i % 5] * 3) % 9) / 8;
}

/// Everything above the words.
class _Picture extends StatelessWidget {
  const _Picture({
    required this.room,
    required this.open,
    required this.lay,
    required this.at,
    required this.time,
    required this.flowing,
    required this.faces,
    required this.scenes,
  });

  /// How much of the screen's height is above the words.
  final double room;
  final Animation<double> open;
  final Animation<double> lay;
  final Animation<double> at;
  final Animation<double> time;
  final _Flowing flowing;
  final List<String?> faces;
  final List<int> scenes;

  @override
  Widget build(BuildContext context) {
    final StartGeo geo = StartGeo.of(context);
    final Size size = geo.size;
    final double head = geo.inset.top;
    final double mark = kStartLogo.value * geo.pick<double>(1, small: 0.8);
    final Offset rests = Offset(size.width / 2, room - mark / 2);
    final double tall = room - mark - 18 - head;
    final Offset middle = Offset(size.width / 2, head + tall / 2 + 4);
    // The ring as large as its room lets it be, its glow clear of the edges.
    final double z = math.min(
      1.28 * math.max(1, size.width / 430),
      math.min(tall / 2 - 12, size.width / 2 - 34) / (kWheelRadius + 4),
    );
    // What the pages after the first have for their picture.
    final Rect free = Rect.fromLTRB(
      0,
      head + geo.pick(18, small: 10),
      size.width,
      room - geo.pick(14, small: 8),
    );
    final _Places places = _Places(
      size: size,
      middle: middle,
      ring: kWheelRadius * z,
      band: free.center.dy,
    );
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.expand,
      children: [
        Positioned(
          left: 0,
          top: 0,
          width: size.width,
          height: size.height,
          child: _Air(at: at, scenes: scenes),
        ),
        IgnorePointer(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _RingPainter(
                open: open,
                lay: lay,
                time: time,
                middle: middle,
                z: z,
              ),
            ),
          ),
        ),
        IgnorePointer(
          child: ExcludeSemantics(
            child: Flow(
              clipBehavior: Clip.none,
              delegate: _CardsFlow(
                lay: lay,
                at: at,
                time: time,
                flowing: flowing,
                places: places,
                listed: scenes.contains(_kSubjects),
                faces: [for (final String? f in faces) f != null],
              ),
              children: [
                for (final MixSubject s in kMixSubjects)
                  RepaintBoundary(child: _Back(subject: s)),
                for (final String? id in faces)
                  RepaintBoundary(
                    child: id == null
                        ? const SizedBox.expand()
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(11),
                            child: StartCardFace(
                              id: id,
                              pill: PillBank.byId(id),
                            ),
                          ),
                  ),
              ],
            ),
          ),
        ),
        // The dark that lets the words be read over the wall, and one place
        // of light wandering in it.
        Positioned(
          left: 0,
          top: 0,
          width: size.width,
          height: size.height,
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: Listenable.merge([lay, at, time]),
              builder: (context, _) => CustomPaint(
                painter: _DuskPainter(
                  t: (time.value * 1200 / 15) % 1,
                  k:
                      Curves.easeInOut.transform(
                        ((lay.value - 0.03) / 0.34).clamp(0, 1),
                      ) *
                      (1 -
                          Curves.easeInOut.transform(
                            ((at.value - 0.2) / 0.24).clamp(0, 1),
                          )),
                  shade: kStartShade.value / 100,
                ),
              ),
            ),
          ),
        ),
        if (scenes.contains(_kSubjects))
          IgnorePointer(
            child: ExcludeSemantics(
              child: _Names(
                at: at,
                time: time,
                flowing: flowing,
                places: places,
                free: free,
              ),
            ),
          ),
        _Scenes(at: at, scenes: scenes, free: free),
        AnimatedBuilder(
          animation: Listenable.merge([open, lay, at]),
          builder: (context, _) => _mark(size, middle, rests, mark, 78 * z),
        ),
      ],
    );
  }

  /// The A: in the air from the middle of the phone, in the middle of the
  /// ring, over the words once the ring has let go, and gone with its page.
  Widget _mark(
    Size size,
    Offset middle,
    Offset rests,
    double small,
    double large,
  ) {
    final double here = (1 - at.value * 3.2).clamp(0, 1);
    if (here <= 0) return const SizedBox.shrink();
    final double ms = open.value * 2100;
    double span(double from, double to, [Curve curve = Curves.linear]) =>
        curve.transform(((ms - from) / (to - from)).clamp(0, 1));
    final double k = Curves.easeInOutCubic.transform(
      (lay.value / 0.62).clamp(0, 1),
    );
    final Offset down = Offset.lerp(middle, rests, k)!;
    final double side = _lerp(large, small, k) * (0.86 + 0.14 * here);
    final double set = span(1140, 1420) * here;
    final double fly = span(360, 1240, const Cubic(0.5, 0, 0.1, 1));
    final Offset air = Offset.lerp(size.center(Offset.zero), down, fly)!;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: down.dx - side / 2,
          top: down.dy - side / 2,
          child: Opacity(
            opacity: set,
            child: StartMark(size: side, radius: side * 0.26),
          ),
        ),
        if (ms < 1440)
          Positioned(
            left: air.dx - kLaunchSquare / 2,
            top: air.dy - kLaunchSquare / 2,
            child: IgnorePointer(
              child: Opacity(
                opacity: 1 - span(1240, 1440),
                child: Transform.scale(
                  scale: _lerp(1, side / kLaunchSquare, fly),
                  child: Image.asset(
                    'assets/brand/launch-a.png',
                    width: kLaunchSquare,
                    height: kLaunchSquare,
                    gaplessPlayback: true,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The colour in the air of the pages after the first, as the opening always
/// had it, dark by the row the words start on.
class _Air extends StatelessWidget {
  const _Air({required this.at, required this.scenes});

  final Animation<double> at;
  final List<int> scenes;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: at,
      builder: (context, _) {
        final double k = ((at.value - 0.5) / 0.5).clamp(0, 1);
        if (k <= 0) return const SizedBox.shrink();
        final int scene = scenes[at.value.round().clamp(0, scenes.length - 1)];
        return Opacity(
          opacity: k * 0.7,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AmbientBlooms(colors: kSceneBlooms[scene % kSceneBlooms.length]),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x00000000),
                      Color(0x00000000),
                      Color(0xE6000000),
                      Color(0xFF000000),
                    ],
                    stops: [0, 0.28, 0.44, 0.58],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

/// The pages after the subjects: the opening's own scenes, each playing from
/// its start as it comes up.
class _Scenes extends StatelessWidget {
  const _Scenes({required this.at, required this.scenes, required this.free});

  final Animation<double> at;
  final List<int> scenes;
  final Rect free;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: AnimatedBuilder(
        animation: at,
        builder: (context, _) => Stack(
          clipBehavior: Clip.none,
          children: [
            for (int i = 1; i < scenes.length; i++)
              if (scenes[i] != _kSubjects && (at.value - i).abs() < 0.5)
                Positioned.fromRect(
                  key: ValueKey('start-scene-${scenes[i]}'),
                  rect: free,
                  child: Opacity(
                    opacity: (1 - (at.value - i).abs() * 2).clamp(0, 1),
                    child: Transform.translate(
                      offset: Offset((i - at.value) * 70, 0),
                      child: MediaQuery.withNoTextScaling(
                        child: FittedBox(
                          alignment: const Alignment(0, 0.3),
                          child: SizedBox(
                            width: kIntroBandWidth,
                            height: kIntroBandHeight,
                            child: introScene(DebugLooks.introShips, scenes[i]),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ),
    ),
  );
}

/// A card's other side: its subject's colour, flat as the cards are, and the
/// subject's sign.
class _Back extends StatelessWidget {
  const _Back({required this.subject});

  final MixSubject subject;

  /// The corners and the sign at the card's whole size.
  static const double radius = 17;
  static const double sign = 44;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: subject.color,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: const [
        BoxShadow(
          color: Color(0x5C000000),
          blurRadius: 22,
          offset: Offset(0, 9),
        ),
      ],
    ),
    child: Center(
      child: SubjectIcon(
        subject: subject.name,
        size: sign,
        ink: inkOn(subject.color),
        stroke: 1.8,
      ),
    ),
  );
}

/// The ribbon settling into the twenty subjects by name: every card closes
/// into its own, its sign going to the side and the word coming out.
class _Names extends StatefulWidget {
  const _Names({
    required this.at,
    required this.time,
    required this.flowing,
    required this.places,
    required this.free,
  });

  final Animation<double> at;
  final Animation<double> time;
  final _Flowing flowing;
  final _Places places;
  final Rect free;

  @override
  State<_Names> createState() => _NamesState();
}

class _NamesState extends State<_Names> {
  /// Each name's place, and its height, which everything in it follows.
  List<Rect> _slots = const [];
  double _tall = 38;

  double get _pad => _tall * 0.35;
  double get _sign => _tall * 0.46;
  TextStyle _style(double tall, Color ink) => AppText.body(
    size: tall * 0.405,
    height: 1.2,
    weight: FontWeight.w600,
    color: ink,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _measure();
  }

  @override
  void didUpdateWidget(_Names old) {
    super.didUpdateWidget(old);
    if (old.free != widget.free) _measure();
  }

  /// The largest the twenty can be and still all stand in the room there is,
  /// in rows set in the middle.
  void _measure() {
    final l = context.l10n;
    final double most = math.min(widget.free.width - 36, 460);
    final List<double> ones = [
      for (final MixSubject s in kMixSubjects)
        () {
          final TextPainter p = TextPainter(
            text: TextSpan(
              text: l.subjectOf(s.name),
              style: _style(100, Colors.white),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          final double w = p.width / 100;
          p.dispose();
          // The sign and the margins, for a height of one.
          return w + 0.35 + 0.46 + 0.17 + 0.40;
        }(),
    ];
    for (double h = 38 * widget.places.wide; h >= 24; h -= 0.5) {
      final double gap = h * 0.21, line = h * 1.25;
      final List<List<int>> rows = [[]];
      double x = 0;
      for (int i = 0; i < ones.length; i++) {
        final double w = ones[i] * h;
        if (x > 0 && x + gap + w > most) {
          rows.add([]);
          x = 0;
        }
        rows.last.add(i);
        x += (x > 0 ? gap : 0) + w;
      }
      final double all = (rows.length - 1) * line + h;
      if (all > widget.free.height && h > 24.5) continue;
      final List<Rect> slots = List.filled(ones.length, Rect.zero);
      // A touch under the middle, towards the words.
      double y = widget.free.top + math.max(0, widget.free.height - all) * 0.62;
      for (final List<int> row in rows) {
        final double wide = row.fold(
          -gap,
          (double sum, int i) => sum + gap + ones[i] * h,
        );
        double left = widget.free.center.dx - wide / 2;
        for (final int i in row) {
          slots[i] = Rect.fromLTWH(left, y, ones[i] * h, h);
          left += ones[i] * h + gap;
        }
        y += line;
      }
      _tall = h;
      _slots = slots;
      return;
    }
  }

  late final List<Widget> _signs = [
    for (final MixSubject s in kMixSubjects)
      SubjectIcon(
        subject: s.name,
        size: _Back.sign,
        ink: inkOn(s.color),
        stroke: 1.8,
      ),
  ];

  /// Subject [i], [e] of the way from its card on the ribbon ([from]) to its
  /// name.
  Widget _one(int i, (Offset, double, double)? from, double e) {
    final MixSubject s = kMixSubjects[i];
    final Rect slot = _slots[i];
    final (Offset o, double lean, double scale) =
        from ?? (slot.center, 0.0, 1.0);
    final Offset c = Offset.lerp(o, slot.center, e)!;
    final double w = _lerp(_Places.cardWidth * scale, slot.width, e);
    final double h = _lerp(_Places.cardHeight * scale, slot.height, e);
    final double sign = _lerp(_Back.sign * scale, _sign, e);
    final double x = _lerp(w / 2, _pad + _sign / 2, e);
    final double word = ((e - 0.7) / 0.3).clamp(0, 1);
    final Color ink = inkOn(s.color);
    return Positioned(
      left: c.dx - w / 2,
      top: c.dy - h / 2,
      width: w,
      height: h,
      child: Transform.rotate(
        angle: lean * (1 - e),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: s.color,
            borderRadius: BorderRadius.circular(
              _lerp(_Back.radius * scale, slot.height / 2, e),
            ),
            boxShadow: [
              BoxShadow(
                color: Color.lerp(
                  const Color(0x5C000000),
                  s.color.withValues(alpha: 0.35),
                  e,
                )!,
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: x - _Back.sign / 2,
                top: h / 2 - _Back.sign / 2,
                child: Transform.scale(
                  scale: sign / _Back.sign,
                  child: _signs[i],
                ),
              ),
              if (word > 0)
                Positioned(
                  left: _pad + _sign + _tall * 0.17,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: Text(
                      context.l10n.subjectOf(s.name),
                      softWrap: false,
                      textScaler: TextScaler.noScaling,
                      style: _style(_tall, ink.withValues(alpha: word * ink.a)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _settling() => AnimatedBuilder(
    animation: widget.time,
    builder: (context, _) {
      final double p = widget.at.value;
      final List<(double, int)> order = [
        for (int i = 0; i < _Places.count; i++)
          ((i / _Places.count + widget.flowing.ribbon) % 1.0, i),
      ]..sort((x, y) => x.$1.compareTo(y.$1));
      return Stack(
        clipBehavior: Clip.none,
        children: [
          for (final (double u, int i) in order)
            _one(
              i,
              widget.places.along(u),
              // The middle of the ribbon first, its ends after it.
              Curves.easeInOutCubic.transform(
                ((p - _kSettle - (u - 0.5).abs() * 0.26) / 0.31).clamp(0, 1),
              ),
            ),
        ],
      );
    },
  );

  late Widget _settled;

  @override
  Widget build(BuildContext context) {
    _settled = RepaintBoundary(
      child: Stack(
        clipBehavior: Clip.none,
        children: [for (int i = 0; i < _Places.count; i++) _one(i, null, 1)],
      ),
    );
    return AnimatedBuilder(
      animation: widget.at,
      builder: (context, _) {
        final double p = widget.at.value;
        if (p < 0.5 || p >= 1.5) return const SizedBox.shrink();
        final double gone = ((p - 1) * 2).clamp(0, 1);
        final double rain = ((p - 0.84) / 0.16).clamp(0, 1) * (1 - gone);
        return Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            if (rain > 0)
              Positioned(
                left: -30,
                right: -30,
                top: 0,
                height: widget.free.bottom,
                child: Opacity(opacity: rain, child: const IntroCardRain()),
              ),
            if (p < 1)
              _settling()
            else
              Opacity(
                opacity: 1 - gone,
                child: Transform.translate(
                  offset: Offset((1 - p) * 70, 0),
                  child: _settled,
                ),
              ),
          ],
        );
      },
    );
  }
}

/// The twenty arcs of the wheel, drawing themselves round, and a day's five
/// going round inside them; they let go as the cards leave.
class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.open,
    required this.lay,
    required this.time,
    required this.middle,
    required this.z,
  }) : super(repaint: Listenable.merge([open, lay, time]));

  final Animation<double> open;
  final Animation<double> lay;
  final Animation<double> time;
  final Offset middle;
  final double z;

  /// Five subjects far apart on the wheel.
  static const List<int> _five = [7, 2, 13, 18, 10];

  @override
  void paint(Canvas canvas, Size size) {
    final double gone = (lay.value / 0.3).clamp(0, 1);
    if (gone >= 1) return;
    final double ms = open.value * 2100;
    final double drawn = Curves.easeInOut.transform(
      ((ms - 820) / 980).clamp(0, 1),
    );
    final double inner = Curves.easeOut.transform(
      ((ms - 1300) / 620).clamp(0, 1),
    );
    final double k = 1 - gone;
    canvas
      ..save()
      ..translate(middle.dx, middle.dy)
      ..scale(z * (1 + 0.22 * gone));
    canvas.drawCircle(
      Offset.zero,
      150,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset.zero,
          150,
          [
            const Color(0xFF2B4BFF).withValues(alpha: 0.3 * inner * k),
            const Color(0x002B4BFF),
          ],
          const [0, 1],
        ),
    );
    final Rect circle = Rect.fromCircle(
      center: Offset.zero,
      radius: kWheelRadius,
    );
    const int n = _Places.count;
    const double each = 2 * math.pi / n;
    final double turned = _Places.turn(time.value);
    for (int i = 0; i < n; i++) {
      final double shown = (drawn * n - i).clamp(0, 1);
      if (shown <= 0) continue;
      paintWheelArc(
        canvas,
        circle,
        _Places.angle(i.toDouble(), turned) - kWheelGap / 2,
        -(each - kWheelGap) * Curves.easeOut.transform(shown),
        kMixSubjects[i].color,
        shown * k,
      );
    }
    final double five = time.value * 1200 / 40 * 2 * math.pi;
    canvas.drawCircle(
      Offset.zero,
      73,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = Color.fromRGBO(255, 255, 255, 0.14 * inner * k),
    );
    for (int i = 0; i < 5; i++) {
      final double a = -math.pi / 2 + five + i * 2 * math.pi / 5;
      final Color c = kMixSubjects[_five[i]].color;
      canvas
        ..save()
        ..translate(73 * math.cos(a), 73 * math.sin(a))
        ..rotate(a + math.pi / 2);
      final RRect card = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 10, height: 15),
        const Radius.circular(2.6),
      );
      canvas
        ..drawRRect(
          card,
          Paint()
            ..color = c.withValues(alpha: 0.8 * inner * k)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
        )
        ..drawRRect(card, Paint()..color = c.withValues(alpha: inner * k))
        ..restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.middle != middle || old.z != z || old.open != open;
}

/// The twenty cards on their way: off the ring and onto the wall, where they
/// turn over to real ones; and off the wall into the ribbon.
class _CardsFlow extends FlowDelegate {
  _CardsFlow({
    required this.lay,
    required this.at,
    required this.time,
    required this.flowing,
    required this.places,
    required this.listed,
    required this.faces,
  }) : super(repaint: Listenable.merge([lay, at, time]));

  final Animation<double> lay;
  final Animation<double> at;
  final Animation<double> time;
  final _Flowing flowing;
  final _Places places;

  /// Whether the page after this one is the subjects', which the ribbon is
  /// for; before any other the wall only gives way.
  final bool listed;

  /// Whether each has a card to turn over to.
  final List<bool> faces;

  static const double _w = _Places.cardWidth;
  static const double _h = _Places.cardHeight;
  static const Cubic _over = Cubic(0.5, 0.05, 0.3, 1);

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      BoxConstraints.tight(const Size(_w, _h));

  @override
  void paintChildren(FlowPaintingContext context) {
    final double laid = lay.value, p = at.value;
    if (laid <= 0 || p >= 0.5) return;
    final int n = faces.length;
    final double wall = listed ? _wallOf(p) : 1;
    final double turned = _Places.turn(time.value);
    final List<(double, int)> order = [
      for (int i = 0; i < n; i++) ((i / n + flowing.ribbon) % 1.0, i),
    ]..sort((x, y) => x.$1.compareTo(y.$1));

    for (final (double u, int i) in order) {
      final Offset there = places.onWall(i, flowing.wall);
      final double late = _Places.late(i) * 0.14;
      Offset to = there;
      double lean = _Places.slant, scale = places.wide, over = 1;
      if (wall < 1) {
        final double go = Curves.easeInOutCubic.transform(
          ((wall - u * 0.16) / 0.64).clamp(0, 1),
        );
        final (Offset o, double tilt, double small) = places.along(u);
        // A little rise on the way, so they come off the wall and onto it.
        to = Offset.lerp(
          o,
          there,
          go,
        )!.translate(0, -34 * math.sin(go * math.pi));
        lean = _lerp(tilt, lean, go);
        scale = _lerp(small, scale, go);
        over = _over.transform(((wall - 0.62 - late) / 0.24).clamp(0, 1));
      }
      double shown = listed ? 1 : (1 - p * 2.2).clamp(0, 1);
      if (laid < 1) {
        final (Offset o, double tip, double small) = places.onRing(i, turned);
        final double out = Curves.easeInOutCubic.transform(
          ((laid - i / n * 0.14) / 0.62).clamp(0, 1),
        );
        // Out of the ring on a curve, as it was turning.
        final Offset way = Offset.lerp(o, to, out)! - places.middle;
        final double bend = 0.55 * math.sin(out * math.pi);
        to =
            places.middle +
            Offset.fromDirection(way.direction - bend, way.distance);
        lean = _lerp(tip, lean, out);
        scale = _lerp(small, scale, out);
        over = math.min(
          over,
          _over.transform(((laid - 0.64 - late) / 0.22).clamp(0, 1)),
        );
        shown *= (laid * 7).clamp(0, 1);
      }
      final bool face = faces[i] && over >= 0.5;
      final Matrix4 m = Matrix4.translationValues(to.dx, to.dy, 0)
        ..rotateZ(lean);
      if (over > 0 && over < 1 && faces[i]) {
        m
          ..multiply(Matrix4.identity()..setEntry(3, 2, 1 / 600))
          ..rotateY((face ? over - 1 : over) * math.pi);
      }
      m
        ..scaleByDouble(scale, scale, 1, 1)
        ..translateByDouble(-_w / 2, -_h / 2, 0, 1);
      context.paintChild(face ? n + i : i, transform: m, opacity: shown);
    }
  }

  @override
  bool shouldRepaint(_CardsFlow old) =>
      old.places.size != places.size ||
      old.places.middle != places.middle ||
      old.places.band != places.band ||
      old.at != at;
}

/// The dark over the wall: one place of light wandering in it, and black
/// under the words.
class _DuskPainter extends CustomPainter {
  const _DuskPainter({required this.t, required this.k, required this.shade});

  /// Once round, 0 to 1.
  final double t;

  /// How much of it there is.
  final double k;

  /// How much of the height, from the foot, it takes.
  final double shade;

  static const List<Offset> _stops = [
    Offset(0.50, 0.26),
    Offset(0.80, 0.14),
    Offset(0.56, 0.38),
    Offset(0.20, 0.20),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (k <= 0) return;
    final double at = t * 4;
    final int i = at.floor() % 4;
    final Offset o = Offset.lerp(
      _stops[i],
      _stops[(i + 1) % 4],
      Curves.easeInOut.transform(at - at.floor()),
    )!;
    final Offset c = Offset(size.width * o.dx, size.height * o.dy);
    final double rx = 270 * math.max(1, size.width / 430);
    final double ry = rx * 290 / 250;
    Color black(double a) => Color.fromRGBO(0, 0, 0, a * k);
    canvas
      ..drawRect(
        Offset.zero & size,
        Paint()
          ..shader = ui.Gradient.radial(
            c,
            rx,
            [black(0), black(0.03), black(0.17)],
            const [0.1, 0.55, 1],
            TileMode.clamp,
            (Matrix4.identity()
                  ..translateByDouble(c.dx, c.dy, 0, 1)
                  ..scaleByDouble(1, ry / rx, 1, 1)
                  ..translateByDouble(-c.dx, -c.dy, 0, 1))
                .storage,
          ),
      )
      ..drawRect(
        Rect.fromLTRB(0, size.height * (1 - shade), size.width, size.height),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, size.height * (1 - shade)),
            Offset(0, size.height),
            [black(0), black(0.74), black(1), black(1)],
            const [0, 0.24, 0.43, 1],
          ),
      );
  }

  @override
  bool shouldRepaint(_DuskPainter old) =>
      old.t != t || old.k != k || old.shade != shade;
}
