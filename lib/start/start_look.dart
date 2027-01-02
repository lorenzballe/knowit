/// The pieces every page of the start is made of (lib/start/start_flow.dart):
/// one grid, one title always in the same place, one button always in the
/// same place, one light from above, and one glass to choose on. A page that
/// needs something else is the exception and draws it itself.
///
/// The start is black in both themes, as the first run always was: the light
/// falls from above as on the logo, white at first and then in the colours of
/// what the reader said (lib/start/start_hues.dart).
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';
import '../widgets/fit_text.dart';
import '../widgets/press_scale.dart';
import 'start_hues.dart';
import 'start_icons.dart';
import 'start_remote.dart';

/// The start's inks, on its black.
const Color kStartInk = Color(0xFFF2F1EC);
const Color kStartMuted = Color(0xFFA3A3AB);
const Color kStartFaint = Color(0xFF7E7E86);

/// A surface laid on the black, and one a step higher.
const Color kStartSurface = Color(0x0EFFFFFF);
const Color kStartRaised = Color(0x17FFFFFF);
const Color kStartLine = Color(0x14FFFFFF);

/// The ink on the white button.
const Color kStartOnInk = Color(0xFF131316);

/// The easing everything of the start comes in by.
const Cubic kStartEase = Cubic(0.16, 0.84, 0.3, 1);

/// The spring of what is picked.
const Cubic kStartSpring = Cubic(0.3, 1.5, 0.5, 1);

/// How much room the phone gives the pages.
enum StartRoom { small, middle, large }

/// The measures of this phone: three rooms, one grid.
class StartGeo {
  StartGeo.of(BuildContext context)
    : size = MediaQuery.sizeOf(context),
      inset = MediaQuery.paddingOf(context);

  final Size size;
  final EdgeInsets inset;

  double get _usable => size.height - inset.vertical;

  late final StartRoom room = _usable <= 664
      ? StartRoom.small
      : _usable <= 738
      ? StartRoom.middle
      : StartRoom.large;

  bool get small => room == StartRoom.small;

  /// [large] on a phone with room, [middle] and [small] on the others.
  T pick<T>(T large, {T? middle, required T small}) => switch (room) {
    StartRoom.small => small,
    StartRoom.middle => middle ?? large,
    StartRoom.large => large,
  };

  /// The side margin, widened on a tablet so the page keeps a phone's width.
  double get side {
    final double own = small ? 20 : 24;
    return math.max(own, (size.width - 430) / 2 + own);
  }

  /// Where the pages' titles begin.
  double get top => inset.top + (small ? 68 : 80);

  /// Above the phone's own bar at the foot, or its edge where it has none.
  double get low => math.max(inset.bottom, 4);

  /// Where the button stands.
  double get foot => low + 12;
  double get button => small ? 54 : 58;

  /// What a page leaves free at its foot, for the button.
  double get bottom => low + (small ? 84 : 92);
}

/// The one light of every page, from above as on the logo's A: white, and
/// once the reader has said something, the three colours of what they said.
class StartLight extends StatefulWidget {
  const StartLight({super.key, this.strength = 1, this.hues = const []});

  /// Dimmed where a page brings light of its own.
  final double strength;

  /// Its three colours, left to right; none, and it is white.
  final List<StartHue> hues;

  @override
  State<StartLight> createState() => _StartLightState();
}

class _StartLightState extends State<StartLight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
    value: 1,
  );
  late _Lit _from = _aim(), _to = _aim();

  /// The light asked for now.
  _Lit _aim() {
    final double colour = kStartColour.value / 100;
    final bool lit = widget.hues.length >= 3 && colour > 0;
    return _Lit(kStartLight.value / 100 * widget.strength * (lit ? 0.3 : 1), [
      for (int i = 0; i < 3; i++)
        lit
            ? (
                widget.hues[i].$1.withValues(
                  alpha: (0.66 * colour * widget.strength).clamp(0, 1),
                ),
                widget.hues[i].$2.withValues(
                  alpha: (0.36 * colour * widget.strength).clamp(0, 1),
                ),
              )
            : null,
    ]);
  }

  _Lit get _now =>
      _Lit.lerp(_from, _to, Curves.easeInOut.transform(_turn.value));

  @override
  void didUpdateWidget(StartLight old) {
    super.didUpdateWidget(old);
    final _Lit aim = _aim();
    if (aim == _to) return;
    _from = _now;
    _to = aim;
    _turn.forward(from: 0);
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: _turn,
      builder: (context, _) =>
          CustomPaint(size: Size.infinite, painter: _LightPainter(_now)),
    ),
  );
}

