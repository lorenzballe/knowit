/// The reader's pass: a card of dark glass with their start on it, which
/// turns under the finger, and the two ways in under it, Apple's and
/// Google's. Shown where an account keeps the start just made, and where one
/// already made is come back to.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../screens/mix_screen.dart' show MixSubject;
import '../state/app_state.dart';
import '../sync/account.dart';
import '../theme.dart';
import '../widgets/fit_text.dart';
import '../widgets/profile_menu.dart' show GoogleMark;
import '../widgets/sign_in_sheet.dart';
import '../widgets/subject_icon.dart';
import 'start_flame.dart';
import 'start_hues.dart';
import 'start_look.dart';
import 'start_remote.dart';

class StartPass extends StatefulWidget {
  const StartPass({
    super.key,
    this.subjects = const [],
    this.greeting,
    this.days,
    this.hues = const [],
    required this.foot,
  });

  /// The three colours it is lit by from above; white with none.
  final List<StartHue> hues;

  /// The subjects loved, by name; or, with none, [greeting].
  final List<MixSubject> subjects;
  final String? greeting;

  /// The days in a row beside the flame; only the flame where null.
  final int? days;

  /// What stands at its foot: a small word over its answer, twice.
  final List<(String, String)> foot;

  @override
  State<StartPass> createState() => _StartPassState();
}

class _StartPassState extends State<StartPass>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_turn);

  /// How far it is turned, in degrees: about its height, and its width.
  final ValueNotifier<Offset> _tilt = ValueNotifier(const Offset(7, 3));
  Offset? _finger;

  void _turn(Duration t) {
    final double ms = t.inMicroseconds / 1000;
    final Offset to = _finger == null
        // On its own it breathes, slowly, from side to side.
        ? Offset(math.sin(ms / 1700) * 9, math.cos(ms / 2100) * 5)
        : Offset(_finger!.dx * 16, -_finger!.dy * 14);
    _tilt.value += (to - _tilt.value) * 0.07;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _ticker.stop();
      _tilt.value = Offset.zero;
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _tilt.dispose();
    super.dispose();
  }

  void _touch(Offset at, Size size) => _finger = Offset(
    (at.dx / size.width - 0.5).clamp(-0.6, 0.6),
    (at.dy / size.height - 0.5).clamp(-0.6, 0.6),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final double h = math.min(396, box.maxHeight);
      final double w = math.min(h * 272 / 396, box.maxWidth);
      // Everything on it was set at its full size: smaller, it is the same
      // card seen from further away.
      final double k = h / 396;
      final Size size = Size(w, h);
      final Widget face = RepaintBoundary(
        child: SizedBox(
          width: w,
          height: h,
          child: FittedBox(
            child: SizedBox(
              width: 272,
              height: 396,
              child: _Face(
                subjects: widget.subjects,
                greeting: widget.greeting,
                days: widget.days,
                hues: kStartColour.value > 0 ? widget.hues : const [],
                foot: widget.foot,
              ),
            ),
          ),
        ),
      );
      final Widget card = Center(
        child: Listener(
          onPointerDown: (e) => _touch(e.localPosition, size),
          onPointerMove: (e) => _touch(e.localPosition, size),
          onPointerUp: (_) => _finger = null,
          onPointerCancel: (_) => _finger = null,
          child: ValueListenableBuilder<Offset>(
            valueListenable: _tilt,
            child: face,
            builder: (context, t, child) => Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 1 / 900)
                ..rotateY(t.dx * math.pi / 180)
                ..rotateX(t.dy * math.pi / 180),
              child: Stack(
                children: [
                  child!,
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(painter: _SheenPainter(t.dx, 30 * k)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      if (widget.hues.length < 3 || kStartColour.value <= 0) return card;
      // Its middle colour on the black under it.
      return Stack(
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: -46,
            height: 170,
            child: IgnorePointer(
              child: CustomPaint(painter: _UnderPainter(widget.hues[1].$1)),
            ),
          ),
          card,
        ],
      );
    },
  );
}

class _UnderPainter extends CustomPainter {
  const _UnderPainter(this.colour);

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final double ry = size.height / 2;
    canvas
      ..translate(size.width / 2, ry)
      ..scale(size.width / size.height, 1)
      ..drawCircle(
        Offset.zero,
        ry,
        Paint()
          ..shader = ui.Gradient.radial(Offset.zero, ry, [
            colour.withValues(alpha: 0.46),
            colour.withValues(alpha: 0),
          ]),
      );
  }

  @override
  bool shouldRepaint(_UnderPainter old) => old.colour != colour;
}

