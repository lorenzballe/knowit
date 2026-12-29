import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/topics.dart';
import '../l10n/l10n.dart';
import '../remote/knobs.dart';
import '../theme.dart';
import '../widgets/balanced_text.dart';
import '../widgets/magic_edge.dart';
import '../widgets/subject_icon.dart';

/// Between the last question and the first card: one line in the middle of
/// an empty screen, and a light that rises from where the reader's thumb just
/// was, runs up both sides and closes round the edge while the first five are
/// chosen (the owner's picture, 28 December 2026).
///
/// It is here because something is being done here: the five are chosen from
/// what the reader has just said, so the subjects they picked stand under the
/// line. The whole edge is one colour at a time and turns through the rainbow
/// (the owner, 29 December 2026), and each subject lights as its own colour
/// goes by. Nowhere else in the app, and not on the site: a light round the
/// edge that waits for nothing is only decoration.
///
/// The first run is black from end to end and the app may be paper: on paper
/// the light first sweeps the black away, the new ground right behind it, so
/// this is also where the night of the questions ends.
///
/// Everything drawn is a function of one number, how far through it is
/// ([CraftingLight]), so a camera can ask for any instant. A tap lets go of it
/// early; with motion off it is a still light and a short wait.
class CraftingScreen extends StatefulWidget {
  const CraftingScreen({
    super.key,
    required this.onDone,
    this.subjects = const [],
  });

  /// Called once, when the light has let go.
  final VoidCallback onDone;

  /// The subjects the first five are chosen from, by key.
  final List<String> subjects;

  /// How long it all takes, in thousandths of a second; 0 leaves it out.
  static const RemoteNumber kMs = RemoteNumber(
    'onboarding.magicMs',
    fallback: 3400,
    min: 0,
    max: 9000,
  );

  /// The light's thickness, in hundredths of the owner's picture.
  static const RemoteNumber kThick = RemoteNumber(
    'onboarding.magicThick',
    fallback: 100,
    min: 40,
    max: 300,
  );

  /// 0: blue, as in the picture; 1: the app's whole spectrum, running round
  /// the edge; 2: one colour at a time, the whole edge turning through it.
  static const RemoteNumber kLook = RemoteNumber(
    'onboarding.magicLook',
    fallback: 2,
    min: 0,
    max: 2,
  );

  /// How many times that one colour goes round the rainbow while the light is
  /// up, in hundredths.
  static const RemoteNumber kTurns = RemoteNumber(
    'onboarding.magicTurns',
    fallback: 100,
    min: 0,
    max: 400,
  );

  /// How many of the reader's subjects stand under the line; 0 for none.
  static const RemoteNumber kSubjects = RemoteNumber(
    'onboarding.magicSubjects',
    fallback: 12,
    min: 0,
    max: 21,
  );

  /// Whether it stands between the questions and the first card at all.
  static bool get on => kMs.value > 0;

  @override
  State<CraftingScreen> createState() => _CraftingScreenState();
}

class _CraftingScreenState extends State<CraftingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);
  bool _started = false;
  bool _still = false;
  bool _closed = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _c
      ..addListener(_feel)
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) _leave();
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _still = MediaQuery.disableAnimationsOf(context);
    final int ms = CraftingScreen.kMs.value;
    _c.duration = Duration(
      milliseconds: math.max(1, _still ? math.min(ms, 1400) : ms),
    );
    _c.forward();
  }

  /// The one thing felt: the light closing at the top.
  void _feel() {
    if (_closed || _still || _c.value < CraftingLight.closes) return;
    _closed = true;
    HapticFeedback.lightImpact();
  }

  void _leave() {
    if (_done || !mounted) return;
    _done = true;
    widget.onDone();
  }

  /// A tap lets go of it now, rather than in a second.
  void _hurry() {
    if (_done || _c.value >= CraftingLight.letsGo) return;
    _c.forward(from: CraftingLight.letsGo);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: context.l10n.craftingFive,
    child: ExcludeSemantics(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _hurry,
        child: CraftingLight(
          at: _c,
          seconds: (_c.duration?.inMilliseconds ?? 0) / 1000,
          still: _still,
          subjects: widget.subjects,
        ),
      ),
    ),
  );
}

