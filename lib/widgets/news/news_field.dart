/// The pieces of the news flow (docs/explore/NEWS.md, prototyped in
/// tool/news_flow_shots.dart): a story's colour field, its compact card for
/// the rows that swipe, the glass pill that leads on, the desk chips, and
/// the carousel with the next card peeking.
///
/// No photographs: each story stands on its desk's colour, lit from a
/// corner, with a small drawing of its own over it (bars, orbits, contours,
/// a grid, waves, rings), chosen by the story so a row is never all alike.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../courses/voice.dart' show VoicePlayer;
import '../../data/news_paper.dart';
import '../../data/topics.dart';
import '../../l10n/l10n.dart';
import '../../models/pill.dart';
import '../../theme.dart';
import '../explore/challenges.dart' show ChallengeDots;
import '../hand_glass.dart' show LiquidGlass;
import 'news_parts.dart';

/// The drawings a story's field can carry.
enum NewsMotif { bars, orbit, contour, grid, wave, rings }

/// The drawing of [pill]'s field: the same for a story every time.
NewsMotif newsMotif(Pill pill) {
  int h = 0;
  for (final int c in pill.id.codeUnits) {
    h = (h * 31 + c) & 0x3fffffff;
  }
  return NewsMotif.values[h % NewsMotif.values.length];
}

/// A desk by its key ([NewsPaper.deskOf]): its name and colour.
NewsDesk newsDeskOf(BuildContext context, String key) {
  if (key == NewsPaper.worldDesk) {
    return NewsDesk(context.l10n.newsWorld, context.p.ink);
  }
  final String? topic = topicKeyForName(key);
  final TopicStyle? style = topic == null ? null : kTopics[topic];
  return NewsDesk(
    topic == null ? key : context.l10n.subjectName(topic),
    style?.color ?? context.p.ink,
  );
}

/// What Listen reads of a story: its headline, its lines, its points and
/// the reasoning behind it.
String newsSpoken(Pill pill) {
  final NewsScene s = pill.scene! as NewsScene;
  return [
    s.headline,
    if (s.summary.isNotEmpty) s.summary,
    ...s.points,
    if (s.simply.isNotEmpty) s.simply,
    pill.answer,
  ].where((t) => t.isNotEmpty).join('\n\n');
}

/// Reads [pill] aloud. Tests replace it.
void Function(Pill pill) newsListen = (Pill pill) {
  VoicePlayer.instance.play(
    pill.id,
    newsSpoken(pill),
    title: (pill.scene! as NewsScene).headline,
  );
};

/// About a minute a hundred and sixty words, at least one.
int newsMinutes(Iterable<Pill> stories) {
  int words = 0;
  for (final Pill p in stories) {
    words += newsSpoken(p).split(RegExp(r'\s+')).length;
  }
  return math.max(1, (words / 160).round());
}

/// A story's colour field: its desk's light from a corner, and its drawing
/// faint over it.
class NewsFieldPainter extends CustomPainter {
  const NewsFieldPainter({
    required this.color,
    required this.motif,
    required this.ground,
    this.strength = 1,
  });

  final Color color;
  final NewsMotif motif;
  final Color ground;
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final double w = size.width, h = size.height;
    canvas.drawRect(rect, Paint()..color = ground);
    final Offset corner = Offset(w * 0.92, h * 0.02);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: 0.42 * strength),
            color.withValues(alpha: 0.10 * strength),
            color.withValues(alpha: 0),
          ],
          stops: const [0, 0.45, 1],
        ).createShader(Rect.fromCircle(center: corner, radius: w * 0.95)),
    );
    final Paint line = Paint()
      ..color = color.withValues(alpha: 0.30 * strength)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    switch (motif) {
      case NewsMotif.bars:
        final double bw = w * 0.045;
        for (int i = 0; i < 7; i++) {
          final double bh = h * (0.12 + 0.05 * i + (i * 37 % 5) * 0.01);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(w * 0.60 + i * bw * 1.6, h * 0.04, bw, bh),
              Radius.circular(bw / 2),
            ),
            Paint()
              ..color = color.withValues(alpha: (0.10 + i * 0.03) * strength),
          );
        }
      case NewsMotif.orbit:
        final Offset o = Offset(w * 0.86, h * 0.12);
        for (int i = 1; i <= 4; i++) {
          canvas.drawOval(
            Rect.fromCenter(
              center: o,
              width: w * 0.22 * i,
              height: w * 0.11 * i,
            ),
            line,
          );
        }
        canvas.drawCircle(
          o,
          6,
          Paint()..color = color.withValues(alpha: 0.8 * strength),
        );
      case NewsMotif.contour:
        final Offset o = Offset(w * 0.95, 0);
        for (int i = 1; i <= 7; i++) {
          final Path p = Path();
          for (int a = 0; a <= 40; a++) {
            final double t = math.pi * 0.5 + a / 40 * math.pi * 0.5;
            final double r = w * 0.07 * i * (1 + 0.08 * math.sin(a * 0.6 + i));
            final Offset pt =
                o + Offset(math.cos(t) * r * 1.3, math.sin(t).abs() * r);
            a == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
          }
          canvas.drawPath(p, line);
        }
      case NewsMotif.grid:
        for (double x = w * 0.55; x < w; x += 14) {
          for (double y = 10; y < h * 0.4; y += 14) {
            final double d = (Offset(x, y) - Offset(w, 0)).distance / w;
            canvas.drawCircle(
              Offset(x, y),
              1.3,
              Paint()
                ..color = color.withValues(
                  alpha: (0.5 - d * 0.6).clamp(0.0, 1.0) * strength,
                ),
            );
          }
        }
      case NewsMotif.wave:
        for (int i = 0; i < 6; i++) {
          final Path p = Path();
          for (int a = 0; a <= 60; a++) {
            final double x = w * 0.45 + a / 60 * w * 0.6;
            final double y =
                h * (0.06 + i * 0.035) +
                math.sin(a / 60 * math.pi * 2 + i * 0.5) * h * 0.04;
            a == 0 ? p.moveTo(x, y) : p.lineTo(x, y);
          }
          canvas.drawPath(p, line);
        }
      case NewsMotif.rings:
        final Offset o = Offset(w * 0.88, h * 0.1);
        for (int i = 1; i <= 6; i++) {
          canvas.drawCircle(o, i * w * 0.05, line);
        }
    }
  }

  @override
  bool shouldRepaint(NewsFieldPainter old) =>
      old.color != color ||
      old.motif != motif ||
      old.ground != ground ||
      old.strength != strength;
}

