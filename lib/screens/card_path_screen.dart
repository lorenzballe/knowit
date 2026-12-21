/// A path's own page (prototype A6): what it is, its ten in order, which
/// are read, which the free plan opens, and the way on.
///
/// A path is ten cards of one theme, easy before hard
/// (lib/explore/blocks/core/paths_block.dart). A theme with twenty cards or
/// more goes on in a second part, and with thirty in a third: the same
/// theme, deeper. The page says which part it is and opens the next one.
///
/// On the free plan the first two cards of every part are open, the rest
/// locked behind the plans; on Astute+ all of them. Reading is done in the
/// viewer, a card at a time, from the card tapped.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../remote/knobs.dart';
import '../analytics.dart';
import '../courses/courses.dart';
import '../courses/cover.dart' show ShelfCover;
import '../courses/theme_course.dart';
import '../data/topics.dart';
import '../explore/blocks/core/paths_block.dart';
import '../data/genre_names.dart';
import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/chunky.dart';
import '../widgets/move_words.dart';
import '../widgets/premium.dart';
import '../widgets/quick_return.dart';
import '../widgets/subject_icon.dart';
import '../widgets/ui.dart';

/// About how long a card takes, for the page's "about N min": ten cards,
/// about ten minutes, as Learn's chip says.
const double kMinutesPerCard = 1.0;

class CardPathScreen extends StatelessWidget {
  const CardPathScreen({super.key, required this.app, required this.path});

  final AppState app;
  final CardPath path;

  /// How a course's cards are laid out: 1, a list of rows; 2, stations
  /// along a winding trail, as the long courses once were (`path.look`).
  static const RemoteNumber kLook = RemoteNumber(
    'path.look',
    fallback: 2,
    min: 1,
    max: 2,
  );

  /// The room a station takes on the trail, in points (`path.step`).
  static const RemoteNumber kStep = RemoteNumber(
    'path.step',
    fallback: 104,
    min: 84,
    max: 140,
  );

