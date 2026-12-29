/// The one surface every Astute question is drawn on: the sign-in sheet,
/// its waiting and its "You're in", the account offers, and — laid flat in
/// a page — the Where you live tile.
///
/// It is the reminder sheet's language (lib/widgets/notif_preprompt.dart)
/// made shared: a card floating a little above the bottom edge, the page's
/// own ground deepened by a soft tonal gradient, the subjects' colours as a
/// faint light at its top, a hairline rim that catches that light, and a
/// grabber. Never a flat black slab, never glass.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../remote/knobs.dart';
import '../theme.dart';
import 'brand_mark.dart';

/// The subjects' colours the sheets take their light from: the intro's
/// first scene, so the first sheet a reader sees is lit like the welcome.
const List<Color> kSheetGlow = [
  Color(0xFFFF2E9C),
  Color(0xFF2B4BFF),
  Color(0xFF00B083),
];

/// The ring of subject dots around the mark, in the wheel's order.
const List<Color> _kRing = [
  Color(0xFFFFE600),
  Color(0xFF00D451),
  Color(0xFF00D9D9),
  Color(0xFF2B5CFF),
  Color(0xFF9B5CFF),
  Color(0xFFFF00A8),
  Color(0xFFFF3B30),
  Color(0xFFFF7A1A),
];

/// Whether a sheet with a whole page's worth in it stands on the foot of the
/// screen, edge to edge (`sheet.whole`); off, it floats a little above it as
/// the small ones do.
const RemoteFlag kSheetWhole = RemoteFlag('sheet.whole', fallback: true);

/// The dim laid over the page under a sheet: the page stays there, darker.
Color sheetScrim(Palette p) =>
    Colors.black.withValues(alpha: p.isDark ? 0.62 : 0.42);

/// Raises [builder]'s sheet on the shared surface's terms.
Future<T?> showAstuteSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  elevation: 0,
  barrierColor: sheetScrim(context.p),
  builder: builder,
);

/// The two tones the surface is graded between, top to bottom.
(Color, Color) _ground(Palette p) => p.isDark
    ? (const Color(0xFF1C1C21), const Color(0xFF111114))
    : (const Color(0xFFFFFFFF), const Color(0xFFF8F6F1));

/// The floating sheet itself.
class AstuteSheet extends StatelessWidget {
  const AstuteSheet({
    super.key,
    required this.child,
    this.glow = kSheetGlow,
    this.bleed = false,
    this.whole = false,
  });

  final Widget child;

  /// The colours lighting its top, left to right.
  final List<Color> glow;

  /// Whether [child] begins at the very top, under the grabber: a sheet with
  /// a picture across its head does.
  final bool bleed;

  /// Whether it stands on the foot of the screen, edge to edge, its top
  /// corners alone round: a sheet that holds a page. Its [child] then keeps
  /// clear of the home bar itself ([SheetPage] does).
  final bool whole;

