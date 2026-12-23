import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../remote/knobs.dart';
import '../theme.dart';
import '../widgets/launch_intro.dart'
    show LaunchFrame, kWheelGap, kWheelRadius, paintWheelArc;
import '../widgets/ui.dart' show ScreenView;
import 'mix_screen.dart' show kMixSubjects;
import '../books/player_room.dart' show PlayerAway;

/// The screen after the store's purchase sheet closes: the app's own opening
/// (lib/widgets/launch_intro.dart), played again for the reader who has just
/// come in.
///
/// While the store confirms, the A stands in a wheel of the twenty subjects'
/// cards, dark, one light running round them. On yes the cards go free in
/// a ribbon round it, fly into the rippling plus of Astute+, and open again
/// round the A in a wave (_Hero).
///
/// Everything runs off a single clock [kSuccessPace] times the wall's. Only
/// what loops for ever once the take is over keeps the wall's pace.
class PurchaseSuccessScreen extends StatefulWidget {
  /// The title: "Purchase complete." or, for a free trial, that the trial
  /// has started — never a purchase that did not happen.
  final String title;

  /// The line under it: today's five ready, or tomorrow's all the reader's
  /// when today's are already read.
  final String welcome;

  /// "Astute+ Yearly" or "Astute+ Monthly", already worded.
  final String planName;

  /// What the plan does next, in one line: free until when, or when it
  /// renews and for how much.
  final String planLine;

  /// The small line under the button.
  final String foot;

  /// Where "Receipt" goes; with none — a week a friend's invitation gave,
  /// where nothing was bought — there is no "Receipt" at all.
  final VoidCallback? onReceipt;

  /// The name the screen is measured under: a purchase's, or a week's from
  /// a friend's invitation (lib/widgets/invite_sheet.dart).
  final String screenName;

  /// The store's answer, when it is still on its way: null while it is,
  /// true once the purchase is confirmed, false when it did not go through.
  ///
  /// The store's sheet has gone, the reader has paid, and the confirmation
  /// takes a few seconds more (the store's servers and RevenueCat's). The
  /// screen opens on that wait rather than leave the reader on the paywall
  /// with "One moment" and a cross to leave by: the ring turns, open, and one
  /// line says the payment is being confirmed. Nothing is celebrated yet —
  /// no check, no confetti, no title. The take starts from its first frame
  /// the moment the answer is yes, exactly as drawn, so the confetti lands
  /// on the real confirmation; an answer of no closes the screen with
  /// nothing said. A wait that runs past [_slowAfter] says so, and lets the
  /// reader go on: Astute+ turns on by itself when the answer comes.
  ///
  /// Without it the purchase is already confirmed and the take starts at
  /// once.
  final ValueListenable<bool?>? confirmed;

  const PurchaseSuccessScreen({
    super.key,
    required this.title,
    required this.welcome,
    required this.planName,
    required this.planLine,
    required this.foot,
    this.onReceipt,
    this.confirmed,
    this.screenName = 'purchase success',
  });

  /// The mark's two pictures, decoded ahead — the paywall asks for them as
  /// it opens — so the first frames are whole rather than waiting on a file.
  static Future<void> precache() async {
    for (final String name in const ['launch-a', 'launch-hull']) {
      AssetImage('assets/brand/$name.png').resolve(ImageConfiguration.empty);
    }
  }

  @override
  State<PurchaseSuccessScreen> createState() => _PurchaseSuccessScreenState();
}

/// How much faster than the wall's the take's clock runs: the take was
/// drawn at about 4.3 seconds, and lands at about three.
///
/// In hundredths, from the remote document (`success.pace`).
const RemoteNumber kSuccessPace = RemoteNumber(
  'success.pace',
  fallback: 140,
  min: 60,
  max: 300,
);
double get _pace => kSuccessPace.value / 100;

/// How many pieces of confetti fall (`success.confetti`).
const RemoteNumber kSuccessConfetti = RemoteNumber(
  'success.confetti',
  fallback: 220,
  min: 0,
  max: 400,
);

/// How long a wait for the store's confirmation may run, in the wall's
/// seconds, before the screen says it is taking long and lets the reader go.
const double _slowAfter = 20;

/// How long the wait's ring and line take to fade once the answer is in,
/// in the wall's seconds: the take's own ring draws itself meanwhile.
const double _waitFade = .5;

