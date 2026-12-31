/// The pieces of the news flow (docs/explore/NEWS.md, prototyped in
/// tool/news_flow_shots.dart): a story's colour field, its compact card for
/// the rows that swipe, the glass pill that leads on, the desk chips, and
/// the carousel with the next card peeking.
///
/// A story stands on its photograph when the paper may show one, dark only
/// behind its words. One without stands on its desk's colour, lit from a
/// corner, with a small drawing of its own over it (bars, orbits, contours,
/// a grid, waves, rings), chosen by the story so a row is never all alike.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../courses/voice.dart' show VoicePlayer;
import '../../sync/voice_clip_client.dart' show VoiceAsk;
import '../../data/news_paper.dart';
import '../../data/topics.dart';
import '../../l10n/l10n.dart';
import '../../models/pill.dart';
import '../../remote/knobs.dart';
import '../../theme.dart';
import '../fit_text.dart';
import '../hand_glass.dart' show LiquidGlass;
import 'news_listen_mark.dart';
import 'news_parts.dart';
import '../explore/section_look.dart' show ShelfScale;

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
    return NewsDesk(context.l10n.newsWorld, context.p.ink, plain: true);
  }
  final String? topic = topicKeyForName(key);
  final TopicStyle? style = topic == null ? null : kTopics[topic];
  return NewsDesk(
    topic == null ? key : context.l10n.subjectName(topic),
    style?.color ?? context.p.ink,
    plain: style == null,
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
  if (NewsListenMark.toggle(pill.id)) return;
  VoicePlayer.instance.play(
    pill.id,
    newsSpoken(pill),
    title: pill.scene is NewsScene
        ? (pill.scene! as NewsScene).headline
        : pill.question,
    story: pill,
    ask: VoiceAsk.news([pill.id]),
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

/// How a picture's address becomes a picture: the network's, and in a
/// photograph of the app a file's.
typedef NewsPhoto = ImageProvider Function(Uri url);

/// [child] on [pill]'s colour field, in rounded corners; over its
/// photograph when the story has one (owner, 20 December 2026: pictures
/// as the news apps have them, only those the paper may show).
class NewsField extends StatefulWidget {
  const NewsField({
    super.key,
    required this.pill,
    required this.child,
    this.radius = 24,
    this.strength = 1,
    this.image,
  });

  final Pill pill;
  final Widget child;
  final double radius;
  final double strength;

  /// The story's photograph, when the caller has it already; else the one
  /// its scene names ([NewsScene.picture]).
  final ImageProvider? image;

  /// Photographs on the stories (1) or the drawn fields alone (0).
  static const RemoteNumber kPictures = RemoteNumber(
    'news.pictures',
    fallback: 1,
    min: 0,
    max: 1,
  );

  /// How dark the foot of a photograph goes under the words, in hundredths.
  static const RemoteNumber kScrim = RemoteNumber(
    'news.pictureScrim',
    fallback: 94,
    min: 60,
    max: 100,
  );

  /// How much of the subject's colour that foot has, in hundredths; the
  /// rest is black. A fifth of it turned a yellow desk's photographs olive.
  static const RemoteNumber kTint = RemoteNumber(
    'news.pictureTint',
    fallback: 3,
    min: 0,
    max: 40,
  );

  /// Over how many points above its words a photograph darkens into that
  /// foot; higher up it is left as it was taken.
  static const RemoteNumber kFade = RemoteNumber(
    'news.pictureFade',
    fallback: 72,
    min: 0,
    max: 200,
  );

  /// How dark a photograph's top edge goes, under the subject's name, in
  /// hundredths; it is as it was taken again a finger's width further down.
  static const RemoteNumber kTop = RemoteNumber(
    'news.pictureTop',
    fallback: 60,
    min: 0,
    max: 100,
  );

  /// How much taller a story stands with its photograph, in points, alone
  /// or in a row: room for the picture over the words.
  static const RemoteNumber kLift = RemoteNumber(
    'news.pictureLift',
    fallback: 140,
    min: 0,
    max: 160,
  );

  /// How much of a card's height its photograph takes, in hundredths from
  /// the top: the rest is the words'. Filling the card, a wide photograph
  /// showed its sky and kept its city behind the headline.
  static const RemoteNumber kTall = RemoteNumber(
    'news.pictureTall',
    fallback: 74,
    min: 40,
    max: 100,
  );

  /// The picture at an address; a camera swaps it for a file's.
  static NewsPhoto photo = _network;
  static ImageProvider _network(Uri url) => NetworkImage(url.toString());

  /// [pill]'s photograph, or null: none named, or switched off.
  static ImageProvider? photoOf(Pill pill) {
    final NewsPicture? pic = pictureOf(pill);
    return pic == null || kPictures.value != 1 ? null : photo(pic.url);
  }

  /// The photograph [pill] names, shown or not.
  static NewsPicture? pictureOf(Pill pill) {
    final Scene? s = pill.scene;
    return s is NewsScene ? s.picture : null;
  }

  /// How much taller than its words ask a card of [stories] stands: [kLift]
  /// when one of them has a photograph, nothing when none has.
  static double liftOf(Iterable<Pill> stories) =>
      stories.any((s) => photoOf(s) != null) ? kLift.value.toDouble() : 0;

  @override
  State<NewsField> createState() => _NewsFieldState();
}

class _NewsFieldState extends State<NewsField> {
  ImageProvider? _shot;
  ImageStream? _stream;
  late final ImageStreamListener _listener = ImageStreamListener(
    (_, _) {
      if (mounted && !_loaded) setState(() => _loaded = true);
    },
    onError: (_, _) {
      if (mounted && _loaded) setState(() => _loaded = false);
    },
  );

  /// The photograph is here to be painted: until then, and for good if it
  /// never comes, the story stands on its drawn field as it always did.
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(NewsField old) {
    super.didUpdateWidget(old);
    _resolve();
  }

  void _resolve() {
    final ImageProvider? shot = widget.image ?? NewsField.photoOf(widget.pill);
    if (shot == _shot && (_stream != null || shot == null)) return;
    _stream?.removeListener(_listener);
    _shot = shot;
    _loaded = false;
    _stream = shot?.resolve(createLocalImageConfiguration(context));
    _stream?.addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final Pill pill = widget.pill;
    final double radius = widget.radius;
    final Color desk = NewsDesk.of(context, pill).color;
    final ImageProvider? shot = _loaded ? _shot : null;
    if (shot == null) {
      return ClipRRect(
        borderRadius: rounded(radius),
        child: CustomPaint(
          painter: NewsFieldPainter(
            color: desk,
            motif: newsMotif(pill),
            ground: p.surfaceRaised,
            strength: p.isDark ? widget.strength : widget.strength * 0.6,
          ),
          child: widget.child,
        ),
      );
    }
    // On a photograph the words are the night's, whatever the hour: light
    // on a foot of near black, which the words bring with them ([NewsFoot]).
    // Above them the picture is left as it was taken: a face hidden behind
    // its headline is no picture of the story (31 December 2026).
    final ThemeData night = buildAstutoTheme(Brightness.dark);
    final Color ground = Color.alphaBlend(
      desk.withValues(alpha: NewsField.kTint.value / 100),
      const Color(0xFF101012),
    );
    final double top = NewsField.kTop.value / 100;
    return ClipRRect(
      borderRadius: rounded(radius),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(child: ColoredBox(color: ground)),
          Positioned.fill(
            child: FractionallySizedBox(
              alignment: Alignment.topCenter,
              heightFactor: NewsField.kTall.value / 100,
              child: Image(
                image: shot,
                fit: BoxFit.cover,
                // What it has no room for goes from its foot, unless the
                // paper says otherwise: a portrait has its face above.
                alignment: Alignment(
                  0,
                  (NewsField.pictureOf(pill)?.at ?? 0) / 50 - 1,
                ),
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => ColoredBox(color: ground),
              ),
            ),
          ),
          // Its lower edge melts into the card, behind the words.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [
                    NewsField.kTall.value / 100 - 0.17,
                    NewsField.kTall.value / 100,
                  ],
                  colors: [ground.withValues(alpha: 0), ground],
                ),
              ),
            ),
          ),
          // Dark for a moment at the very top too, under the subject's name.
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 96,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0, 0.35, 1],
                  colors: [
                    ground.withValues(alpha: top),
                    ground.withValues(alpha: top * 0.8),
                    ground.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Theme(
            data: night,
            child: _OnPhoto(ground: ground, child: widget.child),
          ),
        ],
      ),
    );
  }
}