  static Widget _grabber(Color colour) => Center(
    child: Container(
      width: 36,
      height: 5,
      decoration: BoxDecoration(
        color: colour,
        borderRadius: BorderRadius.circular(3),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final double foot = math.max(MediaQuery.paddingOf(context).bottom, 12);
    return Padding(
      padding: whole
          ? EdgeInsets.zero
          : EdgeInsets.fromLTRB(10, 0, 10, foot - 4),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: whole ? 560 : 440),
          child: AstuteSurface(
            radius: 38,
            glow: glow,
            lift: true,
            grounded: whole,
            child: bleed
                ? Stack(
                    children: [
                      child,
                      Positioned(
                        top: 8,
                        left: 0,
                        right: 0,
                        child: IgnorePointer(
                          child: _grabber(const Color(0xB3FFFFFF)),
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 8),
                      _grabber(p.inkFaint.withValues(alpha: 0.45)),
                      Flexible(child: child),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// The surface without the sheet: graded ground, the light at its top,
/// the rim. [lift] floats it with a shadow, as a sheet; without it the
/// surface sits in a page.
class AstuteSurface extends StatelessWidget {
  const AstuteSurface({
    super.key,
    required this.child,
    this.radius = 24,
    this.glow = kSheetGlow,
    this.lift = false,
    this.glowHeight = 300,
    this.rim = true,
    this.grounded = false,
  });

  final Widget child;
  final double radius;
  final List<Color> glow;
  final bool lift;
  final double glowHeight;

  /// Whether the hairline rim is drawn: a sheet's edge against the page;
  /// a surface set in a page stands on its fill alone.
  final bool rim;

  /// Whether it stands on the screen's foot: round at the top alone, and its
  /// rim the line over it.
  final bool grounded;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final (Color top, Color bottom) = _ground(p);
    final BorderRadius r = grounded
        ? BorderRadius.vertical(top: Radius.circular(radius))
        : BorderRadius.circular(radius);
    final double a = p.isDark ? 0.2 : 0.11;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: [
          if (lift)
            BoxShadow(
              color: Colors.black.withValues(alpha: p.isDark ? 0.5 : 0.18),
              blurRadius: 40,
              offset: const Offset(0, 16),
            )
          else if (!p.isDark)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [top, bottom],
                  ),
                ),
              ),
            ),
            // The subjects' light: a soft bloom per colour across the top.
            for (int i = 0; i < glow.length; i++)
              Positioned(
                top: 0,
                height: glowHeight,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment(
                          glow.length == 1
                              ? 0
                              : -0.85 + 1.7 * i / (glow.length - 1),
                          -1.15,
                        ),
                        radius: 1.0,
                        colors: [
                          glow[i].withValues(alpha: a),
                          glow[i].withValues(alpha: a * 0.35),
                          glow[i].withValues(alpha: 0),
                        ],
                        stops: const [0, 0.45, 1],
                      ),
                    ),
                  ),
                ),
              ),
            child,
            // The rim: a hairline that is brightest where the light is.
            if (rim)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _Rim(
                      radius: radius,
                      dark: p.isDark,
                      grounded: grounded,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Rim extends CustomPainter {
  _Rim({required this.radius, required this.dark, this.grounded = false});

  final double radius;
  final bool dark;

  /// Only the line over the top: its sides and its foot are the screen's.
  final bool grounded;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: dark
            ? [
                Colors.white.withValues(alpha: 0.2),
                Colors.white.withValues(alpha: 0.05),
              ]
            : [Colors.white, Colors.black.withValues(alpha: 0.07)],
      ).createShader(rect);
    if (grounded) {
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(-1, 0.5, size.width + 1, size.height + 2),
          topLeft: Radius.circular(radius),
          topRight: Radius.circular(radius),
        ),
        paint,
      );
      return;
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(0.5), Radius.circular(radius)),
      paint,
    );
  }

  @override
  bool shouldRepaint(_Rim old) =>
      old.radius != radius || old.dark != dark || old.grounded != grounded;
}

/// A page on a sheet: [head] across its top, as tall as what is left lets it
/// be, between [least] and [most]; [body] whole where it fits, and under the
/// finger where it does not; [foot] always in view, clear of the home bar.
class SheetPage extends MultiChildRenderObjectWidget {
  SheetPage({
    super.key,
    required Widget head,
    required Widget body,
    required Widget foot,
    this.least = 150,
    this.most = 216,
  }) : super(
         children: [
           head,
           SingleChildScrollView(child: body),
           foot,
         ],
       );

  final double least;
  final double most;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSheetPage(least: least, most: most);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) => (renderObject as _RenderSheetPage)
    ..least = least
    ..most = most;
}

class _SheetPart extends ContainerBoxParentData<RenderBox> {}

class _RenderSheetPage extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SheetPart>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SheetPart> {
  _RenderSheetPage({required double least, required double most})
    : _least = least,
      _most = most;

  double _least;
  set least(double value) {
    if (value == _least) return;
    _least = value;
    markNeedsLayout();
  }

