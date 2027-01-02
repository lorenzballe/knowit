/// Why it works: a page between the questions that asks nothing and gives
/// something back. A hundred lights, those still on a week after reading a
/// thing again, and those still on after testing oneself on it, as they were
/// measured.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme.dart';
import '../widgets/fit_text.dart';
import 'start_hues.dart';
import 'start_look.dart';
import 'start_model.dart';
import 'start_remote.dart';

/// What is left after a week, out of a hundred: the lights come out of the
/// middle, those of reading again come on in white, and then, in the reader's
/// own three colours, the ones testing oneself adds.
class StartProof extends StatefulWidget {
  const StartProof({super.key, required this.model});

  final StartModel model;

  @override
  State<StartProof> createState() => _StartProofState();
}

class _StartProofState extends State<StartProof>
    with SingleTickerProviderStateMixin {
  static const double _span = 3500;
  late final AnimationController _play = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3500),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_play.status != AnimationStatus.dismissed) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _play.value = 1;
    } else {
      _play.forward();
    }
  }

  @override
  void dispose() {
    _play.dispose();
    super.dispose();
  }

  double _t(double from, double long, [Curve curve = Curves.linear]) =>
      curve.transform(((_play.value * _span - from) / long).clamp(0, 1));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final int read = kStartProofRead.value;
    final int tested = math.max(read, kStartProofTested.value);
    final List<Color> three = [
      for (int i = 0; i < 3; i++) startFlat(widget.model.loved, i),
    ];
    return StartPageFrame(
      title: StartTitle(l.startProofTitle),
      sub: StartSub(l.startProofLine),
      needs: geo.pick(480, middle: 440, small: 400),
      child: Semantics(
        label:
            '$read% ${l.startProofRead}. $tested% ${l.startProofTested}. '
            '${l.startProofSaid} ${l.startProofSource}',
        excludeSemantics: true,
        child: Column(
          children: [
            SizedBox(height: geo.pick(20, middle: 14, small: 10)),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: _Hundred(
                          play: _play,
                          span: _span,
                          read: read,
                          tested: tested,
                          colours: three,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: geo.pick(22, middle: 16, small: 12)),
            AnimatedBuilder(
              animation: _play,
              builder: (context, _) {
                // The two are read against each other: one size for both.
                final TextStyle said = AppText.body(
                  size: startOneSize(
                    context,
                    [l.startProofRead, l.startProofTested],
                    AppText.body(size: geo.pick(15.5, small: 14)),
                    width: (geo.size.width - 2 * geo.side) / 2 - 44,
                  ),
                  height: 1.3,
                  color: kStartMuted,
                );
                final double first = _t(1150, 700, Curves.easeOut);
                final double then = _t(2100, 760, Curves.easeOut);
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _Share(
                        number: (read * first).round(),
                        label: l.startProofRead,
                        said: said,
                        ink: const Color(0xFFB9B7C2),
                        marks: const [_Hundred.cream],
                        shown: _t(1050, 300),
                      ),
                    ),
                    Expanded(
                      child: _Share(
                        number: (read + (tested - read) * then).round(),
                        label: l.startProofTested,
                        said: said,
                        ink: kStartInk,
                        marks: three,
                        shown: _t(2000, 300),
                      ),
                    ),
                  ],
                );
              },
            ),
            SizedBox(height: geo.pick(24, middle: 16, small: 12)),
            AnimatedBuilder(
              animation: _play,
              child: Column(
                children: [
                  FitText(
                    l.startProofSaid,
                    maxLines: 1,
                    minSize: 15,
                    textAlign: TextAlign.center,
                    style: AppText.display(
                      size: geo.pick(21, small: 18),
                      height: 1.25,
                      spacing: -0.3,
                      color: kStartInk,
                    ),
                  ),
                  SizedBox(height: geo.pick(5, small: 3)),
                  FitText(
                    l.startProofSource,
                    maxLines: 1,
                    minSize: 12,
                    textAlign: TextAlign.center,
                    style: AppText.body(
                      size: 13,
                      height: 1.35,
                      color: kStartFaint,
                    ),
                  ),
                ],
              ),
              builder: (context, child) {
                final double k = _t(2750, 620, kStartEase);
                return Opacity(
                  opacity: _t(2750, 420),
                  child: Transform.translate(
                    offset: Offset(0, 12 * (1 - k)),
                    child: child,
                  ),
                );
              },
            ),
            SizedBox(height: geo.pick(16, middle: 8, small: 2)),
          ],
        ),
      ),
    );
  }
}

