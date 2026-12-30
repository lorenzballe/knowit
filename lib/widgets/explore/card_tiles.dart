/// A card as a tile, at any size a section asks for: the subject's colour,
/// its mark and name, and the question set as large as the tile takes.
///
/// Explore drew two tiles before it came from the server — the big one of
/// today's shelf and the small one further down — and a row of either. They
/// are the middle of a scale here ([TileSize.l] and [TileSize.m], drawn
/// exactly as they were), with a smaller step on each side and a larger one
/// above, and a tile that takes any box a grid, a mosaic or a pair gives it
/// ([BoxTile]).
///
/// A question is never cut and never runs out of its tile. It is set with
/// the app's own [ScaledText], as large as the box allows and no smaller than
/// the size each tile is designed for; a card whose question cannot be set
/// whole at that size, in that box, at the reader's text size, is not put in
/// it ([questionFits]) — the section takes the next card instead, so a small
/// box gets a short question and a long one waits for a bigger box.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../remote/knobs.dart';
import '../../data/topics.dart' show legibleOn, quieter;
import '../../data/explore_mix.dart' show minutesFor;
import '../../data/genre_names.dart';
import '../../data/video_cards.dart';
import '../../l10n/l10n.dart';
import '../../models/pill.dart';
import '../../theme.dart';
import '../card_edge.dart';
import '../scaled_text.dart';
import '../subject_icon.dart';
import '../hard_ring.dart';
import '../web/card_thumb.dart';
import '../video_card.dart' show filmClock;
import 'first_shelves.dart' show ReadTick;

/// The steps of a row of cards, smallest first. [m] and [l] are the two
/// tiles Explore always had: the small one of the shelves further down and
/// the big one of today's shelf.
enum TileSize {
  xs(width: 120, row: 144),
  s(width: 140, row: 162),
  m(width: 158, row: 176),
  l(width: 214, row: 240),
  xl(width: 280, row: 304);

  const TileSize({required this.width, required this.row});

  /// How wide a tile is.
  final double width;

  /// How tall its row is: the tile, and two points above and below it for
  /// the lift of the card on the day paper.
  final double row;

  /// How tall the tile itself is.
  double get height => row - 4;

  /// The step a section names, `xs` to `xl`, or null for one this build
  /// does not draw.
  static TileSize? named(String? name) {
    for (final TileSize size in values) {
      if (size.name == name) return size;
    }
    return null;
  }
}

/// How a tile is drawn: its margins and corner, its head, the band its
/// question is set in, and whether it has a foot.
@immutable
class TileLook {
  const TileLook({
    required this.padding,
    required this.radius,
    required this.icon,
    required this.tick,
    required this.label,
    required this.labelSize,
    required this.labelGap,
    required this.questionGap,
    required this.min,
    required this.max,
    required this.lineHeight,
    required this.spacing,
    required this.alignment,
    required this.foot,
    this.footLines,
    this.even = false,
  });

  /// The margin inside the tile, all round.
  final double padding;

  /// The tile's corner.
  final double radius;

  /// The subject's mark, and the read tick beside it.
  final double icon;
  final double tick;

  /// Whether the subject's name follows its mark, and at what size and how
  /// far from it. Without it the mark stands alone and the tick goes to the
  /// far end.
  final bool label;
  final double labelSize;
  final double labelGap;

  /// The room between the head and the question, and under the question
  /// when the tile has a foot.
  final double questionGap;

  /// The band the question is set in.
  final double min;
  final double max;
  final double lineHeight;

  /// The question's letter spacing at a size, as the tile it came from set
  /// it.
  final double Function(double size) spacing;
  final Alignment alignment;

  /// Whether the foot says how long the card takes (and, once read, the line
  /// to keep).
  final bool foot;

  /// The most lines the line to keep takes in the foot, or null for as many
  /// as it needs; the tile Explore always had kept it to two.
  final int? footLines;

  /// Whether the question's lines are broken evenly.
  final bool even;

  /// This look with its question never set smaller than [size] (nor
  /// larger than its own top): what a box asks of a question to hold it at
  /// a size that reads from across the room.
  TileLook withMin(double size) => TileLook(
    padding: padding,
    radius: radius,
    icon: icon,
    tick: tick,
    label: label,
    labelSize: labelSize,
    labelGap: labelGap,
    questionGap: questionGap,
    min: math.min(math.max(min, size), max),
    max: max,
    lineHeight: lineHeight,
    spacing: spacing,
    alignment: alignment,
    foot: foot,
    footLines: footLines,
    even: even,
  );

