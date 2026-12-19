import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import '../../models/scene.dart';
import '../../theme.dart';
import '../place_it.dart' show roughNumber;

/// Plays a [CountScene]: bet the number.
///
/// Before the bet the scene is the bet: a big question mark over what is
/// counted, then the options standing as tall steps, one per order of
/// magnitude, each with its figure set big at the top. A soft lift runs
/// along the steps twice on arrival (not with animations off) and a line
/// at the foot says to tap one. A tap on a step (or a slide along the row,
/// lifted on one) places the bet. Then, in one movement, the steps settle
/// into a row of chips at the foot, the field opens above them, the number
/// counts up, the dots fill the field from the bottom like a glass, and a
/// TRUTH marker travels along the chips past the smaller bets to where the
/// answer sits. The gap between it and the reader's chip is how far off
/// they were; the note of their chip says so in words.
///
/// Until the count has landed, taps anywhere in the scene stay in the
/// scene: a stray tap must not turn the card over and spoil the bet.
class CountSceneView extends StatefulWidget {
  final CountScene scene;
  final Color ink;
  final Color ground;
  const CountSceneView({
    super.key,
    required this.scene,
    required this.ink,
    required this.ground,
  });

  @override
  State<CountSceneView> createState() => _CountSceneViewState();
}

class _CountSceneViewState extends State<CountSceneView>
    with TickerProviderStateMixin {
  /// The reveal, in one controller: the count runs over the first 78%,
  /// the note settles in over the last part.
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2900),
  )..addListener(_onTick);

  static const _countEnd = 0.78;
  static const _noteStart = 0.8;

  /// The idle hint: a soft lift runs along the steps, twice, so the bets
  /// are seen to be the thing to touch. Off with animations off.
  late final AnimationController _hint = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  bool _hinted = false;

  /// The reader's bet, once placed.
  int? _bet;

  /// The chip under a finger sliding along the row, before it lifts.
  int? _hover;

  /// The last option the truth's marker passed, for a click as it passes.
  int _passed = 0;

  @override
  void didUpdateWidget(CountSceneView old) {
    super.didUpdateWidget(old);
    if (!identical(old.scene, widget.scene)) {
      _run.value = 0;
      _bet = null;
      _hover = null;
      _passed = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hinted && !MediaQuery.disableAnimationsOf(context)) {
      _hinted = true;
      _hint.repeat(count: 2);
    }
  }

  @override
  void dispose() {
    _hint.dispose();
    _run.dispose();
    super.dispose();
  }

  /// How far the count has got, 0 to 1: fast at first, settling on the
  /// number, so the last digits are seen to land.
  double get _count =>
      Curves.easeOutCubic.transform((_run.value / _countEnd).clamp(0.0, 1.0));

  double get _value => widget.scene.answer * _count;

  bool get _landed => _run.value >= _countEnd;

  void _onTick() {
    final stop = widget.scene.stopOf(_value);
    final passed = (stop + 1e-6).floor();
    if (passed > _passed) {
      _passed = passed;
      HapticFeedback.selectionClick();
    }
    if (_run.isCompleted) HapticFeedback.lightImpact();
  }

  void _place(int i) {
    if (_bet != null) return;
    HapticFeedback.selectionClick();
    _hint
      ..stop()
      ..value = 0;
    setState(() {
      _bet = i;
      _hover = null;
    });
    if (MediaQuery.disableAnimationsOf(context)) {
      _passed = widget.scene.stopOf(widget.scene.answer).floor();
      _run.value = 1;
    } else {
      _run.forward(from: 0);
    }
  }

  int _chipAt(double dx, double width) =>
      (dx / width * widget.scene.options.length).floor().clamp(
        0,
        widget.scene.options.length - 1,
      );

  void _slide(Offset p, double width) {
    if (_bet != null) return;
    final i = _chipAt(p.dx, width);
    if (i != _hover) {
      HapticFeedback.selectionClick();
      setState(() => _hover = i);
    }
  }

  /// Exact, with thousands marked; past a quadrillion, in words.
  String _fmt(double v) {
    final s = widget.scene;
    if (v >= 1e15) return '${s.prefix}${roughNumber(v)}';
    final fixed = v.toStringAsFixed(s.decimals);
    final parts = fixed.split('.');
    final whole = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return '${s.prefix}$whole${parts.length > 1 ? '.${parts[1]}' : ''}';
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => AnimatedBuilder(
        animation: _run,
        builder: (context, _) => _build(context, box),
      ),
    );
  }

  Widget _build(BuildContext context, BoxConstraints box) {
    final s = widget.scene;
    final ink = widget.ink;
    final ground = widget.ground;
    final h = box.maxHeight;
    final w = box.maxWidth;
    final short = h < 300;
    final bet = _bet;
    final counting = bet != null;
    final calm = MediaQuery.disableAnimationsOf(context);

    // The giant number is sized once, to its final width, so it never
    // jumps as digits arrive.
    final finalText = _fmt(s.answer);
    final giantMax = short ? 46.0 : (h * 0.17).clamp(52.0, 84.0).toDouble();
    final giant = _fit(finalText, w, giantMax);
    final giantStyle = AppText.display(
      size: giant,
      weight: FontWeight.w800,
      height: 1,
      spacing: -giant * 0.03,
      color: ink,
    ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

    // Before the bet the bets stand as tall steps, one per order of
    // magnitude, and fill the scene; as the count starts they settle into a
    // row of chips at the foot and the field opens above them.
    final settle = counting
        ? Curves.easeInOutCubic.transform((_run.value / 0.22).clamp(0.0, 1.0))
        : 0.0;
    final chipH = short ? 50.0 : 58.0;
    final noteH = short ? 38.0 : 42.0;
    final keyH = (short ? 22.0 : 26.0) * settle;
    final noteT = ((_run.value - _noteStart) / (1 - _noteStart)).clamp(
      0.0,
      1.0,
    );
    final note = bet == null ? '' : s.options[bet].note;

    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The number, and what it counts.
        Semantics(
          liveRegion: _landed,
          label: _landed ? '${_fmt(s.answer)} ${s.unit}' : s.unit,
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  counting ? _fmt(_value) : '?',
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.visible,
                  // The question mark is one glyph: it takes the full size.
                  style: counting
                      ? giantStyle
                      : giantStyle.copyWith(fontSize: giantMax * 1.1),
                ),
                SizedBox(height: short ? 4 : 8),
                Text(
                  s.unit.toUpperCase(),
                  maxLines: short ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.label(
                    size: 12,
                    weight: FontWeight.w800,
                    spacing: 2,
                    height: 1.3,
                    color: ink.withValues(alpha: 0.78),
                  ),
                ),
                if (s.compare.isNotEmpty && h >= 400) ...[
                  const SizedBox(height: 6),
                  Opacity(
                    opacity: noteT,
                    child: Text(
                      s.compare,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(
                        size: 15,
                        weight: FontWeight.w600,
                        color: ink.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        SizedBox(height: short ? 8 : 14),
        Expanded(
          child: LayoutBuilder(
            builder: (context, area) {
              final avail = area.maxHeight;
              final tall = math.max(chipH, avail - _Bets.lane);
              final slabH = tall + (chipH - tall) * settle;
              final fieldH = math.max(
                0.0,
                avail - _Bets.lane - slabH - keyH,
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // The field the dots fill.
                  SizedBox(
                    height: fieldH,
                    child: fieldH < 1
                        ? null
                        : Semantics(
                            image: true,
                            label: s.eachLabel,
                            child: ExcludeSemantics(
                              child: RepaintBoundary(
                                child: _Field(
                                  scene: s,
                                  shown: counting ? s.dots * _count : 0,
                                  paper: 0,
                                  ink: ink,
                                ),
                              ),
                            ),
                          ),
                  ),
                  // The key to the dots.
                  SizedBox(
                    height: keyH,
                    child: keyH < 12
                        ? null
                        : Opacity(
                            opacity: settle,
                            child: ExcludeSemantics(
                              child: Align(
                                alignment: Alignment.bottomLeft,
                                child: Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: ink,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        s.eachLabel.toUpperCase(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppText.label(
                                          size: 12,
                                          weight: FontWeight.w800,
                                          color: ink.withValues(alpha: 0.72),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                  ),
                  // The lane for the truth's marker, then the bets.
                  _Bets(
                    scene: s,
                    ink: ink,
                    ground: ground,
                    slabHeight: slabH,
                    chipHeight: chipH,
                    settle: settle,
                    hint: _hint,
                    bet: bet,
                    hover: _hover,
                    landed: _landed,
                    calm: calm,
                    truth: counting ? s.stopOf(_value) : null,
                    guessLabel: context.l10n.sceneYourGuess.toUpperCase(),
                    truthLabel: context.l10n.sceneTruth,
                    tapHint: context.l10n.sceneTapToPick,
                    onTap: (dx, width) => _place(_chipAt(dx, width)),
                    onSlide: _slide,
                    onLift: () {
                      final i = _hover;
                      if (i != null) _place(i);
                    },
                    onPick: _place,
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        // The line that lands: how far off the bet was.
        SizedBox(
          height: noteH,
          child: Align(
            alignment: Alignment.topLeft,
            child: bet == null
                ? Row(
                    children: [
                      ExcludeSemantics(
                        child: AnimatedBuilder(
                          animation: _hint,
                          builder: (context, _) => Transform.translate(
                            offset: Offset(0, -3 * _hintBump(0)),
                            child: SizedBox.square(
                              dimension: 18,
                              child: CustomPaint(painter: _TapPainter(ink)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          context.l10n.sceneTapToPick,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(
                            size: 15,
                            weight: FontWeight.w700,
                            color: ink,
                          ),
                        ),
                      ),
                    ],
                  )
                : Semantics(
                    liveRegion: noteT > 0,
                    child: Opacity(
                      opacity: noteT,
                      child: Transform.translate(
                        offset: Offset(
                          0,
                          8 * (1 - Curves.easeOut.transform(noteT)),
                        ),
                        child: Text(
                          note,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(
                            size: 15,
                            weight: FontWeight.w600,
                            height: 1.3,
                            color: ink.withValues(alpha: 0.94),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );

    // Until the count lands, a tap in the scene belongs to the scene.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: _landed ? null : () {},
      child: column,
    );
  }

  /// The idle hint's lift for step [i]: a soft bump that runs along the
  /// steps from left to right, zero when the hint is at rest.
  double _hintBump(int i) => _Bets.bump(_hint.value, i);

  /// The largest size up to [max] at which [text] fits [width] on one line.
  static double _fit(String text, double width, double max) {
    double measure(double size) {
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: AppText.display(
            size: size,
            weight: FontWeight.w800,
            spacing: -size * 0.03,
          ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      final w = tp.width;
      tp.dispose();
      return w;
    }

    // Fraunces widens as its optical size drops, so the width is not
    // linear in the size: guess, then measure again where the guess lands.
    var size = max;
    for (var k = 0; k < 3; k++) {
      final w = measure(size);
      if (w <= width - 2) break;
      size = size * (width - 2) / w * 0.99;
    }
    return size.clamp(18.0, max);
  }
}

/// The bets as one row of slabs, and the lane above them where the truth's
/// marker travels. Before the bet the slabs are tall steps, each as high as
/// its order of magnitude, the figure set big at the top; once the bet is
/// placed they settle into a row of chips. One recogniser for the row: a
/// tap places a bet, a slide lights the slab under the finger and lifting
/// places it. The row also keeps horizontal drags from swiping the deck
/// away mid-bet.
class _Bets extends StatelessWidget {
  final CountScene scene;
  final Color ink;
  final Color ground;

  /// The tallest step's height now, from the full scene down to [chipHeight].
  final double slabHeight;
  final double chipHeight;

  /// 0 while the bets stand as steps, 1 once they are a row of chips.
  final double settle;

  /// The idle hint, running along the steps until the reader bets.
  final Animation<double> hint;
  final int? bet;
  final int? hover;
  final bool landed;

  /// Animations are off: chips change at once.
  final bool calm;

  /// Where the truth's marker is, in option steps (see [CountScene.stopOf]).
  final double? truth;
  final String guessLabel;
  final String truthLabel;
  final String tapHint;
  final void Function(double dx, double width) onTap;
  final void Function(Offset p, double width) onSlide;
  final VoidCallback onLift;
  final ValueChanged<int> onPick;

  const _Bets({
    required this.scene,
    required this.ink,
    required this.ground,
    required this.slabHeight,
    required this.chipHeight,
    required this.settle,
    required this.hint,
    required this.bet,
    required this.hover,
    required this.landed,
    required this.calm,
    required this.truth,
    required this.guessLabel,
    required this.truthLabel,
    required this.tapHint,
    required this.onTap,
    required this.onSlide,
    required this.onLift,
    required this.onPick,
  });

  static const lane = 28.0;
  static const _gap = 8.0;

  /// A bump that travels along the steps once per hint cycle: 0 at rest,
  /// up to 1 as it passes step [i].
  static double bump(double t, int i) {
    if (t <= 0 || t >= 1) return 0;
    final centre = 0.15 + i * 0.16;
    final d = (t - centre).abs() / 0.14;
    if (d >= 1) return 0;
    return 0.5 + 0.5 * math.cos(d * math.pi);
  }

  /// How tall each step stands, 0.5 to 1 of the tallest, by its order of
  /// magnitude among the bets.
  List<double> _steps() {
    final logs = [
      for (final o in scene.options)
        math.log(math.max(o.value.abs(), 1e-9)) / math.ln10,
    ];
    final positive = [
      for (var i = 0; i < logs.length; i++)
        if (scene.options[i].value > 0) logs[i],
    ];
    if (positive.length < 2) return List.filled(logs.length, 1.0);
    final lo = positive.reduce(math.min);
    final hi = positive.reduce(math.max);
    return [
      for (var i = 0; i < logs.length; i++)
        scene.options[i].value <= 0
            ? 0.42
            : hi - lo < 1e-9
            ? 1.0
            : 0.5 + 0.5 * (logs[i] - lo) / (hi - lo),
    ];
  }

  /// The label split for setting: the figure big, the word beside it
  /// small. The text reads as the label with its first space a line break.
  static (String, String) _lines(String label) {
    final i = label.indexOf(' ');
    if (i < 0) return (label, '');
    return (label.substring(0, i), label.substring(i + 1));
  }

  static bool _digits(String s) => s.contains(RegExp(r'\d'));

  /// One size for every figure, the largest at which each fits its slab.
  double _figureSize(double width, double max) {
    var size = max;
    for (final o in scene.options) {
      final (a, b) = _lines(o.label);
      for (final part in [a, b]) {
        if (part.isEmpty) continue;
        if (_digits(a) != _digits(b) && !_digits(part)) continue;
        final tp = TextPainter(
          text: TextSpan(
            text: part,
            style: AppText.display(
              size: size,
              weight: FontWeight.w800,
              spacing: -size * 0.02,
            ),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
        )..layout();
        if (tp.width > width) size = size * width / tp.width * 0.98;
        tp.dispose();
      }
    }
    return size.clamp(13.0, max);
  }

  @override
  Widget build(BuildContext context) {
    final n = scene.options.length;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final step = w / n;
        final slabW = step - _gap * (n - 1) / n;
        final steps = _steps();
        final tallFont = _figureSize(
          slabW - 12,
          math.min(34.0, slabHeight * 0.26),
        );
        final chipFont = math.min(tallFont, 19.0);
        final font = tallFont + (chipFont - tallFont) * settle;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapUp: bet == null ? (d) => onTap(d.localPosition.dx, w) : null,
          onPanStart: (d) => onSlide(d.localPosition, w),
          onPanUpdate: (d) => onSlide(d.localPosition, w),
          onPanEnd: (_) => onLift(),
          child: SizedBox(
            height: lane + slabHeight,
            child: AnimatedBuilder(
              animation: hint,
              builder: (context, _) => Stack(
                clipBehavior: Clip.none,
                children: [
                  // The lane: an eyebrow before the bet, the marker after.
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: lane,
                    child: truth == null
                        ? Align(
                            alignment: Alignment.topLeft,
                            child: Text(
                              guessLabel,
                              style: AppText.label(
                                size: 12,
                                weight: FontWeight.w800,
                                spacing: 2,
                                color: ink.withValues(alpha: 0.72),
                              ),
                            ),
                          )
                        : ExcludeSemantics(
                            child: CustomPaint(
                              painter: _LanePainter(
                                from: (bet! + 0.5) * step,
                                to: (truth! + 0.5) * step,
                                ink: ink,
                              ),
                            ),
                          ),
                  ),
                  if (truth != null) _marker(context, (truth! + 0.5) * step, w),
                  for (var i = 0; i < n; i++)
                    () {
                      final f = steps[i] + (1 - steps[i]) * settle;
                      final hi = math.max(chipHeight, slabHeight * f);
                      return Positioned(
                        left: i * (slabW + _gap),
                        width: slabW,
                        top: lane + slabHeight - hi,
                        height: hi,
                        child: _chip(i, font, bump(hint.value, i)),
                      );
                    }(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// The TRUTH pill riding the lane, its point on the exact place.
  Widget _marker(BuildContext context, double x, double width) {
    final style = AppText.label(
      size: 12,
      weight: FontWeight.w800,
      spacing: 1.4,
      color: ground,
    );
    final tp = TextPainter(
      text: TextSpan(text: truthLabel, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final pillW = tp.width + 20;
    tp.dispose();
    final left = (x - pillW / 2)
        .clamp(0.0, math.max(0.0, width - pillW))
        .toDouble();
    return Positioned(
      left: left,
      top: 0,
      width: pillW,
      height: 21,
      child: ExcludeSemantics(
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: ink,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(truthLabel, maxLines: 1, style: style),
        ),
      ),
    );
  }

  Widget _chip(int i, double font, double lift) {
    final o = scene.options[i];
    final mine = bet == i;
    final lit = hover == i;
    final right = landed && i == scene.nearest;
    final faded = bet != null && !mine && !right;
    final fg = mine ? ground : ink.withValues(alpha: faded ? 0.5 : 1);
    final fill = mine
        ? ink
        : ink.withValues(
            alpha: lit
                ? 0.26
                : right
                ? 0.24
                : faded
                ? 0.07
                : 0.12 + 0.12 * lift,
          );
    final (a, b) = _lines(o.label);
    final split = b.isNotEmpty && _digits(a) != _digits(b);
    final small = math.max(12.0, math.min(14.0, font * 0.55));
    TextStyle big(Color c) => AppText.display(
      size: font,
      weight: FontWeight.w800,
      height: 1.05,
      spacing: -font * 0.02,
      color: c,
    );
    final smallStyle = AppText.body(
      size: small,
      weight: FontWeight.w700,
      height: 1.25,
      color: fg.withValues(alpha: mine ? 0.85 : fg.a * 0.78),
    );
    final text = Text.rich(
      TextSpan(
        children: [
          if (!split)
            TextSpan(text: b.isEmpty ? a : '$a\n$b', style: big(fg))
          else if (_digits(a)) ...[
            TextSpan(text: a, style: big(fg)),
            TextSpan(text: '\n$b', style: smallStyle),
          ] else ...[
            TextSpan(text: '$a\n', style: smallStyle),
            TextSpan(text: b, style: big(fg)),
          ],
        ],
      ),
      maxLines: 2,
      textAlign: TextAlign.left,
    );
    // Tall, the figure sits at the top of its step; as a chip, centred.
    final align = Alignment.lerp(
      Alignment.topLeft,
      Alignment.centerLeft,
      settle,
    )!;
    return Semantics(
      button: true,
      enabled: bet == null,
      selected: mine,
      label: o.label,
      hint: bet == null ? tapHint : null,
      onTap: bet == null ? () => onPick(i) : null,
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: calm ? Duration.zero : const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.fromLTRB(
            7,
            10 - 4 * settle,
            4,
            10 - 4 * settle,
          ),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(18 - 2 * settle),
          ),
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              Align(
                alignment: align,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: text,
                ),
              ),
              if (right && !mine)
                Positioned(
                  right: 0,
                  top: 0,
                  child: SizedBox.square(
                    dimension: 14,
                    child: CustomPaint(painter: _TickPainter(ink)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A tick in the corner of the bet that held the truth.
class _TickPainter extends CustomPainter {
  final Color ink;
  _TickPainter(this.ink);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.1, h * 0.55)
        ..lineTo(w * 0.4, h * 0.85)
        ..lineTo(w * 0.92, h * 0.18),
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_TickPainter old) => old.ink != ink;
}

/// A fingertip pressing: a filled dot with a ring round it, the sign that
/// the thing beside it is for tapping.
class _TapPainter extends CustomPainter {
  final Color ink;
  _TapPainter(this.ink);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas.drawCircle(c, r, Paint()..color = ink.withValues(alpha: 0.22));
    canvas.drawCircle(c, r * 0.42, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_TapPainter old) => old.ink != ink;
}

/// A hairline from the reader's chip to the truth: the size of the miss.
class _LanePainter extends CustomPainter {
  final double from;
  final double to;
  final Color ink;
  _LanePainter({required this.from, required this.to, required this.ink});

  late final Paint _line = Paint()
    ..color = ink.withValues(alpha: 0.45)
    ..strokeWidth = 1.5
    ..strokeCap = StrokeCap.round;
  late final Paint _caret = Paint()..color = ink;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height - 3;
    canvas.drawLine(Offset(from, y - 4), Offset(from, y + 3), _line);
    canvas.drawLine(Offset(from, y), Offset(to, y), _line);
    // The marker's point, from the pill down to the chips.
    final caret = Path()
      ..moveTo(to - 5, 20)
      ..lineTo(to + 5, 20)
      ..lineTo(to, size.height + 1)
      ..close();
    canvas.drawPath(caret, _caret);
  }

  @override
  bool shouldRepaint(_LanePainter old) =>
      old.from != from || old.to != to || old.ink != ink;
}

/// The field: dot paper before the bet, then the dots filling it.
class _Field extends StatefulWidget {
  final CountScene scene;

  /// How many dots are out, fractional: the last one is still arriving.
  final double shown;

  /// How much of the faint dot paper still shows, 1 to 0.
  final double paper;
  final Color ink;
  const _Field({
    required this.scene,
    required this.shown,
    required this.paper,
    required this.ink,
  });

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  _Dots? _dots;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        final s = widget.scene;
        var d = _dots;
        if (d == null ||
            d.size != size ||
            d.count != s.dots ||
            d.arrange != s.arrange) {
          d = _dots = _Dots.lay(size, s.dots, s.arrange);
        }
        return CustomPaint(
          size: size,
          painter: _FieldPainter(
            dots: d,
            shown: widget.shown,
            paper: widget.paper,
            ink: widget.ink,
          ),
        );
      },
    );
  }
}

/// Where every dot goes, worked out once per size. Dots are stored in the
/// order they arrive, split into three shades by arrival (dot i is shade
/// i % 3), so a cloud has depth and any first k dots draw in three calls.
class _Dots {
  final Size size;
  final int count;
  final CountArrange arrange;
  final double radius;

  /// x, y pairs per shade, in arrival order.
  final List<Float32List> shades;

  /// The same, for every dot, in arrival order.
  final Float32List all;

  /// The faint dot paper.
  final Float32List paper;

  _Dots(
    this.size,
    this.count,
    this.arrange,
    this.radius,
    this.shades,
    this.all,
    this.paper,
  );

  static const alphas = [1.0, 0.72, 0.48];

  /// A cloud has depth; a grid is for counting, so every dot is whole ink.
  double alpha(int shade) => arrange == CountArrange.grid ? 1.0 : alphas[shade];

  factory _Dots.lay(Size size, int n, CountArrange arrange) {
    final w = math.max(1.0, size.width);
    final h = math.max(1.0, size.height);
    final rnd = math.Random(n * 31 + 7);
    final pts = <Offset>[];
    double r;
    if (n > 0) {
      var cols = math.max(1, (math.sqrt(n * w / h)).ceil());
      var rows = (n / cols).ceil();
      if (arrange == CountArrange.grid) {
        // Rows of ten, in reading order: a grid is for counting, and
        // people count by tens.
        cols = math.min(n, 10);
        rows = (n / cols).ceil();
        final cell = math.min(w / cols, h / rows);
        r = (cell * 0.32).clamp(1.0, 15.0);
        for (var i = 0; i < n; i++) {
          pts.add(
            Offset(((i % cols) + 0.5) * cell, ((i ~/ cols) + 0.5) * cell),
          );
        }
      } else {
        final cw = w / cols;
        final ch = h / rows;
        r = (math.min(cw, ch) * 0.3).clamp(1.0, 10.0);
        // Every cell of the full rows, and a random few of the top one.
        final cells = <(int, int, double)>[];
        for (var row = 0; row < rows; row++) {
          for (var c = 0; c < cols; c++) {
            cells.add((c, row, rnd.nextDouble()));
          }
        }
        final top = cells.where((e) => e.$2 == rows - 1).toList()..shuffle(rnd);
        final drop = cols * rows - n;
        final dropped = top.take(drop).toSet();
        final keep = cells.where((e) => !dropped.contains(e)).toList();
        // Arrival rises from the floor, ragged, like a filling glass.
        keep.sort((a, b) => (a.$2 + a.$3 * 2.5).compareTo(b.$2 + b.$3 * 2.5));
        // Jitter up to half a cell: neighbours may touch, which is what
        // keeps a cloud from reading as a grid.
        final jx = cw / 2;
        final jy = ch / 2;
        for (final (c, row, _) in keep) {
          pts.add(
            Offset(
              (c + 0.5) * cw + (rnd.nextDouble() * 2 - 1) * jx * 0.9,
              h - (row + 0.5) * ch + (rnd.nextDouble() * 2 - 1) * jy * 0.9,
            ),
          );
        }
      }
    } else {
      r = 4;
    }

    final all = Float32List(pts.length * 2);
    final shades = List.generate(
      3,
      (b) => Float32List(((pts.length - b + 2) ~/ 3) * 2),
    );
    for (var i = 0; i < pts.length; i++) {
      all[i * 2] = pts[i].dx;
      all[i * 2 + 1] = pts[i].dy;
      final sh = shades[i % 3];
      final j = i ~/ 3;
      sh[j * 2] = pts[i].dx;
      sh[j * 2 + 1] = pts[i].dy;
    }

    const gap = 16.0;
    final pc = math.max(1, (w / gap).floor());
    final pr = math.max(1, (h / gap).floor());
    final ox = (w - (pc - 1) * gap) / 2;
    final oy = (h - (pr - 1) * gap) / 2;
    final paper = Float32List(pc * pr * 2);
    for (var y = 0; y < pr; y++) {
      for (var x = 0; x < pc; x++) {
        final k = (y * pc + x) * 2;
        paper[k] = ox + x * gap;
        paper[k + 1] = oy + y * gap;
      }
    }
    return _Dots(size, n, arrange, r, shades, all, paper);
  }
}

class _FieldPainter extends CustomPainter {
  final _Dots dots;
  final double shown;
  final double paper;
  final Color ink;
  _FieldPainter({
    required this.dots,
    required this.shown,
    required this.paper,
    required this.ink,
  });

  final Paint _pts = Paint()..strokeCap = StrokeCap.round;
  final Paint _one = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    if (paper > 0.01 && dots.paper.isNotEmpty) {
      _pts
        ..color = ink.withValues(alpha: 0.17 * paper)
        ..strokeWidth = 2.4;
      canvas.drawRawPoints(PointMode.points, dots.paper, _pts);
    }
    final n = dots.count;
    if (n == 0 || shown <= 0) return;

    // The newest dots grow in over the last few percent; those before them
    // are whole and drawn three shades at a time.
    // [shown] runs to n; the arrivals run a window further, so that when
    // the count lands the last dot has landed too.
    final window = math.max(1.0, n * 0.05);
    final out = shown * (n + window) / n;
    final whole = (out - window).floor().clamp(0, n);
    final r = dots.radius;
    _pts.strokeWidth = r * 2;
    for (var b = 0; b < 3; b++) {
      final k = ((whole - b + 2) ~/ 3).clamp(0, dots.shades[b].length ~/ 2);
      if (k == 0) continue;
      _pts.color = ink.withValues(alpha: dots.alpha(b));
      canvas.drawRawPoints(
        PointMode.points,
        Float32List.sublistView(dots.shades[b], 0, k * 2),
        _pts,
      );
    }
    final last = out.ceil().clamp(0, n);
    for (var i = whole; i < last; i++) {
      final t = ((out - i) / window).clamp(0.0, 1.0);
      if (t <= 0) continue;
      final e = Curves.easeOutBack.transform(t);
      _one.color = ink.withValues(alpha: dots.alpha(i % 3) * t);
      canvas.drawCircle(
        Offset(dots.all[i * 2], dots.all[i * 2 + 1] + 6 * (1 - t)),
        r * e,
        _one,
      );
    }
  }

  @override
  bool shouldRepaint(_FieldPainter old) =>
      old.shown != shown ||
      old.paper != paper ||
      old.ink != ink ||
      !identical(old.dots, dots);
}
