/// The door of the app: the welcome, a wall of real cards turning their
/// faces to whoever comes in, and the page a reader with an account comes
/// back through.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../data/pill_bank.dart';
import '../data/topics.dart' show inkOn;
import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../screens/intro_screen.dart' show TermsLine;
import '../state/app_state.dart';
import '../sync/account.dart';
import '../widgets/launch_intro.dart' show LaunchIntro, kLaunchSquare;
import '../widgets/subject_icon.dart';
import 'start_icons.dart';
import 'start_hues.dart';
import 'start_look.dart';
import 'start_pass.dart';
import 'start_remote.dart';
import 'start_tastes.dart';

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
  State<StartWelcome> createState() => _StartWelcomeState();
}

class _StartWelcomeState extends State<StartWelcome>
    with TickerProviderStateMixin {
  /// The opening: the A the phone's launch screen drew, held, then set down
  /// on its square while the cards come up behind it. Once a run.
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2100),
  );

  /// The cards turning over, one after another.
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  /// The wall's own slow way up and down, and the light moving over it.
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(minutes: 20),
  );

  final GlobalKey _mark = GlobalKey();
  final GlobalKey _whole = GlobalKey();
  Offset? _lands;
  bool _set = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_set) return;
    _set = true;
    final bool still = MediaQuery.disableAnimationsOf(context);
    if (still || LaunchIntro.played) {
      _open.value = 1;
      if (still) {
        _turn.value = 1;
      } else {
        _turn.forward();
      }
    } else {
      LaunchIntro.played = true;
      _open.forward();
      Future<void>.delayed(const Duration(milliseconds: 700), () {
        if (mounted) _turn.forward();
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _find());
    }
    if (!still) _drift.repeat();
  }

  void _find() {
    if (!mounted) return;
    final RenderObject? a = _mark.currentContext?.findRenderObject();
    final RenderObject? b = _whole.currentContext?.findRenderObject();
    if (a is RenderBox && b is RenderBox && a.hasSize && b.hasSize) {
      setState(
        () => _lands = a.localToGlobal(a.size.center(Offset.zero), ancestor: b),
      );
    }
  }

  @override
  void dispose() {
    _open.dispose();
    _turn.dispose();
    _drift.dispose();
    super.dispose();
  }

  double _span(double from, double to, [Curve curve = Curves.linear]) =>
      curve.transform(((_open.value * 2100 - from) / (to - from)).clamp(0, 1));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    // The words of the page, one after another once the A has landed.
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
    return Stack(
      key: _whole,
      fit: StackFit.expand,
      children: [
        AnimatedBuilder(
          animation: _open,
          child: _Wall(turn: _turn, drift: _drift),
          builder: (context, child) =>
              Opacity(opacity: _span(620, 1500, Curves.ease), child: child),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: geo.size.height * kStartShade.value / 100,
          child: const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x00000000),
                    Color(0xBD000000),
                    Colors.black,
                    Colors.black,
                  ],
                  stops: [0, 0.24, 0.43, 1],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: geo.side,
          right: geo.side,
          bottom: geo.foot,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: AnimatedBuilder(
                  animation: _open,
                  child: DecoratedBox(
                    key: _mark,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33FFFFFF),
                          blurRadius: 46,
                          offset: Offset(0, 16),
                          spreadRadius: -10,
                        ),
                      ],
                    ),
                    child: const StartMark(size: 58, radius: 15),
                  ),
                  builder: (context, child) =>
                      Opacity(opacity: _span(1140, 1420), child: child),
                ),
              ),
              const SizedBox(height: 18),
              up(
                0,
                StartTitle(
                  l.startOpenTitle,
                  size: geo.pick(36, small: 32),
                  lines: 2,
                ),
              ),
              const SizedBox(height: 11),
              up(1, StartSub(l.startOpenLine, size: geo.pick(17, small: 16))),
              SizedBox(height: geo.pick(26, small: 20)),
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
              up(
                4,
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.5,
                  child: const TermsLine(),
                ),
              ),
            ],
          ),
        ),
        // The A in the air, from the middle of the phone to its square.
        AnimatedBuilder(
          animation: _open,
          builder: (context, _) {
            if (_open.value * 2100 >= 1440) return const SizedBox.shrink();
            final double k = _span(360, 1240, const Cubic(0.5, 0, 0.1, 1));
            final Offset middle = geo.size.center(Offset.zero);
            final Offset at = Offset.lerp(middle, _lands ?? middle, k)!;
            final double s = ui.lerpDouble(
              1,
              _lands == null ? 1 : 58 / kLaunchSquare,
              k,
            )!;
            return Positioned(
              left: at.dx - kLaunchSquare / 2,
              top: at.dy - kLaunchSquare / 2,
              child: IgnorePointer(
                child: Opacity(
                  opacity: 1 - _span(1240, 1440),
                  child: Transform.scale(
                    scale: s,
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
            );
          },
        ),
      ],
    );
  }
}