  /// This look with another corner: a mosaic whose tiles are of several
  /// sizes keeps one corner for all of them.
  TileLook withRadius(double corner) => TileLook(
    padding: padding,
    radius: corner,
    icon: icon,
    tick: tick,
    label: label,
    labelSize: labelSize,
    labelGap: labelGap,
    questionGap: questionGap,
    min: min,
    max: max,
    lineHeight: lineHeight,
    spacing: spacing,
    alignment: alignment,
    foot: foot,
    footLines: footLines,
    even: even,
  );

  /// The step of a row of cards.
  static TileLook of(TileSize size) => switch (size) {
    TileSize.xs => TileLook(
      padding: 11,
      radius: 16,
      icon: 13,
      tick: 12,
      label: false,
      labelSize: 0,
      labelGap: 0,
      questionGap: 8,
      min: 9.5,
      max: 12.5,
      lineHeight: 1.15,
      spacing: _spacingOf(15, 0.4),
      alignment: Alignment.topLeft,
      foot: false,
    ),
    TileSize.s => TileLook(
      padding: 12,
      radius: 17,
      icon: 14,
      tick: 13,
      label: false,
      labelSize: 0,
      labelGap: 0,
      questionGap: 9,
      min: 10,
      max: 13.5,
      lineHeight: 1.15,
      spacing: _spacingOf(15, 0.4),
      alignment: Alignment.topLeft,
      foot: false,
    ),
    // The small tile of the shelves further down, as it always was.
    TileSize.m => TileLook(
      padding: 14,
      radius: 19,
      icon: 15,
      tick: 14,
      label: false,
      labelSize: 0,
      labelGap: 0,
      questionGap: 10,
      min: 10.5,
      max: 15,
      lineHeight: 1.15,
      spacing: (size) => -0.4 * size / 15,
      alignment: Alignment.topLeft,
      foot: false,
    ),
    // The big tile of today's shelf, as it always was.
    TileSize.l => TileLook(
      padding: 17,
      radius: 22,
      icon: 15,
      tick: 14,
      label: true,
      labelSize: 12,
      labelGap: 7,
      questionGap: 12,
      min: 12,
      max: 19,
      lineHeight: 1.14,
      spacing: (size) => -0.6 * size / 19,
      alignment: Alignment.centerLeft,
      foot: true,
      footLines: 2,
    ),
    TileSize.xl => TileLook(
      padding: 20,
      radius: 26,
      icon: 17,
      tick: 16,
      label: true,
      labelSize: 12,
      labelGap: 8,
      questionGap: 14,
      min: 14,
      max: 26,
      lineHeight: 1.12,
      spacing: _spacingOf(26, 0.7),
      alignment: Alignment.centerLeft,
      foot: true,
    ),
  };

  /// A tile for any box: margins, corner and type that grow with the box,
  /// the subject's name once there is room for it, and a foot on a tile
  /// tall enough to carry one. The band of the question starts where the
  /// steps of a row start, by the box's shorter side, and its top grows with
  /// the box's area, so a card as wide as the page reads as a poster.
  static TileLook forBox(Size box) {
    final double side = math.min(box.width, box.height);
    final double min = side < 110
        ? 9.5
        : side < 150
        ? 10
        : side < 200
        ? 10.5
        : side < 260
        ? 12
        : 14;
    final double max = (math.sqrt(box.width * box.height) / 9.5).clamp(
      min + 2,
      38,
    );
    final bool foot = box.height >= 200 && box.width >= 180;
    // Under a hundred points, every point of margin is a word of the
    // question: the margin, the mark and the room under it are the least
    // that still read as a card. A four-column grid on the narrowest phone
    // holds a fifth more of the bank for it.
    final bool tiny = side < 100;
    return TileLook(
      padding: tiny ? 7 : (side * 0.085).clamp(8, 24).roundToDouble(),
      radius: (side * 0.11).clamp(13, 30).roundToDouble(),
      icon: tiny
          ? 11
          : side < 110
          ? 12
          : side < 170
          ? 14
          : side < 260
          ? 15
          : 18,
      tick: tiny
          ? 10
          : side < 110
          ? 11
          : side < 170
          ? 13
          : side < 260
          ? 14
          : 17,
      label: box.width >= 150,
      labelSize: 12,
      labelGap: box.width >= 260 ? 8 : 7,
      questionGap: tiny ? 4 : (side * 0.06).clamp(5, 16).roundToDouble(),
      min: min,
      max: max,
      lineHeight: max >= 24 ? 1.1 : 1.15,
      spacing: _spacingOf(15, 0.4),
      alignment: foot ? Alignment.centerLeft : Alignment.topLeft,
      foot: foot,
    );
  }