/// A light at one moment: how white, and its three colours.
@immutable
class _Lit {
  const _Lit(this.white, this.hues);

  final double white;
  final List<StartHue?> hues;

  /// From one light to another. A colour that was not there comes up in its
  /// own hue, never through grey.
  static _Lit lerp(_Lit a, _Lit b, double t) =>
      _Lit(a.white + (b.white - a.white) * t, [
        for (int i = 0; i < 3; i++)
          if ((a.hues[i], b.hues[i]) case (final StartHue x, final StartHue y))
            (Color.lerp(x.$1, y.$1, t)!, Color.lerp(x.$2, y.$2, t)!)
          else if (b.hues[i] case final StartHue y)
            _faint(y, t)
          else if (a.hues[i] case final StartHue x)
            _faint(x, 1 - t)
          else
            null,
      ]);

  static StartHue _faint(StartHue h, double k) =>
      (h.$1.withValues(alpha: h.$1.a * k), h.$2.withValues(alpha: h.$2.a * k));

  @override
  bool operator ==(Object other) =>
      other is _Lit && other.white == white && listEquals(other.hues, hues);

  @override
  int get hashCode => Object.hash(white, Object.hashAll(hues));
}

class _LightPainter extends CustomPainter {
  const _LightPainter(this.lit);

  final _Lit lit;

  /// An ellipse of light: its heart, half its height, its edge.
  static void _glow(
    Canvas canvas,
    Offset at,
    double rx,
    double ry,
    List<Color> colours,
    double half, {
    BlendMode blend = BlendMode.srcOver,
  }) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(rx / ry, 1)
      ..drawCircle(
        Offset.zero,
        ry,
        Paint()
          ..blendMode = blend
          ..shader = ui.Gradient.radial(Offset.zero, ry, colours, [0, half, 1]),
      )
      ..restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (lit.white > 0) {
      // Wider than the phone, its heart above the top edge.
      _glow(
        canvas,
        Offset(size.width / 2, -50),
        math.max(380, size.width * 0.97),
        280,
        [
          Color.fromRGBO(255, 255, 255, lit.white),
          Color.fromRGBO(255, 255, 255, lit.white * 0.35),
          const Color(0x00FFFFFF),
        ],
        0.48,
      );
    }
    final double rx = math.max(280, size.width * 0.72);
    final List<Offset> at = [
      const Offset(-50, 60),
      Offset(size.width / 2, 0),
      Offset(size.width + 50, 60),
    ];
    for (int i = 0; i < 3; i++) {
      final StartHue? h = lit.hues[i];
      if (h == null) continue;
      _glow(
        canvas,
        at[i],
        rx,
        310,
        [h.$1, h.$2, h.$2.withValues(alpha: 0)],
        0.46,
        blend: BlendMode.screen,
      );
    }
  }

  @override
  bool shouldRepaint(_LightPainter old) => old.lit != lit;
}

/// How a page is coming in or going out, for the pieces on it ([Rise]).
class StartMotion extends InheritedWidget {
  const StartMotion({
    super.key,
    required this.enter,
    required this.leave,
    required this.from,
    required this.to,
    required super.child,
  });

  /// 0 to 1 over [span]; done at 1.
  final Animation<double> enter;

  /// 0 to 1 as the page goes.
  final Animation<double> leave;

  /// Where its pieces come from, and where they go.
  final Offset from;
  final Offset to;

  /// The whole of the way in, in milliseconds.
  static const int span = 900;

  static StartMotion? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StartMotion>();