/// Told to the words of a card that stands on its photograph: what the
/// picture's foot is made of.
class _OnPhoto extends InheritedWidget {
  const _OnPhoto({required this.ground, required super.child});

  final Color ground;

  @override
  bool updateShouldNotify(_OnPhoto old) => old.ground != ground;
}

/// A story's words, which may stand on its photograph ([NewsField]): there
/// the picture darkens just above them and stays dark behind them, however
/// tall the card is and however many lines they take. Elsewhere, only them.
class NewsFoot extends StatelessWidget {
  const NewsFoot({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Color? ground = context
        .dependOnInheritedWidgetOfExactType<_OnPhoto>()
        ?.ground;
    if (ground == null) return child;
    return CustomPaint(
      painter: _FootPainter(
        ground: ground,
        solid: NewsField.kScrim.value / 100,
        fade: NewsField.kFade.value.toDouble(),
      ),
      child: child,
    );
  }
}

class _FootPainter extends CustomPainter {
  const _FootPainter({
    required this.ground,
    required this.solid,
    required this.fade,
  });

  final Color ground;

  /// How dark behind the words, and over how many points above them the
  /// dark comes.
  final double solid, fade;

  /// Past the words on every side, to the edges of any card: the card's own
  /// corners cut it.
  static const double _past = 80;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect foot = Rect.fromLTRB(
      -_past,
      -fade,
      size.width + _past,
      size.height + _past,
    );
    // Most of the way by the first small line, whole under the headline.
    double at(double y) => ((y + fade) / foot.height).clamp(0.0, 1.0);
    canvas.drawRect(
      foot,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0, at(-fade * 0.45), at(0), at(30), 1],
          colors: [
            ground.withValues(alpha: 0),
            ground.withValues(alpha: solid * 0.42),
            ground.withValues(alpha: solid * 0.92),
            ground.withValues(alpha: solid * 0.96),
            ground.withValues(alpha: solid),
          ],
        ).createShader(foot),
    );
  }

  @override
  bool shouldRepaint(_FootPainter old) =>
      old.ground != ground || old.solid != solid || old.fade != fade;
}