/// The light and its line at [at] of the way through, 0 to 1.
class CraftingLight extends StatelessWidget {
  const CraftingLight({
    super.key,
    required this.at,
    required this.seconds,
    this.still = false,
    this.subjects = const [],
  });

  final Animation<double> at;

  /// The subjects under the line, by key.
  final List<String> subjects;

  /// How long the whole of it lasts.
  final double seconds;

  /// With motion off: the ring where it stands, the line, nothing moving.
  final bool still;

  /// Where on the way the ring closes, and where it lets go.
  static const double closes = 0.5;
  static const double letsGo = 0.87;

  /// By when, on paper, the light has swept the black off the top.
  static const double _paperUp = 0.24;

  static double _seg(double p, double from, double to, Curve curve) =>
      curve.transform(((p - from) / (to - from)).clamp(0, 1).toDouble());

  /// How round this screen's corners are: Android says; an iPhone with an
  /// island or a notch is near enough 55 all round; a browser's window is
  /// square and only looks better a little round.
  static double cornerOf(BuildContext context) {
    final double? told = MediaQuery.maybeDisplayCornerRadiiOf(context)
        ?.topLeft
        .x;
    if (told != null && told > 0) return told.clamp(18, 80).toDouble();
    return defaultTargetPlatform == TargetPlatform.iOS ? 55 : 32;
  }

  /// The instant [p] of the way through, on paper or on black.
  MagicEdgeFrame frame(
    double p, {
    required bool paper,
    required double corner,
  }) {
    final double thick = CraftingScreen.kThick.value / 100;
    final MagicEdgeLook look = switch (CraftingScreen.kLook.value) {
      0 => MagicEdgeLook.blue,
      1 => MagicEdgeLook.spectrum,
      _ => MagicEdgeLook.turning,
    };
    if (still) {
      return MagicEdgeFrame(
        seconds: 2,
        flood: paper ? 1 : 0,
        strength: 1 - _seg(p, letsGo, 1, Curves.easeIn),
        thick: thick,
        corner: corner,
        hue: _from,
        look: look,
      );
    }
    final double late = paper ? 0.1 : 0;
    final double up = _seg(p, 0.02 + late, 0.24 + late, Curves.easeOutCubic);
    final double down = _seg(p, 0.3 + late, 0.54 + late, Curves.easeInOutSine);
    // A breath in before it lets go.
    final double breath =
        _seg(p, 0.76, letsGo, Curves.easeInOutSine) *
        (1 - _seg(p, letsGo, 1, Curves.easeIn));
    return MagicEdgeFrame(
      seconds: p * seconds,
      flood: paper ? _seg(p, 0, 0.3, Curves.easeInOutSine) : 0,
      wave: up * (1 - down),
      ring: _seg(p, 0.14 + late, closes + late / 2, Curves.easeInOutSine),
      open: _seg(p, letsGo, 1, Curves.easeInCubic),
      thick: thick * (1 + 0.5 * breath),
      corner: corner,
      hue: hueAt(p),
      look: look,
    );
  }

  /// Where the rainbow starts: Space's blue, the colour the light had.
  static const double _from = 6 / 18;

  /// Between which moments it goes once round, or as often as the server says.
  static const double _turnsFrom = 0.08;
  static const double _turnsTo = 0.84;

  /// Where on the spectrum the light is, [p] of the way through.
  static double hueAt(double p) =>
      _from +
      (p - _turnsFrom) /
          (_turnsTo - _turnsFrom) *
          CraftingScreen.kTurns.value /
          100;