  @override
  bool updateShouldNotify(StartMotion old) =>
      old.enter != enter ||
      old.leave != leave ||
      old.from != from ||
      old.to != to;
}

/// One piece of a page coming in with it: the title first, then what is
/// under it, each a breath after the one before.
class Rise extends StatelessWidget {
  const Rise(this.order, {super.key, required this.child, this.after = 0});

  final int order;

  /// A wait of its own on top of its turn, in milliseconds.
  final int after;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final StartMotion? m = StartMotion.maybeOf(context);
    if (m == null) return child;
    final double wait =
        after + const [0.0, 30.0, 70.0, 110.0, 150.0][order.clamp(0, 4)];
    return AnimatedBuilder(
      animation: Listenable.merge([m.enter, m.leave]),
      child: child,
      builder: (context, child) {
        final double ms = m.enter.value * StartMotion.span - wait;
        final double shown = m.enter.isCompleted
            ? 1
            : Curves.ease.transform((ms / 340).clamp(0, 1));
        final double way = m.enter.isCompleted
            ? 0
            : 1 - kStartEase.transform((ms / 520).clamp(0, 1));
        final double gone = m.leave.value;
        final Offset at = m.from * way + m.to * Curves.easeIn.transform(gone);
        return Opacity(
          opacity: shown * (1 - (gone * 1.3).clamp(0, 1)),
          child: Transform.translate(offset: at, child: child),
        );
      },
    );
  }
}

/// A page's title: the serif, in the middle, on one line.
class StartTitle extends StatelessWidget {
  const StartTitle(this.text, {super.key, this.size, this.lines = 1});

  final String text;
  final double? size;
  final int lines;

  @override
  Widget build(BuildContext context) {
    final bool small = StartGeo.of(context).small;
    final double at = size ?? (small ? 27 : 30);
    return Semantics(
      header: true,
      child: FitText(
        text,
        maxLines: lines,
        minSize: at * 0.72,
        balanced: true,
        textAlign: TextAlign.center,
        style: AppText.display(
          size: at,
          height: small ? 32 / 27 : 1.2,
          spacing: -0.012 * at,
          color: kStartInk,
        ),
      ),
    );
  }
}

/// The line under it.
class StartSub extends StatelessWidget {
  const StartSub(this.text, {super.key, this.size});

  final String text;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final bool small = StartGeo.of(context).small;
    final double at = size ?? (small ? 15 : 16);
    return FitText(
      text,
      maxLines: 1,
      minSize: at - 2,
      balanced: true,
      textAlign: TextAlign.center,
      style: AppText.body(size: at, height: 22 / 16, color: kStartMuted),
    );
  }
}

/// A page of the start: its title and line where every page has them, and
/// the rest under them, as tall as the phone leaves. [needs] is the height
/// the rest cannot do without at the phone's own text size: a reader with
/// larger letters, or a phone smaller than any it was drawn for, scrolls
/// the page instead of finding it cut.
class StartPageFrame extends StatelessWidget {
  const StartPageFrame({
    super.key,
    required this.title,
    this.sub,
    required this.needs,
    this.bottom,
    required this.child,
  });

  /// The title and the line under it: words, or words that change as the
  /// page is read.
  final Widget title;
  final Widget? sub;
  final double needs;

  /// What the page leaves free at its foot, where it is not the button.
  final double? bottom;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final StartGeo geo = StartGeo.of(context);
    final double letters = MediaQuery.textScalerOf(context).scale(16) / 16;
    return Padding(
      padding: EdgeInsets.only(top: geo.top, bottom: bottom ?? geo.bottom),
      child: LayoutBuilder(
        builder: (context, box) {
          final double head = (sub == null ? 36 : 68) * letters;
          final double tall = math.max(
            box.maxHeight,
            head + needs * (0.55 + 0.45 * letters),
          );
          final Widget page = Padding(
            padding: EdgeInsets.symmetric(horizontal: geo.side),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Rise(0, child: title),
                if (sub != null) ...[
                  SizedBox(height: geo.small ? 6 : 9),
                  Rise(1, child: sub!),
                ],
                Expanded(child: child),
              ],
            ),
          );
          if (tall <= box.maxHeight + 0.5) return page;
          return SingleChildScrollView(
            child: SizedBox(height: tall, child: page),
          );
        },
      ),
    );
  }
}

