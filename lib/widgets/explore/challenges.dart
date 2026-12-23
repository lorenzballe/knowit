/// Explore's challenges: four tiles to a page, two by two, and the pages
/// side by side — a swipe brings the next four, and the dots under them
/// say how many pages there are and which one is showing.
///
/// A tile is a small poster in its challenge's own colour, no line round
/// it: the game's illustrated art, the skill it trains in small capitals,
/// the name in the app's serif, and a pill with the reader's own figure or
/// an invitation to play (see [ChallengeTile]). Every tile is the same size
/// on every page.
///
/// A tile opens its challenge on a screen of its own
/// (challenge_screen.dart): its panel grows into the page, its words fading
/// as it goes ([challengeFlight]), and back.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../../data/topics.dart' show inkOn, legibleOn;
import '../../l10n/l10n.dart';
import '../../theme.dart';
import 'challenge_marks.dart';
import 'game_art.dart' show LiveChallengePoster, PosterColours;
import 'game_scenes.dart';
import 'parts.dart' show upper;

/// A challenge's colour, from the subjects' wheel as the app's cards
/// have theirs: its tile and its cards that colour, with the ink it
/// carries; a deep tone on paper and a lifted one at night for anything of
/// it set on the page itself.
@immutable
class ChallengeTone {
  const ChallengeTone(this.deep, this.lifted, this.vivid);

  /// The colour itself: the tile's and the challenge's cards'.
  final Color vivid;

  /// The ink the colour carries, black or white.
  Color get ink => inkOn(vivid);

  /// The tile's ground.
  Color tile(Palette p) => vivid;

  /// The screen's ground: the app's own page.
  Color page(Palette p) => p.surface;

  /// The colour the screen is bathed in at its top: deep at night, pale
  /// on paper.
  Color bath(Palette p) {
    final HSLColor c = HSLColor.fromColor(vivid);
    // A yellow deepens through amber, never olive.
    final double hue = c.hue > 40 && c.hue < 75 ? c.hue - 16 : c.hue;
    return c
        .withHue(hue)
        .withSaturation(c.saturation.clamp(0.0, p.isDark ? 0.62 : 0.7))
        .withLightness(p.isDark ? 0.15 : 0.87)
        .toColor();
  }

  /// On the day's paper.
  final Color deep;

  /// On the night's.
  final Color lifted;

  /// The tone on [p].
  Color on(Palette p) => p.isDark ? lifted : deep;
}

/// The challenge a screen is taken on, for whatever on it is drawn in the
/// challenge's colour without being handed it: its cards.
class ChallengeToneScope extends InheritedWidget {
  const ChallengeToneScope({
    super.key,
    required this.tone,
    required super.child,
  });

  final ChallengeTone tone;

  static ChallengeTone? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ChallengeToneScope>()?.tone;

  @override
  bool updateShouldNotify(ChallengeToneScope old) => old.tone != tone;
}

/// The colours a verdict is told in, the app's own: its green for right
/// (the one a win is told in), its alert for wrong.
Color challengeRight(Palette p) =>
    p.isDark ? const Color(0xFF3BE07A) : const Color(0xFF128A43);
Color challengeWrong(Palette p) => p.alert;

/// The short rule in a challenge's tone over a small-caps label, as Go
/// deeper's magazine sets its sections.
class ChallengeRule extends StatelessWidget {
  const ChallengeRule({super.key, required this.colour, this.width = 18});

  final Color colour;
  final double width;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Container(width: width, height: 2, color: colour),
  );
}

/// One of the reader's own figures: what it is, and the figure.
typedef ChallengeFigure = ({String label, String value});

/// How a challenge looks wherever it is drawn: its tile, its screen, the
/// card that offers it as the next.
@immutable
class ChallengeLook {
  const ChallengeLook({
    required this.title,
    required this.skill,
    required this.line,
    required this.tone,
    required this.mark,
    this.figure,
  });

  /// The challenge's name, in the reader's language.
  final String title;

  /// The skill it trains: "Calibration", "Chronology".
  final String skill;

  /// What it asks, in a quiet line.
  final String line;