/// The take's second the words come at, while the plus still ripples.
const double _closes = 3.05;

/// The second every card is in the plus: the pulse, and the hand's.
const double _plusAt = 2.95;

/// The second the confetti pops, as the circle closes.
const double _rainAt = 4.95;

// The design's curves.
const Curve _easeOut = Cubic(0, 0, .58, 1);
const Curve _up = Cubic(.2, .8, .2, 1);
const Curve _wave = Cubic(.2, .7, .3, 1);
const Curve _bump = Cubic(.3, 0, .3, 1);

double _c01(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);

/// How far a CSS animation with `both` fill has got at time [t].
double _prog(double t, double delay, double dur) => _c01((t - delay) / dur);

/// A value through keyframes `[offset, value]`, each segment eased by
/// [curve] as CSS does.
double _keys(double p, List<List<double>> k, [Curve curve = Curves.linear]) {
  if (p <= k.first[0]) return k.first[1];
  for (int i = 0; i < k.length - 1; i++) {
    final a = k[i], b = k[i + 1];
    if (p <= b[0]) {
      final double span = b[0] - a[0];
      final double u = span <= 0 ? 1 : curve.transform(_c01((p - a[0]) / span));
      return a[1] + (b[1] - a[1]) * u;
    }
  }
  return k.last[1];
}