  double _most;
  set most(double value) {
    if (value == _most) return;
    _most = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SheetPart) child.parentData = _SheetPart();
  }

  @override
  void performLayout() {
    final RenderBox head = firstChild!;
    final RenderBox body = childAfter(head)!;
    final RenderBox foot = childAfter(body)!;
    final double width = constraints.maxWidth;
    final BoxConstraints free = BoxConstraints.tightFor(width: width);
    foot.layout(free, parentUsesSize: true);
    // What the head's own words take, and all of the body.
    head.layout(free, parentUsesSize: true);
    body.layout(free, parentUsesSize: true);
    final double room = constraints.maxHeight - foot.size.height;
    final double least = math.max(head.size.height, _least);
    final double top = math.max(
      least,
      math.min(_most, room - body.size.height),
    );
    head.layout(BoxConstraints.tightFor(width: width, height: top));
    final double under = math.max(0, room - top);
    if (body.size.height > under) {
      body.layout(
        BoxConstraints(minWidth: width, maxWidth: width, maxHeight: under),
        parentUsesSize: true,
      );
    }
    (body.parentData! as _SheetPart).offset = Offset(0, top);
    final double at = top + body.size.height;
    (foot.parentData! as _SheetPart).offset = Offset(0, at);
    size = constraints.constrain(Size(width, at + foot.size.height));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// Where the sheet's mark is.
enum EmblemState {
  /// At rest: the mark in its ring of subjects.
  idle,

  /// Something is under way: the ring turns, the mark breathes.
  waiting,

  /// Done: the ring opens out and the mark turns into a check.
  done,
}

/// The sheets' small header: the Astute mark in a ring of subject-colour
/// dots. Still where the reader asks for less motion.
class AstuteEmblem extends StatefulWidget {
  const AstuteEmblem({
    super.key,
    this.state = EmblemState.idle,
    this.size = 92,
  });

  final EmblemState state;
  final double size;

  /// How long the turn into the check takes.
  static const Duration doneTakes = Duration(milliseconds: 560);

  @override
  State<AstuteEmblem> createState() => _AstuteEmblemState();
}

class _AstuteEmblemState extends State<AstuteEmblem>
    with TickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  late final AnimationController _done = AnimationController(
    vsync: this,
    duration: AstuteEmblem.doneTakes,
    value: widget.state == EmblemState.done ? 1 : 0,
  );

  bool get _still => MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(AstuteEmblem old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) _sync();
  }

  void _sync() {
    if (widget.state == EmblemState.waiting && !_still) {
      if (!_spin.isAnimating) _spin.repeat();
    } else {
      _spin.stop();
    }
    if (widget.state == EmblemState.done) {
      _still ? _done.value = 1 : _done.forward();
    } else {
      _done.value = 0;
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    _done.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final double s = widget.size;
    final double mark = s * 0.56;
    return ExcludeSemantics(
      child: SizedBox(
        width: s,
        height: s,
        child: AnimatedBuilder(
          animation: Listenable.merge([_spin, _done]),
          builder: (context, _) {
            final double t = _spin.value;
            final double d = _done.value;
            final double dEase = Curves.easeOutCubic.transform(d);
            final double breath = widget.state == EmblemState.waiting
                ? 0.5 - 0.5 * math.cos(t * 2 * math.pi * 2)
                : 0;
            final double pop = Curves.easeOutBack.transform(
              ((d - 0.25) / 0.75).clamp(0.0, 1.0),
            );
            return Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // A soft light under it.
                Container(
                  width: s * (0.95 + 0.1 * breath),
                  height: s * (0.95 + 0.1 * breath),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Color.lerp(
                          const Color(0xFF7A5CFF),
                          const Color(0xFF00C98D),
                          dEase,
                        )!.withValues(alpha: p.isDark ? 0.3 : 0.16),
                        const Color(0x007A5CFF),
                      ],
                    ),
                  ),
                ),
                CustomPaint(
                  size: Size.square(s),
                  painter: _Ring(
                    turn: t,
                    open: dEase,
                    waiting: widget.state == EmblemState.waiting,
                  ),
                ),
                Opacity(
                  opacity: (1 - d * 1.6).clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: 1 + 0.05 * breath,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(mark * 0.24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: p.isDark ? 0.45 : 0.14,
                            ),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(mark * 0.24),
                        child: BrandMark(size: mark),
                      ),
                    ),
                  ),
                ),
                if (d > 0.25)
                  Transform.scale(
                    scale: 0.5 + 0.5 * pop,
                    child: Container(
                      width: mark,
                      height: mark,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: p.isDark
                            ? const Color(0xFF00C98D)
                            : const Color(0xFF00A877),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00C98D)
                                .withValues(alpha: 0.35),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: mark * 0.6,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The eight subject dots on their circle; turning while it waits, opening
/// out and fading as it is done.
class _Ring extends CustomPainter {
  _Ring({required this.turn, required this.open, required this.waiting});

  final double turn;
  final double open;
  final bool waiting;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.width * (0.44 + 0.12 * open);
    final double fade = (1 - open).clamp(0.0, 1.0);
    for (int i = 0; i < _kRing.length; i++) {
      final double a = -math.pi / 2 + 2 * math.pi * (i / _kRing.length + turn);
      // While it waits, a wave of size travels round the ring.
      double grow = 1;
      if (waiting) {
        final double phase = (i / _kRing.length - turn) % 1;
        grow = 0.75 + 0.5 * math.pow(math.cos(phase * math.pi), 8);
      }
      final double dot = size.width * 0.032 * grow;
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * r,
        dot,
        Paint()..color = _kRing[i].withValues(alpha: 0.95 * fade),
      );
    }
  }

  @override
  bool shouldRepaint(_Ring old) =>
      old.turn != turn || old.open != open || old.waiting != waiting;
}