  /// Its one colour.
  final ChallengeTone tone;

  /// Its mark.
  final ChallengeMark mark;

  /// The reader's own figure on its tile — the best, today's — or none.
  final ChallengeFigure? figure;
}

/// One tile of the challenges: what it shows and what a tap on it does.
@immutable
class ChallengeTileSpec {
  const ChallengeTileSpec({
    required this.id,
    required this.look,
    required this.onTap,
    this.heroTag,
  });

  /// The game's name in a section's `games`: the tile's key.
  final String id;
  final ChallengeLook look;
  final VoidCallback onTap;

  /// Set when the challenge has a screen of its own its tile grows into.
  final Object? heroTag;
}

/// The corners of a tile.
const double kChallengeCorner = 20;

/// The small capitals every challenge names its skill in, and its heads.
TextStyle challengeSmallCaps(Color colour, [double size = 10.5]) =>
    AppText.label(
      size: size,
      weight: FontWeight.w600,
      spacing: size * 0.13,
      height: 1.2,
      color: colour,
    );

/// A challenge's panel — the part of a tile that grows into its screen, and
/// the screen's own page — and on a tile its words ([foreground]), laid out
/// at the tile's size ([foregroundSize]) so they never reflow as the panel
/// grows.
class ChallengeGround extends StatelessWidget {
  const ChallengeGround({
    super.key,
    required this.colour,
    this.bath,
    this.shade = false,
    this.radius = 0,
    this.border,
    this.foreground,
    this.foregroundSize,
    this.foregroundOpacity = 1,
    this.deepen,
  });

  final Color colour;

  /// The colour it deepens to at its far corner, a tile's wash; none for
  /// a flat ground.
  final Color? deepen;

  /// Whether it deepens a little to its corner, as the app's tiles do.
  final bool shade;

  /// The colour the page is bathed in at its top, fading into its ground
  /// over most of the screen, as Go deeper's sheet is in its subject's.
  final Color? bath;

  final double radius;

  /// The hairline round it, or none.
  final Color? border;

  final Widget? foreground;
  final Size? foregroundSize;
  final double foregroundOpacity;

  @override
  Widget build(BuildContext context) {
    final Color? line = border;
    final Widget? words = foreground;
    final Size? at = foregroundSize;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: shade || bath != null || deepen != null ? null : colour,
        gradient: deepen != null
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colour, deepen!],
              )
            : bath != null
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [bath!, colour],
                stops: const [0, 0.62],
              )
            : shade
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  colour,
                  Color.alphaBlend(
                    Colors.black.withValues(alpha: 0.16),
                    colour,
                  ),
                ],
              )
            : null,
        borderRadius: BorderRadius.circular(radius),
        border: line == null || line.a == 0
            ? null
            : Border.all(color: line, width: 1),
      ),
      child: words == null || foregroundOpacity <= 0
          ? const SizedBox.expand()
          : ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: Opacity(
                opacity: foregroundOpacity.clamp(0.0, 1.0),
                child: at == null
                    ? SizedBox.expand(child: words)
                    : OverflowBox(
                        alignment: Alignment.topLeft,
                        minWidth: at.width,
                        maxWidth: at.width,
                        minHeight: at.height,
                        maxHeight: at.height,
                        child: words,
                      ),
              ),
            ),
    );
  }
}

/// A tile grows straight into the screen.
RectTween challengeRectTween(Rect? begin, Rect? end) =>
    RectTween(begin: begin, end: end);