  /// Letter spacing that tightens with the size, [by] points at [at].
  static double Function(double) _spacingOf(double at, double by) =>
      (size) => -by * size / at;

  /// The question's type at [size].
  TextStyle questionStyle(Pill pill, double size) => AppText.display(
    size: size,
    weight: FontWeight.w600,
    height: lineHeight,
    spacing: spacing(size),
    color: pill.ink,
  );

  /// The subject's name, small and spaced, in the card's quieter ink.
  TextStyle labelStyle(Pill pill) => AppText.label(
    size: labelSize,
    weight: FontWeight.w700,
    spacing: 1.1,
    color: quieter(pill.ink),
  );

  /// The theme's name in the subject's place, on the subject's own page: a
  /// name and not a stamp, in the case it is written in.
  TextStyle themeStyle(Pill pill) => AppText.body(
    size: labelSize + 1,
    weight: FontWeight.w600,
    height: 1.05,
    color: quieter(pill.ink),
  );

  /// How long the card takes, in the foot.
  TextStyle minutesStyle(Pill pill) => AppText.label(
    size: 12,
    weight: FontWeight.w700,
    spacing: 1.2,
    color: quieter(pill.ink),
  );

  /// The line to keep, in the foot of a card read.
  TextStyle moveStyle(Pill pill) => AppText.body(
    size: 12,
    weight: FontWeight.w500,
    height: 1.3,
    color: pill.ink,
  );
}

/// A card at one step of a row.
class CardTile extends StatelessWidget {
  const CardTile({
    super.key,
    required this.pill,
    required this.size,
    this.read = false,
  });

  /// The card.
  final Pill pill;

  /// Its step; the height is the row's to give.
  final TileSize size;

  /// Read already: a tick by its mark, and on the steps with a foot, the line
  /// to keep in place of how long it takes.
  final bool read;

  @override
  Widget build(BuildContext context) => Quieter(
    read: read && marksProgress(pill),
    child: Container(
      width: size.width,
      padding: margins(context, EdgeInsets.all(TileLook.of(size).padding)),
      decoration: cardFace(
        context,
        pill.color,
        radius: TileLook.of(size).radius,
      ),
      child: TileBody(pill: pill, look: TileLook.of(size), read: read),
    ),
  );
}

/// A card done already, a little quieter than the ones still to read, so
/// the eye goes to those first; it still opens like any.
class Quieter extends StatelessWidget {
  const Quieter({super.key, required this.read, required this.child});

  /// Whether the card was read or answered.
  final bool read;

  /// The tile.
  final Widget child;

  /// How much of the tile shows through, done.
  static const double opacity = 0.72;

  @override
  Widget build(BuildContext context) =>
      read ? Opacity(opacity: opacity, child: child) : child;
}

/// A card in a box of any size: a cell of a grid or a mosaic, one of a pair,
/// the one card across the page.
class BoxTile extends StatelessWidget {
  const BoxTile({
    super.key,
    required this.pill,
    required this.box,
    this.read = false,
    this.look,
    this.picture = false,
    this.quiet = false,
  });

  /// On the page's raised paper, only its mark and its subject's name in
  /// its colour.
  final bool quiet;

  /// The card.
  final Pill pill;

  /// The tile's size.
  final Size box;

  /// Read already.
  final bool read;

  /// How it is drawn, when not as [TileLook.forBox] draws a box this size.
  final TileLook? look;

  /// Whether a free card with a picture of its front is shown by it, in a
  /// box that shows it well ([pictureFits]).
  final bool picture;

