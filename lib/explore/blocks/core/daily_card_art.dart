/// What the day's large card (daily_card_block.dart) is drawn with: its
/// frame, its words and button, and the picture each kind has — a photo
/// that breathes, a field of dots that lights up, a diamond that turns.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../data/card_pages.dart' show kCardsBase;
import '../../../data/topics.dart' show inkOn;
import '../../../theme.dart';
import '../../../widgets/web/card_thumb.dart';
import 'daily_card_block.dart';

/// The picture [ref] (`daily/p-curie.webp`), from the site or the phone.
ImageProvider dailyImage(String ref) =>
    CardThumb.image(Uri.parse(kCardsBase).resolve(ref));

/// Draws [builder] again as time goes, 0 to 1, over and over or once. It
/// starts the first time it is painted, rests while nobody sees it, and
/// stands at [still] for a reader who asked for less motion or when the
/// server stands the pictures still (`daily.motion`).
class Living extends StatefulWidget {
  const Living({
    super.key,
    required this.period,
    required this.builder,
    this.once = false,
    this.still = 0,
  });

  final Duration period;
  final bool once;
  final double still;
  final Widget Function(BuildContext context, double t) builder;

  @override
  State<Living> createState() => _LivingState();
}

class _LivingState extends State<Living> with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: widget.period,
  )..addListener(_tick);

  int _ticks = 0, _paintedAt = 0;
  bool _calm = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _calm = MediaQuery.disableAnimationsOf(context) || kDailyMotion.value == 0;
    if (_calm) _clock.stop();
  }

  void _tick() {
    // Unseen for a few frames: no more of them, until it is painted again.
    if (_clock.isAnimating && ++_ticks - _paintedAt > 3) _clock.stop();
  }

  void _painted() {
    _paintedAt = _ticks;
    if (_calm || _clock.isAnimating || (widget.once && _clock.isCompleted)) {
      return;
    }
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _calm || _clock.isAnimating) return;
      if (!widget.once) {
        _clock.repeat();
      } else if (!_clock.isCompleted) {
        _clock.forward();
      }
    });
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _Seen(_clock, _painted),
      child: AnimatedBuilder(
        animation: _clock,
        builder: (context, _) =>
            widget.builder(context, _calm ? widget.still : _clock.value),
      ),
    ),
  );
}

/// Paints nothing, and says when it does.
class _Seen extends CustomPainter {
  _Seen(Listenable clock, this.onPaint) : super(repaint: clock);

  final VoidCallback onPaint;

  @override
  void paint(Canvas canvas, Size size) => onPaint();

  @override
  bool shouldRepaint(_Seen old) => false;
}

/// The card's own shape: a picture over its top, its words at its foot. It
/// grows with the reader's text rather than cut a word.
class DailyFrame extends StatelessWidget {
  const DailyFrame({
    super.key,
    required this.ground,
    required this.art,
    required this.children,
    this.scrim,
    this.glow,
    this.artShare = .84,
    this.middle = false,
  });

  final Color ground;
  final Widget art;
  final List<Widget> children;

  /// The colour the picture sinks into under the words.
  final Color? scrim;

  /// A light behind the picture.
  final Color? glow;

  /// How much of the card's height the picture has.
  final double artShare;
  final bool middle;