  /// How far round from where the light starts [colour] is, 0 to 1: its own
  /// place on the spectrum, or for the three colours that are not on it the
  /// place of the nearest hue.
  static double wayTo(Color colour) {
    int at = kSpectrum.indexOf(colour);
    if (at < 0) {
      final HSVColor own = HSVColor.fromColor(colour);
      // Thinking's paper has no hue of its own: the last to light.
      if (own.saturation < 0.12) return 1;
      double least = 361;
      for (final (int i, Color c) in kSpectrum.indexed) {
        final double d = (HSVColor.fromColor(c).hue - own.hue).abs();
        final double off = math.min(d, 360 - d);
        if (off < least) {
          least = off;
          at = i;
        }
      }
    }
    return (at / kSpectrum.length - _from) % 1;
  }

  /// The subjects in the order the light comes to them, and when it does.
  static List<(TopicStyle, double)> _due(List<String> keys) {
    final List<(TopicStyle, double)> all = [
      for (final String k in keys)
        if (kTopics[k] case final TopicStyle t) (t, wayTo(t.color)),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    return all.take(CraftingScreen.kSubjects.value).toList();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final bool paper = !p.isDark;
    final Color ground = p.surface;
    final double corner = cornerOf(context);
    final Animation<double> words = _Words(at, paper: paper, still: still);
    return AnimatedBuilder(
      animation: at,
      // The phone's own signs are light while the top of the screen is the
      // questions' night, dark once the paper has come up behind them.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: paper && (still || at.value > _paperUp)
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light,
        child: child!,
      ),
      // A material, so its words are the app's and not a bare window's.
      child: Material(
        color: Colors.black,
        child: CustomPaint(
          painter: MagicEdgePainter(
            repaint: at,
            ground: ground,
            frame: () => frame(at.value, paper: paper, corner: corner),
          ),
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: MediaQuery.sizeOf(context).width < 360 ? 26 : 44,
              ),
              // Large already: with the phone's text larger it grows, never
              // past what the ring can hold.
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.35,
                child: FadeTransition(
                  opacity: words,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.14),
                      end: Offset.zero,
                    ).animate(words),
                    // As tall as its lines, so the middle is theirs.
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        BalancedText(
                          context.l10n.craftingFive,
                          textAlign: TextAlign.center,
                          style: AppText.display(
                            size: 30,
                            weight: FontWeight.w600,
                            height: 1.18,
                            color: p.ink,
                          ),
                        ),
                        if (_due(subjects) case final due when due.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 28),
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 20,
                              runSpacing: 18,
                              children: [
                                for (final (TopicStyle t, double way) in due)
                                  _Chosen(
                                    at: at,
                                    subject: t,
                                    lights: still
                                        ? 0
                                        : _turnsFrom +
                                              (_turnsTo - _turnsFrom) * way,
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One of the reader's subjects under the line: its mark, faint until the
/// light round the edge comes to its colour, then in it, with a small beat.
class _Chosen extends StatelessWidget {
  const _Chosen({
    required this.at,
    required this.subject,
    required this.lights,
  });

  final Animation<double> at;
  final TopicStyle subject;

  /// Where on the way it lights.
  final double lights;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final Color own = legibleOn(subject.color, p.surface);
    final Color rest = p.ink.withValues(alpha: 0.26);
    return AnimatedBuilder(
      animation: at,
      builder: (context, _) {
        final double x = ((at.value - lights) / 0.07).clamp(0, 1).toDouble();
        final double lit = Curves.easeOutCubic.transform(x);
        return Transform.scale(
          scale: 1 + 0.22 * math.sin(math.pi * x),
          child: SubjectIcon(
            subject: subject.name,
            size: 28,
            ink: Color.lerp(rest, own, lit)!,
          ),
        );
      },
    );
  }
}

/// How much of the line is there: in once the light is up, out as it lets go.
class _Words extends Animation<double> with AnimationWithParentMixin<double> {
  _Words(this.parent, {required this.paper, required this.still});

  @override
  final Animation<double> parent;
  final bool paper;
  final bool still;

  @override
  double get value {
    final double p = parent.value;
    final double from = still
        ? 0
        : paper
        ? 0.27
        : 0.16;
    return CraftingLight._seg(p, from, from + 0.15, Curves.easeOutCubic) *
        (1 - CraftingLight._seg(p, 0.86, 0.96, Curves.easeIn));
  }
}
