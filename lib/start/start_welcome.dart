/// The welcome, in three pictures that are one: the twenty subjects as a ring
/// round the A, strung out into a ribbon, laid down as a wall of real cards.
/// The same twenty all the way, in the order of the rainbow: on the wall every
/// column keeps a quarter of it, so it reads from yellow to red however the
/// columns drift.
///
/// A swipe goes either way; left alone, it goes on by itself.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../data/pill_bank.dart';
import '../data/topics.dart' show inkOn;
import '../l10n/l10n.dart';
import '../screens/intro_screen.dart' show TermsLine;
import '../screens/mix_screen.dart' show MixSubject, kMixSubjects;
import '../state/app_state.dart';
import '../widgets/launch_intro.dart'
    show LaunchIntro, kLaunchSquare, kWheelGap, kWheelRadius, paintWheelArc;
import '../widgets/subject_icon.dart';
import 'start_look.dart';
import 'start_pass.dart' show StartMark;
import 'start_remote.dart';
import 'start_tastes.dart' show StartCardFace;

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
  /// The opening: the A the phone's launch screen drew, held, then set down
  /// in the middle of the ring while the ring draws itself round. Once a run.
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2100),
  );

  /// Which picture is up: 0 the ring, 1 the ribbon, 2 the wall, and every
  /// moment between one and the next.
  late final AnimationController at = AnimationController(
    vsync: this,
    upperBound: 2,
  );

  /// The time everything that flows goes by.
  late final AnimationController _time = AnimationController(
    vsync: this,
    duration: const Duration(minutes: 20),
  )..addListener(_flow);
  final _Flowing _flowing = _Flowing();

  Timer? _on;
  bool _set = false;
  bool _touched = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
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
    final bool still = MediaQuery.disableAnimationsOf(context);
    if (still || LaunchIntro.played) {
      _open.value = 1;
      at.value = 2;
    } else {
      LaunchIntro.played = true;
      _open.forward().whenComplete(_wait);
    }
    if (!still) _time.repeat();
  }

  @override
  void dispose() {
    _on?.cancel();
    _open.dispose();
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

  /// The ribbon and the wall each move only while they are what is looked at:
  /// a card on its way from one to the other then flies to a place that
  /// stays where it is.
  void _flow() {
    final double b = (at.value - 1).clamp(0, 1);
    _flowing.step(
      _time.value * 1200,
      1 - (b * 5).clamp(0.0, 1.0),
      ((b - 0.72) / 0.28).clamp(0, 1),
    );
  }

  /// On to the next picture once this one has been looked at.
  void _wait() {
    _on?.cancel();
    final int ms = kStartOpenMs.value;
    if (!mounted || _touched || ms <= 0 || at.value >= 2) return;
    _on = Timer(Duration(milliseconds: ms), () {
      if (mounted && !widget.leaving) _go(at.value.floor() + 1);
    });
  }

  void _go(int to) {
    final double end = to.clamp(0, 2).toDouble();
    final double way = (end - at.value).abs();
    at
        .animateTo(
          end,
          duration: Duration(milliseconds: math.max(380, (way * 1900).round())),
        )
        .whenComplete(_wait);
  }

  void _drag(DragUpdateDetails d) {
    _touched = true;
    _on?.cancel();
    final double w = MediaQuery.sizeOf(context).width;
    at.value = (at.value - (d.primaryDelta ?? 0) / (w * 0.9)).clamp(0, 2);
  }

  void _let(DragEndDetails d) {
    final double v = d.primaryVelocity ?? 0;
    _go(
      v < -260
          ? at.value.floor() + 1
          : v > 260
          ? at.value.ceil() - 1
          : at.value.round(),
    );
  }

  double _span(double from, double to, [Curve curve = Curves.linear]) =>
      curve.transform(((_open.value * 2100 - from) / (to - from)).clamp(0, 1));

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
                  at: at,
                  time: _time,
                  flowing: _flowing,
                  faces: _faces,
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
                      pages: [
                        (l.introFiveTitle, 1, l.introFiveLine, 2),
                        (l.introTopicsTitle, 1, l.startOpenTwentyLine, 2),
                        (l.startOpenTitle, 2, l.startOpenLine, 1),
                      ],
                    ),
                  ),
                  SizedBox(height: geo.pick(18, small: 12)),
                  up(1, _Dots(at: at, onPick: _pick)),
                  SizedBox(height: geo.pick(18, small: 12)),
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

  void _pick(int i) {
    _touched = true;
    _on?.cancel();
    _go(i);
  }
}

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

