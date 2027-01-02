/// A path as its picture: a road made of its own thing, going up to its own
/// sun, with its chapters the stops on it and, at the foot, the one thing to
/// do next. A stop opens its chapter over the page (path_chapter.dart).
///
/// The pictures, and where the road is in them, are the document's
/// (`remote/paths.json`, `art` and `road`; tool/paths/art draws them): a path
/// is given another without a build. One without a picture is told in words
/// (path_view.dart), and so it is to a reader who asked the phone for large
/// text, which a picture has no room for.
///
/// Owner, 29 December 2026: "the graphics of that thing there are not super
/// beautiful", of the grey rows and the thin bars the paths were.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../courses/cover_print.dart' show CoverPrint;
import '../l10n/l10n.dart';
import '../remote/knobs.dart';
import '../remote/remote.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/balanced_text.dart';
import '../widgets/fit_text.dart';
import '../widgets/hand_glass.dart' show LiquidGlass;
import 'path_chapter.dart';
import 'path_steps.dart';
import 'paths.dart';
import 'whole_page.dart' show openWholePath, wholeLine;

/// Whether a path is shown as its picture (`path.road`); off, in words.
const RemoteFlag kPathRoad = RemoteFlag('path.road', fallback: true);

/// How tall the picture stands on its page, in hundredths of its width
/// (`path.roadTall`): the pictures themselves are 162.
const RemoteNumber kPathRoadTall = RemoteNumber(
  'path.roadTall',
  fallback: 162,
  min: 110,
  max: 200,
);

/// How much of the phone's height is not the picture's, between the parts of
/// the screen the system keeps (`path.roadRoom`): the chips over it, the bar
/// under it, and the first words of what comes next.
const RemoteNumber kPathRoadRoom = RemoteNumber(
  'path.roadRoom',
  fallback: 180,
  min: 80,
  max: 400,
);

/// The size of what the path promises, in the sky of its picture
/// (`path.roadTitle`).
const RemoteNumber kPathRoadTitle = RemoteNumber(
  'path.roadTitle',
  fallback: 27,
  min: 20,
  max: 36,
);

/// The width to the height of a path's picture.
const double kPathShape = 800 / 1300;

/// Text larger than this, against the phone's own, is not set on a picture.
const double _kLargest = 1.35;

/// Where the road is in every picture, from its foot up: the middle of it,
/// how far down, and half its width, each a share of the picture.
class PathRoad {
  const PathRoad(this.points);

  final List<({double x, double y, double half})> points;

  /// The document's road, or null when it is none.
  static PathRoad? read(Object? raw) {
    if (raw is! List || raw.length < 8) return null;
    final List<({double x, double y, double half})> points = [];
    for (final Object? p in raw) {
      if (p is! List || p.length != 3) return null;
      final Object? x = p[0], y = p[1], half = p[2];
      if (x is! num || y is! num || half is! num) return null;
      if (points.isNotEmpty && y >= points.last.y) return null;
      points.add((x: x.toDouble(), y: y.toDouble(), half: half.toDouble()));
    }
    return PathRoad(points);
  }

  /// The road as far down as [y].
  ({double x, double half}) at(double y) {
    if (y >= points.first.y)
      return (x: points.first.x, half: points.first.half);
    for (int i = 1; i < points.length; i++) {
      final a = points[i - 1], b = points[i];
      if (y < b.y) continue;
      final double t = (a.y - y) / (a.y - b.y);
      return (x: a.x + (b.x - a.x) * t, half: a.half + (b.half - a.half) * t);
    }
    return (x: points.last.x, half: points.last.half);
  }

  /// The road's left edge at its furthest between [top] and [foot], and its
  /// right one.
  double leftOf(double top, double foot) =>
      _edge(top, foot, (r) => r.x - r.half, math.min);
  double rightOf(double top, double foot) =>
      _edge(top, foot, (r) => r.x + r.half, math.max);

  double _edge(
    double top,
    double foot,
    double Function(({double x, double half}) road) edge,
    double Function(double a, double b) furthest,
  ) {
    double out = furthest(edge(at(top)), edge(at(foot)));
    for (final p in points) {
      if (p.y > top && p.y < foot) {
        out = furthest(out, edge((x: p.x, half: p.half)));
      }
    }
    return out;
  }
}