/// A challenge's panel on its way from its tile to its screen and back: the
/// box grows from the tile to the whole screen, its corners going square,
/// its surface becoming the page's and its hairline fading, and the tile's
/// words gone in the first part of the way.
Widget challengeFlight(
  BuildContext flightContext,
  Animation<double> animation,
  HeroFlightDirection direction,
  BuildContext fromContext,
  BuildContext toContext,
) {
  final bool push = direction == HeroFlightDirection.push;
  final BuildContext tileContext = push ? fromContext : toContext;
  final BuildContext screenContext = push ? toContext : fromContext;
  final ChallengeGround tile =
      (tileContext.widget as Hero).child as ChallengeGround;
  final ChallengeGround screen =
      (screenContext.widget as Hero).child as ChallengeGround;
  final RenderObject? box = tileContext.findRenderObject();
  final Size tileSize = box is RenderBox && box.hasSize
      ? box.size
      : const Size(160, 200);
  final Color line = tile.border ?? Colors.transparent;
  return AnimatedBuilder(
    animation: animation,
    builder: (context, _) {
      final double t = animation.value;
      return ChallengeGround(
        colour: Color.lerp(tile.colour, screen.colour, t)!,
        deepen: tile.deepen == null
            ? null
            : Color.lerp(tile.deepen, screen.colour, t),
        shade: tile.shade && t < 0.5,
        radius: lerpDouble(tile.radius, screen.radius, t)!,
        border: line.withValues(alpha: line.a * (1 - t).clamp(0.0, 1.0)),
        foreground: tile.foreground,
        foregroundSize: tileSize,
        foregroundOpacity: 1 - t / 0.3,
      );
    },
  );
}

/// The challenges, four to a page, and the dots under the pages.
class ChallengePager extends StatefulWidget {
  const ChallengePager({super.key, required this.id, required this.tiles});

  /// The section's id: what the page shown is kept under while the reader
  /// is elsewhere.
  final String id;
  final List<ChallengeTileSpec> tiles;

  /// Tiles to a page.
  static const int perPage = 4;

  /// The room between two tiles.
  static const double gap = 10;

  /// What each pager is asked to show, by its id: a tile's id.
  static final Map<String, ValueNotifier<String?>> _asked = {};

  static ValueNotifier<String?> _askOf(String id) =>
      _asked.putIfAbsent(id, () => ValueNotifier<String?>(null));

  /// Turns pager [id] to the page with tile [tile] on it — the next
  /// challenge, offered at the end of one, opens out of its own tile.
  static void reveal(String id, String tile) {
    final ValueNotifier<String?> ask = _askOf(id);
    ask.value = null;
    ask.value = tile;
  }

  @override
  State<ChallengePager> createState() => _ChallengePagerState();
}

class _ChallengePagerState extends State<ChallengePager> {
  late final PageController _pages = PageController();
  late ValueNotifier<String?> _ask = ChallengePager._askOf(widget.id)
    ..addListener(_asked);

  @override
  void didUpdateWidget(ChallengePager old) {
    super.didUpdateWidget(old);
    if (old.id != widget.id) {
      _ask.removeListener(_asked);
      _ask = ChallengePager._askOf(widget.id)..addListener(_asked);
    }
  }

  @override
  void dispose() {
    _ask.removeListener(_asked);
    _pages.dispose();
    super.dispose();
  }

  /// A tile asked for: its page, at once — the screen in front hides the
  /// turn.
  void _asked() {
    final String? tile = _ask.value;
    if (tile == null || !_pages.hasClients) return;
    final int at = widget.tiles.indexWhere((t) => t.id == tile);
    if (at < 0) return;
    _pages.jumpToPage(at ~/ ChallengePager.perPage);
  }

  int get _count =>
      (widget.tiles.length / ChallengePager.perPage).ceil().clamp(1, 99);