  /// The way a picture sinks into [sink], [from] as far down as it starts.
  static Gradient sinking(Color sink, {double from = 0}) => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      sink.withValues(alpha: 0),
      sink.withValues(alpha: .8),
      sink.withValues(alpha: .96),
      sink,
    ],
    stops: [
      for (final double s in const [0, .4, .62, .8]) from + s * (1 - from),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final double height = kDailyHeight.value.toDouble();
    final Color? sink = scrim;
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: ground,
          gradient: glow == null
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.lerp(ground, Colors.white, .09)!,
                    ground,
                    Color.lerp(ground, Colors.black, .14)!,
                  ],
                )
              : RadialGradient(
                  center: const Alignment(0, -.36),
                  radius: .95,
                  colors: [
                    Color.lerp(glow, Colors.black, .12)!,
                    Color.lerp(glow, Colors.black, .58)!,
                    ground,
                  ],
                  stops: const [0, .5, 1],
                ),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: height * artShare,
                child: ExcludeSemantics(child: art),
              ),
              // Over a picture the words bring their own dark with them, so
              // it reaches as high as they do; under one they start where it
              // ends, and the card grows.
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                  24,
                  sink == null ? height * artShare : 110,
                  24,
                  24,
                ),
                decoration: sink == null
                    ? null
                    : BoxDecoration(gradient: sinking(sink)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: middle
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: children,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The narrowest [text] goes on as few lines as it can: lines of a
/// length, and never a last word left alone.
double evenWidth(
  BuildContext context,
  String text,
  TextStyle style,
  double most,
) {
  if (!most.isFinite) return most;
  final TextPainter p = TextPainter(
    text: TextSpan(
      text: text,
      style: DefaultTextStyle.of(context).style.merge(style),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.maybeLocaleOf(context),
  )..layout(maxWidth: most);
  final int lines = p.computeLineMetrics().length;
  double low = most / 2, high = lines > 1 ? most : p.width + 1;
  if (lines > 1) {
    while (high - low > 2) {
      final double mid = (low + high) / 2;
      p.layout(maxWidth: mid);
      // A word broken in two would be a line more, never fewer.
      if (p.computeLineMetrics().length <= lines && p.width <= mid) {
        high = mid;
      } else {
        low = mid;
      }
    }
  }
  p.dispose();
  return math.min(most, high + 1);
}

/// The card's headline, in the app's serif.
class DailyTitle extends StatelessWidget {
  const DailyTitle(
    this.text, {
    super.key,
    required this.size,
    this.align = TextAlign.start,
    this.color = Colors.white,
  });

  final String text;
  final double size;
  final TextAlign align;
  final Color color;

  static const double leading = 1.09;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = AppText.display(
      size: size,
      weight: FontWeight.w600,
      height: leading,
      spacing: -size * .027,
      color: color,
    );
    return LayoutBuilder(
      builder: (context, box) => SizedBox(
        width: align == TextAlign.center ? box.maxWidth : null,
        child: Align(
          alignment: align == TextAlign.center
              ? Alignment.topCenter
              : AlignmentDirectional.topStart,
          widthFactor: 1,
          heightFactor: 1,
          child: SizedBox(
            width: evenWidth(context, text, style, box.maxWidth),
            child: Text(text, textAlign: align, style: style),
          ),
        ),
      ),
    );
  }
}

/// The card's one button: a white pill, or a quiet one beside it.
class DailyButton extends StatelessWidget {
  const DailyButton(
    this.label, {
    super.key,
    required this.onTap,
    this.quiet = false,
    this.onPage = false,
    this.wide = 12,
  });

  final String label;
  final VoidCallback onTap;
  final bool quiet;

  /// Whether it stands on the page rather than on a card: then it is the
  /// page's own reverse, ink on paper and paper on the night.
  final bool onPage;

  /// The room beside its word.
  final double wide;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        padding: EdgeInsets.symmetric(horizontal: wide, vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: quiet
              ? Colors.white.withValues(alpha: .2)
              : onPage
              ? context.p.inverse
              : const Color(0xFFF2F1EC),
          borderRadius: BorderRadius.circular(27),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppText.body(
            size: 16.5,
            weight: FontWeight.w700,
            height: 1.15,
            spacing: -.2,
            color: quiet
                ? Colors.white
                : onPage
                ? context.p.onInverse
                : const Color(0xFF0A0A0C),
          ),
        ),
      ),
    ),
  );
}