/// The road of the pictures: the document's, or the build's.
PathRoad? pathRoad() {
  final RemoteConfig config = Remote.config;
  if (_road case (final RemoteConfig from, final PathRoad? made)
      when identical(from, config)) {
    return made;
  }
  final PathRoad? made =
      PathRoad.read(config.part('paths')['road']) ??
      PathRoad.read(Remote.embedded.part('paths')['road']);
  _road = (config, made);
  return made;
}

(RemoteConfig, PathRoad?)? _road;

/// Whether [path] is shown as its picture here.
bool hasRoad(BuildContext context, AppState app, LearnPath path) =>
    path.art != null &&
    kPathRoad.on(app.remoteHere) &&
    pathRoad() != null &&
    MediaQuery.textScalerOf(context).scale(16) / 16 <= _kLargest;

/// The picture of [path] over the whole room it is given, from [top] of it
/// down (a share of it), as wide as the room, or [zoom] times that: the sun
/// is in the middle of it, so what is cut either side is the land's.
class PathCrop extends StatelessWidget {
  const PathCrop(this.path, {super.key, this.top = 0, this.zoom = 1});

  final LearnPath path;
  final double top;
  final double zoom;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final double width = math.max(
        box.maxWidth * zoom,
        box.maxHeight * kPathShape,
      );
      final double height = width / kPathShape;
      final double cut = math.min(top * height, height - box.maxHeight);
      return Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            left: (box.maxWidth - width) / 2,
            top: -cut,
            width: width,
            height: height,
            child: _picture(path),
          ),
        ],
      );
    },
  );
}

/// The picture of [path] over its own dusk, the whole of it.
Widget _picture(LearnPath path) => switch (path.art) {
  final String art => CoverPrint(
    art,
    shape: kPathShape,
    under: _Dusk(path: path),
  ),
  null => _Dusk(path: path),
};

/// What is seen before the picture comes, and with no network where the build
/// does not carry it: the picture's own light, its sky down to where the sun
/// is and its land from there to its foot, so that what is drawn comes up out
/// of it and nothing flashes; the path's colour where the document does not
/// say it.
class _Dusk extends StatelessWidget {
  const _Dusk({required this.path});

  final LearnPath path;

  @override
  Widget build(BuildContext context) {
    final Color c = lookOf(context, path).colour;
    Color deep(double by) => Color.lerp(c, const Color(0xFF07060B), by)!;
    final List<Color>? tone = path.tone;
    return DecoratedBox(
      key: ValueKey('path-dusk-${path.id}'),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          // Where tool/paths/pictures.py read them, the land's edge between
          // the third and the fourth.
          stops: tone == null
              ? const [0, 0.4, 0.41, 1]
              : const [0.02, 0.2, 0.395, 0.41, 0.66, 0.97],
          colors: tone ?? [deep(0.9), deep(0.45), deep(0.7), deep(0.92)],
        ),
      ),
    );
  }
}

/// Where each of [count] stops is on the road, how far down the picture: the
/// first as low as [first], each closer to the one before it, as steps are
/// that go away from who looks.
List<double> stopsOn(int count, {double first = 0.79}) {
  if (count <= 0) return const [];
  if (count == 1) return [first];
  const List<double> last = [0.56, 0.52, 0.5, 0.478, 0.455, 0.45];
  final double end = math.min(
    last[math.min(count - 2, last.length - 1)],
    first,
  );
  // Many of them stand more evenly: the far ones were too close to one
  // another for a finger.
  final double nearer = count > 5 ? 0.93 : 0.85;
  final double whole = 1 - math.pow(nearer, count - 1).toDouble();
  return [
    for (int i = 0; i < count; i++)
      first - (first - end) * (1 - math.pow(nearer, i).toDouble()) / whole,
  ];
}

/// The path of a page: its picture, with what it promises in the sky, its
/// chapters on the road and the next step at the foot.
class PathScene extends StatefulWidget {
  const PathScene({
    super.key,
    required this.app,
    required this.path,
    this.note = true,
    this.chapter,
  });

  final AppState app;
  final LearnPath path;

  /// Whether a chapter says, to a reader on the free plan, what is open and
  /// where the rest is.
  final bool note;

  /// The id of the chapter to open at once, where the reader asked for it.
  final String? chapter;

  /// How tall it stands at [width]: the picture's own height, or what the
  /// phone has left for it. Never so low that the stops touch, or that the
  /// sun is under the promise: on the smallest phones the page scrolls.
  static double heightFor(BuildContext context, double width) {
    final MediaQueryData m = MediaQuery.of(context);
    final double room =
        m.size.height -
        m.viewPadding.top -
        m.viewPadding.bottom -
        kPathRoadRoom.value;
    return math.max(
      math.max(430, width * 1.5),
      math.min(width * kPathRoadTall.value / 100, room),
    );
  }