/// One of the two: its number, and whose lights they are under it.
class _Share extends StatelessWidget {
  const _Share({
    required this.number,
    required this.label,
    required this.said,
    required this.ink,
    required this.marks,
    required this.shown,
  });

  final int number;
  final String label;
  final TextStyle said;
  final Color ink;
  final List<Color> marks;
  final double shown;

  @override
  Widget build(BuildContext context) {
    final StartGeo geo = StartGeo.of(context);
    return Opacity(
      opacity: shown,
      child: Column(
        children: [
          Text(
            '$number%',
            textScaler: TextScaler.noScaling,
            style:
                AppText.display(
                  size: geo.pick(52, middle: 46, small: 40),
                  height: 1.1,
                  spacing: -1.6,
                  color: ink,
                ).copyWith(
                  fontFeatures: const [
                    FontFeature.tabularFigures(),
                    FontFeature.liningFigures(),
                  ],
                ),
          ),
          SizedBox(height: geo.pick(4, small: 2)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final Color c in marks)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 4),
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                    child: const SizedBox.square(dimension: 8),
                  ),
                ),
              const SizedBox(width: 3),
              Flexible(child: Text(label, maxLines: 1, style: said)),
            ],
          ),
        ],
      ),
    );
  }
}

/// A hundred lights set as a sunflower sets its seeds, each as far from the
/// next: so many out of a hundred are so much of the disc.
class _Hundred extends CustomPainter {
  _Hundred({
    required this.play,
    required this.span,
    required this.read,
    required this.tested,
    required this.colours,
  }) : super(repaint: play);

  final Animation<double> play;
  final double span;
  final int read;
  final int tested;
  final List<Color> colours;

  static const Color cream = Color(0xFFE9E7F0);

  static const double _turn = 2.399963;

  @override
  void paint(Canvas canvas, Size size) {
    final double ms = play.value * span;
    double k(double from, double long, [Curve curve = Curves.linear]) =>
        curve.transform(((ms - from) / long).clamp(0, 1));
    final Offset c = size.center(Offset.zero);
    final double all = size.shortestSide / 2;
    final double r = all * 0.066, halo = all * 0.087;
    final double far = all - halo;
    // Round the ring the new ones come on in, from its top.
    final List<int> ring = [for (int i = read; i < tested; i++) i]
      ..sort((a, b) => _way(a).compareTo(_way(b)));
    final Map<int, int> turn = {
      for (final (int n, int i) in ring.indexed) i: n,
    };
    final Paint paint = Paint();
    for (int i = 0; i < 100; i++) {
      final double out = math.sqrt((i + 0.5) / 100);
      final double come = k(240 + 460 * out, 560, Curves.easeOutCubic);
      if (come <= 0) continue;
      final double a = i * _turn - math.pi / 2 - 0.9 * (1 - come);
      final Offset at =
          c + Offset(math.cos(a), math.sin(a)) * (far * out * come);
      final int? n = turn[i];
      final double lit = i < read
          ? k(1150 + 620 * i / math.max(1, read), 240, Curves.easeOut)
          : n != null
          ? k(2100 + 640 * n / math.max(1, ring.length), 260, Curves.easeOut)
          : 0;
      if (lit < 1) {
        canvas.drawCircle(
          at,
          r * come,
          paint..color = Colors.white.withValues(alpha: 0.1 * come),
        );
      }
      if (lit <= 0) continue;
      // The three colours stand in turn round the ring, a third of it each.
      final Color ink = n == null
          ? cream
          : colours[(n * colours.length ~/ math.max(1, ring.length)) %
                colours.length];
      // A light just come on is a little larger than it will be.
      final double swell = 1 + 0.34 * math.sin(math.pi * lit);
      canvas
        ..drawCircle(
          at,
          halo * swell,
          paint..color = ink.withValues(alpha: (n == null ? 0.13 : 0.24) * lit),
        )
        ..drawCircle(at, r * swell, paint..color = ink.withValues(alpha: lit));
    }
  }

  /// How far round the disc light [i] stands, from the top, 0 to 1.
  static double _way(int i) => (i * _turn / (2 * math.pi)) % 1;

  @override
  bool shouldRepaint(_Hundred old) =>
      old.read != read || old.tested != tested || old.colours != colours;
}