/// The face of the person of the day, on the card and at the head of the
/// page it opens. One grows into the other whole: the picture from the size
/// it had, the words of one going as those of the other come. Flown alone,
/// the picture passed over the words, which were gone until it landed (owner,
/// 24 December 2026).
class PersonFace extends StatelessWidget {
  const PersonFace({
    super.key,
    required this.tag,
    required this.image,
    required this.tall,
    required this.corners,
    required this.sink,
    required this.fade,
    required this.words,
    required this.type,
    this.under = 0,
    required this.child,
  });

  final String tag, image;

  /// How tall the picture stands, from the top.
  final double tall;
  final double corners;

  /// The colour the picture sinks into, and the way it does.
  final Color sink;
  final Gradient fade;

  /// Its words, along the foot, [_pad] from the edges; the size of its
  /// title, and how much stands under it.
  final Widget words;
  final double type, under;
  final Widget child;

  /// How near each card's breathing picture last stood, so it flies from
  /// there and not from rest.
  static final Map<String, double> near = {};
  static const Alignment nearTo = Alignment(0, -.3);

  @override
  Widget build(BuildContext context) => Hero(
    tag: tag,
    createRectTween: (a, b) => RectTween(begin: a, end: b),
    flightShuttleBuilder: _fly,
    child: Material(type: MaterialType.transparency, child: child),
  );

  static const double _pad = 24;

  /// How tall a title's line is laid at this size: in whole points, so not
  /// quite as the sizes are to each other.
  static double _line(double type) =>
      (type * DailyTitle.leading).roundToDouble();

  static PersonFace _of(BuildContext hero) =>
      hero.findAncestorWidgetOfExactType<PersonFace>()!;

