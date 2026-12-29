/// The other shapes of the day's card (daily_card_block.dart), so no two
/// days look alike: a number alone on the black of the page, a row of hard
/// cards edged in their colour, and a row of stories as posters.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/pill_bank.dart';
import '../../../l10n/l10n.dart';
import '../../../models/pill.dart';
import '../../../remote/knobs.dart';
import '../../../theme.dart';
import '../../../widgets/explore/parts.dart';
import '../../explore_block.dart';
import 'daily_card_art.dart';
import 'daily_card_block.dart';
import 'shelves.dart';

/// How tall a poster of True stories stands, in points.
const RemoteNumber kDailyPoster = RemoteNumber(
  'daily.poster',
  fallback: 356,
  min: 280,
  max: 460,
);

/// How tall a card of For the sharpest stands, in points.
const RemoteNumber kDailyHard = RemoteNumber(
  'daily.hard',
  fallback: 264,
  min: 210,
  max: 380,
);

/// How many more hard cards, the reader's own, follow the ones the document
/// names in For the sharpest.
const RemoteNumber kDailyHardMore = RemoteNumber(
  'daily.hardMore',
  fallback: 4,
  min: 0,
  max: 12,
);

/// How tall the dots of One number stand, in points.
const RemoteNumber kDailyDots = RemoteNumber(
  'daily.dots',
  fallback: 288,
  min: 200,
  max: 360,
);

/// How many of its own items a row shows at a time.
const RemoteNumber kDailyRow = RemoteNumber(
  'daily.row',
  fallback: 4,
  min: 2,
  max: 10,
);

/// A light tone of [colour], to be seen on black.
Color _lit(Color colour, [double least = .74]) {
  final HSLColor c = HSLColor.fromColor(colour);
  return c.withLightness(c.lightness.clamp(least, .84)).toColor();
}

/// How much taller a row stands for a reader with large text.
double _taller(BuildContext context) =>
    1 + (MediaQuery.textScalerOf(context).scale(16) / 16 - 1).clamp(0, 1) * .5;

/// One number with no card around it: its dots light the black of the page,
/// and the figure stands under them as wide as it goes.
class NumberOpen extends StatelessWidget {
  const NumberOpen({
    super.key,
    required this.item,
    required this.button,
    required this.onOpen,
    this.tag,
  });

  final DailyItem item;
  final String button;
  final VoidCallback onOpen;
  final String? tag;