/// The glass a choice stands on: a breath of white on the black, and lit
/// from above once it is picked ([lit], 0 to 1), in the colour of what it is
/// ([hue]) where it has one.
class StartGlass extends StatelessWidget {
  const StartGlass({
    super.key,
    this.lit = 0,
    this.radius = 20,
    this.strong = 1,
    this.hue,
    this.three,
    required this.child,
  });

  final double lit;
  final double radius;

  /// How strong the light is once lit: a small tile takes a stronger one
  /// than a whole row.
  final double strong;

  /// The colour it lights in; white with none.
  final StartHue? hue;

  /// Three colours from above instead of one, for an answer that opens.
  final List<StartHue>? three;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool colour = kStartColour.value > 0;
    return CustomPaint(
      painter: _GlassPainter(
        lit: lit,
        radius: radius,
        strong: strong,
        hue: colour ? hue : null,
        three: colour ? three : null,
      ),
      child: child,
    );
  }
}

class _GlassPainter extends CustomPainter {
  const _GlassPainter({
    required this.lit,
    required this.radius,
    required this.strong,
    required this.hue,
    required this.three,
  });

  final double lit;
  final double radius;
  final double strong;
  final StartHue? hue;
  final List<StartHue>? three;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect box = Offset.zero & size;
    final RRect shape = RRect.fromRectAndRadius(box, Radius.circular(radius));
    final bool coloured = hue != null || three != null;
    Color white(double rest, double on) => Color.fromRGBO(
      255,
      255,
      255,
      (rest + ((coloured ? rest : on * strong) - rest) * lit).clamp(0, 1),
    );
    if (coloured && lit > 0) {
      // What it throws under itself, never through itself.
      final Color glow = hue?.$1 ?? three![1].$1;
      canvas
        ..save()
        ..clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(box.inflate(80))
            ..addRRect(shape),
        )
        ..drawRRect(
          shape
              .shift(Offset(0, hue != null ? 20 : 30))
              .deflate(hue != null ? 18 : 30),
          Paint()
            ..color = glow.withValues(alpha: (hue != null ? 0.66 : 0.8) * lit)
            ..maskFilter = MaskFilter.blur(
              BlurStyle.normal,
              hue != null ? 20 : 27,
            ),
        )
        ..restore();
    }
    canvas.drawRRect(
      shape,
      Paint()
        ..shader = ui.Gradient.linear(
          box.topCenter,
          box.bottomCenter,
          [white(0.055, 0.15), white(0.055, 0.055), white(0.055, 0.055)],
          const [0, 0.62, 1],
        ),
    );
    if (lit > 0) {
      if (hue case final StartHue h) {
        canvas.drawRRect(
          shape,
          Paint()
            ..shader = ui.Gradient.linear(
              box.topCenter,
              box.bottomCenter,
              [
                h.$1.withValues(alpha: 0.74 * lit),
                h.$2.withValues(alpha: 0.50 * lit),
                h.$2.withValues(alpha: 0.38 * lit),
              ],
              const [0, 0.76, 1],
            ),
        );
      }
      if (three case final List<StartHue> t) {
        canvas
          ..save()
          ..clipRRect(shape)
          ..drawRect(
            box,
            Paint()..color = const Color(0xFF0D0D10).withValues(alpha: lit),
          );
        void glow(Offset at, double rx, double ry, StartHue h, double k) =>
            _LightPainter._glow(canvas, at, rx, ry, [
              h.$1.withValues(alpha: k * lit),
              h.$2.withValues(alpha: k * 0.54 * lit),
              h.$2.withValues(alpha: 0),
            ], 0.49);
        glow(Offset(size.width / 2, -50), size.width * 0.74, 200, t[1], 0.58);
        glow(Offset(size.width, -30), size.width * 0.64, 190, t[2], 0.62);
        glow(const Offset(0, -30), size.width * 0.64, 190, t[0], 0.62);
        canvas.restore();
      }
    }
    // The edge, brightest where the light falls on it.
    canvas.drawRRect(
      shape.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = ui.Gradient.linear(
          box.topCenter,
          Offset(box.center.dx, math.min(box.bottom, box.top + 40)),
          [
            Color.lerp(
              const Color(0x1CFFFFFF),
              Color.fromRGBO(255, 255, 255, (0.56 * strong).clamp(0, 0.9)),
              lit,
            )!,
            Color.lerp(
              const Color(0x14FFFFFF),
              hue?.$1.withValues(alpha: 0.78) ??
                  Color.fromRGBO(
                    255,
                    255,
                    255,
                    three != null ? 0.2 : (0.32 * strong).clamp(0, 1),
                  ),
              lit,
            )!,
          ],
        ),
    );
  }

  @override
  bool shouldRepaint(_GlassPainter old) =>
      old.lit != lit ||
      old.radius != radius ||
      old.strong != strong ||
      old.hue != hue ||
      !listEquals(old.three, three);
}