/// The light that crosses the glass as it turns.
class _SheenPainter extends CustomPainter {
  const _SheenPainter(this.turn, this.radius);

  final double turn;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect shape = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    // A slanting band, its place following the turn.
    final double x = size.width * (0.42 + turn * 0.045);
    canvas
      ..save()
      ..clipRRect(shape)
      ..drawRect(
        Offset.zero & size,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(x - size.width * 0.32, size.height * 0.34),
            Offset(x + size.width * 0.32, size.height * 0.56),
            const [
              Color(0x00FFFFFF),
              Color(0x0DFFFFFF),
              Color(0x21FFFFFF),
              Color(0x0DFFFFFF),
              Color(0x00FFFFFF),
            ],
            const [0, 0.34, 0.5, 0.66, 1],
          ),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_SheenPainter old) => old.turn != turn;
}

class _Face extends StatelessWidget {
  const _Face({
    required this.subjects,
    required this.greeting,
    required this.days,
    required this.hues,
    required this.foot,
  });

  final List<MixSubject> subjects;
  final String? greeting;
  final int? days;
  final List<StartHue> hues;
  final List<(String, String)> foot;

  @override
  Widget build(BuildContext context) => MediaQuery.withNoTextScaling(
    child: CustomPaint(
      painter: _GlassCard(hues),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const StartMark(size: 42, radius: 11),
                const Spacer(),
                const StartFlame(width: 32, halo: 0.7),
                if (days != null) ...[
                  const SizedBox(width: 3),
                  Text(
                    '$days',
                    style: AppText.display(
                      size: 22,
                      height: 26 / 22,
                      color: kStartInk,
                    ),
                  ),
                ],
              ],
            ),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: subjects.isEmpty
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          FitText(
                            greeting ?? '',
                            maxLines: 2,
                            minSize: 24,
                            balanced: true,
                            style: AppText.display(
                              size: 34,
                              height: 40 / 34,
                              spacing: -0.5,
                              color: kStartInk,
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final (int i, MixSubject s)
                              in subjects.indexed) ...[
                            if (i > 0) const SizedBox(height: 9),
                            Row(
                              children: [
                                SubjectIcon(
                                  subject: s.name,
                                  size: 23,
                                  ink: kStartInk,
                                ),
                                const SizedBox(width: 13),
                                Expanded(
                                  child: FitText(
                                    context.l10n.subjectOf(s.name),
                                    maxLines: 1,
                                    minSize: 16,
                                    style: AppText.display(
                                      size: 27,
                                      height: 33 / 27,
                                      spacing: -0.3,
                                      color: kStartInk,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
              ),
            ),
            const SizedBox(
              height: 1,
              child: ColoredBox(color: Color(0x2EFFFFFF)),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                for (final (int i, (String label, String value))
                    in foot.indexed) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    flex: i == 0 ? 4 : 3,
                    child: Column(
                      crossAxisAlignment: i == 0
                          ? CrossAxisAlignment.start
                          : CrossAxisAlignment.end,
                      children: [
                        FitText(
                          label,
                          maxLines: 1,
                          minSize: 11,
                          style: AppText.body(
                            size: 13,
                            height: 17 / 13,
                            color: kStartMuted,
                          ),
                        ),
                        FitText(
                          value,
                          maxLines: 1,
                          minSize: 12,
                          style: AppText.body(
                            size: 15,
                            height: 20 / 15,
                            weight: FontWeight.w600,
                            color: kStartInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// The pass's glass: dark, lit from above like the logo, in the reader's
/// three colours, with a bright edge at its top.
class _GlassCard extends CustomPainter {
  const _GlassCard(this.hues);

  final List<StartHue> hues;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect box = Offset.zero & size;
    final RRect shape = RRect.fromRectAndRadius(box, const Radius.circular(30));
    canvas
      ..drawRRect(
        shape.shift(const Offset(0, 24)).deflate(10),
        Paint()
          ..color = const Color(0xB3000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24),
      )
      ..drawRRect(
        shape,
        Paint()
          ..shader = ui.Gradient.linear(
            box.topCenter,
            box.bottomCenter,
            hues.length < 3
                ? const [
                    Color(0xFF232327),
                    Color(0xFF0C0C0E),
                    Color(0xFF0C0C0E),
                  ]
                : const [
                    Color(0xFF0B0B0D),
                    Color(0xFF0B0B0D),
                    Color(0xFF0B0B0D),
                  ],
            const [0, 0.6, 1],
          ),
      )
      ..save()
      ..clipRRect(shape);
    void glow(double x, double y, double rx, double ry, List<Color> c) => canvas
      ..save()
      ..translate(x, y)
      ..scale(rx / ry, 1)
      ..drawCircle(
        Offset.zero,
        ry,
        Paint()
          ..shader = ui.Gradient.radial(Offset.zero, ry, c, const [0, 0.47, 1]),
      )
      ..restore();
    if (hues.length < 3) {
      glow(size.width / 2, -30, 345, 230, const [
        Color(0x40FFFFFF),
        Color(0x14FFFFFF),
        Color(0x00FFFFFF),
      ]);
    } else {
      List<Color> of(StartHue h) => [
        h.$1.withValues(alpha: 0.92),
        h.$2.withValues(alpha: 0.64),
        h.$2.withValues(alpha: 0),
      ];
      final double w = size.width, h = size.height;
      canvas.drawRect(
        box,
        Paint()
          ..shader = ui.Gradient.linear(
            box.topCenter,
            box.bottomCenter,
            [
              hues[1].$2.withValues(alpha: 0),
              hues[1].$2.withValues(alpha: 0),
              hues[1].$2.withValues(alpha: 0.24),
            ],
            const [0, 0.54, 1],
          ),
      );
      glow(w * 0.5, -h * 0.14, w * 0.74, h * 0.58, of(hues[1]));
      glow(w * 0.94, -h * 0.04, w * 0.64, h * 0.5, of(hues[2]));
      glow(w * 0.08, -h * 0.06, w * 0.64, h * 0.5, of(hues[0]));
    }
    canvas
      ..restore()
      ..drawRRect(
        shape.deflate(0.6),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..shader = ui.Gradient.linear(
            box.topCenter,
            box.bottomCenter,
            const [Color(0xA6FFFFFF), Color(0x38FFFFFF), Color(0x30FFFFFF)],
            const [0, 0.24, 1],
          ),
      );
  }

  @override
  bool shouldRepaint(_GlassCard old) => !listEquals(old.hues, hues);
}

/// The logo on its square.
class StartMark extends StatelessWidget {
  const StartMark({super.key, required this.size, required this.radius});

  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    foregroundDecoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: const Color(0x24FFFFFF), width: 0.8),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        'assets/brand/mark-light.png',
        width: size,
        height: size,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
        semanticLabel: 'Astute',
      ),
    ),
  );
}

/// Apple's and Google's buttons, and what went wrong under them if it did.
class StartSignIn extends StatefulWidget {
  const StartSignIn({
    super.key,
    required this.app,
    required this.account,
    required this.from,
    required this.onIn,
  });

  final AppState app;
  final Account account;

  /// Where from, for the measure.
  final String from;

  /// Signed in, and whatever the account had is back on the phone.
  final VoidCallback onIn;

  @override
  State<StartSignIn> createState() => _StartSignInState();
}

class _StartSignInState extends State<StartSignIn> {
  String? _running;
  String? _note;

  Future<void> _go(String method) async {
    if (_running != null || widget.account.busy) return;
    setState(() {
      _running = method;
      _note = null;
    });
    final result = await runSignIn(
      account: widget.account,
      app: widget.app,
      method: method,
      from: widget.from,
    );
    if (!mounted) return;
    final l = context.l10n;
    if (result.outcome == SignInOutcome.signedIn) {
      HapticFeedback.mediumImpact();
      widget.onIn();
      return;
    }
    setState(() {
      _running = null;
      _note = switch (result.outcome) {
        SignInOutcome.cancelled when !result.noSheet => null,
        SignInOutcome.unavailable => l.signInNotAvailableBuild,
        SignInOutcome.busy => null,
        _ => l.couldNotSignInWith(method),
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final bool free = _running == null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_note case final String note)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Semantics(
              liveRegion: true,
              child: Text(
                note,
                key: const ValueKey('start-sign-in-note'),
                textAlign: TextAlign.center,
                style: AppText.body(
                  size: 14,
                  height: 19 / 14,
                  color: const Color(0xFFFF8A80),
                ),
              ),
            ),
          ),
        StartButton(
          key: const ValueKey('start-apple'),
          label: l.continueWithApple,
          busy: _running == 'Apple',
          leading: const Icon(Icons.apple, size: 23, color: kStartOnInk),
          onTap: free ? () => _go('Apple') : () {},
        ),
        const SizedBox(height: 10),
        StartButton(
          key: const ValueKey('start-google'),
          label: l.continueWithGoogle,
          quiet: true,
          busy: _running == 'Google',
          leading: const GoogleMark(size: 20),
          onTap: free ? () => _go('Google') : () {},
        ),
      ],
    );
  }
}