  @override
  Widget build(BuildContext context) {
    final Color glow = item.colour('colour', const Color(0xFF2047F5));
    final Palette p = context.p;
    // Its words stand on the page itself: light on the night, ink on paper.
    final Color ink = p.isDark ? Colors.white : p.ink;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            SizedBox(
              height: kDailyDots.value.toDouble(),
              width: double.infinity,
              child: ExcludeSemantics(
                child: Stack(
                  fit: StackFit.expand,
                  clipBehavior: Clip.none,
                  children: [
                    // The light the dots throw on the page.
                    Transform.scale(
                      scale: 1.3,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            radius: .5,
                            colors: [
                              _lit(glow).withValues(alpha: .34),
                              glow.withValues(alpha: .16),
                              glow.withValues(alpha: 0),
                            ],
                            stops: const [0, .5, 1],
                          ),
                        ),
                      ),
                    ),
                    NumberArt(
                      item: item,
                      tag: tag,
                      ground: _lit(glow, .62),
                      onPaper: !p.isDark,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                item.text('figure')!,
                maxLines: 1,
                style: AppText.display(
                  size: 104,
                  weight: FontWeight.w600,
                  height: 1,
                  spacing: -4.4,
                  color: ink,
                ),
              ),
            ),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: LayoutBuilder(
                builder: (context, box) => SizedBox(
                  width: math.max(
                    evenWidth(
                      context,
                      item.text('line') ?? '',
                      NumberLines.style,
                      box.maxWidth,
                    ),
                    evenWidth(
                      context,
                      item.text('lit') ?? '',
                      NumberLines.style.copyWith(
                        fontWeight: FontWeight.w700,
                        fontVariations: const [FontVariation('wght', 700)],
                      ),
                      box.maxWidth - (p.isDark ? 0 : 2 * NumberLines.marker),
                    ) +
                    (p.isDark ? 0 : 2 * NumberLines.marker),
                  ),
                  child: NumberLines(
                    item: item,
                    align: TextAlign.center,
                    ink: ink,
                    marked: !p.isDark,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            IntrinsicWidth(
              child: DailyButton(
                button,
                wide: 34,
                onPage: true,
                onTap: onOpen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Hard cards in a row: the day's own first, under a short question, then
/// the bank's hardest.
class HardRow extends StatelessWidget {
  const HardRow({
    super.key,
    required this.host,
    required this.section,
    required this.items,
  });

  final ExploreHost host;
  final ExploreSection section;
  final List<DailyItem> items;

  @override
  Widget build(BuildContext context) {
    final Set<String> own = {for (final DailyItem i in items) i.pill!.id};
    final List<Pill> more = [
      for (final Pill p
          in ExploreShelves.of(host).mix.sharpest?.pills ?? const <Pill>[])
        if (!own.contains(p.id) && p.question.length <= 130) p,
    ].take(kDailyHardMore.value).toList();
    final List<Pill> shelf = [
      for (final DailyItem i in items) i.pill!,
      ...more,
    ];
    final double tall = kDailyHard.value * _taller(context);
    return SideRow(
      height: tall + 4,
      gap: 12,
      count: shelf.length,
      itemBuilder: (context, i) {
        final Pill pill = shelf[i];
        final DailyItem? item = i < items.length ? items[i] : null;
        host.seen(section, pill);
        return GestureDetector(
          key: ValueKey('daily-hard-${pill.id}'),
          behavior: HitTestBehavior.opaque,
          onTap: () {
            HapticFeedback.lightImpact();
            host.open(section, shelf, pill);
          },
          child: HardCard(
            pill: pill,
            question: item?.text('question') ?? pill.question,
            image: item?.text('image'),
            focus: item?.focus ?? 0,
            read: host.isRead(pill),
          ),
        );
      },
    );
  }
}

/// One hard card: black, with only its edge in the colour of its subject.
/// A question with a good picture of its own has that behind it.
class HardCard extends StatelessWidget {
  const HardCard({
    super.key,
    required this.pill,
    required this.question,
    this.image,
    this.focus = 0,
    this.read = false,
  });

  final Pill pill;
  final String question;
  final String? image;
  final double focus;
  final bool read;

  @override
  Widget build(BuildContext context) {
    const Color ground = Color(0xFF0B0B0D);
    final Color ink = _lit(pill.color, .5);
    final BorderRadius round = BorderRadius.circular(24);
    final String? picture = image;
    // Over a photo a colour would be lost: the subject's name is white.
    final Color head = picture == null ? ink : Colors.white;
    return Container(
      width: kDailyHard.value * .82,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: ground, borderRadius: round),
      foregroundDecoration: BoxDecoration(
        borderRadius: round,
        border: Border.all(color: ink, width: 1.5),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (picture != null) ...[
            ExcludeSemantics(
              child: DailyPhoto(image: picture, moves: false, focus: focus),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x990B0B0D),
                    Color(0x000B0B0D),
                    Color(0xD90B0B0D),
                    ground,
                  ],
                  stops: [0, .28, .72, 1],
                ),
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CardHead(
                  pill: pill,
                  ink: head,
                  labelInk: head,
                  trailing: read ? ReadMark(pill: pill, color: head) : null,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: DailyHeadline(
                    text: question,
                    min: 12,
                    max: 25,
                    height: 1.12,
                    low: picture != null,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: ink,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    upper(context, context.l10n.hardBadge),
                    style: AppText.label(
                      size: 12,
                      weight: FontWeight.w700,
                      spacing: 1,
                      height: 1,
                      color: ground,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// True stories as posters, side by side: the picture is the whole card,
/// its title at the foot. A tap plays the story.
class PosterRow extends StatelessWidget {
  const PosterRow({
    super.key,
    required this.host,
    required this.section,
    required this.items,
    required this.onOpen,
  });

  final ExploreHost host;
  final ExploreSection section;
  final List<DailyItem> items;
  final void Function(BuildContext context, DailyItem item) onOpen;

  @override
  Widget build(BuildContext context) {
    final double tall = kDailyPoster.value * _taller(context);
    final double wide = kDailyPoster.value * .69;
    return SideRow(
      height: tall + 4,
      gap: 12,
      count: items.length,
      itemBuilder: (context, i) {
        final DailyItem item = items[i];
        host.seen(section, item.pill!);
        final Color foot = item.colour('colour', const Color(0xFF120C07));
        return Builder(
          builder: (context) => Semantics(
            button: true,
            child: GestureDetector(
              key: ValueKey('daily-story-${item.pill!.id}'),
              behavior: HitTestBehavior.opaque,
              onTap: () => onOpen(context, item),
              child: Container(
                width: math.min(wide, MediaQuery.sizeOf(context).width - 64),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: foot,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (item.text('image') case final String image)
                      ExcludeSemantics(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: tall * .1),
                          child: DailyPhoto(
                            image: image,
                            moves: false,
                            focus: item.focus,
                          ),
                        ),
                      ),
                    Column(
                      children: [
                        const Spacer(flex: 40),
                        Expanded(
                          flex: 60,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.fromLTRB(18, 74, 18, 18),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  foot.withValues(alpha: 0),
                                  foot.withValues(alpha: .78),
                                  foot,
                                ],
                                stops: const [0, .46, .82],
                              ),
                            ),
                            child: DailyHeadline(
                              text: item.text('question')!,
                              min: 14,
                              max: 26,
                              height: 1.06,
                              low: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Positioned(
                      top: 14,
                      right: 14,
                      child: host.isRead(item.pill!)
                          ? ReadMark(
                              pill: item.pill!,
                              color: Colors.white,
                              size: 22,
                            )
                          : const _Play(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Play extends StatelessWidget {
  const _Play();

  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 38,
    decoration: const BoxDecoration(
      color: Color(0xFFF2F1EC),
      shape: BoxShape.circle,
    ),
    child: const Icon(
      Icons.play_arrow_rounded,
      size: 24,
      color: Color(0xFF0A0A0C),
    ),
  );
}

/// The [count] items a row of [section] shows on [today]: the next ones
/// each time its day comes round, those not read yet first.
List<DailyItem> dailyRowOf(
  ExploreSection section,
  DateTime today,
  String language, {
  required int count,
  required bool Function(Pill) isRead,
}) {
  final String? kind = section.get<String>('kind');
  final List<Object?>? raw = section.get<List<Object?>>('items');
  if (kind == null || raw == null) return const [];
  final List<DailyItem> all = [
    for (final Object? one in raw)
      if (one is Map<String, Object?>)
        if (DailyItem(
              one,
              language,
              one['card'] is String
                  ? PillBank.byId(one['card']! as String)
                  : null,
            )
            case final DailyItem item when item.fits(kind))
          item,
  ];
  if (all.isEmpty) return all;
  final int most = math.min(count, all.length);
  final int from = dailyTurn(
    today,
    start: dailyStart(section),
    count: all.length,
    weekdays: weekdaysOf(section.audience),
    weekly: section.json['per'] == 'week',
    step: most,
  );
  final List<DailyItem> turned = [
    for (int i = 0; i < all.length; i++) all[(from + i) % all.length],
  ];
  return [
    ...turned.where((i) => i.pill == null || !isRead(i.pill!)),
    ...turned.where((i) => i.pill != null && isRead(i.pill!)),
  ].take(most).toList();
}

/// [text] as large as its room lets it be, from [max] down to [min], on
/// lines of a length: never a last word left alone. At the foot when [low].
class DailyHeadline extends StatelessWidget {
  const DailyHeadline({
    super.key,
    required this.text,
    required this.min,
    required this.max,
    required this.height,
    required this.low,
    this.color = Colors.white,
    this.plain = false,
  });

  final String text;
  final double min, max, height;
  final bool low;
  final Color color;

  /// In the sans of running text rather than the serif of a headline.
  final bool plain;

  TextStyle _style(double size) => (plain
      ? AppText.body(
          size: size,
          weight: FontWeight.w500,
          height: height,
          color: color,
        )
      : AppText.display(
          size: size,
          weight: FontWeight.w600,
          height: height,
          spacing: -.027 * size,
          color: color,
        ));

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final TextPainter p = TextPainter(
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        locale: Localizations.maybeLocaleOf(context),
      );
      final TextStyle base = DefaultTextStyle.of(context).style;
      double size = max;
      while (true) {
        p.text = TextSpan(text: text, style: base.merge(_style(size)));
        p.layout(maxWidth: box.maxWidth);
        if (size <= min ||
            (p.height <= box.maxHeight &&
                p.minIntrinsicWidth <= box.maxWidth)) {
          break;
        }
        size -= .5;
      }
      p.dispose();
      final TextStyle style = _style(size);
      return Align(
        alignment: low
            ? AlignmentDirectional.bottomStart
            : AlignmentDirectional.topStart,
        // Running text is as tall as it is, so what follows it is near.
        heightFactor: plain ? 1 : null,
        child: SizedBox(
          width: evenWidth(context, text, style, box.maxWidth),
          child: Text(text, style: style, overflow: TextOverflow.fade),
        ),
      );
    },
  );
}