  @override
  Widget build(BuildContext context) {
    final TileLook drawn = look ?? TileLook.forBox(box);
    if (picture && showsPicture(pill, box)) {
      // A hard card is shown as it is once opened: its picture taken ringed
      // on this paper, in its ring, as Explore's shelf of the hardest rings
      // its cards (hard_ring.dart, SharpRow).
      final Palette p = context.p;
      final Color? ring = HardRing.ringOf(pill, p);
      final Pill face = ring == null ? pill : HardRing.dressed(pill, p);
      return Container(
        key: ValueKey('tile-picture-${pill.id}'),
        width: box.width,
        height: box.height,
        decoration: cardFace(
          context,
          CardThumb.groundFor(pill, p),
          radius: drawn.radius,
          ring: ring,
        ),
        child: ClipRRect(
          borderRadius: rounded(drawn.radius),
          child: CardThumb(
            pill: pill,
            // Only ever the front: the back would give the answer away.
            side: CardSide.front,
            // From the head down where the box is the card's shape or
            // wider; in a box taller than the card, the card whole, its
            // ground carrying on under it.
            fit: box.width / box.height >= WebThumbs.aspect
                ? BoxFit.cover
                : BoxFit.contain,
            fallback: ColoredBox(
              color: face.color,
              child: Pad(
                padding: EdgeInsets.all(drawn.padding),
                child: TileBody(pill: face, look: drawn, read: read),
              ),
            ),
          ),
        ),
      );
    }
    final Palette paper = context.p;
    final Pill face = quiet
        ? pill.withColours(
            color: paper.surfaceRaised,
            ink: paper.ink,
            tint: paper.surfaceRaised,
          )
        : pill;
    final Widget words = TileBody(
      pill: face,
      look: drawn,
      read: read,
      accent: quiet ? legibleOn(pill.color, paper.surfaceRaised) : null,
    );
    return Quieter(
      read: read && marksProgress(pill),
      child: Container(
        width: box.width,
        height: box.height,
        padding: margins(context, EdgeInsets.all(drawn.padding)),
        decoration: cardFace(context, face.color, radius: drawn.radius),
        child: words,
      ),
    );
  }
}

/// Whether a box of [box] shows a card's picture well: one about as wide as
/// it is tall, or taller. A picture cut to a box twice as wide as it is
/// tall shows only the card's head, a third of the card, and none of its
/// drawing; such a box sets the card in words instead.
bool pictureFits(Size box) => box.width <= box.height * 1.25;

/// Whether [pill] is shown by the picture of its front in a box of [box].
bool showsPicture(Pill pill, Size box) =>
    pictureFits(box) && CardThumb.has(pill, CardSide.front);

/// The subject whose own page the tiles under it stand on, by the name its
/// cards are filed under; null on Explore for every subject.
class PageOf extends InheritedWidget {
  const PageOf({super.key, required this.subject, required super.child});

  final String? subject;

  /// Whether [pill]'s subject is the page's own.
  static bool own(BuildContext context, Pill pill) {
    final String? page = context
        .dependOnInheritedWidgetOfExactType<PageOf>()
        ?.subject;
    return page != null && page == pill.topic;
  }

  /// What a card's head says it is about: its subject, or its theme on that
  /// subject's own page, which has said the subject already; nothing there
  /// for a card of no theme, and its mark stands alone.
  static String headOf(BuildContext context, Pill pill) {
    final AppLocalizations l = context.l10n;
    return own(context, pill)
        ? l.themeById(pill.genre, orElse: '')
        : l.subjectOf(pill.topic);
  }

  @override
  bool updateShouldNotify(PageOf old) => old.subject != subject;
}

/// What is inside a tile's margins: the head, the question, the foot.
///
/// On its subject's own page ([PageOf]) a tile says its theme and not its
/// subject: a page of Economics said ECONOMICS on every card of it.
class TileBody extends StatelessWidget {
  const TileBody({
    super.key,
    required this.pill,
    required this.look,
    required this.read,
    this.accent,
  });

  /// The colour of its mark and its subject's name, when not its ink.
  final Color? accent;

  /// The card.
  final Pill pill;

  /// How it is drawn.
  final TileLook look;

  /// Read already.
  final bool read;