  @override
  State<PathScene> createState() => _PathSceneState();
}

class _PathSceneState extends State<PathScene>
    with SingleTickerProviderStateMixin {
  late PathReader _reader = PathReader(widget.app);

  /// The stops come up one after the other, the first time the page is
  /// opened: the way, walked by the eye.
  late final AnimationController _walk = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _walk.value = 1;
      } else {
        _walk.forward();
      }
      _openAsked();
    });
  }

  void _openAsked() {
    for (final PathChapter c in widget.path.everyChapter) {
      if (c.id == widget.chapter) _open(c);
    }
  }

  @override
  void didUpdateWidget(PathScene old) {
    super.didUpdateWidget(old);
    if (old.app != widget.app) _reader = PathReader(widget.app);
  }

  @override
  void dispose() {
    _walk.dispose();
    super.dispose();
  }

  void _open(PathChapter chapter) =>
      openChapter(context, widget.app, widget.path, chapter, note: widget.note);

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.2,
    child: LayoutBuilder(
      builder: (context, box) {
        final Size size = Size(
          box.maxWidth,
          PathScene.heightFor(context, box.maxWidth),
        );
        return SizedBox.fromSize(
          size: size,
          child: ClipRRect(
            borderRadius: rounded(28),
            child: _scene(context, size),
          ),
        );
      },
    ),
  );

  Widget _scene(BuildContext context, Size size) {
    final LearnPath path = widget.path;
    final PathStep? next = _reader.next(path);
    final PathChapter now = _reader.chapterNow(path);
    final List<PathChapter> chapters = path.everyChapter.toList();
    // The top of a longer road: its stops are dots, the one the reader is at
    // alone has its name, and the whole of it is a touch away.
    final bool whole = path.whole != null;

    // The picture is as wide as the card. What does not fit is cut from the
    // foot more than from the sky, where the promise stands over the sun.
    final double tall = math.max(size.width / kPathShape, size.height);
    final double wide = tall * kPathShape;
    final double cut = (tall - size.height) * 0.3;
    final double side = (size.width - wide) / 2;
    final double unit = size.width / 358;

    final PathOnward onward = PathOnward(
      line: whole
          ? wholeLine(context, _reader, path, next)
          : next == null
          ? context.l10n.pathWalked
          : kPathByChapter.on(widget.app.remoteHere)
          ? chapterWhere(context, _reader, path, next)
          : nextLine(context, _reader, path, next),
      title: next == null ? null : wayTitle(context, _reader, path, next),
    );
    final double foot = onward.heightFor(context, size.width - 24);
    final double floor = size.height - 12 - foot;
    final List<double> stops = stopsOn(
      chapters.length,
      first: math.min(0.79, (floor - 34 * unit + cut) / tall),
    );
    final List<_Stop> placed = [
      for (final (int i, PathChapter c) in chapters.indexed)
        _place(
          context,
          size: size,
          tall: tall,
          wide: wide,
          cut: cut,
          side: side,
          unit: unit,
          y: stops[i],
          number: c.isDeeper ? null : i + 1,
          dot: whole,
          words: chapterTitle(context, c),
          now: c.id == now.id,
          done: _reader.isWhole(c),
          shut: _reader.isShut(path, c),
          look: lookOf(context, path, c),
        ),
    ];
    return Stack(
      children: [
        Positioned(
          left: side,
          top: -cut,
          width: wide,
          height: tall,
          child: _picture(path),
        ),
        if (whole)
          Positioned.fill(
            child: ExcludeSemantics(
              child: GestureDetector(
                key: const ValueKey('path-map'),
                behavior: HitTestBehavior.opaque,
                onTap: () => openWholePath(
                  context,
                  widget.app,
                  path,
                  from: 'map',
                ),
              ),
            ),
          ),
        for (final (int i, _Stop s) in placed.indexed) ...[
          Positioned(
            left: 0,
            right: 0,
            top: i == placed.length - 1
                ? s.y - math.max(30, s.radius + 14)
                : (s.y + placed[i + 1].y) / 2,
            bottom:
                size.height - (i == 0 ? floor : (s.y + placed[i - 1].y) / 2),
            child: Semantics(
              button: true,
              label: [
                if (!chapters[i].isDeeper)
                  chapterPlace(context, path, chapters[i]),
                s.words,
                chapterLine(context, _reader, chapters[i]),
                if (s.shut) context.l10n.lessonLockedA11y,
              ].join('. '),
              child: GestureDetector(
                key: ValueKey('path-open-${chapters[i].id}'),
                behavior: HitTestBehavior.opaque,
                onTap: () => _open(chapters[i]),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: AnimatedBuilder(
                  animation: _walk,
                  builder: (context, _) => _StopView(
                    stop: s,
                    look: lookOf(context, path, chapters[i]),
                    at: Interval(
                      0.08 + 0.55 * i / placed.length,
                      math.min(1, 0.42 + 0.55 * i / placed.length),
                      curve: Curves.easeOutCubic,
                    ).transform(_walk.value),
                  ),
                ),
              ),
            ),
          ),
        ],
        if (whole)
          Positioned(
            right: 14,
            top: 14,
            child: Semantics(
              button: true,
              label: context.l10n.pathWhole,
              child: GestureDetector(
                key: const ValueKey('path-whole'),
                behavior: HitTestBehavior.opaque,
                onTap: () => openWholePath(
                  context,
                  widget.app,
                  path,
                  from: 'map button',
                ),
                child: const _Widen(),
              ),
            ),
          ),
        Positioned(
          left: 22 * unit,
          right: whole ? 74 : 22 * unit,
          top: 21 * unit - cut * 0.5,
          child: Semantics(
            header: true,
            child: FitText(
              pathPromise(context, path),
              key: const ValueKey('path-promise'),
              maxLines: 2,
              minSize: 20,
              balanced: true,
              style: AppText.display(
                size: kPathRoadTitle.value * unit,
                weight: FontWeight.w600,
                height: 1.1,
                spacing: -0.5,
                color: Colors.white,
              ).copyWith(shadows: _kSkyShadow),
            ),
          ),
        ),
        Positioned(
          left: 12,
          right: 12,
          bottom: 12,
          height: foot,
          child: Semantics(
            button: next != null,
            child: GestureDetector(
              key: const ValueKey('path-go'),
              behavior: HitTestBehavior.opaque,
              onTap: next == null
                  ? null
                  : () => goOnPath(
                      context,
                      widget.app,
                      path,
                      next,
                      note: widget.note,
                    ),
              child: onward,
            ),
          ),
        ),
      ],
    );
  }

  /// A chapter's stop: where it is on the road, and its name beside it, as
  /// large as fits between the road and the edge of the card.
  _Stop _place(
    BuildContext context, {
    required Size size,
    required double tall,
    required double wide,
    required double cut,
    required double side,
    required double unit,
    required double y,
    required int? number,
    required bool dot,
    required String words,
    required bool now,
    required bool done,
    required bool shut,
    required PathLook look,
  }) {
    final PathRoad road = pathRoad()!;
    final ({double x, double half}) at = road.at(y);
    final double far =
        (1 - (0.79 - y) * 1.1).clamp(0.6, 1.05).toDouble() * unit;
    final double top = y * tall - cut;
    final bool left = at.x > 0.5;
    const double margin = 16;
    final double gap = 9 * unit;
    final TextPainter painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    );
    // As it will be drawn: over the page's own words, which space theirs.
    final TextStyle base = DefaultTextStyle.of(context).style;
    double font = math.max(12.5, (dot ? 17 : 15.5) * far);
    late double edge, room, high;
    while (true) {
      painter.text = TextSpan(text: words, style: base.merge(_name(font, now)));
      high = font * 1.2;
      for (int pass = 0; pass < 3; pass++) {
        final double from = (top - high / 2 + cut) / tall;
        final double to = (top + high / 2 + cut) / tall;
        edge = left
            ? side + road.leftOf(from, to) * wide - gap
            : side + road.rightOf(from, to) * wide + gap;
        room = left ? edge - margin : size.width - margin - edge;
        painter.layout(maxWidth: math.max(40, room));
        if (painter.height <= high + 0.5) break;
        high = painter.height;
      }
      final int lines = painter.computeLineMetrics().length;
      if (font <= 12 || (lines <= 2 && painter.minIntrinsicWidth <= room)) {
        break;
      }
      font = math.max(12, font - 0.5);
    }
    painter.dispose();
    return _Stop(
      x: side + at.x * wide,
      y: top,
      radius: dot
          ? (now ? 18.8 : 8.06 + (y - 0.45) * 15.2) * unit
          : (now ? 19 : 15.5) * far,
      number: number,
      dot: dot,
      words: words,
      now: now,
      done: done,
      shut: shut,
      left: left,
      edge: edge,
      room: math.max(40, room),
      font: font,
      width: size.width,
    );
  }
}