/// The mark of what is picked: a light disc with a check, or its number.
class StartTick extends StatelessWidget {
  const StartTick({
    super.key,
    required this.on,
    this.size = 24,
    this.number,
    this.disc = kStartInk,
    this.ink = Colors.black,
  });

  final bool on;
  final double size;
  final int? number;
  final Color disc;
  final Color ink;

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: on ? 1 : 0,
    duration: Duration(milliseconds: on ? 340 : 160),
    curve: on ? kStartSpring : Curves.easeIn,
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: disc, shape: BoxShape.circle),
      child: number == null
          ? StartSign('check', size: size * 0.58, ink: ink, weight: 3.2)
          : Text(
              '$number',
              textScaler: TextScaler.noScaling,
              style: AppText.body(
                size: 13,
                height: 1,
                weight: FontWeight.w700,
                color: ink,
              ),
            ),
    ),
  );
}

/// A tap on something of the start, with its press and its feel.
class StartTap extends StatelessWidget {
  const StartTap({
    super.key,
    required this.onTap,
    required this.child,
    this.label,
    this.picked,
  });

  final VoidCallback? onTap;
  final Widget child;

  /// What a screen reader says, where the words on it are not enough.
  final String? label;
  final bool? picked;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    selected: picked,
    label: label,
    excludeSemantics: label != null,
    onTap: onTap,
    child: PressScale(
      live: onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap!();
              },
        child: child,
      ),
    ),
  );
}

/// One answer on a line of its own: a mark, its name, a few words, and the
/// tick once it is the one.
class StartRow extends StatelessWidget {
  const StartRow({
    super.key,
    required this.sign,
    required this.title,
    required this.line,
    required this.picked,
    required this.dim,
    this.hue,
    required this.onTap,
  });

  final String sign;
  final String title;
  final String line;
  final bool picked;

  /// Its colour: its sign's while it waits, its glass's once picked.
  final StartHue? hue;