/// The wall: four columns of cards on a slant, each drifting its own way,
/// each card turning from its subject's colour to its face, and a light that
/// wanders over them.
class _Wall extends StatelessWidget {
  const _Wall({required this.turn, required this.drift});

  final Animation<double> turn;
  final Animation<double> drift;

  static const double _w = 142, _h = 235, _gap = 12;
  static const List<double> _seconds = [74, 88, 80, 94];

  @override
  Widget build(BuildContext context) {
    final List<String> ids = [
      for (final String id in kStartWall.value)
        if (PillBank.byId(id) != null || StartCardFace.bundled.contains(id)) id,
    ];
    if (ids.length < 4) return const SizedBox.shrink();
    final int each = math.max(3, (ids.length / 4).ceil());
    final Size size = MediaQuery.sizeOf(context);
    // A tablet's wall is the same one, seen from nearer.
    final double scale = math.max(1, size.width / 430);
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRect(
              child: OverflowBox(
                alignment: Alignment.topCenter,
                maxWidth: 640 * scale,
                maxHeight: double.infinity,
                minHeight: 0,
                child: Transform.translate(
                  offset: const Offset(0, -90),
                  child: Transform.rotate(
                    angle: -8 * math.pi / 180,
                    child: Transform.scale(
                      scale: scale,
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                        height: 760,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (int c = 0; c < 4; c++) ...[
                              if (c > 0) const SizedBox(width: _gap),
                              _column(c, [
                                for (int i = 0; i < each; i++)
                                  ids[(c * each + i) % ids.length],
                              ]),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            AnimatedBuilder(
              animation: drift,
              builder: (context, _) => CustomPaint(
                painter: _LampPainter((drift.value * 1200 / 15) % 1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _column(int c, List<String> ids) {
    final double round = ids.length * (_h + _gap);
    final Widget cards = RepaintBoundary(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int j = 0; j < ids.length * 3; j++)
            Padding(
              padding: const EdgeInsets.only(bottom: _gap),
              child: _WallCard(
                id: ids[j % ids.length],
                turn: turn,
                after: 0.5 + ((c * 5 + j * 3) % 9) * 0.15,
              ),
            ),
        ],
      ),
    );
    return SizedBox(
      width: _w,
      height: 760,
      child: OverflowBox(
        alignment: Alignment.topCenter,
        maxHeight: double.infinity,
        child: AnimatedBuilder(
          animation: drift,
          child: cards,
          builder: (context, child) {
            final double k = (drift.value * 1200 / _seconds[c]) % 1;
            return Transform.translate(
              offset: Offset(0, -round * (c.isOdd ? 1 - k : k)),
              child: child,
            );
          },
        ),
      ),
    );
  }
}

class _WallCard extends StatelessWidget {
  const _WallCard({required this.id, required this.turn, required this.after});

  final String id;
  final Animation<double> turn;

  /// When it turns, in seconds.
  final double after;

  @override
  Widget build(BuildContext context) {
    final Pill? pill = PillBank.byId(id);
    final String key = id.split('-').first;
    final MapEntry<String, Color> colour = StartCardFace.colourOf(pill, key);
    final Widget face = ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: StartCardFace(id: id, pill: pill),
    );
    final Widget back = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(colour.value, Colors.white, 0.12)!,
            Color.lerp(colour.value, Colors.black, 0.18)!,
          ],
        ),
      ),
      child: Center(
        child: SubjectIcon(
          subject: colour.key,
          size: 46,
          ink: inkOn(colour.value),
          stroke: 1.7,
        ),
      ),
    );
    return SizedBox(
      width: _Wall._w,
      height: _Wall._h,
      child: AnimatedBuilder(
        animation: turn,
        child: face,
        builder: (context, child) {
          final double s = turn.value * 2.6 - after;
          if (s >= 0.86 || turn.isCompleted) return child!;
          final double k = const Cubic(
            0.5,
            0.05,
            0.3,
            1,
          ).transform((s / 0.86).clamp(0, 1));
          final bool shown = k >= 0.5;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 1 / 600)
              ..rotateY((shown ? k - 1 : k) * math.pi),
            child: shown ? child : back,
          );
        },
      ),
    );
  }
}