  static Widget _fly(
    BuildContext context,
    Animation<double> route,
    HeroFlightDirection way,
    BuildContext from,
    BuildContext to,
  ) {
    final bool push = way == HeroFlightDirection.push;
    final PersonFace card = _of(push ? from : to), page = _of(push ? to : from);
    double wide(BuildContext c) =>
        (c.findRenderObject()! as RenderBox).size.width;
    final double cardWide = wide(push ? from : to);
    final double pageWide = wide(push ? to : from);
    // The two titles lie on each other the whole way, line on line, both the
    // size between theirs: one title that grows, never two.
    Widget words(
      PersonFace f,
      double width,
      double type,
      double line,
      double foot,
      double shown,
    ) => Positioned(
      left: _pad,
      bottom: foot - f.under * line / _line(f.type),
      width: width - _pad * 2,
      child: Opacity(
        opacity: shown.clamp(0.0, 1.0),
        child: Transform.scale(
          scaleX: type / f.type,
          scaleY: line / _line(f.type),
          alignment: Alignment.bottomLeft,
          child: f.words,
        ),
      ),
    );
    return Material(
      type: MaterialType.transparency,
      child: AnimatedBuilder(
        animation: route,
        builder: (context, _) {
          final double t = route.value;
          final double at = Curves.fastOutSlowIn.transform(t);
          final double type = card.type + (page.type - card.type) * at;
          final double line =
              _line(card.type) + (_line(page.type) - _line(card.type)) * at;
          final double foot =
              _pad + card.under + (page.under - card.under) * at;
          return ClipRRect(
            borderRadius: BorderRadius.circular(
              card.corners + (page.corners - card.corners) * at,
            ),
            child: ColoredBox(
              color: Color.lerp(card.sink, page.sink, at)!,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: card.tall + (page.tall - card.tall) * at,
                    child: ClipRect(
                      child: Transform.scale(
                        scale: 1 + ((near[card.tag] ?? 1) - 1) * (1 - at),
                        alignment: nearTo,
                        child: DailyPhoto(image: card.image, moves: false),
                      ),
                    ),
                  ),
                  Opacity(
                    opacity: 1 - at,
                    child: DecoratedBox(
                      decoration: BoxDecoration(gradient: card.fade),
                    ),
                  ),
                  Opacity(
                    opacity: at,
                    child: DecoratedBox(
                      decoration: BoxDecoration(gradient: page.fade),
                    ),
                  ),
                  // The one going fades under the one come whole, so
                  // neither is ever seen through.
                  words(card, cardWide, type, line, foot, 1 - (t - .3) / .2),
                  words(page, pageWide, type, line, foot, t / .3),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A photo or a painting from the card's top, drawing slowly nearer and
/// away again; the card's own colour until it comes, and if it does not.
class DailyPhoto extends StatelessWidget {
  const DailyPhoto({
    super.key,
    required this.image,
    this.tag,
    this.moves = true,
    this.focus = 0,
  });

  final String image;
  final String? tag;
  final bool moves;

  /// Where across the picture to look when it is wider than its frame, -1 to
  /// 1.
  final double focus;

  @override
  Widget build(BuildContext context) {
    if (image.isEmpty) return const SizedBox.expand();
    final Widget picture = Image(
      image: dailyImage(image),
      fit: BoxFit.cover,
      alignment: Alignment(focus, -1),
      width: double.infinity,
      height: double.infinity,
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, sync) => sync
          ? child
          : AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: const Duration(milliseconds: 420),
              child: child,
            ),
      errorBuilder: (_, _, _) => const SizedBox.expand(),
    );
    if (!moves) return picture;
    return ClipRect(
      child: Living(
        period: const Duration(seconds: 26),
        builder: (context, t) {
          final double near = 1 + .06 * math.pow(math.sin(math.pi * t), 2);
          if (tag case final String tag) PersonFace.near[tag] = near;
          return Transform.scale(
            scale: near,
            alignment: PersonFace.nearTo,
            child: picture,
          );
        },
      ),
    );
  }
}

/// The picture of a figure: one the document names (the Moon), or a dot
/// for every part of the whole, the part it speaks of lighting up from the
/// middle.
class NumberArt extends StatelessWidget {
  const NumberArt({
    super.key,
    required this.item,
    this.tag,
    this.ground,
    this.onPaper = false,
  });

  final DailyItem item;
  final String? tag;

  /// The colour of the dots not lit; white on a coloured card.
  final Color? ground;

  /// Whether the marks stand on the light page: the lit ones are then ink on
  /// a disc of their colour, which alone would fade into the paper.
  final bool onPaper;

  static String? _shape(Object? v) =>
      v is String && (v == 'bottle' || kDailyShapes.containsKey(v)) ? v : null;

  @override
  Widget build(BuildContext context) {
    if (item.text('image') case final String image) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 6),
        child: Living(
          period: const Duration(seconds: 16),
          builder: (context, t) => Transform.translate(
            offset: Offset(0, 4 * math.sin(2 * math.pi * t)),
            child: Transform.rotate(
              angle: .035 * math.sin(2 * math.pi * t),
              child: Image(
                image: dailyImage(image),
                fit: BoxFit.contain,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      );
    }
    final Object? raw = item.json['dots'];
    final Map<Object?, Object?> dots = raw is Map ? raw : const {};
    int of(String key, int fallback, int most) {
      final Object? v = dots[key];
      return v is num ? v.toInt().clamp(0, most) : fallback;
    }

    final int count = math.max(1, of('count', 100, 1500));
    // Seconds the lit ones take to come, for a figure that is a pace: 250
    // births a minute light up over a minute.
    final int pace = of('pace', 0, 120);
    return Living(
      once: true,
      still: 1,
      period: pace > 0
          ? Duration(seconds: pace)
          : const Duration(milliseconds: 2600),
      builder: (context, t) => CustomPaint(
        size: Size.infinite,
        painter: DotsPainter(
          count: count,
          lit: math.min(count, of('lit', 0, 1500)),
          t: t,
          colour: item.colour('accent', const Color(0xFFFFE600)),
          paced: pace > 0,
          ground: ground ?? Colors.white,
          onPaper: onPaper,
          shape: _shape(dots['shape']),
          litShape: _shape(dots['litShape']),
        ),
      ),
    );
  }
}

/// What a mark of a figure stands for: a person, a bottle, a coin. Named by
/// the document (`dots.shape`, and `dots.litShape` for the ones that light);
/// a name this build has not got is a dot.
const Map<String, IconData> kDailyShapes = {
  'person': Icons.person_rounded,
  'baby': Icons.child_friendly_rounded,
  'coin': Icons.paid_rounded,
  'rocket': Icons.rocket_launch_rounded,
  'food': Icons.restaurant_rounded,
  'truck': Icons.local_shipping_rounded,
  'cake': Icons.cake_rounded,
  'recycle': Icons.recycling_rounded,
};

/// [count] marks in a sunflower's order, [lit] of them in [colour].
class DotsPainter extends CustomPainter {
  DotsPainter({
    required this.count,
    required this.lit,
    required this.t,
    required this.colour,
    this.paced = false,
    this.ground = Colors.white,
    this.onPaper = false,
    this.shape,
    this.litShape,
  });

  final int count, lit;
  final double t;
  final Color colour, ground;
  final bool paced, onPaper;
  final String? shape, litShape;

  static const double _golden = 2.399963229728653;

  /// The glyphs drawn before, by name, size and colour: hundreds of marks a
  /// frame are a handful of these.
  static final Map<(String, int, int), TextPainter> _glyphs = {};

  void _mark(Canvas canvas, String? name, Offset at, double size, Color c) {
    if (name == 'bottle') {
      canvas.drawPath(_bottle(at, size), Paint()..color = c);
      return;
    }
    final IconData? icon = kDailyShapes[name];
    if (icon == null) {
      canvas.drawCircle(at, size * .3, Paint()..color = c);
      return;
    }
    // Sixteen strengths of a colour are as many as the eye tells apart.
    final Color flat = c.withValues(alpha: (c.a * 16).round() / 16);
    if (_glyphs.length > 400) _glyphs.clear();
    final TextPainter glyph = _glyphs.putIfAbsent(
      (name!, (size * 4).round(), flat.toARGB32()),
      () => TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
            fontFamily: icon.fontFamily,
            package: icon.fontPackage,
            fontSize: size,
            height: 1,
            color: flat,
          ),
        ),
      )..layout(),
    );
    glyph.paint(canvas, at - Offset(glyph.width / 2, glyph.height / 2));
  }

  static Path _bottle(Offset at, double size) {
    final double h = size * .92, w = size * .36;
    final double top = at.dy - h / 2;
    Radius r(double v) => Radius.circular(size * v);
    return Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(at.dx, top + h * .06),
            width: w * .56,
            height: h * .12,
          ),
          r(.03),
        ),
      )
      ..moveTo(at.dx - w * .2, top + h * .16)
      ..lineTo(at.dx + w * .2, top + h * .16)
      ..cubicTo(
        at.dx + w * .22,
        top + h * .28,
        at.dx + w / 2,
        top + h * .28,
        at.dx + w / 2,
        top + h * .42,
      )
      ..lineTo(at.dx + w / 2, top + h * .92)
      ..arcToPoint(Offset(at.dx + w / 2 - size * .07, top + h), radius: r(.07))
      ..lineTo(at.dx - w / 2 + size * .07, top + h)
      ..arcToPoint(Offset(at.dx - w / 2, top + h * .92), radius: r(.07))
      ..lineTo(at.dx - w / 2, top + h * .42)
      ..cubicTo(
        at.dx - w / 2,
        top + h * .28,
        at.dx - w * .22,
        top + h * .28,
        at.dx - w * .2,
        top + h * .16,
      )
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Offset middle = size.center(Offset.zero);
    final double radius = size.shortestSide / 2;
    // The room each mark has: a dot fills under half of it, a thing nearly
    // all, or it could not be told.
    final double step = radius / math.sqrt(count + .5);
    final double mark = shape == null
        ? math.min(9, step * .4) / .3 * .82
        : math.min(34, step * 1.62);
    // Where a mark stands, how much of it has come, and how lit it is.
    (Offset, double, double) place(int i) {
      final double r = step * math.sqrt(i + .5);
      // Everyone comes in from the middle outward, then the lit catch.
      final double here = paced
          ? 1
          : Curves.easeOutCubic.transform(
              ((t * 2.2 - r / radius) / .9).clamp(0, 1),
            );
      final Offset at =
          middle +
          Offset(math.cos(i * _golden), math.sin(i * _golden)) *
              r *
              (.86 + .14 * here);
      double on = 0;
      if (i < lit) {
        final double from = lit <= 1 ? 0 : i / lit;
        on = paced
            ? ((t - from) * lit).clamp(0, 1)
            : ((t - .42 - from * .42) / .16).clamp(0, 1);
      }
      return (at, here, on);
    }