class _PurchaseSuccessScreenState extends State<PurchaseSuccessScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;

  /// The take's clock, in the design's seconds: still at 0 while the store's
  /// answer is awaited, running from the moment it is yes.
  final ValueNotifier<double> _t = ValueNotifier<double>(0);

  /// The wall's seconds since the screen opened: what the wait turns by.
  final ValueNotifier<double> _w = ValueNotifier<double>(0);

  /// The wall's second the purchase was confirmed at; null while waiting.
  double? _from;
  late final List<_Piece> _confetti = _Piece.pops(
    kSuccessConfetti.value.round(),
  );

  /// Whether the wheel's closing has been felt under the hand.
  bool _felt = false;
  bool _pressed = false;

  bool get _waiting => _from == null;

  @override
  void initState() {
    super.initState();
    final ValueListenable<bool?>? confirmed = widget.confirmed;
    if (confirmed == null || confirmed.value == true) {
      _from = 0;
    } else {
      confirmed.addListener(_heard);
    }
    _ticker = createTicker((elapsed) {
      final double now = elapsed.inMicroseconds / 1e6;
      _w.value = now;
      final double? from = _from;
      if (from != null) {
        _t.value = (now - from) * _pace;
        if (!_felt && _t.value >= _plusAt) {
          _felt = true;
          if (_t.value < _plusAt + 1) HapticFeedback.mediumImpact();
        }
      }
    })..start();
    // The answer may have come between the paywall asking for the screen
    // and the screen being built.
    if (confirmed != null && confirmed.value == false) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _heard());
    }
  }

  @override
  void dispose() {
    widget.confirmed?.removeListener(_heard);
    _ticker.dispose();
    _t.dispose();
    _w.dispose();
    super.dispose();
  }

  /// The store has answered: the take starts from its first frame, or the
  /// screen closes on a purchase that did not go through.
  void _heard() {
    if (!mounted) return;
    final bool? answer = widget.confirmed?.value;
    if (answer == true && _waiting) {
      setState(() => _from = _w.value);
    } else if (answer == false && _waiting) {
      widget.confirmed?.removeListener(_heard);
      final ModalRoute<Object?>? route = ModalRoute.of(context);
      if (route == null || route.isCurrent) {
        Navigator.of(context).pop();
      } else {
        Navigator.of(context).removeRoute(route);
      }
    }
  }

  void _start() => Navigator.of(context).pop();

  // Nothing of a small player over its foot: a button to go on stands
  // there (BookPlayerRoom).
  @override
  Widget build(BuildContext context) =>
      PlayerAway(child: Builder(builder: _built));

  Widget _built(BuildContext context) =>
      ScreenView(name: widget.screenName, child: _page(context));

  Widget _page(BuildContext context) {
    final l = context.l10n;
    final bool still = MediaQuery.disableAnimationsOf(context);
    final EdgeInsets pad = MediaQuery.viewPaddingOf(context);
    // While the store's answer is awaited there is no way back: the reader
    // has paid, and leaving now would leave them without the answer.
    return PopScope(
      canPop: !_waiting,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: Colors.black,
          body: AnimatedBuilder(
            animation: Listenable.merge([_t, _w]),
            builder: (context, _) {
              final double raw = _t.value;
              final double now = _w.value;
              // With motion turned off the screen opens on its last frame —
              // once there is something to celebrate.
              final double t = still ? (_waiting ? 0 : 60) : raw;
              // The wait: whole while it lasts, fading as the take begins.
              final double? from = _from;
              final double wait = from == null
                  ? 1
                  : (still ? 0 : 1 - _c01((now - from) / _waitFade));
              // Past [_slowAfter] the wait says it is long, and the button to
              // go on comes up, as the take's own does.
              final double slow = _waiting ? _c01((now - _slowAfter) / .6) : 0;
              final double tButton = _waiting ? _closes + .75 + .7 * slow : t;
              return LayoutBuilder(
                builder: (context, box) {
                  // The hero is 340 on a 874-tall phone; a shorter one gives
                  // up some of it rather than scroll.
                  final double rest = _rest(context, box, pad);
                  final double hero = (box.maxHeight - rest).clamp(
                    150.0,
                    340.0,
                  );
                  // The space above the plan: whatever the hero and everything
                  // under it leave over. Nothing flexes, so if a measurement is
                  // off the screen scrolls a little instead of overflowing.
                  final double room = math.max(0, box.maxHeight - rest - hero);
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // One screen, no scrolling — unless a long language on a
                      // short phone needs more than it has, which scrolls
                      // rather than overflows.
                      SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          22,
                          math.max(pad.top, 20) + 6,
                          22,
                          math.max(pad.bottom, 12) + 8,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // What is left over stands a third above the
                            // mark, the rest under the words.
                            SizedBox(height: 10 + room * .34),
                            SizedBox(
                              height: hero,
                              child: Center(
                                child: FittedBox(
                                  clipBehavior: Clip.none,
                                  child: _Hero(
                                    confetti: _confetti,
                                    t: t,
                                    now: still ? 0 : now,
                                    wait: wait,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),
                            Stack(
                              alignment: Alignment.topCenter,
                              children: [
                                _rise(
                                  t,
                                  _closes + .05,
                                  .8,
                                  18,
                                  _up,
                                  Text(
                                    widget.title,
                                    textAlign: TextAlign.center,
                                    style: AppText.display(
                                      size: 40,
                                      height: 1.04,
                                      spacing: -1.5,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                if (wait > 0)
                                  Opacity(
                                    opacity: wait,
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 10),
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxWidth: 320,
                                        ),
                                        child: Text(
                                          slow > 0
                                              ? l.purchaseConfirmingSlow
                                              : l.purchaseConfirming,
                                          key: const ValueKey(
                                            'purchase-confirming',
                                          ),
                                          textAlign: TextAlign.center,
                                          style: AppText.body(
                                            size: 17,
                                            height: 1.45,
                                            color: Colors.white.withValues(
                                              alpha: .72,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _rise(
                              t,
                              _closes + .2,
                              .8,
                              18,
                              _up,
                              Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 320,
                                  ),
                                  child: Text(
                                    widget.welcome,
                                    textAlign: TextAlign.center,
                                    style: AppText.body(
                                      size: 17,
                                      height: 1.45,
                                      color: Colors.white.withValues(alpha: .6),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: room * .66),
                            _rise(t, _closes + .55, .9, 26, _up, _plan(l)),
                            const SizedBox(height: 14),
                            // Not to be pressed before it is there: while the
                            // answer is awaited it comes up only for a long
                            // wait.
                            IgnorePointer(
                              ignoring: _waiting && slow < 1,
                              child: _rise(
                                tButton,
                                _closes + .75,
                                .7,
                                18,
                                _up,
                                _button(l),
                              ),
                            ),
                            Opacity(
                              opacity: _easeOut.transform(
                                _prog(t, _closes + .95, .7),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.only(top: 16),
                                child: Text(
                                  widget.foot,
                                  textAlign: TextAlign.center,
                                  style: AppText.body(
                                    size: 12.5,
                                    weight: FontWeight.w500,
                                    height: 1.4,
                                    color: Colors.white.withValues(alpha: .5),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  /// How tall everything under the hero is, measured in this language at
  /// this width: the hero is 340 when the rest leaves room for it, and gives
  /// up what it must on a shorter phone or under a longer title.
  double _rest(BuildContext context, BoxConstraints box, EdgeInsets pad) {
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final double width = box.maxWidth - 44;
    double measure(String text, TextStyle style, double maxWidth) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: scaler,
      )..layout(maxWidth: maxWidth);
      final double h = painter.height;
      painter.dispose();
      return h;
    }

    final double title = measure(
      widget.title,
      AppText.display(size: 40, height: 1.04, spacing: -1.5),
      width,
    );
    final double sub = measure(
      widget.welcome,
      AppText.body(size: 17, height: 1.45),
      math.min(320, width),
    );
    final double foot =
        16 +
        measure(
          widget.foot,
          AppText.body(size: 12.5, weight: FontWeight.w500, height: 1.4),
          width,
        );
    const double plan = 72, button = 60, gaps = 10 + 22 + 12 + 14;
    return math.max(pad.top, 20) +
        6 +
        math.max(pad.bottom, 12) +
        8 +
        title +
        sub +
        plan +
        button +
        foot +
        gaps;
  }

  /// suUp / suRise: up from [dy] below, fading in.
  Widget _rise(
    double t,
    double delay,
    double dur,
    double dy,
    Curve curve,
    Widget child,
  ) {
    final double p = _prog(t, delay, dur);
    final double k = curve.transform(p);
    return Opacity(
      opacity: _c01(k),
      child: Transform.translate(offset: Offset(0, dy * (1 - k)), child: child),
    );
  }

  Widget _plan(AppLocalizations l) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: BoxDecoration(
        color: const Color(0xFF141416),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.planName,
                  style: AppText.body(
                    size: 15,
                    weight: FontWeight.w600,
                    height: 1.1,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  widget.planLine,
                  style: AppText.body(
                    size: 12.5,
                    height: 1.3,
                    color: Colors.white.withValues(alpha: .62),
                  ),
                ),
              ],
            ),
          ),
          if (widget.onReceipt != null) ...[
            const SizedBox(width: 12),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.onReceipt,
              child: Text(
                '${l.successReceipt} ›',
                style: AppText.body(
                  size: 13,
                  weight: FontWeight.w600,
                  height: 1,
                  color: Colors.white.withValues(alpha: .7),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _button(AppLocalizations l) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: _start,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          height: 60,
          transform: Matrix4.translationValues(0, _pressed ? 3 : 0, 0),
          decoration: BoxDecoration(
            color: const Color(0xFFF1EFEA),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFA8A59D),
                offset: Offset(0, _pressed ? 2 : 5),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: .45),
                offset: Offset(0, _pressed ? 10 : 16),
                blurRadius: _pressed ? 24 : 34,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            l.letsStart,
            style: AppText.body(
              size: 16.5,
              weight: FontWeight.w700,
              height: 1,
              spacing: .3,
              color: const Color(0xFF111113),
            ),
          ),
        ),
      ),
    );
  }
}

/// The 340 × 340 hero: the twenty cards and the A.
///
/// Awaiting the store, the A stands in the opening's thin wheel of twenty
/// colours, dark, one light running round it. On yes the wheel lights, arc
/// by arc, and the fan opens behind the A, as the app itself opens; the arcs
/// swell into cards and the ring unrolls into one long wave across the page,
/// in the colours' own order; every other card of it swings upright, and the
/// wave is the plus of Astute+; and the plus opens into a perfect circle
/// round the A, in a burst of confetti. Every card is one flat colour,
/// always (owner, 23 December 2026).
class _Hero extends StatelessWidget {
  final double t;

  /// The wall's seconds, for what never stops: the running light, the turn.
  final double now;

  /// How much of the wait still shows, 1 to 0.
  final double wait;

  final List<_Piece> confetti;

  const _Hero({
    required this.t,
    required this.now,
    required this.wait,
    required this.confetti,
  });

  @override
  Widget build(BuildContext context) {
    // The A, with the opening's fan: there until the wave gathers, gone into
    // the plus, back with the circle.
    final double leave = Curves.easeInCubic.transform(_prog(t, 2.05, .45));
    final double back = const Cubic(
      .2,
      1.3,
      .4,
      1,
    ).transform(_prog(t, 4.65, .6));
    final double letter = 1 - leave + back;
    // The opening's own clock, run to where its fan stands open, and back as
    // the wheel's arcs turn into cards.
    final double fan =
        (_c01(t / .7) - Curves.easeInOutCubic.transform(_prog(t, .8, .5))) *
        790 /
        2400;
    // Large in the wide thin wheel, a little smaller among the cards.
    // Back in the circle, smaller again, and raised: its feet are wider than
    // its head, so level with the middle they would reach for the cards.
    final bool home = t > 3.5;
    final double large = home
        ? .84
        : 1.28 - .2 * Curves.easeInOutCubic.transform(_prog(t, .8, .7));
    final double beat = _keys(_prog(t, _plusAt, .6), [
      [0, 1],
      [.35, 1.08],
      [1, 1],
    ], _bump);
    return SizedBox(
      width: 340,
      height: 340,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _ConfettiPainter(t, confetti, near: false),
            ),
          ),
          _pulse(_plusAt, 1, 1.9),
          _pulse(_plusAt + .16, 1.2, 2.3),
          Positioned.fill(
            child: Transform.scale(
              scale: beat,
              child: CustomPaint(
                painter: _CardsPainter(
                  t: t,
                  now: now,
                  wait: wait,
                  front: false,
                ),
              ),
            ),
          ),
          if (letter > 0.001)
            Positioned.fill(
              // Never faded: it goes down into the plus as the cards close
              // over it, and comes up out of the circle. What passes under
              // it is seen through its holes.
              child: Transform.translate(
                offset: home ? const Offset(.5, -6) : Offset.zero,
                child: Transform.scale(
                  scale: large * math.max(0, letter),
                  child: LaunchFrame(
                    t: math.max(0, fan),
                    solid: 1 - _prog(t, .85, .3),
                  ),
                ),
              ),
            ),
          Positioned.fill(
            child: Transform.scale(
              scale: beat,
              child: CustomPaint(
                painter: _CardsPainter(t: t, now: now, wait: wait, front: true),
              ),
            ),
          ),
          Positioned.fill(
            child: CustomPaint(
              painter: _ConfettiPainter(t, confetti, near: true),
            ),
          ),
        ],
      ),
    );
  }

  /// A ring of light off the plus, swelling as it fades.
  Widget _pulse(double delay, double dur, double to) {
    final double k = _wave.transform(_prog(t, delay, dur));
    if (k <= 0 || k >= 1) return const SizedBox.shrink();
    return Positioned(
      left: 60,
      top: 60,
      width: 220,
      height: 220,
      child: Transform.scale(
        scale: .5 + to * k,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: .4 * (1 - k)),
              width: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

/// Where a card is, how it is turned, how large, and how near: over the A
/// with [z] above 0, behind it below.
class _Pose {
  const _Pose(this.x, this.y, this.a, this.w, this.h, this.z);
  final double x, y, a, w, h, z;

  _Pose to(_Pose o, double k) => _Pose(
    x + (o.x - x) * k,
    y + (o.y - y) * k,
    a + (o.a - a) * k,
    w + (o.w - w) * k,
    h + (o.h - h) * k,
    z + (o.z - z) * k,
  );
}

/// Draws the cards behind the A, or the ones before it ([front]).
class _CardsPainter extends CustomPainter {
  _CardsPainter({
    required this.t,
    required this.now,
    required this.wait,
    required this.front,
  });

  final double t, now, wait;
  final bool front;
  static const int n = 20;
  static const double _each = 2 * math.pi / n;

  static double _span(double t, double from, double dur) =>
      _c01((t - from) / dur);

  /// The thin wheel's scale against the opening's, and its turning.
  static const double _wheelScale = 1.5;
  static double _spin(double now) => now * .32;

  /// An arc of the thin wheel, as the sliver of card it is about to be.
  _Pose _arc(int i) {
    final double a = (i + .5) * _each + _spin(now);
    const double r = kWheelRadius * _wheelScale;
    return _Pose(math.sin(a) * r, -math.cos(a) * r, a, 40, 4.5, -1);
  }

  /// Where in the row card [i] stands: the ring cut at its foot and laid
  /// flat, however far it had turned when the answer came, so no card
  /// crosses another on the way.
  int _slot(int i) {
    final double turned = _spin(now - t / _pace) / _each;
    return (i + turned.round() + n ~/ 2) % n;
  }

  /// In the circle the screen ends on: even, level, turning slowly.
  _Pose _circle(int slot) {
    final double a = math.pi + slot * _each + now * 2 * math.pi / 40;
    return _Pose(math.sin(a) * 118, -math.cos(a) * 118, a, 50, 78, -1);
  }

  /// In the wave: twenty cards side by side right across the page. Two
  /// swells run through it, a long one and a shorter one under it, so no two
  /// crests are alike; each card leans the way the wave runs and stands
  /// larger on the crest than in the hollow, as if it came nearer.
  _Pose _ribbon(int slot) {
    final double d = slot - (n - 1) / 2;
    final double beat = slot * .44 - now * 5;
    final double under = slot * .8 - now * 3.1;
    final double up = -math.sin(beat);
    return _Pose(
      d * 20.5,
      math.sin(beat) * 52 + math.sin(under) * 10,
      math.cos(beat) * .4 + math.cos(under) * .1,
      58 + 7 * up,
      86 + 10 * up,
      -1,
    );
  }

  /// In the great plus: every other card up its post, the rest along its
  /// arm, the middle ones over the outer ones, so the two halves mirror each
  /// other. It never stands still: a swell runs out along the four arms and
  /// bends them all the one way round, like a flag's, and the whole of it
  /// rocks with them.
  _Pose _plus(int slot) {
    final double d = (slot ~/ 2 - 4.5) * 24;
    final double out = d.abs() / 108;
    final double beat = now * 4.6 - out * 2.7;
    final double side = math.sin(beat) * 17 * out * d.sign;
    final double size = 61 + 5 * math.sin(beat + 1);
    final double rock = .07 * math.sin(now * 2.3);
    final double turn = rock + math.cos(beat) * .2 * out;
    final double x = slot.isEven ? -side : d, y = slot.isEven ? d : side;
    final double c = math.cos(rock), s = math.sin(rock);
    return _Pose(
      x * c - y * s,
      x * s + y * c,
      turn,
      size,
      size,
      (slot.isEven ? .5 : .49) - .4 * out,
    );
  }

  /// [a] turned the short way to [b].
  static double _near(double a, double b) {
    double d = (a - b) % (2 * math.pi);
    if (d > math.pi) d -= 2 * math.pi;
    return b + d;
  }

  /// How far card [i] is out of the thin wheel: from the middle of the wave
  /// to its ends.
  double _off(int i) => Curves.easeInOutCubic.transform(
    _span(t, .75 + .028 * (_slot(i) - 9.5).abs(), .65),
  );

  /// From [a] to [b] round the middle rather than straight across it.
  static _Pose _round(_Pose a, _Pose b, double k) {
    final double from = math.atan2(a.y, a.x);
    final double to = _near(math.atan2(b.y, b.x), from);
    final double far = math.sqrt(a.x * a.x + a.y * a.y);
    final double near = math.sqrt(b.x * b.x + b.y * b.y);
    final double at = from + (to - from) * k, r = far + (near - far) * k;
    final _Pose p = a.to(b, k);
    return _Pose(r * math.cos(at), r * math.sin(at), p.a, p.w, p.h, p.z);
  }

  _Pose _at(int i) {
    final int slot = _slot(i);
    final double edge = (slot - 9.5).abs() / 9.5;
    final double off = _off(i);
    final double into = const Cubic(
      .5,
      0,
      .1,
      1,
    ).transform(_span(t, 2.1 + .12 * (1 - edge), .75));
    final double from = const Cubic(
      .5,
      0,
      .1,
      1,
    ).transform(_span(t, 4.05 + .012 * slot, .85));
    final _Pose end = _circle(slot);
    if (from >= 1) return end;
    _Pose q = _ribbon(slot);
    if (off < 1) {
      final _Pose p = _arc(i);
      // A sliver lies along the ring, its long side across: stood up by the
      // short way as it swells.
      q = _Pose(p.x, p.y, _near(p.a, q.a), p.w, p.h, p.z).to(q, off);
    }
    if (into > 0) {
      final _Pose plus = _plus(slot);
      q = slot.isEven ? _swing(q, plus, into) : q.to(plus, into);
    }
    if (from > 0) {
      final _Pose p = _round(
        _Pose(q.x, q.y, _near(q.a, end.a), q.w, q.h, q.z),
        end,
        from,
      );
      q = _Pose(p.x, p.y, p.a, p.w, p.h, from > .3 ? -1 : p.z);
    }
    return q;
  }

  /// A card of the wave swung a quarter turn into the plus's post: its left
  /// half up, its right half down, like the hands of one clock.
  static _Pose _swing(_Pose a, _Pose b, double k) {
    final _Pose p = a.to(b, k);
    final double along = a.x + (b.y - a.x) * k;
    final double turn = math.pi / 2 * k;
    return _Pose(
      along * math.cos(turn),
      along * math.sin(turn) + a.y * (1 - k),
      p.a,
      p.w,
      p.h,
      p.z,
    );
  }

  /// The thin wheel, as the welcome draws it: every arc's dark track, a
  /// light running round while the store is awaited, then each lit in turn.
  void _thin(Canvas canvas) {
    final Rect circle = Rect.fromCircle(
      center: Offset.zero,
      radius: kWheelRadius,
    );
    final double head = (now / 1.6) % 1 * n;
    canvas.save();
    canvas.scale(_wheelScale);
    canvas.rotate(_spin(now));
    for (int i = 0; i < n; i++) {
      if (_off(i) > 0) continue;
      final double start = -math.pi / 2 + i * _each + kWheelGap / 2;
      const double sweep = _each - kWheelGap;
      canvas.drawArc(
        circle,
        start,
        sweep,
        false,
        Paint()
          ..color = Colors.white.withValues(alpha: .09)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
      final double chased = wait * math.max(0, 1 - ((head - i) % n) / 9);
      final double lit = _easeOut.transform(_prog(t, i * .022, .25));
      final double shown = math.max(lit, chased * chased);
      if (shown <= 0) continue;
      // Each flares as it lights.
      final double flare = lit > 0 && lit < 1 ? 1 - lit : 0;
      paintWheelArc(
        canvas,
        circle,
        start,
        sweep,
        Color.lerp(kMixSubjects[i].color, Colors.white, flare)!,
        shown,
      );
    }
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final List<(int, _Pose)> cards = [
      for (int i = 0; i < n; i++)
        if (_off(i) > 0) (i, _at(i)),
    ]..sort((a, b) => _slot(a.$1).compareTo(_slot(b.$1)));
    final bool wheel = t >= 5.2;
    if (!wheel) {
      // The far ones first; cards level with each other keep their order.
      cards.sort((a, b) {
        final int z = a.$2.z.compareTo(b.$2.z);
        return z != 0 ? z : _slot(a.$1).compareTo(_slot(b.$1));
      });
    }
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    if (!front && t < 2.4) _thin(canvas);
    void draw(int i, _Pose p) {
      canvas.save();
      canvas.translate(p.x, p.y);
      canvas.rotate(p.a);
      final RRect card = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: p.w, height: p.h),
        Radius.circular(math.min(p.w * .24, p.h / 2)),
      );
      canvas.drawRRect(card, Paint()..color = kMixSubjects[i].color);
      canvas.restore();
    }

    for (final (int i, _Pose p) in cards) {
      if (p.z > 0 == front) draw(i, p);
    }
    // Round a wheel each card lies on the one before it: the first on the
    // last too, so there is no seam.
    // Already on the way in: the last card flies in under the first, and
    // nothing changes place once the circle is closed.
    if (t >= 4.6 && !front) {
      final (int first, _Pose p) = cards.firstWhere((c) => _slot(c.$1) == 0);
      final double a = p.a;
      final Offset d = Offset(math.sin(a), -math.cos(a)) * 400;
      final Offset side = Offset(-math.cos(a), -math.sin(a)) * 400;
      canvas.save();
      canvas.clipPath(
        Path()
          ..lineTo(d.dx, d.dy)
          ..lineTo(d.dx + side.dx, d.dy + side.dy)
          ..lineTo(side.dx, side.dy)
          ..close(),
      );
      draw(first, p);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CardsPainter old) =>
      old.t != t || old.now != now || old.wait != wait;
}

/// One bit of confetti, its flight fixed when the screen opens.
class _Piece {
  const _Piece({
    required this.w,
    required this.h,
    required this.from,
    required this.throwBy,
    required this.wait,
    required this.fall,
    required this.sway,
    required this.swing,
    required this.spin,
    required this.turn,
    required this.kind,
    required this.near,
    required this.color,
  });

  final double w, h;

  /// Where its pop goes off, from the middle of the circle, and how hard and
  /// which way it is thrown, in points a second.
  final Offset from, throwBy;

  /// The seconds before its pop, and the points it falls in one once the
  /// throw is spent.
  final double wait, fall;

  /// How far it sways to each side as it falls, and how fast.
  final double sway, swing;

  /// How it turns over, and how it turns round.
  final double spin, turn;

  /// 0 and 1 a strip of paper, 2 a disc, 3 a curl.
  final int kind;

  /// Whether it flies before the circle rather than behind it.
  final bool near;
  final Color color;

  /// The pops, one after another: where, when, which way (0 is up) and how
  /// wide. The first out of the circle, all round; then one on each side of
  /// it, and a last one over it.
  static const List<(Offset, double, double, double)> _pops = [
    (Offset.zero, 0, 0, math.pi),
    (Offset(-118, 40), .3, -.35, 1),
    (Offset(118, 40), .55, .35, 1),
    (Offset(0, -110), .9, 0, 1.5),
  ];

  static List<_Piece> pops(int n) {
    final rnd = math.Random();
    double some(double from, double to) =>
        from + rnd.nextDouble() * (to - from);
    return List.generate(n, (i) {
      // Two in five out of the first pop, one in five out of each other.
      final (Offset from, double at, double way, double wide) =
          _pops[const [0, 1, 0, 2, 3][i % 5]];
      final int kind = (i ~/ 5 + i) % 4;
      final double a = way + some(-wide, wide);
      final double hard = some(500, 1650);
      final double w = some(7, 11);
      return _Piece(
        w: w,
        h: kind == 2 ? w : w * some(1.4, 1.9),
        from: from,
        throwBy: Offset(math.sin(a), -math.cos(a)) * hard,
        wait: at + some(0, .05),
        fall: some(130, 230),
        sway: some(6, 20),
        swing: some(1.6, 3.2),
        spin: some(5, 11),
        turn: some(-3, 3),
        kind: kind,
        near: i % 3 == 0,
        color: kMixSubjects[(i * 7) % kMixSubjects.length].color,
      );
    });
  }
}

/// The confetti: paper in the twenty subjects' colours, bursting out of the
/// circle in four pops, thrown far and slowed by the air, then falling on
/// its own, swaying and turning over. Some flies before the circle and the
/// rest behind it, all of it behind the words. On the wall's clock, not the
/// take's: a fall played faster reads as a glitch.
class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter(this.t, this.pieces, {required this.near});

  final double t;
  final List<_Piece> pieces;
  final bool near;

  /// How fast the air takes the throw out of a piece.
  static const double _air = 3.4;

  @override
  void paint(Canvas canvas, Size size) {
    final double since = (t - _rainAt) / _pace;
    if (since <= 0) return;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    for (final (int i, _Piece q) in pieces.indexed) {
      if (q.near != near) continue;
      final double s = since - q.wait;
      if (s <= 0) continue;
      final double spent = (1 - math.exp(-_air * s)) / _air;
      final double calm = _c01(s / .9);
      final double x =
          q.from.dx +
          q.throwBy.dx * spent +
          q.sway * calm * math.sin(s * q.swing + i);
      final double y = q.from.dy + q.throwBy.dy * spent + q.fall * (s - spent);
      // Gone softly before the button.
      final double shown = 1 - _c01((y - 250) / 150);
      if (shown <= 0) continue;
      final double over = math.cos(s * q.spin + i);
      final Paint paint = Paint()
        ..color = Color.lerp(
          q.color,
          Colors.black,
          over < 0 ? .2 : 0,
        )!.withValues(alpha: shown);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(s * q.turn + i);
      final double grown = _c01(.3 + s / .15);
      canvas.scale(grown, grown * math.max(.15, over.abs()));
      if (q.kind == 3) {
        final double u = q.w * .62;
        canvas.drawPath(
          Path()
            ..moveTo(0, -u * 1.7)
            ..cubicTo(u * 1.5, -u, -u * 1.5, 0, 0, u * .4)
            ..cubicTo(u * 1.2, u * .9, u * .2, u * 1.5, 0, u * 1.9),
          paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round,
        );
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: q.w, height: q.h),
            Radius.circular(q.kind == 2 ? q.w / 2 : 1.6),
          ),
          paint,
        );
      }
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