  @override
  Widget build(BuildContext context) {
    final VideoCard? film = videoCardOf(pill);
    final bool own = PageOf.own(context, pill);
    final String subject = own
        ? context.l10n.themeById(pill.genre)
        : context.l10n.subjectOf(pill.topic).toUpperCase();
    final TextStyle name = own ? look.themeStyle(pill) : look.labelStyle(pill);
    // The tick only where progress matters (a book's ideas).
    final bool tick = read && marksProgress(pill);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        LayoutBuilder(
          builder: (context, head) {
            // A film says so in the head's far corner: a play mark, and how
            // long it runs where the head has words and the tile no foot to
            // say it in — unless the subject's name would be cut for it
            // ("GESCHICH…" on a small phone in German): then the mark alone.
            String? length = film != null && look.label && !look.foot
                ? filmClock(film.length)
                : null;
            double width(String text, TextStyle style) {
              final TextPainter t = TextPainter(
                // As it is drawn: inside the page's own text style.
                text: TextSpan(
                  text: text,
                  style: DefaultTextStyle.of(context).style.merge(style),
                ),
                textDirection: Directionality.of(context),
                textScaler: MediaQuery.textScalerOf(context),
                maxLines: 1,
              )..layout();
              final double w = t.width;
              t.dispose();
              return w;
            }

            // A theme's name is said whole or not at all: the page has said
            // the subject, and the mark is enough on a narrow tile.
            final bool named =
                look.label &&
                (!own ||
                    (subject.isNotEmpty &&
                        width(subject, name) <=
                            head.maxWidth -
                                look.icon -
                                look.labelGap -
                                (tick ? 6 + look.tick : 0) -
                                (film == null ? 0 : 6 + look.icon * 1.4)));
            if (length != null && named) {
              final double taken =
                  look.icon +
                  look.labelGap +
                  (tick ? 6 + look.tick : 0) +
                  6 +
                  look.icon * 1.4 +
                  width(length, look.labelStyle(pill));
              if (width(subject, name) > head.maxWidth - taken) length = null;
            }
            final Widget? plays = film == null
                ? null
                : FilmMark(
                    ink: pill.ink,
                    ground: pill.color,
                    size: look.icon,
                    length: length,
                    style: look.labelStyle(pill),
                  );
            return Row(
              children: named
                  ? [
                      CardMark(
                        pill: pill,
                        size: look.icon,
                        ink: accent ?? pill.ink,
                      ),
                      SizedBox(width: look.labelGap),
                      // Beside a film's mark the name takes the room up to
                      // it, whole wherever the room allows.
                      // Done, the tick goes to the far corner.
                      Flexible(
                        fit: plays == null && !tick
                            ? FlexFit.loose
                            : FlexFit.tight,
                        // Never cut: a long name on a narrow tile is set
                        // a little smaller instead ("MENSCHLICHER KÖRPER").
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            subject,
                            maxLines: 1,
                            style: name.copyWith(color: accent),
                          ),
                        ),
                      ),
                      if (tick) ...[
                        const Gap.across(6),
                        ReadTick(pill: pill, color: pill.ink, size: look.tick),
                      ],
                      if (plays != null) ...[const Gap.across(6), plays],
                    ]
                  : [
                      CardMark(
                        pill: pill,
                        size: look.icon,
                        ink: accent ?? pill.ink,
                      ),
                      const Spacer(),
                      if (tick)
                        ReadTick(pill: pill, color: pill.ink, size: look.tick),
                      if (plays != null) ...[
                        if (tick) const Gap.across(6),
                        plays,
                      ],
                    ],
            );
          },
        ),
        // The canvas was drawn around four-word questions and the pool is
        // not written to that length. Set to the space rather than cut with
        // an ellipsis: a question that stops mid-sentence is a card nobody
        // taps. From the top on a tile without a foot, whatever the length:
        // a short question at the bottom of its card next to a long one
        // filling its own reads as two designs on one shelf.
        Expanded(
          child: Pad(
            padding: look.foot
                ? EdgeInsets.symmetric(vertical: look.questionGap)
                : EdgeInsets.only(top: look.questionGap),
            child: ScaledText(
              text: pill.question,
              min: look.min,
              max: look.max,
              alignment: look.alignment,
              even: look.even,
              styleFor: (size) => look.questionStyle(pill, size),
            ),
          ),
        ),
        // The line to keep once the card is read; until then, only how long
        // it takes. Printed under a question nobody had answered, it gave the
        // answer away from the shelf.
        if (look.foot)
          if (film != null)
            // A film's foot is how long it runs, watched or not: it has no
            // line to keep.
            Text(filmClock(film.length), style: look.minutesStyle(pill))
          else if (read)
            Text(
              pill.barMove,
              maxLines: look.footLines,
              overflow: look.footLines == null ? null : TextOverflow.ellipsis,
              style: look.moveStyle(pill),
            )
          else
            Text(
              context.l10n.minutesShort(minutesFor(pill)),
              style: look.minutesStyle(pill),
            ),
      ],
    );
  }
}