/// The place sheets' and the Where you live tile's small header: a little
/// map — a few streets, a river, a park — with the pin standing on it.
class PlaceGlyph extends StatelessWidget {
  const PlaceGlyph({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: p.isDark ? 0.4 : 0.1),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size * 0.28),
          child: CustomPaint(
            size: Size.square(size),
            painter: _Map(dark: p.isDark),
          ),
        ),
      ),
    );
  }
}

class _Map extends CustomPainter {
  _Map({required this.dark});

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final Rect rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xFF1F2A2A), Color(0xFF15181F)]
              : const [Color(0xFFEFF5EC), Color(0xFFE6ECF2)],
        ).createShader(rect),
    );
    // A park.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.06, w * 0.56, w * 0.3, w * 0.3),
        Radius.circular(w * 0.08),
      ),
      Paint()
        ..color = const Color(0xFF00D451).withValues(alpha: dark ? 0.3 : 0.28),
    );
    // A river, across.
    final Path river = Path()
      ..moveTo(-w * 0.1, w * 0.3)
      ..cubicTo(w * 0.3, w * 0.12, w * 0.55, w * 0.5, w * 1.1, w * 0.36);
    canvas.drawPath(
      river,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.1
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF00A6FF).withValues(alpha: dark ? 0.45 : 0.35),
    );
    // Streets.
    final Paint street = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.035
      ..strokeCap = StrokeCap.round
      ..color = dark
          ? Colors.white.withValues(alpha: 0.16)
          : Colors.white.withValues(alpha: 0.95);
    canvas.drawLine(Offset(w * 0.45, 0), Offset(w * 0.62, w), street);
    canvas.drawLine(Offset(0, w * 0.72), Offset(w, w * 0.62), street);
    canvas.drawLine(Offset(w * 0.15, 0), Offset(w * 0.08, w * 0.5), street);
    // The pin's shadow on the ground, then the pin.
    final Offset foot = Offset(w * 0.56, w * 0.7);
    canvas.drawOval(
      Rect.fromCenter(center: foot, width: w * 0.24, height: w * 0.08),
      Paint()..color = Colors.black.withValues(alpha: dark ? 0.45 : 0.16),
    );
    final double r = w * 0.15;
    final Offset head = Offset(foot.dx, foot.dy - r * 2.1);
    final Path pin = Path()
      ..moveTo(foot.dx, foot.dy)
      ..quadraticBezierTo(
        foot.dx - r * 0.55,
        head.dy + r * 1.1,
        head.dx - r,
        head.dy + r * 0.15,
      )
      ..arcToPoint(
        Offset(head.dx + r, head.dy + r * 0.15),
        radius: Radius.circular(r),
        largeArc: true,
      )
      ..quadraticBezierTo(
        foot.dx + r * 0.55,
        head.dy + r * 1.1,
        foot.dx,
        foot.dy,
      )
      ..close();
    canvas.drawPath(
      pin,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFF3D7F), Color(0xFFFF2D5F)],
        ).createShader(Rect.fromCircle(center: head, radius: r * 2)),
    );
    canvas.drawCircle(head, r * 0.4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_Map old) => old.dark != dark;
}