  /// To [page], from a dot.
  void _go(int page) {
    if (!_pages.hasClients) return;
    final int to = page.clamp(0, _count - 1);
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(to);
    } else {
      _pages.animateToPage(
        to,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final double width = box.maxWidth;
        final double tileWidth = (width - 40 - ChallengePager.gap) / 2;
        final double tileHeight = ChallengeTile.heightFor(
          context,
          tileWidth,
          widget.tiles.map((t) => t.look),
        );
        // Room under the second row for the tiles' ledges.
        final double pageHeight = tileHeight * 2 + ChallengePager.gap + 6;
        Widget page(int index) {
          final List<ChallengeTileSpec> on = widget.tiles
              .skip(index * ChallengePager.perPage)
              .take(ChallengePager.perPage)
              .toList();
          // A page not full keeps the grid: its tiles where the first page
          // has them, the rest of it empty.
          Widget slot(int i) => SizedBox(
            key: i < on.length ? null : ValueKey('challenge-empty-$index-$i'),
            width: tileWidth,
            height: tileHeight,
            child: i < on.length
                ? ChallengeTile(
                    key: ValueKey('challenge-${on[i].id}'),
                    spec: on[i],
                  )
                : null,
          );
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                Row(
                  children: [
                    slot(0),
                    const SizedBox(width: ChallengePager.gap),
                    slot(1),
                  ],
                ),
                const SizedBox(height: ChallengePager.gap),
                Row(
                  children: [
                    slot(2),
                    const SizedBox(width: ChallengePager.gap),
                    slot(3),
                  ],
                ),
              ],
            ),
          );
        }

        if (_count == 1) return page(0);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: pageHeight,
              child: PageView.builder(
                key: PageStorageKey<String>('challenges-${widget.id}'),
                controller: _pages,
                itemCount: _count,
                itemBuilder: (context, i) => page(i),
              ),
            ),
            // The dots straight under the tiles' ledges: their own padding
            // is the room above and below them, so the section ends where
            // the others do, not a strip of black further down.
            ChallengeDots(controller: _pages, count: _count, onPick: _go),
          ],
        );
      },
    );
  }
}

/// The pages, as dots: the one showing longer and in full ink, the others
/// short and faint, the long one moving as the finger moves the pages. A
/// tap on a dot goes to its page; to a screen reader it is the pages'
/// control, adjusted up and down as iOS's own is.
class ChallengeDots extends StatelessWidget {
  const ChallengeDots({
    super.key,
    required this.controller,
    required this.count,
    required this.onPick,
    this.name = 'challenge',
  });

  final PageController controller;
  final int count;
  final ValueChanged<int> onPick;

  /// What its keys are named after: the challenges' own, or another pager's
  /// that dots its pages the same way (the latest news, as cards).
  final String name;