/// Whether the foot of a tile of [pill] says the line to keep, as a card
/// read does, rather than how long it takes: never on a film, whose foot is
/// how long it runs.
bool footSaysMove(Pill pill, bool read) =>
    kTileReadLine.value == 1 && read && videoCardOf(pill) == null;

/// Whether a tile read changes its foot to the line to keep (1) or stays as
/// it was, saying how long the card takes (0; owner, 21 December 2026: a
/// tile must not change once read).
const RemoteNumber kTileReadLine = RemoteNumber(
  'tile.readLine',
  fallback: 0,
  min: 0,
  max: 1,
);

/// A film's mark in the corner of its tile: a disc of the card's ink with
/// the play mark cut out of it in the card's colour, and how long it runs
/// when [length] is given, set as the subject's name is ([style]). No
/// taller than the subject's mark beside it.
class FilmMark extends StatelessWidget {
  const FilmMark({
    super.key,
    required this.ink,
    required this.ground,
    required this.size,
    required this.style,
    this.length,
  });

  final Color ink;

  /// The card's own colour, which the play mark is cut out in.
  final Color ground;

  /// The height of the subject's mark in the same head.
  final double size;

  final TextStyle style;

  /// How long the film runs, "0:53", or null for the mark alone.
  final String? length;

  @override
  Widget build(BuildContext context) => Row(
    key: const ValueKey('film-mark'),
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: ink, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: Icon(Icons.play_arrow_rounded, size: size * 0.8, color: ground),
      ),
      if (length case final String clock) ...[
        SizedBox(width: size * 0.4),
        Text(clock, maxLines: 1, style: style),
      ],
    ],
  );
}

/// A row of cards at one step, sideways, at the margins every shelf keeps:
/// the row of today's shelf at [TileSize.l], of the shelves further down at
/// [TileSize.m].
class TileRow extends StatelessWidget {
  const TileRow({
    super.key,
    required this.size,
    required this.pills,
    required this.isRead,
    required this.onOpen,
    this.onShown,
  });

  /// The step of its tiles.
  final TileSize size;

  /// The cards, in order.
  final List<Pill> pills;

  /// Whether the reader has read a card.
  final bool Function(Pill) isRead;

  /// A tile tapped: the card, with the rest of the row a swipe away.
  final void Function(List<Pill>, Pill) onOpen;

  /// Each card the row builds, which is a card it shows: a row builds a
  /// tile just before it slides into view.
  final ValueChanged<Pill>? onShown;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size.row,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: margins(
          context,
          const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
        ),
        itemCount: pills.length,
        separatorBuilder: (_, _) => const Gap.across(10),
        itemBuilder: (context, i) {
          final pill = pills[i];
          onShown?.call(pill);
          return GestureDetector(
            key: ValueKey('explore-${pill.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => onOpen(pills, pill),
            child: CardTile(pill: pill, size: size, read: isRead(pill)),
          );
        },
      ),
    );
  }
}

