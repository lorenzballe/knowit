/// An area's own page (prototype D2): where cards pay off in a life
/// (lib/data/goals.dart), as paths to follow, the moves the area trains,
/// and more of its cards.
///
/// Opened from the search before anything is typed (By need), and from the
/// area's shelf on Explore. Its paths are the paths of its themes
/// (lib/explore/blocks/core/paths_block.dart), each at the part the reader
/// has got to; its moves are the reasoning the area trains, each with a
/// card of it to try.
library;

import 'package:flutter/material.dart';

import '../analytics.dart';
import '../data/genre_names.dart';
import '../data/genres.dart';
import '../data/goals.dart';
import '../data/pill_bank.dart';
import '../data/topics.dart';
import '../explore/blocks/core/paths_block.dart';
import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/area_marks.dart';
import '../widgets/move_words.dart';
import '../widgets/quick_return.dart';
import '../widgets/chunky.dart';
import '../widgets/ui.dart';
import 'card_path_screen.dart';
import 'skills_hub_screen.dart' show cardShadow;
import 'deck_viewer_screen.dart';

class AreaScreen extends StatelessWidget implements NamedScreen {
  const AreaScreen({super.key, required this.app, required this.area});

  final AppState app;
  final Goal area;

  /// Opens [area]'s page.
  static Future<void> open(
    BuildContext context,
    AppState app,
    Goal area, {
    required String from,
  }) {
    Analytics.capture('area page opened', {
      'area': area.key,
      'from': from,
      'is_plus': app.isPlus,
    });
    return Navigator.of(context).push(
      AstuteRoute<void>(
        builder: (_) => AreaScreen(app: app, area: area),
      ),
    );
  }

  @override
  String get screenName => 'area';