/// [child] on [pill]'s colour field, in rounded corners.
class NewsField extends StatelessWidget {
  const NewsField({
    super.key,
    required this.pill,
    required this.child,
    this.radius = 24,
    this.strength = 1,
  });

  final Pill pill;
  final Widget child;
  final double radius;
  final double strength;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: CustomPaint(
        painter: NewsFieldPainter(
          color: NewsDesk.of(context, pill).color,
          motif: newsMotif(pill),
          ground: p.surfaceRaised,
          strength: p.isDark ? strength : strength * 0.6,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: p.line),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// A desk's name in small capitals, after a dot in its colour.
class NewsDeskTag extends StatelessWidget {
  const NewsDeskTag({super.key, required this.desk, this.size = 11});

  final NewsDesk desk;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(color: desk.color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          desk.name.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.label(
            size: size,
            spacing: 1.1,
            height: 1.2,
            color: context.p.ink,
          ),
        ),
      ),
    ],
  );
}

/// A pill of glass: a label, an icon before it or a chevron after.
class NewsGlassPill extends StatelessWidget {
  const NewsGlassPill({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.chevron = false,
    this.height = 34,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool chevron;
  final double height;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: LiquidGlass(
          radius: height / 2,
          shadow: false,
          child: SizedBox(
            height: height,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: height * 0.42),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 17, color: p.ink),
                    const SizedBox(width: 5),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(
                        size: 13.5,
                        weight: FontWeight.w600,
                        height: 1.1,
                        color: p.ink,
                      ),
                    ),
                  ),
                  if (chevron) ...[
                    const SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: p.inkMuted,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The round play button on a story's card: Listen.
class NewsPlay extends StatelessWidget {
  const NewsPlay({super.key, required this.pill, this.size = 32});

  final Pill pill;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: context.l10n.newsListen,
    child: GestureDetector(
      key: ValueKey('news-play-${pill.id}'),
      behavior: HitTestBehavior.opaque,
      onTap: () => newsListen(pill),
      child: LiquidGlass(
        circle: true,
        shadow: false,
        child: SizedBox.square(
          dimension: size,
          child: Icon(
            Icons.play_arrow_rounded,
            size: size * 0.6,
            color: context.p.ink,
          ),
        ),
      ),
    ),
  );
}

/// A story's compact card, for the rows that swipe: its desk, how long ago
/// and how many outlets, its headline and a line of it, and Listen.
class NewsRowCard extends StatelessWidget {
  const NewsRowCard({
    super.key,
    required this.pill,
    required this.read,
    required this.onTap,
    this.lead = false,
    this.title = 20,
  });

  final Pill pill;
  final bool read;
  final VoidCallback onTap;