/// Whether [pill]'s question can be set whole in a tile of [box] drawn as
/// [look], at the smallest size the tile allows and the reader's text size:
/// what a section asks before it puts a card in a box.
///
/// It is measured the way [ScaledText] measures — at the size it falls back
/// to, every word whole on its line — in the room the tile's head and foot
/// leave, so a tile never holds a question it would have to scroll.
bool questionFits(
  BuildContext context,
  Pill pill,
  Size box,
  TileLook look, {
  bool read = false,
}) {
  final TextScaler scaler = MediaQuery.textScalerOf(context);
  final TextDirection direction = Directionality.of(context);
  final String key =
      '${pill.id}|${box.width.toStringAsFixed(1)}x'
      '${box.height.toStringAsFixed(1)}|${look.min}|${look.padding}|'
      '${look.icon}|${look.tick}|${look.label ? look.labelSize : 0}|'
      '${look.questionGap}|${look.foot}|${look.footLines}|$read|'
      '${scaler.scale(10)}|$direction';
  final bool? known = _fitted[key];
  if (known != null) return known;

  // A line of the head or the foot is the same height on every card: its
  // colour is the card's, its metrics are the style's.
  double lineOf(TextStyle style) =>
      _lines['${style.fontFamily}|${style.fontSize}|${style.fontWeight}|'
          '${style.letterSpacing}|${style.height}|${scaler.scale(10)}'] ??= () {
        final TextPainter painter = TextPainter(
          text: TextSpan(text: 'Ag', style: style),
          textDirection: direction,
          textScaler: scaler,
        )..layout();
        final double height = painter.height;
        painter.dispose();
        return height;
      }();

  final double width = box.width - look.padding * 2;
  double room = box.height - look.padding * 2;
  room -= math.max(
    math.max(look.icon, look.tick),
    look.label ? lineOf(look.labelStyle(pill)) : 0,
  );
  room -= look.questionGap * (look.foot ? 2 : 1);
  if (look.foot) {
    if (footSaysMove(pill, read)) {
      final TextPainter move = TextPainter(
        text: TextSpan(text: pill.barMove, style: look.moveStyle(pill)),
        textDirection: direction,
        textScaler: scaler,
        maxLines: look.footLines,
      )..layout(maxWidth: width);
      room -= move.height;
      move.dispose();
    } else {
      room -= lineOf(look.minutesStyle(pill));
    }
  }

  bool fits = false;
  if (width > 0 && room > 0) {
    // The size ScaledText falls back to: never below what the tile is drawn
    // for, as the reader sees it.
    final double floor = math.min(
      look.min,
      look.min * look.min / scaler.scale(look.min),
    );
    final TextStyle style = look.questionStyle(pill, floor);
    final TextPainter painter = TextPainter(
      text: TextSpan(text: pill.question, style: style),
      textDirection: direction,
      textScaler: scaler,
    )..layout(maxWidth: width);
    fits = painter.height <= room && painter.width <= width;
    painter.dispose();
    if (fits) {
      // A word wider than its line would be broken in the middle, which no
      // size should buy. Every word on a line of its own, laid out once: the
      // widest of them is how wide the lines come out. Laid out one word at
      // a time, for every card on every shelf, it was most of what a page of
      // them cost.
      final TextPainter words = TextPainter(
        text: TextSpan(
          text: pill.question.split(RegExp(r'\s+')).join('\n'),
          style: style,
        ),
        textDirection: direction,
        textScaler: scaler,
      )..layout();
      fits = words.width <= width;
      words.dispose();
    }
  }
  if (_fitted.length > 4000) _fitted.clear();
  return _fitted[key] = fits;
}

/// What [questionFits] found, by card, box and text size: a grid asks of
/// the same cards on every build, and the answer only changes with them.
final Map<String, bool> _fitted = {};

/// How tall a line of a tile's head or foot is, by its style and the text
/// size.
final Map<String, double> _lines = {};

/// The cards to put in boxes of [boxes], in order, from [cards] in theirs:
/// each box the first card not yet placed whose question it holds whole.
/// The smallest boxes choose first, since they can hold the fewest; a box
/// no card fits is left empty (null), and the section leaves it out.
///
/// With [pictures], as on a feed whose tiles show a free card by its
/// picture ([BoxTile.picture]): a card shown by its picture fits whatever
/// the length of its question, since the picture is the card whole; and a
/// box too wide to show a picture takes a card without one where it can,
/// so the cards with drawings go to the boxes that show them.
List<Pill?> fitCards(
  BuildContext context,
  List<Pill> cards,
  List<Size> boxes, {
  required bool Function(Pill) isRead,
  TileLook Function(Size box)? look,
  bool pictures = false,
}) {
  final List<int> order = List<int>.generate(boxes.length, (i) => i)
    ..sort((a, b) {
      final double byArea =
          boxes[a].width * boxes[a].height - boxes[b].width * boxes[b].height;
      return byArea != 0 ? byArea.sign.toInt() : a.compareTo(b);
    });
  final List<Pill?> placed = List<Pill?>.filled(boxes.length, null);
  final Set<String> used = {};
  for (final int i in order) {
    final TileLook drawn = (look ?? TileLook.forBox)(boxes[i]);
    final bool wide = pictures && !pictureFits(boxes[i]);
    bool fits(Pill pill) =>
        (pictures && showsPicture(pill, boxes[i])) ||
        questionFits(context, pill, boxes[i], drawn, read: isRead(pill));
    // In a wide box, first a card that has no picture to lose there.
    for (final bool plain in wide ? const [true, false] : const [false]) {
      for (final Pill pill in cards) {
        if (used.contains(pill.id)) continue;
        if (plain && CardThumb.has(pill, CardSide.front)) continue;
        if (fits(pill)) {
          placed[i] = pill;
          used.add(pill.id);
          break;
        }
      }
      if (placed[i] != null) break;
    }
  }
  return placed;
}