  @override
  Widget build(BuildContext context) {
    return ScreenView(
      name: 'area',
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
    final List<CardPath> paths = pathsForArea(area, read: app.seenIds);
    final List<(Principle, Pill)> moves = movesOf(area, app.seenIds);
    final Color hue = goalHue(area);
    final Color tone = goalTone(area, p);
    final double top = MediaQuery.paddingOf(context).top;
    int readOf(CardPath path) =>
        path.cards.where((c) => app.seenIds.contains(c.id)).length;
    // The step to go on with: the first started and not finished, else the
    // first not finished, else the first.
    CardPath? next;
    for (final CardPath path in paths) {
      final int r = readOf(path);
      if (r > 0 && r < path.cards.length) {
        next = path;
        break;
      }
    }
    next ??= paths.where((x) => readOf(x) < x.cards.length).firstOrNull;
    next ??= paths.firstOrNull;
    final bool started = paths.any((x) => readOf(x) > 0);
    final List<CardPath> steps = paths.take(5).toList();
    return Stack(
      children: [
        QuickReturn(
          clip: false,
          edgeAtRest: false,
          header: Pad(
            padding: EdgeInsets.fromLTRB(20, top + 8, 20, 4),
            child: SizedBox(
              height: 44,
              child: Row(
                children: [
                  BackCircle(onPressed: () => Navigator.of(context).maybePop()),
                ],
              ),
            ),
          ),
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: _Washed(
              hue: hue,
              child: ListView(
                padding: margins(
                  context,
                  EdgeInsets.only(
                    bottom: MediaQuery.paddingOf(context).bottom + 10 + 56 + 12,
                  ),
                ),
                children: [
                  Pad(
                    padding: EdgeInsets.fromLTRB(20, top + 8 + 44 + 18, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              key: const ValueKey('area-mark'),
                              width: 58,
                              height: 58,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: hue,
                                boxShadow: [
                                  BoxShadow(
                                    color: Color.lerp(hue, Colors.black, 0.28)!,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Icon(
                                goalIcon(area),
                                size: 28,
                                color: inkOn(hue),
                              ),
                            ),
                            const Gap.across(14),
                            Expanded(
                              child: Text(
                                l.areaUsefulFor,
                                style: AppText.body(
                                  size: 15,
                                  weight: FontWeight.w700,
                                  color: tone,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Gap(16),
                        Semantics(
                          header: true,
                          child: Text(
                            goalName(l, area),
                            style: AppText.display(
                              size: 38,
                              weight: FontWeight.w600,
                              height: 1.02,
                              spacing: -0.9,
                              color: p.ink,
                            ),
                          ),
                        ),
                        const Gap(10),
                        Text(
                          goalLine(l, area),
                          style: AppText.body(
                            size: 16,
                            height: 1.45,
                            color: p.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (moves.isNotEmpty) ...[
                    const Gap(22),
                    _Pane(
                      title: l.areaCanDo,
                      children: [
                        for (final (int i, (Principle, Pill) m)
                            in moves.take(3).indexed)
                          _CanDo(
                            key: ValueKey('area-move-${m.$1.name}'),
                            name: moveName(l, m.$1),
                            line: moveLine(l, m.$1),
                            hue: hue,
                            onTap: () => _openCards(
                              context,
                              [for (final x in moves) x.$2],
                              i,
                              moveName(l, m.$1),
                              'area move',
                            ),
                          ),
                      ],
                    ),
                  ],
                  if (steps.isNotEmpty) ...[
                    const Gap(12),
                    _Pane(
                      title: l.areaPaths(paths.length),
                      children: [
                        for (final (int i, CardPath path) in steps.indexed)
                          _Step(
                            key: ValueKey('area-path-${path.genre.id}'),
                            app: app,
                            path: path,
                            read: readOf(path),
                            now: path == next,
                            hue: hue,
                            last: i == steps.length - 1,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (next != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: margins(
                context,
                EdgeInsets.fromLTRB(
                  20,
                  30,
                  20,
                  MediaQuery.paddingOf(context).bottom + 10,
                ),
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    p.surface.withValues(alpha: 0),
                    p.surface,
                    p.surface,
                  ],
                  stops: const [0, 0.42, 1],
                ),
              ),
              child: ChunkyButton(
                key: const ValueKey('area-go'),
                label: started ? l.areaContinue : l.areaStart,
                fill: p.inverse,
                ink: p.onInverse,
                height: 56,
                onPressed: () =>
                    CardPathScreen.open(context, app, next!, from: 'area go'),
              ),
            ),
          ),
      ],
    );
  }

  void _openCards(
    BuildContext context,
    List<Pill> deck,
    int at,
    String title,
    String source,
  ) {
    Analytics.capture('area card opened', {
      'area': area.key,
      'source': source,
      'rank': at + 1,
    });
    Navigator.of(context).push(
      AstuteRoute<void>(
        builder: (_) => DeckViewerScreen(
          app: app,
          deck: deck,
          title: title,
          initialIndex: at,
          countsAsRead: true,
          source: source,
        ),
      ),
    );
  }
}

/// The paths of [area]'s themes, each at the part [read] has got to: the
/// first part not read through, or the last of a theme read through.
List<CardPath> pathsForArea(Goal area, {Set<String> read = const {}}) {
  final List<CardPath> out = [];
  for (final MapEntry<String, List<Genre>> subject in kGenres.entries) {
    for (final Genre genre in subject.value) {
      if (!area.genres.contains(genre.id)) continue;
      final List<CardPath> parts = partsOf(genre, subject.key, PillBank.live);
      if (parts.isEmpty) continue;
      out.add(currentPart(parts, read));
    }
  }
  return out;
}

/// The moves [area] trains, each with a card of it the reader has not read
/// (or, all read, the first): from the area's own subjects first.
List<(Principle, Pill)> movesOf(Goal area, Set<String> read) {
  final List<(Principle, Pill)> out = [];
  for (final Principle move in area.moves) {
    final List<Pill> of =
        [
          for (final Pill p in PillBank.live)
            if (p.principle == move && p.book == null && p.place == null) p,
        ]..sort((a, b) {
          int rank(Pill p) =>
              (read.contains(p.id) ? 2 : 0) +
              (area.topicNames.contains(p.topic) ? 0 : 1);
          final int byRank = rank(a).compareTo(rank(b));
          return byRank != 0 ? byRank : a.id.compareTo(b.id);
        });
    if (of.isNotEmpty) out.add((move, of.first));
  }
  return out;
}

/// A raised pane of the page, its heading in the display face.
class _Pane extends StatelessWidget {
  const _Pane({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: margins(context, const EdgeInsets.fromLTRB(18, 18, 18, 6)),
      decoration: BoxDecoration(
        color: p.surfaceRaised,
        borderRadius: rounded(24),
        boxShadow: cardShadow(p),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppText.display(
              size: 19,
              weight: FontWeight.w600,
              height: 1.15,
              color: p.ink,
            ),
          ),
          const Gap(14),
          ...children,
        ],
      ),
    );
  }
}

/// One thing the reader will be able to do: a move the area trains, named
/// and said in a line, in the reader's language; a card of it behind a tap.
class _CanDo extends StatelessWidget {
  const _CanDo({
    super.key,
    required this.name,
    required this.line,
    required this.hue,
    required this.onTap,
  });

  final String name;
  final String line;
  final Color hue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Pad(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 24,
                height: 24,
                margin: const EdgeInsets.only(top: 1),
                decoration: BoxDecoration(
                  color: hue.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 15,
                  color: legibleOn(hue, p.surfaceRaised),
                ),
              ),
              const Gap.across(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: AppText.body(
                        size: 15,
                        weight: FontWeight.w700,
                        height: 1.3,
                        color: p.ink,
                      ),
                    ),
                    const Gap(2),
                    Text(
                      line,
                      style: AppText.body(
                        size: 14,
                        height: 1.38,
                        color: p.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Pad(
                padding: const EdgeInsets.only(top: 2, left: 8),
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 13,
                  color: p.inkFaint,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A step of the area's path: a theme's mini-course, done, under way or
/// ahead, joined to the next by a rail.
class _Step extends StatelessWidget {
  const _Step({
    super.key,
    required this.app,
    required this.path,
    required this.read,
    required this.now,
    required this.hue,
    required this.last,
  });

  final AppState app;
  final CardPath path;
  final int read;
  final bool now;
  final Color hue;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final int total = path.cards.length;
    final bool done = read >= total && total > 0;
    final bool lit = done || now;
    final String caption = done
        ? l.areaStepDone
        : read > 0
        ? l.pathReadOf(read, total)
        : path.parts > 1
        ? '${l.subjectOf(kTopics[path.topicKey]!.name)} · ${l.pathPartOf(path.part, path.parts)}'
        : l.subjectOf(kTopics[path.topicKey]!.name);
    const double d = 36;
    final Color off = p.ink.withValues(alpha: p.isDark ? 0.1 : 0.07);
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => CardPathScreen.open(context, app, path, from: 'area'),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: d,
                child: Column(
                  children: [
                    Container(
                      width: d,
                      height: d,
                      decoration: BoxDecoration(
                        color: lit ? hue : off,
                        shape: BoxShape.circle,
                        boxShadow: lit
                            ? [
                                BoxShadow(
                                  color: Color.lerp(hue, Colors.black, 0.28)!,
                                  offset: const Offset(0, 3),
                                ),
                              ]
                            : null,
                      ),
                      child: Icon(
                        done
                            ? Icons.check_rounded
                            : now
                            ? Icons.play_arrow_rounded
                            : Icons.circle,
                        size: done || now ? 19 : 7,
                        color: lit ? inkOn(hue) : p.inkFaint,
                      ),
                    ),
                    if (!last)
                      Expanded(
                        child: Container(
                          width: 4,
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: done ? hue.withValues(alpha: 0.5) : off,
                            borderRadius: rounded(2),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const Gap.across(14),
              Expanded(
                child: Pad(
                  padding: EdgeInsets.only(top: 1, bottom: last ? 12 : 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.themeOf(path.genre),
                        style: AppText.body(
                          size: 15.5,
                          weight: FontWeight.w700,
                          height: 1.25,
                          color: lit ? p.ink : p.inkMuted,
                        ),
                      ),
                      const Gap(2),
                      Text(
                        caption,
                        style: AppText.body(size: 13, color: p.inkMuted),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The area's colour as a light from the top of the screen: drawn behind
/// the page, going up with it as it scrolls, and staying put when the page
/// is pulled down past its top, so no edge of it ever shows. It fades over
/// a long, eased ramp into the page's own ground.
class _Washed extends StatefulWidget {
  const _Washed({required this.hue, required this.child});

  final Color hue;
  final Widget child;

  @override
  State<_Washed> createState() => _WashedState();
}

class _WashedState extends State<_Washed> {
  final ValueNotifier<double> _at = ValueNotifier(0);

  @override
  void dispose() {
    _at.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final double a = p.isDark ? 0.34 : 0.30;
    final Color h = widget.hue;
    const double tall = 640;
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: ValueListenableBuilder<double>(
              valueListenable: _at,
              builder: (context, at, child) => Stack(
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: -at.clamp(0.0, tall),
                    height: tall,
                    child: child!,
                  ),
                ],
              ),
              child: DecoratedBox(
                key: const ValueKey('area-wash'),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      for (final double t in const [
                        1.0,
                        0.82,
                        0.58,
                        0.36,
                        0.19,
                        0.08,
                        0.02,
                        0.0,
                      ])
                        h.withValues(alpha: a * t),
                    ],
                    stops: const [0, 0.14, 0.3, 0.46, 0.62, 0.78, 0.9, 1],
                  ),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(-0.7, -0.55),
                      radius: 0.9,
                      colors: [
                        h.withValues(alpha: a * 0.45),
                        h.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.depth == 0 && n.metrics.axis == Axis.vertical) {
              _at.value = n.metrics.pixels;
            }
            return false;
          },
          child: widget.child,
        ),
      ],
    );
  }
}