/// The story's photograph at the head of its page, with who made it and
/// under what licence beneath it: a picture is never shown uncredited.
/// Nothing when the story has none, or it does not load.
class NewsStoryPicture extends StatefulWidget {
  const NewsStoryPicture({super.key, required this.pill});

  final Pill pill;

  /// How tall the picture stands on the story's page, in points.
  static const RemoteNumber kHeight = RemoteNumber(
    'news.storyPicture',
    fallback: 210,
    min: 120,
    max: 360,
  );

  /// Which part of a photograph taller than that it keeps, in hundredths
  /// from its top: high, where a portrait has its face. The paper may say
  /// it of a single one ([NewsPicture.at]).
  static const RemoteNumber kAt = RemoteNumber(
    'news.storyPictureAt',
    fallback: 7,
    min: 0,
    max: 100,
  );

  @override
  State<NewsStoryPicture> createState() => _NewsStoryPictureState();
}

class _NewsStoryPictureState extends State<NewsStoryPicture> {
  bool _failed = false;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final NewsPicture? pic = NewsField.pictureOf(widget.pill);
    final ImageProvider? shot = NewsField.photoOf(widget.pill);
    if (pic == null || shot == null || _failed) return const SizedBox.shrink();
    return Pad(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: rounded(22),
            child: SizedBox(
              height: NewsStoryPicture.kHeight.value.toDouble(),
              child: Image(
                key: ValueKey('news-picture-${widget.pill.id}'),
                image: shot,
                fit: BoxFit.cover,
                alignment: Alignment(
                  0,
                  (pic.at ?? NewsStoryPicture.kAt.value) / 50 - 1,
                ),
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) setState(() => _failed = true);
                  });
                  return const SizedBox.shrink();
                },
                frameBuilder: (_, picture, frame, sync) => AnimatedOpacity(
                  opacity: frame == null && !sync ? 0 : 1,
                  duration: const Duration(milliseconds: 220),
                  child: picture,
                ),
              ),
            ),
          ),
          const Gap(7),
          Text(
            pic.line,
            key: ValueKey('news-credit-${widget.pill.id}'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.body(size: 12, color: p.inkMuted),
          ),
        ],
      ),
    );
  }
}