  /// The lead of the day: marked so, and its summary in two lines.
  final bool lead;
  final double title;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final NewsScene s = pill.scene! as NewsScene;
    final NewsDesk desk = NewsDesk.of(context, pill);
    final String? ago = newsAgo(context, s);
    final String meta = [
      ?ago,
      context.l10n.newsOutlets(s.outlets.length),
    ].join('  ·  ').toUpperCase();
    return Semantics(
      button: true,
      child: GestureDetector(
        key: ValueKey('explore-${pill.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: NewsField(
          pill: pill,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (lead) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: p.ink.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          context.l10n.newsLead.toUpperCase(),
                          style: AppText.label(
                            size: 10,
                            spacing: 1.1,
                            color: p.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Flexible(child: NewsDeskTag(desk: desk)),
                  ],
                ),
                const Spacer(),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.label(
                    size: 10.5,
                    spacing: 1.0,
                    color: p.inkMuted,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  s.headline,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.display(
                    size: title,
                    weight: FontWeight.w600,
                    height: 1.14,
                    spacing: -0.3,
                    color: read ? p.inkMuted : p.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        s.summary.isNotEmpty ? s.summary : s.panels.first.text,
                        maxLines: lead ? 2 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          size: 13.5,
                          height: 1.35,
                          color: p.inkMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    NewsPlay(pill: pill),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Stories in a row that swipes, the next one peeking at the edge, and dots
/// under them when [dots].
class NewsCarousel extends StatefulWidget {
  const NewsCarousel({
    super.key,
    required this.stories,
    required this.isRead,
    required this.onOpen,
    this.onShown,
    this.height = 214,
    this.dots = true,
    this.name = 'news-row',
  });

  final List<Pill> stories;
  final bool Function(Pill) isRead;
  final void Function(Pill) onOpen;
  final void Function(Pill)? onShown;
  final double height;
  final bool dots;

  /// What its keys are named after.
  final String name;

  @override
  State<NewsCarousel> createState() => _NewsCarouselState();
}

class _NewsCarouselState extends State<NewsCarousel> {
  PageController? _pages;
  double _fraction = 0;
  final Set<String> _said = {};

  @override
  void initState() {
    super.initState();
    _say(0);
  }

  void _say(int i) {
    if (i >= widget.stories.length) return;
    final Pill p = widget.stories[i];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _said.add(p.id)) widget.onShown?.call(p);
    });
  }

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  PageController _controller(double width) {
    // A card about as wide as a phone allows less the next one's edge,
    // never wider than a reading width.
    final double card = math.min(width - 56, 360);
    final double fraction = ((card + 10) / width).clamp(0.3, 1.0);
    if (_pages == null || (fraction - _fraction).abs() > 0.001) {
      final int at = _pages?.hasClients == true
          ? (_pages!.page ?? 0).round()
          : 0;
      _pages?.dispose();
      _pages = PageController(viewportFraction: fraction, initialPage: at);
      _fraction = fraction;
    }
    return _pages!;
  }

  void _go(int page) => _pages?.animateToPage(
    page,
    duration: MediaQuery.disableAnimationsOf(context)
        ? const Duration(milliseconds: 1)
        : const Duration(milliseconds: 320),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final int count = widget.stories.length;
    return LayoutBuilder(
      builder: (context, box) {
        final PageController pages = _controller(box.maxWidth);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: widget.height,
              child: PageView.builder(
                key: PageStorageKey<String>(widget.name),
                controller: pages,
                padEnds: false,
                itemCount: count,
                onPageChanged: _say,
                itemBuilder: (context, i) => Padding(
                  padding: EdgeInsets.only(left: i == 0 ? 16 : 5, right: 5),
                  child: NewsRowCard(
                    pill: widget.stories[i],
                    read: widget.isRead(widget.stories[i]),
                    onTap: () => widget.onOpen(widget.stories[i]),
                  ),
                ),
              ),
            ),
            if (widget.dots && count > 1) ...[
              const SizedBox(height: 4),
              ChallengeDots(
                controller: pages,
                count: count,
                onPick: _go,
                name: widget.name,
              ),
            ],
          ],
        );
      },
    );
  }
}

/// The desks as chips: All, then each desk after a dot in its colour; the
/// one [at] filled. A tap on one picks it (null for All).
class NewsDeskChips extends StatelessWidget {
  const NewsDeskChips({
    super.key,
    required this.desks,
    required this.at,
    required this.onPick,
  });

  final List<String> desks;
  final String? at;
  final ValueChanged<String?> onPick;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    Widget chip(String? key) {
      final bool on = key == at;
      final NewsDesk? desk = key == null ? null : newsDeskOf(context, key);
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Semantics(
          button: true,
          selected: on,
          child: GestureDetector(
            key: ValueKey('news-chip-${key ?? 'all'}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => onPick(key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: on ? p.ink : p.surfaceRaised,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: on ? p.ink : p.line),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (desk != null) ...[
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: desk.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 7),
                  ],
                  Text(
                    desk?.name ?? context.l10n.all,
                    style: AppText.body(
                      size: 14,
                      weight: FontWeight.w600,
                      height: 1.1,
                      color: on ? p.surface : p.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [chip(null), for (final String d in desks) chip(d)],
      ),
    );
  }
}