  @override
  Widget build(BuildContext context) {
    final Color ink = context.p.ink;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final double at =
            controller.hasClients && controller.position.haveDimensions
            ? (controller.page ?? 0)
            : controller.initialPage.toDouble();
        final int shown = at.round().clamp(0, count - 1);
        final l = context.l10n;
        return Semantics(
          key: ValueKey('$name-dots'),
          container: true,
          value: l.challengesPage(shown + 1, count),
          increasedValue: shown + 1 < count
              ? l.challengesPage(shown + 2, count)
              : null,
          decreasedValue: shown > 0 ? l.challengesPage(shown, count) : null,
          onIncrease: shown + 1 < count ? () => onPick(shown + 1) : null,
          onDecrease: shown > 0 ? () => onPick(shown - 1) : null,
          child: ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < count; i++)
                  GestureDetector(
                    key: ValueKey('$name-dot-$i'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onPick(i),
                    child: Padding(
                      // Room to tap above the dot, none under it: the
                      // next section's own gap is the room below.
                      padding: const EdgeInsets.fromLTRB(3, 8, 3, 0),
                      child: Builder(
                        builder: (context) {
                          final double near = (1 - (at - i).abs()).clamp(
                            0.0,
                            1.0,
                          );
                          return Container(
                            width: lerpDouble(5, 18, near),
                            height: 5,
                            decoration: BoxDecoration(
                              color: ink.withValues(
                                alpha: lerpDouble(0.2, 0.9, near),
                              ),
                              borderRadius: BorderRadius.circular(2.5),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// One challenge's tile, the calm index card's size: a wash of the
/// challenge's own colour, deep at night and pale on paper, no line round
/// it; the skill in small capitals across its top; the name in the app's
/// serif; the reader's own figure under it where there is one; and in the
/// lower corner the game's art, drawn as an editorial figure
/// (game_art.dart), playing one short entrance and then still.
class ChallengeTile extends StatefulWidget {
  const ChallengeTile({super.key, required this.spec});

  final ChallengeTileSpec spec;

  /// The words' room from the tile's edges.
  static const EdgeInsets pad = EdgeInsets.fromLTRB(14, 14, 13, 14);

  /// How tall the art is on a tile [width] wide.
  static double artFor(double width) =>
      (width * 0.3).clamp(44.0, 56.0).roundToDouble();

  /// The room the skill has across the tile, [inner] wide.
  static double skillRoom(double inner) => inner;

  /// The room the name and the figure have beside the art.
  static double nameRoom(double inner) =>
      inner - artFor(inner + pad.horizontal) * 1.25 + 5;

  static const double _afterTitle = 5;

  static TextStyle skillStyle(Color ink, [double size = 9.5]) => AppText.label(
    size: size,
    weight: FontWeight.w700,
    spacing: 1.2,
    height: 1.2,
    color: ink,
  );
  static TextStyle titleStyle(Color ink, [double size = 23]) => AppText.display(
    size: size,
    weight: FontWeight.w600,
    height: 1.05,
    spacing: -0.5,
    color: ink,
  );
  static TextStyle lineStyle(Color ink, [double size = 12.5]) => AppText.body(
    size: size,
    weight: FontWeight.w500,
    height: 1.3,
    color: ink,
  );
  static TextStyle figureLabelStyle(Color ink, [double size = 11.5]) =>
      AppText.body(
        size: size,
        weight: FontWeight.w700,
        height: 1.2,
        color: ink,
      );
  static TextStyle figureStyle(Color ink) => AppText.body(
    size: 12.5,
    weight: FontWeight.w800,
    height: 1.2,
    color: ink,
  ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  /// The reader's text size, as far as a tile of a grid of four follows it.
  static TextScaler scalerOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.45);

  /// Whether the tile has room for its art: not at the largest text
  /// sizes, where the name and the figure take the tile.
  static bool showsArt(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(1) <= 1.3;

  /// Kept for callers: what the challenge asks is not on the tile.
  static bool showsLine(BuildContext context) => false;

  /// The size [text] is set at in [style], [inner] wide: [size], or less
  /// where its longest word would not fit the line — a word is never
  /// broken in the middle ("Sechzig Sekunden").
  static double fitSize(
    BuildContext context,
    String text,
    TextStyle Function(Color ink, double size) style,
    double inner, {
    required double size,
    required double least,
  }) {
    final TextScaler scaler = scalerOf(context);
    final TextDirection direction = Directionality.of(context);
    final TextStyle inherited = DefaultTextStyle.of(context).style;
    double widest(double at) {
      double most = 0;
      for (final String word in text.split(RegExp(r'\s+'))) {
        final TextPainter p = TextPainter(
          text: TextSpan(
            text: word,
            style: inherited.merge(style(Colors.black, at)),
          ),
          textDirection: direction,
          textScaler: scaler,
          maxLines: 1,
        )..layout();
        most = math.max(most, p.width);
        p.dispose();
      }
      return most;
    }

    double at = size;
    while (at > least && widest(at) > inner) {
      at -= 0.5;
    }
    return at;
  }

  /// [size], or less until the name [text] takes at most two lines
  /// [inner] wide — a long name in another language never runs to three.
  static double twoLines(
    BuildContext context,
    String text,
    double inner,
    double size, {
    required double least,
  }) {
    final TextScaler scaler = scalerOf(context);
    final TextDirection direction = Directionality.of(context);
    final TextStyle inherited = DefaultTextStyle.of(context).style;
    double at = size;
    while (at > least) {
      final TextPainter p = TextPainter(
        text: TextSpan(
          text: text,
          style: inherited.merge(titleStyle(Colors.black, at)),
        ),
        textDirection: direction,
        textScaler: scaler,
      )..layout(maxWidth: inner);
      final int lines = p.computeLineMetrics().length;
      p.dispose();
      if (lines <= 2) break;
      at -= 0.5;
    }
    return at;
  }

  /// The sizes [look]'s skill, name and line are set at, [inner] wide.
  static (double, double, double) sizesFor(
    BuildContext context,
    ChallengeLook look,
    double inner,
  ) => (
    fitSize(
      context,
      upper(context, look.skill),
      skillStyle,
      skillRoom(inner),
      size: 9.5,
      least: 7,
    ),
    twoLines(
      context,
      look.title,
      nameRoom(inner),
      fitSize(
        context,
        look.title,
        titleStyle,
        nameRoom(inner),
        size: 19,
        least: 12,
      ),
      least: 12,
    ),
    fitSize(context, look.line, lineStyle, inner, size: 12.5, least: 9),
  );

  /// How tall every tile is, [width] wide, for [looks] to all fit — so
  /// the tiles are one size on every page, at any text size.
  static double heightFor(
    BuildContext context,
    double width,
    Iterable<ChallengeLook> looks,
  ) {
    final TextScaler scaler = scalerOf(context);
    final TextDirection direction = Directionality.of(context);
    final TextStyle inherited = DefaultTextStyle.of(context).style;
    final double inner = width - pad.horizontal;
    double measure(String text, TextStyle style, double maxWidth) {
      final TextPainter p = TextPainter(
        text: TextSpan(text: text, style: inherited.merge(style)),
        textDirection: direction,
        textScaler: scaler,
      )..layout(maxWidth: maxWidth);
      final double h = p.height;
      p.dispose();
      return h;
    }

    double head = 0, title = 0, foot = 0;
    for (final ChallengeLook look in looks) {
      final (double s, double t, _) = sizesFor(context, look, inner);
      head = math.max(
        head,
        measure(
          upper(context, look.skill),
          skillStyle(Colors.black, s),
          skillRoom(inner),
        ),
      );
      title = math.max(
        title,
        measure(look.title, titleStyle(Colors.black, t), nameRoom(inner)),
      );
      if (look.figure case final ChallengeFigure f) {
        foot = math.max(
          foot,
          math.max(
            measure(f.label, figureLabelStyle(Colors.black), nameRoom(inner)),
            measure(f.value, figureStyle(Colors.black), nameRoom(inner)),
          ),
        );
      }
    }
    // The tile's footprint is the calm index card's, to the pixel: the art
    // and the figure fit inside it.
    return (pad.top +
            head +
            8 +
            math.max(
              artFor(width),
              title + (foot > 0 ? _afterTitle + foot : 0),
            ) +
            pad.bottom)
        .ceilToDouble();
  }

  /// The tile's ground on [p], in [tone]: its two ends, top-left to
  /// bottom-right.
  static (Color, Color) groundOf(ChallengeTone tone, Palette p) {
    // One family: every tile the same depth and the same quiet
    // saturation, only the hue its own — a set of inks, not of sweets.
    final HSLColor base = _hueOf(tone).withSaturation(p.isDark ? 0.34 : 0.42);
    return p.isDark
        ? (
            base.withLightness(0.175).toColor(),
            base.withLightness(0.105).toColor(),
          )
        : (
            base.withLightness(0.925).toColor(),
            base.withLightness(0.875).toColor(),
          );
  }

  /// The tone's hue, a yellow turned to amber, never olive.
  static HSLColor _hueOf(ChallengeTone tone) {
    final HSLColor c = HSLColor.fromColor(tone.vivid);
    return c.withHue(c.hue > 40 && c.hue < 75 ? c.hue - 12 : c.hue);
  }

  /// The tone's accent on the tile — the art, the skill, the figure — at
  /// one saturation and lightness for every challenge, so the set reads as
  /// one family: soft at night, deep on paper.
  static Color accentOf(ChallengeTone tone, Palette p) =>
      _hueOf(tone)
          .withSaturation(p.isDark ? 0.62 : 0.55)
          .withLightness(p.isDark ? 0.7 : 0.4)
          .toColor();

  @override
  State<ChallengeTile> createState() => _ChallengeTileState();
}

class _ChallengeTileState extends State<ChallengeTile> {
  bool _down = false;
  int _replay = 0;

  void _press(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  void _tap() {
    HapticFeedback.selectionClick();
    setState(() => _replay++);
    widget.spec.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final ChallengeTileSpec spec = widget.spec;
    final ChallengeLook look = spec.look;
    final TextScaler scaler = ChallengeTile.scalerOf(context);
    final ChallengeFigure? figure = look.figure;
    final Palette p = context.p;
    final bool full = kVividChallenges.value == 1 && hasScene(look.mark);
    final (Color top, Color bottom) = full
        ? (gameGroundOf(look.mark), gameGroundOf(look.mark))
        : ChallengeTile.groundOf(look.tone, p);
    final Color mid = Color.lerp(top, bottom, 0.5)!;
    final Color ink = full
        ? inkOn(top)
        : p.isDark
        ? Colors.white
        : const Color(0xFF15130F);
    final Color accent = ChallengeTile.accentOf(look.tone, p);
    final Color vivid = p.isDark ? accent : legibleOn(accent, mid);
    final Color kicker = full
        ? ink.withValues(alpha: 0.78)
        : p.isDark
        ? Color.lerp(accent, Colors.white, 0.2)!
        : legibleOn(accent, mid);
    final PosterColours colours = PosterColours(
      vivid: vivid,
      pale: Color.lerp(accent, Colors.white, p.isDark ? 0.55 : 0.6)!,
      ground: p.isDark ? bottom : const Color(0xFF15130F),
      ink: ink,
    );
    final bool art = ChallengeTile.showsArt(context);
    final Widget words = LayoutBuilder(
      builder: (context, box) {
        final double inner = box.maxWidth - ChallengeTile.pad.horizontal;
        final (double skill, double title, _) = ChallengeTile.sizesFor(
          context,
          look,
          inner,
        );
        final double side = ChallengeTile.artFor(box.maxWidth);
        return Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            // The art, larger than its slot, bleeding a little off the
            // tile's far corner, as a poster's picture does.
            if (art)
              PositionedDirectional(
                end: 8,
                bottom: 8,
                width: side * 1.25,
                height: side * 1.25,
                child: LiveChallengePoster(
                  mark: look.mark,
                  colours: colours,
                  replay: _replay,
                ),
              ),
            Padding(
              padding: ChallengeTile.pad,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    upper(context, look.skill),
                    key: const ValueKey('challenge-skill'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textScaler: scaler,
                    style: ChallengeTile.skillStyle(kicker, skill),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                look.title,
                                textScaler: scaler,
                                style: ChallengeTile.titleStyle(ink, title),
                              ),
                              if (figure != null) ...[
                                const SizedBox(
                                  height: ChallengeTile._afterTitle,
                                ),
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '${figure.label}  ',
                                        style: ChallengeTile.figureLabelStyle(
                                          ink.withValues(alpha: 0.6),
                                        ),
                                      ),
                                      TextSpan(
                                        text: figure.value,
                                        style: ChallengeTile.figureStyle(
                                          kicker,
                                        ),
                                      ),
                                    ],
                                  ),
                                  key: const ValueKey('challenge-figure'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textScaler: scaler,
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (art) SizedBox(width: side * 1.25 - 5),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
    final Widget ground = ChallengeGround(
      colour: top,
      deepen: bottom,
      radius: kChallengeCorner,
      foreground: words,
    );
    final bool calm = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      label: [
        look.skill,
        look.title,
        look.line,
        if (figure != null) '${figure.label} ${figure.value}',
      ].join(', '),
      excludeSemantics: true,
      onTap: spec.onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _press(true),
        onTapUp: (_) => _press(false),
        onTapCancel: () => _press(false),
        onTap: _tap,
        // Pressed in under the finger, springing back as it lifts; a soft
        // pool of its colour under it, no line round it.
        child: AnimatedScale(
          scale: _down ? 0.955 : 1,
          duration: calm
              ? Duration.zero
              : Duration(milliseconds: _down ? 90 : 320),
          curve: _down ? Curves.easeOut : Curves.easeOutBack,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(kChallengeCorner),
            ),
            child: spec.heroTag == null
                ? ground
                : Hero(
                    tag: spec.heroTag!,
                    createRectTween: challengeRectTween,
                    flightShuttleBuilder: challengeFlight,
                    child: ground,
                  ),
          ),
        ),
      ),
    );
  }
}