const List<Shadow> _kSkyShadow = [
  Shadow(color: Color(0x73000000), blurRadius: 14),
];

const List<Shadow> _kLandShadow = [
  Shadow(color: Color(0xD9000000), blurRadius: 3, offset: Offset(0, 1)),
  Shadow(color: Color(0xBF000000), blurRadius: 14),
];

TextStyle _name(double size, bool now) => AppText.body(
  size: size,
  weight: now ? FontWeight.w700 : FontWeight.w600,
  height: 1.18,
  color: Colors.white,
).copyWith(shadows: _kLandShadow);

/// A stop as it is placed: on the card, in points.
class _Stop {
  const _Stop({
    required this.x,
    required this.y,
    required this.radius,
    required this.number,
    required this.dot,
    required this.words,
    required this.now,
    required this.done,
    required this.shut,
    required this.left,
    required this.edge,
    required this.room,
    required this.font,
    required this.width,
  });

  final double x;
  final double y;
  final double radius;

  /// Its number in the path; null on what goes deeper, after the last.
  final int? number;

  /// Whether it is a dot on the top of a longer road, its name kept for the
  /// whole of it.
  final bool dot;
  final String words;
  final bool now;
  final bool done;

  /// Whether every step of it waits for its turn.
  final bool shut;

  /// Whether its name is on the road's left, and where the name begins: the
  /// road's edge there, and the room from it to the card's.
  final bool left;
  final double edge;
  final double room;
  final double font;