    void disc(Offset at, double on, double alpha) => canvas.drawCircle(
      at,
      mark * (.62 + .4 * (1 - on)),
      Paint()..color = colour.withValues(alpha: alpha * on),
    );

    // On paper the discs are solid: all of them first, or each would cover
    // the mark beside it.
    if (onPaper) {
      for (int i = math.min(lit, count) - 1; i >= 0; i--) {
        final (Offset at, double here, double on) = place(i);
        if (here > 0 && on > 0) disc(at, on, 1);
      }
    }
    final Color caught = onPaper ? inkOn(colour) : colour;
    for (int i = count - 1; i >= 0; i--) {
      final (Offset at, double here, double on) = place(i);
      if (here <= 0) continue;
      if (on < 1) {
        _mark(
          canvas,
          shape,
          at,
          mark,
          ground.withValues(alpha: (.9 - .5 * i / count) * here * (1 - on)),
        );
      }
      if (on <= 0) continue;
      if (!onPaper) disc(at, on, .2);
      _mark(
        canvas,
        litShape ?? shape,
        at,
        mark * (shape == null ? 1.36 : 1.12),
        Color.lerp(onPaper ? caught : Colors.white, caught, on)!.withValues(
          alpha: on,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(DotsPainter old) =>
      old.t != t ||
      old.count != count ||
      old.lit != lit ||
      old.onPaper != onPaper ||
      old.ground != ground ||
      old.colour != colour ||
      old.shape != shape ||
      old.litShape != litShape;
}

/// The diamond, turning: six stills of one facet's turn, each melting into
/// the next, over a light on the ground beneath it.
class GemArt extends StatelessWidget {
  const GemArt({super.key, required this.glow});

  final Color glow;

  static const int stills = 6;

  static AssetImage still(int i) =>
      AssetImage('assets/daily/gem-${i % stills}.webp');

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
    child: Living(
      period: const Duration(seconds: 12),
      builder: (context, t) {
        final double at = t * stills;
        final int i = at.floor() % stills;
        final double rise = math.sin(2 * math.pi * t);
        return Column(
          children: [
            Expanded(
              child: Transform.translate(
                offset: Offset(0, -4 * rise),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Every still stays in the tree, so none is decoded in
                    // the middle of the turn.
                    for (int k = 0; k < stills; k++)
                      Image(
                        image: still(k),
                        fit: BoxFit.contain,
                        gaplessPlayback: true,
                        opacity: AlwaysStoppedAnimation(
                          k == i
                              ? 1
                              : k == (i + 1) % stills
                              ? Curves.easeInOut.transform(at - at.floor())
                              : 0,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: 34,
              width: 250 - 14 * rise,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: .5,
                    transform: const _Flat(),
                    colors: [
                      Color.lerp(
                        glow,
                        const Color(0xFFE040FB),
                        .5,
                      )!.withValues(alpha: .62 - .1 * rise),
                      glow.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

/// Makes a round light as wide as its box.
class _Flat extends GradientTransform {
  const _Flat();

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final double wide = bounds.width / bounds.height;
    return Matrix4.identity()
      ..translateByDouble(bounds.center.dx, 0, 0, 1)
      ..scaleByDouble(wide, 1, 1, 1)
      ..translateByDouble(-bounds.center.dx, 0, 0, 1);
  }
}