/// The dark over the wall, with one place of light wandering in it.
class _LampPainter extends CustomPainter {
  const _LampPainter(this.t);

  /// Once round, 0 to 1.
  final double t;

  static const List<Offset> _stops = [
    Offset(0.50, 0.26),
    Offset(0.80, 0.14),
    Offset(0.56, 0.40),
    Offset(0.20, 0.20),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final double at = t * 4;
    final int i = at.floor() % 4;
    final Offset o = Offset.lerp(
      _stops[i],
      _stops[(i + 1) % 4],
      Curves.easeInOut.transform(at - at.floor()),
    )!;
    final Offset c = Offset(size.width * o.dx, size.height * o.dy);
    final double rx = 250 * math.max(1, size.width / 430);
    final double ry = rx * 290 / 250;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          c,
          rx,
          const [Color(0x00000000), Color(0x57000000), Color(0xC2000000)],
          const [0.08, 0.52, 1],
          TileMode.clamp,
          (Matrix4.identity()
                ..translateByDouble(c.dx, c.dy, 0, 1)
                ..scaleByDouble(1, ry / rx, 1, 1)
                ..translateByDouble(-c.dx, -c.dy, 0, 1))
              .storage,
        ),
    );
  }

  @override
  bool shouldRepaint(_LampPainter old) => old.t != t;
}

/// The way back in, for a reader who has an account: no question asked, and
/// everything as it was left.
class StartBack extends StatelessWidget {
  const StartBack({
    super.key,
    required this.app,
    required this.account,
    required this.onBack,
    required this.onIn,
  });

  final AppState app;
  final Account account;
  final VoidCallback onBack;
  final VoidCallback onIn;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final double buttons = geo.button * 2 + 10;
    return Stack(
      fit: StackFit.expand,
      children: [
        StartPageFrame(
          title: StartTitle(l.startBackTitle),
          sub: StartSub(l.startBackLine),
          needs: 300,
          bottom: geo.foot + buttons,
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: geo.pick(26, middle: 20, small: 16),
            ),
            child: Rise(
              2,
              child: StartPass(
                greeting: l.comebackTitle,
                hues: startThree(const []),
                foot: [
                  (l.startBackStreak, l.startBackStreakSafe),
                  (l.startBackBooks, l.startBackBooksHere),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: geo.side,
          right: geo.side,
          bottom: geo.foot,
          child: Rise(
            3,
            child: StartSignIn(
              app: app,
              account: account,
              from: 'intro',
              onIn: onIn,
            ),
          ),
        ),
        PositionedDirectional(
          start: geo.side - 14,
          top: geo.inset.top + 21,
          child: Semantics(
            button: true,
            label: MaterialLocalizations.of(context).backButtonTooltip,
            child: GestureDetector(
              key: const ValueKey('start-back'),
              behavior: HitTestBehavior.opaque,
              onTap: onBack,
              child: const SizedBox.square(
                dimension: 44,
                child: Center(
                  child: StartSign(
                    'chevron-left',
                    size: 24,
                    ink: kStartInk,
                    weight: 2,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