/// A desk's name in small capitals, after a dot in its colour.
class NewsDeskTag extends StatelessWidget {
  const NewsDeskTag({super.key, required this.desk, this.size = 12});

  final NewsDesk desk;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          color: desk.mark(context),
          shape: BoxShape.circle,
        ),
      ),
      const Gap.across(6),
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
            child: Pad(
              padding: EdgeInsets.symmetric(horizontal: height * 0.42),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 17, color: p.ink),
                    const Gap.across(5),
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
                    const Gap.across(2),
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
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: context.p.ink, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: NewsListenMark(
          id: pill.id,
          size: size * 0.62,
          color: context.p.surface,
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
    this.image,
  });

  final Pill pill;
  final bool read;
  final VoidCallback onTap;

  /// The story's photograph, when it has one ([NewsField.image]).
  final ImageProvider? image;

  /// The lead of the day: marked so, and its summary in two lines.
  final bool lead;
  final double title;

  @override
  Widget build(BuildContext context) {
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
          image: image,
          // Read under the field: on a photograph the words are the
          // night's ([NewsField]).
          child: Builder(
            builder: (context) {
              final Palette p = context.p;
              return Pad(
                padding: const EdgeInsets.fromLTRB(18, 16, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (lead) ...[
                          Container(
                            padding: margins(
                              context,
                              const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                            ),
                            decoration: BoxDecoration(
                              color: p.ink.withValues(alpha: 0.12),
                              borderRadius: rounded(6),
                            ),
                            child: Text(
                              context.l10n.newsLead.toUpperCase(),
                              style: AppText.label(
                                size: 12,
                                spacing: 1.1,
                                color: p.ink,
                              ),
                            ),
                          ),
                          const Gap.across(8),
                        ],
                        Flexible(child: NewsDeskTag(desk: desk)),
                      ],
                    ),
                    const Spacer(),
                    NewsFoot(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            meta,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.label(
                              size: 12,
                              spacing: 1.0,
                              color: p.inkMuted,
                            ),
                          ),
                          const Gap(7),
                          // Whole, a little smaller where its three lines
                          // ask it, and no word of it alone on the last.
                          FitText(
                            s.headline,
                            minSize: title * 0.8,
                            maxLines: 3,
                            ellipsis: true,
                            balanced: true,
                            style: AppText.display(
                              size: title,
                              weight: FontWeight.w600,
                              height: 1.14,
                              spacing: -0.3,
                              // Full contrast, read or not: a headline on a
                              // card is never greyed (a read one used to fall
                              // to inkMuted, which read as a dimmed, disabled
                              // card).
                              color: p.ink,
                            ),
                          ),
                          const Gap(8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Text(
                                  s.summary.isNotEmpty
                                      ? s.summary
                                      : s.panels.first.text,
                                  maxLines: lead ? 2 : 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.body(
                                    size: 13.5,
                                    height: 1.35,
                                    color: p.inkMuted,
                                  ),
                                ),
                              ),
                              const Gap.across(10),
                              NewsPlay(pill: pill),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Stories in a row that swipes, the next one peeking at the edge.
class NewsCarousel extends StatefulWidget {
  const NewsCarousel({
    super.key,
    required this.stories,
    required this.isRead,
    required this.onOpen,
    this.onShown,
    this.height = 214,
    this.name = 'news-row',
    this.dots = false,
  });

  /// A quiet page indicator under the cards ([NewsPageDots]).
  final bool dots;

  final List<Pill> stories;
  final bool Function(Pill) isRead;
  final void Function(Pill) onOpen;
  final void Function(Pill)? onShown;
  final double height;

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

  /// Where the first card's edge stands, and the gap between two cards.
  static const double _gutter = 16, _gap = 10;

  PageController _controller(double width, double scale) {
    // The pages start [_gap] short of the gutter, each card after a gap, so
    // every card that settles stands at the gutter and the one before it
    // is out of sight. A card is as wide as leaves the next one's edge
    // peeking, never wider than a reading width.
    final double view = width - (_gutter - _gap);
    // Larger (`size` l), a card takes more of the page, up to all of it
    // but the next one's edge.
    final double card = math.min(width - _gutter - 44, 360 * scale);
    final double fraction = ((card + _gap) / view).clamp(0.3, 1.0);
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

  @override
  Widget build(BuildContext context) {
    final int count = widget.stories.length;
    // The document sizes the row (`size`: s, m, l): the cards as much taller.
    final double scale = ShelfScale.of(context);
    final double height =
        (widget.height + NewsField.liftOf(widget.stories)) * scale;
    if (count == 1) {
      // One story: the card full width between the gutters, as the other
      // blocks' cards stand, nothing to swipe to and no dots.
      final Pill only = widget.stories.first;
      return Pad(
        padding: const EdgeInsets.symmetric(horizontal: _gutter),
        child: SizedBox(
          height: height,
          child: NewsRowCard(
            pill: only,
            read: widget.isRead(only),
            onTap: () => widget.onOpen(only),
          ),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final PageController pages = _controller(box.maxWidth, scale);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: height,
              padding: margins(
                context,
                const EdgeInsets.only(left: _gutter - _gap),
              ),
              child: NewsSideFade(
                start: 6,
                end: 24,
                child: PageView.builder(
                  key: PageStorageKey<String>(widget.name),
                  controller: pages,
                  padEnds: false,
                  itemCount: count,
                  onPageChanged: _say,
                  itemBuilder: (context, i) => Pad(
                    padding: const EdgeInsets.only(left: _gap),
                    child: NewsRowCard(
                      pill: widget.stories[i],
                      read: widget.isRead(widget.stories[i]),
                      onTap: () => widget.onOpen(widget.stories[i]),
                    ),
                  ),
                ),
              ),
            ),
            if (widget.dots && count > 1) ...[
              const Gap(14),
              NewsPageDots(
                key: ValueKey('${widget.name}-dots'),
                controller: pages,
                count: count,
              ),
            ],
          ],
        );
      },
    );
  }
}

/// A page indicator in the quiet manner of a system pager: tiny dots, the
/// current one drawn out into a short pill, all in the ink at low alpha so
/// it sits under the cards without competing with them. It follows the
/// swipe continuously, the pill sliding from one dot to the next.
class NewsPageDots extends StatelessWidget {
  const NewsPageDots({
    super.key,
    required this.controller,
    required this.count,
  });

  final PageController controller;
  final int count;

  static const double _dot = 5, _pill = 16, _space = 6;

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
        return Semantics(
          container: true,
          value: context.l10n.challengesPage(shown + 1, count),
          child: ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < count; i++)
                  Builder(
                    builder: (context) {
                      final double near = (1 - (at - i).abs()).clamp(0.0, 1.0);
                      return Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: _space / 2,
                        ),
                        width: _dot + (_pill - _dot) * near,
                        height: _dot,
                        decoration: BoxDecoration(
                          color: ink.withValues(alpha: 0.16 + 0.54 * near),
                          borderRadius: rounded(_dot / 2),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The desks as chips: All, then each desk after a dot in its colour; the
/// one [at] filled. A tap on one picks it (null for All).
class NewsDeskChips extends StatefulWidget {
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
  State<NewsDeskChips> createState() => _NewsDeskChipsState();
}

/// Drawn as Explore's subject row draws its chips: a soft ground, corners
/// of 12, the desk's dot in its colour; lit in the desk's colour when
/// chosen, "All" in the page's inverse. A chip chosen from elsewhere (a
/// desk's See all) is brought into view.
class _NewsDeskChipsState extends State<NewsDeskChips> {
  final Map<String, GlobalKey> _keys = {};

  GlobalKey _keyOf(String? desk) =>
      _keys.putIfAbsent(desk ?? '', () => GlobalKey());

  @override
  void initState() {
    super.initState();
    // Built again with a desk chosen (the page scrolled back up to it).
    if (widget.at != null) _reveal();
  }

  @override
  void didUpdateWidget(NewsDeskChips old) {
    super.didUpdateWidget(old);
    if (old.at != widget.at) _reveal();
  }

  void _reveal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? chip = _keys[widget.at ?? '']?.currentContext;
      if (!mounted || chip == null) return;
      // The row's own scroll only: the page around it may be moving to
      // its top at the same time.
      final RenderObject? box = chip.findRenderObject();
      if (box == null) return;
      Scrollable.of(chip).position.ensureVisible(
        box,
        alignment: 0.5,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final String? at = widget.at;
    Widget chip(String? key) {
      final bool on = key == at;
      final NewsDesk? desk = key == null ? null : newsDeskOf(context, key);
      final Color lit = desk?.color ?? p.inverse;
      final Color ink = desk == null
          ? (on ? p.onInverse : p.ink)
          : (on ? inkOn(lit) : p.ink);
      return Pad(
        key: _keyOf(key),
        padding: const EdgeInsets.only(right: 7),
        child: Semantics(
          button: true,
          selected: on,
          child: GestureDetector(
            key: ValueKey('news-chip-${key ?? 'all'}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => widget.onPick(key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              constraints: const BoxConstraints(minHeight: 36, minWidth: 44),
              padding: margins(
                context,
                const EdgeInsets.symmetric(horizontal: 13),
              ),
              decoration: BoxDecoration(
                color: on ? lit : p.ink.withValues(alpha: 0.06),
                borderRadius: rounded(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (desk != null) ...[
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: on ? ink : desk.mark(context),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const Gap.across(8),
                  ],
                  Text(
                    desk?.name ?? context.l10n.all,
                    style: AppText.body(
                      size: 13,
                      weight: FontWeight.w600,
                      height: 1.1,
                      color: on ? ink : p.ink.withValues(alpha: 0.62),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // The row fades out at its edges, so a chip cut by the screen reads
    // as more to swipe to, not as a mistake.
    return SizedBox(
      height: MediaQuery.textScalerOf(context).scale(36).clamp(36, 54),
      child: NewsSideFade(
        // Every chip built, so the chosen one can be brought into view.
        child: SingleChildScrollView(
          key: const ValueKey('news-chips'),
          scrollDirection: Axis.horizontal,
          padding: margins(context, const EdgeInsets.fromLTRB(20, 0, 28, 0)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              chip(null),
              for (final String d in widget.desks) chip(d),
            ],
          ),
        ),
      ),
    );
  }
}

/// The foot of a page of the news: what scrolls down goes soft and
/// dissolves into the page's colour over the home bar, in many steps so
/// the fade shows no bands. Lay it over the page; it takes no taps.
class NewsSoftBottom extends StatelessWidget {
  const NewsSoftBottom({super.key, required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final Color ground = context.p.surface;
    const int steps = 12;
    return IgnorePointer(
      child: SizedBox(
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                for (int i = 0; i <= steps; i++)
                  // Eased, so the fade starts gently and has no edge.
                  ground.withValues(
                    alpha: Curves.easeInOutSine.transform(i / steps) * 0.96,
                  ),
              ],
              stops: [for (int i = 0; i <= steps; i++) i / steps],
            ),
          ),
        ),
      ),
    );
  }
}

/// [child], a row that swipes sideways, fading out at both its edges: by
/// [start] on the left, [end] on the right.
class NewsSideFade extends StatelessWidget {
  const NewsSideFade({
    super.key,
    required this.child,
    this.start = 12,
    this.end = 28,
  });

  final Widget child;
  final double start;
  final double end;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (rect) => LinearGradient(
      stops: [
        0,
        (start / rect.width).clamp(0.0, 0.5),
        (1 - end / rect.width).clamp(0.5, 1.0),
        1,
      ],
      colors: const [
        Color(0x00000000),
        Color(0xFF000000),
        Color(0xFF000000),
        Color(0x00000000),
      ],
    ).createShader(rect),
    child: child,
  );
}