  /// The card's width.
  final double width;
}

class _StopView extends StatelessWidget {
  const _StopView({required this.stop, required this.look, required this.at});

  final _Stop stop;
  final PathLook look;

  /// How far it has come up, 0 to 1.
  final double at;

  @override
  Widget build(BuildContext context) {
    final double r = stop.radius;
    return Opacity(
      opacity: at,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: stop.x - r,
            top: stop.y - r,
            width: 2 * r,
            height: 2 * r,
            child: Transform.scale(
              scale: 0.5 + 0.5 * Curves.easeOutBack.transform(at),
              child: _disc(r),
            ),
          ),
          if (!stop.dot || stop.now)
            Positioned(
            left: stop.left ? null : stop.edge,
            right: stop.left ? stop.width - stop.edge : null,
            top: stop.y,
            width: stop.room,
            child: FractionalTranslation(
              translation: const Offset(0, -0.5),
              child: Transform.translate(
                offset: Offset((stop.left ? 8 : -8) * (1 - at), 0),
                child: BalancedText(
                  stop.words,
                  textAlign: stop.left ? TextAlign.right : TextAlign.left,
                  style: _name(stop.font, stop.now),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _disc(double r) {
    const Color night = Color(0xFF10100C);
    if (stop.dot) {
      return Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: stop.done
              ? look.colour
              : stop.now
              ? Colors.white
              : night,
          shape: BoxShape.circle,
          border: stop.now ? Border.all(color: night, width: r * 0.17) : null,
          boxShadow: const [
            BoxShadow(
              color: Color(0x59000000),
              blurRadius: 7,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: stop.now && !stop.done
            ? Icon(Icons.play_arrow_rounded, size: r * 1.15, color: night)
            : stop.done && r > 7
            ? Icon(Icons.check_rounded, size: r * 1.3, color: look.ink)
            : null,
      );
    }
    final (Color ground, Color ink) = stop.done
        ? (look.colour, look.ink)
        : stop.now
        ? (Colors.white, night)
        : (const Color(0xD60C0A12), Colors.white);
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: ground,
        shape: BoxShape.circle,
        border: stop.done || stop.now
            ? null
            : Border.all(color: const Color(0xC7FFFFFF), width: 1.4),
        boxShadow: [
          if (stop.now)
            BoxShadow(color: const Color(0x57FFFFFF), spreadRadius: r * 0.24),
          const BoxShadow(
            color: Color(0x73000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: stop.done
          ? Icon(Icons.check_rounded, size: r * 1.2, color: ink)
          : stop.now
          ? Icon(Icons.play_arrow_rounded, size: r * 1.25, color: ink)
          : stop.shut
          ? Icon(Icons.lock_rounded, size: r * 0.98, color: ink)
          : stop.number == null
          ? Icon(Icons.add_rounded, size: r * 1.2, color: ink)
          : Text(
              '${stop.number}',
              textScaler: TextScaler.noScaling,
              style: AppText.body(
                size: r * 0.98,
                weight: FontWeight.w700,
                height: 1,
                color: ink,
              ),
            ),
    );
  }
}

/// The way to the whole of a path, over its picture.
class _Widen extends StatelessWidget {
  const _Widen();

  @override
  Widget build(BuildContext context) => const SizedBox.square(
    dimension: 48,
    child: LiquidGlass(
      circle: true,
      tint: Color(0xFF101013),
      strength: 2,
      solid: BoxDecoration(color: Color(0xB3000000), shape: BoxShape.circle),
      child: Center(
        child: Icon(Icons.open_in_full_rounded, size: 21, color: Colors.white),
      ),
    ),
  );
}

/// What the next step asks, short: where the reader is in it once begun, or
/// how long it takes and whether it is free.
String nextLine(
  BuildContext context,
  PathReader reader,
  LearnPath path,
  PathStep step,
) {
  final l = context.l10n;
  final int read = reader.read(step);
  final bool begun = read > 0 && step is! CheckStep;
  return [
    if (begun)
      l.pathContinue
    else if (reader.isBegun(path))
      l.pathNextStep
    else
      l.goalStart,
    if (step is LessonsStep || step is ActStep) stepKind(context, step),
    if (step is CheckStep)
      l.pathQuestionsCount(reader.of(step))
    else if (begun)
      step is LessonsStep
          ? l.sjLessons(read, reader.of(step))
          : l.pathReadOf(read, reader.of(step))
    else
      l.minutesLabel(step.minutes),
    if (!begun &&
        !reader.app.isPlus &&
        (step is CardsStep || step is ActStep) &&
        path.isFree(step))
      l.pathFreeTag,
  ].join(' · ');
}

/// The paper of what stands at a picture's foot, and its ink.
const Color kRoadPaper = Color(0xFFFFF7EA);
const Color kRoadInk = Color(0xFF10100C);

/// The next step, at the foot of the picture: what it asks, its name, and
/// the way on.
class PathOnward extends StatelessWidget {
  const PathOnward({super.key, required this.line, required this.title});

  final String line;

  /// Null when nothing is left to do.
  final String? title;

  static final TextStyle _line = AppText.body(
    size: 13.5,
    weight: FontWeight.w600,
    height: 1.25,
    color: const Color(0xFF6B665C),
  );

  static TextStyle _title(double size) => AppText.display(
    size: size,
    weight: FontWeight.w600,
    height: 1.14,
    spacing: -0.3,
    color: kRoadInk,
  );

  static const double _big = 20, _small = 17;
  static const EdgeInsets _pad = EdgeInsets.fromLTRB(18, 13, 14, 14);
  static const double _disc = 42, _gap = 12;

  double _room(double width) => width - _pad.horizontal - _disc - _gap;

  static int _lines(
    BuildContext context,
    String text,
    TextStyle style,
    double w,
  ) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    )..layout(maxWidth: w);
    final int lines = painter.computeLineMetrics().length;
    painter.dispose();
    return lines;
  }

  /// The size its name is set in: on one line if any size takes it there.
  double _size(BuildContext context, double width) =>
      _lines(context, title!, _title(_big), _room(width)) == 1 ? _big : _small;

  double heightFor(BuildContext context, double width) {
    final TextScaler t = MediaQuery.textScalerOf(context);
    final double over =
        math.min(2, _lines(context, line, _line, _room(width))) *
        t.scale(13.5) *
        1.25;
    if (title == null) return math.max(64, _pad.vertical + over);
    final double size = _size(context, width);
    final int lines = math.min(
      2,
      _lines(context, title!, _title(size), _room(width)),
    );
    return math
        .max(
          _disc + _pad.vertical,
          _pad.vertical + over + 3 + lines * t.scale(size) * 1.14,
        )
        .ceilToDouble();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Container(
      padding: _pad,
      decoration: BoxDecoration(
        color: kRoadPaper,
        borderRadius: rounded(19),
        boxShadow: const [
          BoxShadow(
            color: Color(0x59000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: _line,
                ),
                if (title != null) ...[
                  const Gap(3),
                  Text(
                    title!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: _title(_size(context, box.maxWidth)),
                  ),
                ],
              ],
            ),
          ),
          if (title != null) ...[
            const SizedBox(width: _gap),
            Container(
              width: _disc,
              height: _disc,
              decoration: const BoxDecoration(
                color: kRoadInk,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_forward_rounded,
                size: 22,
                color: Colors.white,
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