  /// Opens [path]'s page, from wherever a path is shown.
  static Future<void> open(
    BuildContext context,
    AppState app,
    CardPath path, {
    required String from,
  }) {
    app.notePathOpened(path.genre.id, path.topicKey, path.part);
    Analytics.capture('path page opened', {
      'genre': path.genre.id,
      'part': path.part,
      'parts': path.parts,
      'read': path.cards.where((p) => app.seenIds.contains(p.id)).length,
      'from': from,
      'is_plus': app.isPlus,
    });
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CardPathScreen(app: app, path: path),
      ),
    );
  }

  /// Opens the viewer on card [at]: on the free plan only a card it opens;
  /// any other goes through the plans first.
  void _read(BuildContext context, int at) {
    if (!app.isPlus && at >= kPathFree) {
      requirePlus(
        context,
        app,
        () => openPath(context, app, path, from: at),
        source: 'path page',
      );
      return;
    }
    openPath(context, app, path, from: at);
  }

  @override
  Widget build(BuildContext context) {
    return ScreenView(
      name: 'path page',
      child: Scaffold(
        backgroundColor: context.p.surface,
        // Not under the status bar: the page runs on under it, and goes
        // soft and dark there ([QuickReturn]).
        body: SafeArea(
          top: false,
          child: ListenableBuilder(
            listenable: app,
            builder: (context, _) => _page(context),
          ),
        ),
      ),
    );
  }

  Widget _page(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final TopicStyle style = kTopics[path.topicKey]!;
    final List<bool> read = [
      for (final Pill c in path.cards) app.seenIds.contains(c.id),
    ];
    final bool plus = app.isPlus;
    bool open(int i) => plus || i < kPathFree;
    // The card to go on with: the first not read that the plan opens.
    int? next;
    for (int i = 0; i < path.cards.length; i++) {
      if (!read[i] && open(i)) {
        next = i;
        break;
      }
    }
    final int done = read.where((r) => r).length;
    final CardPath? deeper = path.part < path.parts
        ? partOf(path, path.part + 1)
        : null;

    final Course? course = courseForTheme(path.genre.id);

    final Widget action;
    if (next != null) {
      final int at = next;
      action = ChunkyButton(
        key: const ValueKey('path-go'),
        label: done == 0 ? l.pathStart : l.pathContinueAt(at + 1),
        fill: style.color,
        ink: style.ink,
        height: 54,
        onPressed: () => _read(context, at),
      );
    } else if (!plus) {
      action = ChunkyButton(
        key: const ValueKey('path-unlock'),
        label: l.pathUnlock,
        fill: p.inverse,
        ink: p.onInverse,
        height: 54,
        onPressed: () => _read(context, kPathFree),
      );
    } else if (deeper != null) {
      action = ChunkyButton(
        key: const ValueKey('path-deeper'),
        label: l.pathNextPart(deeper.part),
        fill: style.color,
        ink: style.ink,
        height: 54,
        onPressed: () => Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => CardPathScreen(app: app, path: deeper),
          ),
        ),
      );
    } else {
      action = ChunkyButton(
        key: const ValueKey('path-again'),
        label: l.pathAgain,
        fill: p.inverse,
        ink: p.onInverse,
        height: 54,
        onPressed: () => _read(context, 0),
      );
    }

    // The status bar's room, which the page runs on under.
    final double top = MediaQuery.paddingOf(context).top;
    // The way on stays in sight at the foot, the ten scrolling above it.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The way back and the line beside it are part of the page, as
        // Instagram's are: they go up and away with it, and come straight
        // back the moment the reader goes back up ([QuickReturn]). Apple's
        // glass is a layer over the page, never laid inside the list, where
        // a native button is drawn away from its place.
        Expanded(
          child: QuickReturn(
            clip: false,
            header: Padding(
              padding: EdgeInsets.fromLTRB(20, top + 8, 20, 4),
              child: SizedBox(
                height: 44,
                child: Row(
                  children: [
                    BackCircle(
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l.pathKicker.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.label(
                          size: 12,
                          weight: FontWeight.w700,
                          spacing: 1.4,
                          color: p.inkMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: ListView(
                // Under the way back and its line, as tall as they stand.
                padding: EdgeInsets.fromLTRB(20, top + 8 + 44 + 4 + 12, 20, 20),
                children: [
                  _Head(path: path, style: style, read: read),
                  const SizedBox(height: 14),
                  if (kLook.value == 2)
                    _Trail(
                      cards: path.cards,
                      style: style,
                      read: read,
                      open: open,
                      next: next,
                      onTap: (i) => _read(context, i),
                    )
                  else
                    for (int i = 0; i < path.cards.length; i++)
                      _Row(
                        key: ValueKey('path-card-$i'),
                        index: i,
                        pill: path.cards[i],
                        style: style,
                        read: read[i],
                        open: open(i),
                        next: i == next,
                        free: !plus && i < kPathFree,
                        onTap: () => _read(context, i),
                      ),
                  // The theme goes on: the next part, from here on either plan.
                  if (deeper != null && (next != null || !plus)) ...[
                    const SizedBox(height: 12),
                    _Deeper(app: app, path: deeper, style: style),
                  ],
                  // The theme has a real course: the way on from ten cards.
                  if (course != null) ...[
                    const SizedBox(height: 12),
                    ContinueWithCourse(course: course),
                  ],
                ],
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          decoration: BoxDecoration(
            color: p.surface,
            border: Border(top: BorderSide(color: p.line)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              action,
              if (!plus) ...[
                const SizedBox(height: 8),
                Text(
                  l.pathFreeLine,
                  textAlign: TextAlign.center,
                  style: AppText.body(
                    size: 12.5,
                    height: 1.35,
                    color: p.inkMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The head, in the subject's colour: subject, how many cards, how long,
/// the theme's name, which part, the moves it trains, and how far along.
class _Head extends StatelessWidget {
  const _Head({required this.path, required this.style, required this.read});

  final CardPath path;
  final TopicStyle style;
  final List<bool> read;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Color ink = style.ink;
    final int minutes = (path.cards.length * kMinutesPerCard).round();
    final List<String> moves = [
      for (final Principle m in {
        for (final Pill c in path.cards)
          if (c.principle.isReal) c.principle,
      })
        moveName(l, m),
    ];
    final int done = read.where((r) => r).length;
    return Container(
      key: const ValueKey('path-head'),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        color: style.color,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SubjectIcon(subject: style.name, size: 15, ink: ink),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            l
                                .pathMeta(
                                  l.subjectOf(style.name),
                                  path.cards.length,
                                  minutes,
                                )
                                .toUpperCase(),
                            style: AppText.label(
                              size: 12,
                              weight: FontWeight.w700,
                              spacing: 1.1,
                              color: ink.withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Semantics(
                      header: true,
                      child: Text(
                        context.l10n.themeOf(path.genre),
                        style: AppText.display(
                          size: 30,
                          weight: FontWeight.w600,
                          height: 1.05,
                          spacing: -0.8,
                          color: ink,
                        ),
                      ),
                    ),
                    if (path.parts > 1) ...[
                      const SizedBox(height: 4),
                      Text(
                        l.pathPartOf(path.part, path.parts),
                        key: const ValueKey('path-part'),
                        style: AppText.body(
                          size: 14,
                          weight: FontWeight.w700,
                          color: ink.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 14),
              ShelfCover(
                key: const ValueKey('path-cover'),
                spec: miniCourseCover(context, path),
                width: 84,
              ),
            ],
          ),
          if (moves.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              l.pathTrains(moves.join(', ')),
              style: AppText.body(
                size: 14.5,
                height: 1.35,
                color: ink.withValues(alpha: 0.88),
              ),
            ),
          ],
          const SizedBox(height: 16),
          ExcludeSemantics(
            child: Row(
              children: [
                for (int i = 0; i < read.length; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  Expanded(
                    child: Container(
                      height: 5,
                      decoration: BoxDecoration(
                        color: ink.withValues(alpha: read[i] ? 0.92 : 0.22),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l.pathReadOf(done, read.length),
            key: const ValueKey('path-read'),
            style: AppText.body(
              size: 12.5,
              weight: FontWeight.w600,
              color: ink.withValues(alpha: 0.78),
            ),
          ),
        ],
      ),
    );
  }
}

/// One of the ten: its number, its question, and whether it is read, open
/// on the free plan, or locked.
class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.index,
    required this.pill,
    required this.style,
    required this.read,
    required this.open,
    required this.next,
    required this.free,
    required this.onTap,
  });

  final int index;
  final Pill pill;
  final TopicStyle style;
  final bool read;
  final bool open;

  /// The card to go on with, set apart.
  final bool next;

  /// Open on the free plan.
  final bool free;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final Color text = read || !open ? p.inkMuted : p.ink;
    final Widget mark = read
        ? Icon(
            Icons.check_rounded,
            size: 18,
            color: p.ink.withValues(alpha: 0.7),
          )
        : !open
        ? Icon(Icons.lock_outline_rounded, size: 17, color: p.inkFaint)
        : free
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: style.color,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              l.pathFreeTag.toUpperCase(),
              style: AppText.label(
                size: 12,
                weight: FontWeight.w800,
                spacing: 0.6,
                color: style.ink,
              ),
            ),
          )
        : Icon(Icons.chevron_right_rounded, size: 20, color: p.inkFaint);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        // The card to read next stands on a wash of its subject's colour,
        // not inside a line.
        color: next
            ? Color.alphaBlend(
                style.color.withValues(alpha: p.isDark ? 0.2 : 0.14),
                p.surfaceRaised,
              )
            : Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Row(
              children: [
                SizedBox(
                  width: 28,
                  child: Text(
                    '${index + 1}',
                    style: AppText.display(
                      size: 19,
                      weight: FontWeight.w600,
                      color: next
                          ? (p.isDark ? style.color : p.ink)
                          : p.inkMuted,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    pill.question,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(
                      size: 14.5,
                      weight: FontWeight.w600,
                      height: 1.3,
                      color: text,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                mark,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The next part of the theme, as a row to open.
class _Deeper extends StatelessWidget {
  const _Deeper({required this.app, required this.path, required this.style});

  final AppState app;
  final CardPath path;
  final TopicStyle style;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    return Material(
      color: p.surfaceRaised,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        key: const ValueKey('path-next-part'),
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => CardPathScreen(app: app, path: path),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: style.color,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.south_rounded, size: 18, color: style.ink),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.pathNextPart(path.part),
                      style: AppText.body(
                        size: 14.5,
                        weight: FontWeight.w700,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l.pathDeeperLine(path.cards.length),
                      style: AppText.body(size: 12.5, color: p.inkMuted),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: p.inkFaint),
            ],
          ),
        ),
      ),
    );
  }
}

/// The course's cards as stations along a winding trail: a round mark
/// each, joined by a dashed line, the card's question beside it on the
/// side with more room; the one to go on with larger, ringed in the
/// subject's colour.
class _Trail extends StatelessWidget {
  const _Trail({
    required this.cards,
    required this.style,
    required this.read,
    required this.open,
    required this.next,
    required this.onTap,
  });

  final List<Pill> cards;
  final TopicStyle style;
  final List<bool> read;
  final bool Function(int) open;
  final int? next;
  final ValueChanged<int> onTap;

  /// Where station [i] stands across the page, 0 to 1.
  static double _across(int i) => 0.5 + 0.27 * math.sin(i * 1.05 + 0.4);

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final double step = CardPathScreen.kStep.value.toDouble();
    return LayoutBuilder(
      builder: (context, box) {
        final double w = box.maxWidth;
        Offset at(int i) =>
            Offset(34 + (w - 68) * _across(i), step * i + step / 2);
        return SizedBox(
          height: step * cards.length,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _TrailLine(
                    points: [for (int i = 0; i < cards.length; i++) at(i)],
                    done: read,
                    colour: style.color,
                    rest: p.ink.withValues(alpha: p.isDark ? 0.22 : 0.18),
                  ),
                ),
              ),
              for (int i = 0; i < cards.length; i++)
                _station(context, i, at(i), w),
            ],
          ),
        );
      },
    );
  }

  Widget _station(BuildContext context, int i, Offset c, double w) {
    final Palette p = context.p;
    final bool isNext = i == next;
    final bool isRead = read[i];
    final bool isOpen = open(i);
    final double size = isNext ? 62 : 50;
    final bool right = c.dx < w / 2;
    final double room = (right ? w - c.dx : c.dx) - size / 2 - 12;
    final Color fill = isRead || isNext
        ? style.color
        : Color.alphaBlend(
            style.color.withValues(alpha: p.isDark ? 0.16 : 0.12),
            p.surfaceRaised,
          );
    final Color on = isRead || isNext
        ? style.ink
        : (p.isDark ? style.color : p.ink);
    final Widget mark = isRead
        ? Icon(Icons.check_rounded, size: 24, color: on)
        : !isOpen
        ? Icon(Icons.lock_outline_rounded, size: 19, color: p.inkMuted)
        : Text(
            '${i + 1}',
            style: AppText.display(
              size: isNext ? 24 : 19,
              weight: FontWeight.w600,
              color: on,
            ),
          );
    final Widget disc = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        boxShadow: isNext
            ? [
                BoxShadow(
                  color: style.color.withValues(alpha: 0.3),
                  blurRadius: 0,
                  spreadRadius: 6,
                ),
              ]
            : null,
      ),
      child: mark,
    );
    final Widget words = SizedBox(
      width: room,
      child: Text(
        cards[i].question,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        textAlign: right ? TextAlign.left : TextAlign.right,
        style: AppText.body(
          size: 13.5,
          weight: isNext ? FontWeight.w700 : FontWeight.w600,
          height: 1.25,
          color: isNext ? p.ink : p.inkMuted,
        ),
      ),
    );
    return Positioned(
      key: ValueKey('path-card-$i'),
      left: right ? c.dx - size / 2 : c.dx - size / 2 - 12 - room,
      top: c.dy - 40,
      height: 80,
      child: Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onTap(i),
          child: Row(
            children: right
                ? [disc, const SizedBox(width: 12), words]
                : [words, const SizedBox(width: 12), disc],
          ),
        ),
      ),
    );
  }
}

/// The dashed line from station to station, in the subject's colour as
/// far as the reader has come.
class _TrailLine extends CustomPainter {
  _TrailLine({
    required this.points,
    required this.done,
    required this.colour,
    required this.rest,
  });

  final List<Offset> points;
  final List<bool> done;
  final Color colour;
  final Color rest;

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i + 1 < points.length; i++) {
      final Offset a = points[i], b = points[i + 1];
      final Path path = Path()
        ..moveTo(a.dx, a.dy)
        ..cubicTo(a.dx, (a.dy + b.dy) / 2, b.dx, (a.dy + b.dy) / 2, b.dx, b.dy);
      final Paint paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = done[i] && done[i + 1] ? colour : rest;
      for (final metric in path.computeMetrics()) {
        for (double d = 0; d < metric.length; d += 16) {
          canvas.drawPath(
            metric.extractPath(d, math.min(d + 7, metric.length)),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_TrailLine old) =>
      old.points.length != points.length ||
      old.colour != colour ||
      old.rest != rest ||
      !_same(old.done, done) ||
      (points.isNotEmpty && old.points.last != points.last);

  static bool _same(List<bool> a, List<bool> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