/// A picture's title and the line under it, each fading into the next.
class _Words extends StatelessWidget {
  const _Words({required this.at, required this.pages});

  final Animation<double> at;

  /// The title, its lines, the line under it, its lines.
  final List<(String, int, String, int)> pages;

  @override
  Widget build(BuildContext context) {
    final StartGeo geo = StartGeo.of(context);
    return AnimatedBuilder(
      animation: at,
      builder: (context, _) => Stack(
        alignment: Alignment.topCenter,
        children: [
          for (final (int i, (String, int, String, int) p) in pages.indexed)
            Opacity(
              opacity: (1 - (at.value - i).abs() * 2.3).clamp(0, 1),
              child: Transform.translate(
                offset: Offset((i - at.value) * 54, 0),
                child: ExcludeSemantics(
                  excluding: at.value.round() != i,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      StartTitle(
                        p.$1,
                        size: geo.pick(36, small: 31),
                        lines: p.$2,
                      ),
                      SizedBox(height: geo.pick(11, small: 8)),
                      StartSub(
                        p.$3,
                        size: geo.pick(17, small: 16),
                        lines: p.$4,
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
  const _Dots({required this.at, required this.onPick});

  final Animation<double> at;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: 7,
      child: AnimatedBuilder(
        animation: at,
        builder: (context, _) => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < 3; i++)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onPick(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Builder(
                    builder: (context) {
                      final double k = (1 - (at.value - i).abs()).clamp(0, 1);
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
    ),
  );
}

double _lerp(double a, double b, double t) => a + (b - a) * t;

/// The ring, the ribbon and the wall, drawn from one place to the other.
class _Picture extends StatelessWidget {
  const _Picture({
    required this.room,
    required this.open,
    required this.at,
    required this.time,
    required this.flowing,
    required this.faces,
  });

  /// How much of the screen's height is above the words.
  final double room;
  final Animation<double> open;
  final Animation<double> at;
  final Animation<double> time;
  final _Flowing flowing;
  final List<String?> faces;

  static const double cardWidth = 101;
  static const double cardHeight = cardWidth / StartCardFace.ratio;

  @override
  Widget build(BuildContext context) {
    final StartGeo geo = StartGeo.of(context);
    final Size size = geo.size;
    final double head = geo.inset.top;
    final double mark = geo.pick(58, small: 48);
    final Offset rests = Offset(size.width / 2, room - mark / 2);
    final double tall = room - mark - 18 - head;
    final Offset middle = Offset(size.width / 2, head + tall / 2 + 4);
    // The ring as large as its room lets it be, its glow clear of the edges.
    final double z = math.min(
      1.28 * math.max(1, size.width / 430),
      math.min(tall / 2 - 12, size.width / 2 - 34) / (kWheelRadius + 4),
    );
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _RingPainter(
                open: open,
                at: at,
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
                at: at,
                time: time,
                flowing: flowing,
                size: size,
                middle: middle,
                ring: kWheelRadius * z,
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
              animation: Listenable.merge([at, time]),
              builder: (context, _) => CustomPaint(
                painter: _DuskPainter(
                  t: (time.value * 1200 / 15) % 1,
                  k: Curves.easeInOut.transform(
                    ((at.value - 1.02) / 0.34).clamp(0, 1),
                  ),
                  shade: kStartShade.value / 100,
                ),
              ),
            ),
          ),
        ),
        AnimatedBuilder(
          animation: Listenable.merge([open, at]),
          builder: (context, _) => _mark(size, middle, rests, mark, 78 * z),
        ),
      ],
    );
  }

  /// The A: in the air from the middle of the phone, in the middle of the
  /// ring, and over the words once the ring has let go.
  Widget _mark(
    Size size,
    Offset middle,
    Offset rests,
    double small,
    double large,
  ) {
    final double ms = open.value * 2100;
    double span(double from, double to, [Curve curve = Curves.linear]) =>
        curve.transform(((ms - from) / (to - from)).clamp(0, 1));
    final double k = Curves.easeInOutCubic.transform(at.value.clamp(0, 1));
    final Offset down = Offset.lerp(middle, rests, k)!;
    final double side = _lerp(large, small, k);
    final double set = span(1140, 1420);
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

/// A card's other side: its subject's colour, flat as the cards are, and the
/// subject's sign.
class _Back extends StatelessWidget {
  const _Back({required this.subject});

  final MixSubject subject;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: subject.color,
      borderRadius: BorderRadius.circular(17),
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
        size: 44,
        ink: inkOn(subject.color),
        stroke: 1.8,
      ),
    ),
  );
}

/// The twenty arcs of the wheel, drawing themselves round, and a day's five
/// going round inside them; they let go as the cards leave.
class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.open,
    required this.at,
    required this.time,
    required this.middle,
    required this.z,
  }) : super(repaint: Listenable.merge([open, at, time]));

  final Animation<double> open;
  final Animation<double> at;
  final Animation<double> time;
  final Offset middle;
  final double z;

  /// Five subjects far apart on the wheel.
  static const List<int> _five = [7, 2, 13, 18, 10];

  /// How far the wheel has turned, in radians.
  static double turn(double time) => time * 1200 / 90 * 2 * math.pi;

  @override
  void paint(Canvas canvas, Size size) {
    final double gone = (at.value / 0.34).clamp(0, 1);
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
    const int n = 20;
    const double each = 2 * math.pi / n;
    final double round = turn(time.value);
    for (int i = 0; i < n; i++) {
      final double shown = (drawn * n - i).clamp(0, 1);
      if (shown <= 0) continue;
      paintWheelArc(
        canvas,
        circle,
        -math.pi / 2 + round + i * each + kWheelGap / 2,
        (each - kWheelGap) * Curves.easeOut.transform(shown),
        kMixSubjects[i].color,
        shown * k,
      );
    }
    final double five = -time.value * 1200 / 40 * 2 * math.pi;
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

/// The twenty cards wherever they are: small on the ring, along the ribbon,
/// in their place on the wall, and turning over there.
class _CardsFlow extends FlowDelegate {
  _CardsFlow({
    required this.at,
    required this.time,
    required this.flowing,
    required this.size,
    required this.middle,
    required this.ring,
    required this.faces,
  }) : super(repaint: Listenable.merge([at, time]));

  final Animation<double> at;
  final Animation<double> time;
  final _Flowing flowing;
  final Size size;
  final Offset middle;
  final double ring;

  /// Whether each has a card to turn over to.
  final List<bool> faces;

  static const double _w = _Picture.cardWidth;
  static const double _h = _Picture.cardHeight;
  static const double _gap = 9;
  static const double _slant = -8 * math.pi / 180;

  /// Where each of a column's five stands in it: neighbours in the column are
  /// neighbours in the rainbow, and so are its last and its first.
  static const List<int> _row = [0, 4, 1, 3, 2];

  /// The rainbow as the wall comes up is one line that runs down the first
  /// column, up the second, down the third and up the last: whatever a card
  /// stands beside is near it on the wheel.
  static const List<bool> _down = [true, false, true, false];

  /// How far off the row each column is as the wall comes up, and how fast it
  /// goes, up or down.
  static const List<double> _off = [-30, 26, -52, 8];
  static const List<double> _speed = [-11.5, 9.8, -10.6, 9.2];

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      BoxConstraints.tight(const Size(_w, _h));

  @override
  void paintChildren(FlowPaintingContext context) {
    final double p = at.value;
    if (p <= 0) return;
    final int n = faces.length;
    final double a = p.clamp(0, 1), b = (p - 1).clamp(0, 1);
    final double out = Curves.easeInOutCubic.transform(a);
    final double w = size.width;
    final double wide = math.max(1, w / 430);
    final double wave = math.min(64 * wide, ring * 0.62);
    final double small = 0.56 * math.min(1.15, w / 390) * wide;
    final double turned = _RingPainter.turn(time.value);

    final List<(double, int)> order = [
      for (int i = 0; i < n; i++) ((i / n + flowing.ribbon) % 1.0, i),
    ]..sort((x, y) => x.$1.compareTo(y.$1));

    for (final (double u, int i) in order) {
      // On the ring.
      final double angle = -math.pi / 2 + turned + (i + 0.5) / n * 2 * math.pi;
      final Offset on = middle + Offset.fromDirection(angle, ring);
      // Along the ribbon: it twists, its near half larger.
      final double phase = u * math.pi * 4;
      final double near = (math.cos(phase * 0.8) + 1) / 2;
      final Offset along = Offset(
        -0.5 * w + u * 2 * w,
        middle.dy + 6 + math.sin(phase) * wave,
      );
      Offset to = Offset.lerp(on, along, out)!;
      double lean = _lerp(angle + math.pi / 2, math.cos(phase) * 0.3, out);
      double scale = small * _lerp(0.26, 0.78 + 0.38 * near, out);
      double flip = 0;
      if (b > 0) {
        final int column = i ~/ 5, row = _row[i % 5];
        final double go = Curves.easeInOutCubic.transform(
          ((b - u * 0.16) / 0.64).clamp(0, 1),
        );
        final Offset there = _place(column, row, wide);
        to = Offset.lerp(to, there, go)!;
        // A little rise on the way, so they come down onto the wall.
        to = to.translate(0, -34 * math.sin(go * math.pi));
        lean = _lerp(lean, _slant, go);
        scale = _lerp(scale, wide, go);
        final double late = ((column * 5 + row * 3) % 9) / 8 * 0.14;
        flip = const Cubic(
          0.5,
          0.05,
          0.3,
          1,
        ).transform(((b - 0.62 - late) / 0.24).clamp(0, 1));
      }
      final bool face = faces[i] && flip >= 0.5;
      final Matrix4 m = Matrix4.translationValues(to.dx, to.dy, 0)
        ..rotateZ(lean);
      if (flip > 0 && flip < 1 && faces[i]) {
        m
          ..multiply(Matrix4.identity()..setEntry(3, 2, 1 / 600))
          ..rotateY((face ? flip - 1 : flip) * math.pi);
      }
      m
        ..scaleByDouble(scale, scale, 1, 1)
        ..translateByDouble(-_w / 2, -_h / 2, 0, 1);
      context.paintChild(
        face ? n + i : i,
        transform: m,
        opacity: (a * 3.2).clamp(0, 1),
      );
    }
  }

  /// The middle of a place on the wall, now.
  Offset _place(int column, int row, double wide) {
    const double pitch = _h + _gap;
    const double round = pitch * 5;
    const double top = -pitch * 2.3;
    final double y =
        (((_down[column] ? row - 1 : 1 - row) * pitch +
                _off[column] +
                _speed[column] * flowing.wall -
                top) %
            round) +
        top;
    final double x = (column - 1.5) * (_w + _gap);
    final double cos = math.cos(_slant), sin = math.sin(_slant);
    return Offset(
      size.width / 2 + (x * cos - y * sin) * wide,
      size.height * 0.3 + (x * sin + y * cos) * wide,
    );
  }

  @override
  bool shouldRepaint(_CardsFlow old) =>
      old.size != size ||
      old.middle != middle ||
      old.ring != ring ||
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