  /// Whether another is the one.
  final bool dim;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final StartGeo geo = StartGeo.of(context);
    return StartTap(
      picked: picked,
      onTap: onTap,
      child: AnimatedOpacity(
        opacity: dim ? 0.58 : 1,
        duration: const Duration(milliseconds: 300),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: picked ? 1 : 0),
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOut,
          builder: (context, lit, child) =>
              StartGlass(lit: lit, hue: hue, child: child!),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: geo.pick(72, small: 60)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  StartSign(
                    sign,
                    size: 23,
                    ink: picked
                        ? Colors.white
                        : kStartColour.value > 0 && hue != null
                        ? hue!.$1
                        : kStartInk.withValues(alpha: 0.88),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FitText(
                          title,
                          maxLines: 1,
                          minSize: 14,
                          style: AppText.body(
                            size: 17,
                            height: 22 / 17,
                            weight: FontWeight.w600,
                            color: kStartInk,
                          ),
                        ),
                        const SizedBox(height: 1),
                        FitText(
                          line,
                          maxLines: 1,
                          minSize: 12,
                          style: AppText.body(
                            size: 14,
                            height: 19 / 14,
                            color: picked && hue != null
                                ? const Color(0xD1FFFFFF)
                                : kStartMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  StartTick(on: picked),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A few values on one line, one of them chosen: a light slides under it.
class StartScale extends StatelessWidget {
  const StartScale({
    super.key,
    required this.names,
    this.under,
    required this.at,
    required this.onPick,
    required this.height,
    this.radius = 15,
    this.ground = const Color(0x12FFFFFF),
    this.size = 15,
    this.labels,
  });

  final List<String> names;

  /// A smaller word under each.
  final List<String>? under;

  /// Which one is chosen; none below zero.
  final int at;
  final ValueChanged<int> onPick;
  final double height;
  final double radius;
  final Color ground;
  final double size;

  /// What a screen reader says for each, where the word is not enough.
  final List<String>? labels;

  @override
  Widget build(BuildContext context) {
    final int n = names.length;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Container(
        height: height,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: ground,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: kStartLine),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (at >= 0)
              AnimatedAlign(
                alignment: AlignmentDirectional(
                  n < 2 ? 0 : -1 + 2 * at / (n - 1),
                  0,
                ),
                duration: const Duration(milliseconds: 420),
                curve: const Cubic(0.2, 0.9, 0.25, 1),
                child: FractionallySizedBox(
                  widthFactor: 1 / n,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: kStartInk,
                      borderRadius: BorderRadius.circular(radius - 4),
                    ),
                  ),
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < n; i++)
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: i == at,
                      label: labels?[i],
                      excludeSemantics: labels != null,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          if (i == at) return;
                          HapticFeedback.selectionClick();
                          onPick(i);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _word(names[i], i == at, size, FontWeight.w600),
                              if (under != null)
                                _word(
                                  under![i],
                                  i == at,
                                  12,
                                  FontWeight.w500,
                                  faint: true,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _word(
    String text,
    bool on,
    double size,
    FontWeight weight, {
    bool faint = false,
  }) => TweenAnimationBuilder<Color?>(
    tween: ColorTween(
      end: on
          ? (faint ? const Color(0xB3131316) : kStartOnInk)
          : (faint ? const Color(0xC8A3A3AB) : kStartMuted),
    ),
    duration: const Duration(milliseconds: 250),
    builder: (context, ink, _) => FitText(
      text,
      maxLines: 1,
      minSize: 11,
      textAlign: TextAlign.center,
      style: AppText.body(
        size: size,
        height: size >= 15 ? 19 / 15 : 1.25,
        weight: weight,
        color: ink,
      ),
    ),
  );
}

/// The one button of a page.
class StartButton extends StatelessWidget {
  const StartButton({
    super.key,
    required this.label,
    required this.onTap,
    this.quiet = false,
    this.leading,
    this.busy = false,
  });

  final String label;

  /// Null while there is nothing to go on with.
  final VoidCallback? onTap;

  /// A second way, beside or under the white one.
  final bool quiet;
  final Widget? leading;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final StartGeo geo = StartGeo.of(context);
    final bool live = onTap != null && !busy;
    final bool white = !quiet && (onTap != null || busy);
    final Color ink = white
        ? kStartOnInk
        : quiet
        ? kStartInk
        : kStartFaint;
    return Semantics(
      button: true,
      enabled: live,
      label: label,
      excludeSemantics: true,
      onTap: live ? onTap : null,
      child: PressScale(
        live: live,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: live
              ? () {
                  HapticFeedback.lightImpact();
                  onTap!();
                }
              : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            constraints: BoxConstraints(minHeight: geo.button),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: white ? kStartInk : kStartRaised,
              borderRadius: BorderRadius.circular(20),
            ),
            child: busy
                ? SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: ink,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (leading != null) ...[
                        leading!,
                        const SizedBox(width: 10),
                      ],
                      Flexible(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          child: FitText(
                            label,
                            key: ValueKey(label),
                            maxLines: 1,
                            minSize: 13,
                            textAlign: TextAlign.center,
                            style: AppText.body(
                              size: 17,
                              height: 22 / 17,
                              weight: FontWeight.w600,
                              color: ink,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// The button that is held rather than tapped: it fills with the flame's own
/// colours under the finger, and empties when it is let go.
class StartHold extends StatefulWidget {
  const StartHold({
    super.key,
    required this.label,
    required this.during,
    required this.nearly,
    required this.onHold,
    required this.onDone,
  });

  final String label;

  /// What it says while it is held, and near the end.
  final String during;
  final String nearly;

  /// How far the hold has come, 0 to 1, at every step of it.
  final ValueChanged<double> onHold;
  final VoidCallback onDone;

  @override
  State<StartHold> createState() => _StartHoldState();
}

class _StartHoldState extends State<StartHold>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hold =
      AnimationController(
          vsync: this,
          duration: Duration(milliseconds: kStartHold.value),
          reverseDuration: const Duration(milliseconds: 420),
        )
        ..addListener(() => widget.onHold(_hold.value))
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed && !_done) {
            _done = true;
            HapticFeedback.heavyImpact();
            widget.onDone();
          }
        });
  bool _done = false;
  int _beat = 0;

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  void _down() {
    if (_done) return;
    HapticFeedback.lightImpact();
    _beat = 0;
    _hold.forward();
  }

  void _up() {
    if (_done) return;
    _hold.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final StartGeo geo = StartGeo.of(context);
    return Semantics(
      button: true,
      label: widget.label,
      excludeSemantics: true,
      // A reader who cannot hold promises with a double tap.
      onTap: () {
        if (_done) return;
        _done = true;
        widget.onDone();
      },
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => _down(),
        onPointerUp: (_) => _up(),
        onPointerCancel: (_) => _up(),
        child: AnimatedBuilder(
          animation: _hold,
          builder: (context, _) {
            final double k = _hold.value;
            // A beat under the finger, quicker towards the end.
            final int beat = (k * k * 9).floor();
            if (beat > _beat && !_done) {
              _beat = beat;
              HapticFeedback.selectionClick();
            }
            final String words = k > 0.62
                ? widget.nearly
                : k > 0.02
                ? widget.during
                : widget.label;
            return Transform.scale(
              scale: 1 - 0.02 * k,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  constraints: BoxConstraints(minHeight: geo.button),
                  color: kStartInk,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: FractionallySizedBox(
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: k,
                          child: const ClipRect(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFFFFC93C),
                                    Color(0xFFFF7A1F),
                                    Color(0xFFF4381F),
                                  ],
                                  stops: [0, 0.55, 1],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                        child: FitText(
                          words,
                          maxLines: 1,
                          minSize: 13,
                          textAlign: TextAlign.center,
                          style: AppText.body(
                            size: 17,
                            height: 22 / 17,
                            weight: FontWeight.w600,
                            color: kStartOnInk,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// What the app does with an answer, said right above the button; the words
/// between the stars are set strong.
class StartEcho extends StatelessWidget {
  const StartEcho(this.text, {super.key});

  final String? text;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 420),
    reverseDuration: const Duration(milliseconds: 180),
    switchInCurve: kStartEase,
    transitionBuilder: (child, a) => FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.4),
          end: Offset.zero,
        ).animate(a),
        child: child,
      ),
    ),
    layoutBuilder: (now, before) =>
        Stack(alignment: Alignment.bottomCenter, children: [...before, ?now]),
    child: text == null
        ? const SizedBox(width: double.infinity)
        : _OneLine(text!, key: ValueKey(text)),
  );
}

/// [StartRich] on the lines it was written on: a size smaller where the
/// width asks for it, and only then on one more.
class _OneLine extends StatelessWidget {
  const _OneLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final TextScaler scaler = MediaQuery.textScalerOf(context);
      final int lines = '\n'.allMatches(text).length + 1;
      double size = 15;
      for (; size > 13; size -= 0.25) {
        final TextPainter words = TextPainter(
          text: StartRich.span(text, size, 1.4),
          textAlign: TextAlign.center,
          textDirection: Directionality.of(context),
          textScaler: scaler,
          maxLines: lines,
        )..layout(maxWidth: box.maxWidth);
        final bool fits = !words.didExceedMaxLines;
        words.dispose();
        if (fits) break;
      }
      return SizedBox(
        width: double.infinity,
        child: StartRich(text, size: size, height: size * 1.4),
      );
    },
  );
}

/// The largest size, from [style]'s down to [least], at which every one of
/// [names] stands in [lines] lines of [width] with its words whole: tiles
/// side by side speak in one voice.
double startOneSize(
  BuildContext context,
  Iterable<String> names,
  TextStyle style, {
  required double width,
  int lines = 1,
  double least = 12,
}) {
  final TextScaler scaler = MediaQuery.textScalerOf(context);
  final TextDirection way = Directionality.of(context);
  double size = style.fontSize!;
  for (final String name in names) {
    for (; size > least; size -= 0.25) {
      final TextStyle set = style.copyWith(fontSize: size);
      final TextPainter words = TextPainter(
        text: TextSpan(text: name, style: set),
        textDirection: way,
        textScaler: scaler,
        maxLines: lines,
      )..layout(maxWidth: width);
      final bool fits =
          !words.didExceedMaxLines &&
          FitText.wordsFit(name, set, scaler, way, width);
      words.dispose();
      if (fits) break;
    }
  }
  return size;
}

/// A line whose words between the stars are strong.
class StartRich extends StatelessWidget {
  const StartRich(
    this.text, {
    super.key,
    this.size = 15,
    this.height = 21,
    this.align = TextAlign.center,
  });

  final String text;
  final double size;
  final double height;
  final TextAlign align;

  /// The pieces of [text], the strong ones marked.
  static List<(String, bool)> pieces(String text) {
    final List<String> parts = text.split('*');
    return [
      for (int i = 0; i < parts.length; i++)
        if (parts[i].isNotEmpty) (parts[i], i.isOdd),
    ];
  }

  /// [text] as it is set at [size], [line] times as tall: what is drawn, and
  /// what is measured.
  static TextSpan span(String text, double size, double line) => TextSpan(
    style: AppText.body(size: size, height: line, color: kStartMuted),
    children: [
      for (final (String words, bool strong) in pieces(text))
        TextSpan(
          text: words,
          style: strong
              ? AppText.body(
                  size: size,
                  height: line,
                  weight: FontWeight.w600,
                  color: kStartInk,
                )
              : null,
        ),
    ],
  );

  @override
  Widget build(BuildContext context) =>
      Text.rich(span(text, size, height / size), textAlign: align);
}

/// A number, or a word, in the serif with the light falling on it.
class StartLit extends StatelessWidget {
  const StartLit(this.text, {super.key, required this.size, this.line = 1});

  final String text;
  final double size;
  final double line;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.srcIn,
    shaderCallback: (r) => const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Colors.white, Color(0x73FFFFFF)],
      stops: [0.22, 1],
    ).createShader(r),
    child: Text(
      text,
      maxLines: 1,
      textScaler: TextScaler.noScaling,
      style: AppText.display(
        size: size,
        height: line,
        spacing: -0.022 * size,
        color: Colors.white,
      ).copyWith(fontFeatures: const [FontFeature.liningFigures()]),
    ),
  );
}

/// A picture with the corner and the edge every picture of the start has.
class StartPicture extends StatelessWidget {
  const StartPicture({
    super.key,
    required this.width,
    required this.height,
    required this.radius,
    required this.child,
    this.shadow = true,
  });

  final double width;
  final double height;
  final double radius;
  final Widget child;
  final bool shadow;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    foregroundDecoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: const Color(0x24FFFFFF), width: 0.5),
    ),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      boxShadow: shadow
          ? const [
              BoxShadow(
                color: Color(0xCC000000),
                blurRadius: 22,
                offset: Offset(0, 12),
                spreadRadius: -8,
              ),
            ]
          : null,
    ),
    child: ClipRRect(borderRadius: BorderRadius.circular(radius), child: child),
  );
}
