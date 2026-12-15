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
import '../widgets/fit_text.dart';
import '../widgets/move_words.dart';
import '../widgets/quick_return.dart';
import '../widgets/subject_icon.dart';
import '../widgets/ui.dart';
import 'card_path_screen.dart';
import 'deck_viewer_screen.dart';

class AreaScreen extends StatelessWidget {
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
      MaterialPageRoute<void>(
        builder: (_) => AreaScreen(app: app, area: area),
      ),
    );
  }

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
    final List<Pill> cards = area.cardsFor(app.today, app.seenIds, count: 12);
    final Color hue = goalHue(area);
    final Color tone = goalTone(area, p);
    // The way back is part of the page, as Instagram's is: it goes up and
    // away with it, and comes straight back the moment the reader goes back
    // up ([QuickReturn]). Apple's glass is a layer over the page, never laid
    // inside the list, where a native button is drawn away from its place.
    // The status bar's room, which the page runs on under.
    final double top = MediaQuery.paddingOf(context).top;
    return QuickReturn(
      clip: false,
      // The wash runs up under the status bar, unveiled until the page
      // scrolls.
      edgeAtRest: false,
      header: Padding(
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
            padding: const EdgeInsets.only(bottom: 40),
            children: [
              // The area's hero: its colour as a soft light from the top, its
              // mark, what it is and what it is for.
              Padding(
                // Under the way back, as tall as it stands.
                padding: EdgeInsets.fromLTRB(20, top + 8 + 44 + 22, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      key: const ValueKey('area-mark'),
                      width: 64,
                      height: 64,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color.lerp(hue, Colors.white, 0.12)!,
                            Color.lerp(hue, Colors.black, 0.12)!,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: hue.withValues(alpha: p.isDark ? 0.4 : 0.3),
                            blurRadius: 28,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Icon(goalIcon(area), size: 30, color: inkOn(hue)),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      l.areaUsefulFor.toUpperCase(),
                      style: AppText.label(
                        size: 12,
                        weight: FontWeight.w700,
                        spacing: 1.4,
                        color: tone,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Semantics(
                      header: true,
                      child: Text(
                        goalName(l, area),
                        style: AppText.display(
                          size: 36,
                          weight: FontWeight.w600,
                          height: 1.05,
                          spacing: -1,
                          color: p.ink,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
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
              if (paths.isNotEmpty) ...[
                const SizedBox(height: 22),
                _SectionLabel(l.areaPaths(paths.length).toUpperCase()),
                const SizedBox(height: 10),
                _Group(
                  children: [
                    for (final CardPath path in paths)
                      _PathRow(
                        key: ValueKey('area-path-${path.genre.id}'),
                        app: app,
                        path: path,
                      ),
                  ],
                ),
              ],
              if (moves.isNotEmpty) ...[
                const SizedBox(height: 34),
                _SectionTitle(l.areaMoves),
                const SizedBox(height: 14),
                SizedBox(
                  height: _MoveTile.height(context),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: moves.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, i) => _MoveTile(
                      key: ValueKey('area-move-${moves[i].$1.name}'),
                      move: moves[i].$1,
                      pill: moves[i].$2,
                      onTap: () => _openCards(
                        context,
                        [for (final m in moves) m.$2],
                        i,
                        moveName(l, moves[i].$1),
                        'area move',
                      ),
                    ),
                  ),
                ),
              ],
              if (cards.isNotEmpty) ...[
                const SizedBox(height: 34),
                _SectionTitle(l.areaMoreCards),
                const SizedBox(height: 12),
                _MoreCards(
                  cards: cards,
                  onOpen: (i) => _openCards(
                    context,
                    cards,
                    i,
                    goalName(l, area),
                    'area card',
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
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
      MaterialPageRoute<void>(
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

/// A small heading in capitals over a group.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Text(
      text,
      style: AppText.label(
        size: 11.5,
        weight: FontWeight.w700,
        spacing: 1.3,
        color: context.p.inkMuted,
      ),
    ),
  );
}

/// A section's title, in the serif.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: AppText.display(
          size: 23,
          weight: FontWeight.w600,
          height: 1.15,
          spacing: -0.5,
          color: context.p.ink,
        ),
      ),
    ),
  );
}

/// Rows set on one raised panel, as Apple's grouped lists are, a hairline
/// between each, inset to where the words start.
class _Group extends StatelessWidget {
  const _Group({required this.children, this.inset = 76});

  final List<Widget> children;
  final double inset;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Material(
          color: p.surfaceRaised,
          child: Column(
            children: [
              for (final (int i, Widget row) in children.indexed) ...[
                if (i > 0)
                  Padding(
                    padding: EdgeInsetsDirectional.only(start: inset),
                    child: Divider(height: 0.5, thickness: 0.5, color: p.line),
                  ),
                row,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// One path of the area: its subject's colour, how far along, its name and
/// subject, and what a tap does.
class _PathRow extends StatelessWidget {
  const _PathRow({super.key, required this.app, required this.path});

  final AppState app;
  final CardPath path;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final TopicStyle style = kTopics[path.topicKey]!;
    final int total = path.cards.length;
    final int done = path.cards.where((c) => app.seenIds.contains(c.id)).length;
    final String? aside = done > 0 && done < total
        ? l.pathContinue
        : !app.isPlus && done == 0
        ? l.pathFree(kPathFree)
        : null;
    final Color mark = legibleOn(style.color, p.surfaceRaised);
    return InkWell(
      onTap: () => CardPathScreen.open(context, app, path, from: 'area'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
        child: LayoutBuilder(
          builder: (context, box) {
            final double width = box.maxWidth;
            // With large text or a narrow phone the aside goes under the
            // name, which keeps the row's whole width.
            final bool stack =
                MediaQuery.textScalerOf(context).scale(100) > 135 ||
                width < 300;
            final TextStyle asideStyle = AppText.body(
              size: 12.5,
              weight: FontWeight.w700,
              color: done > 0 ? mark : p.inkMuted,
            );
            return Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: style.color,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: SubjectIcon(
                    subject: style.name,
                    size: 22,
                    ink: style.ink,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // A step smaller rather than a word broken in two:
                      // "Wirtschaftsnachrichten lesen" on an iPhone SE.
                      FitText(
                        l.themeOf(path.genre),
                        maxLines: 3,
                        minSize: 13,
                        wholeWords: true,
                        style: AppText.body(
                          size: 16,
                          weight: FontWeight.w700,
                          height: 1.25,
                          color: p.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        path.parts > 1
                            ? '${l.subjectOf(style.name)} · ${l.pathPartOf(path.part, path.parts)}'
                            : l.subjectOf(style.name),
                        style: AppText.body(size: 13, color: p.inkMuted),
                      ),
                      if (stack && aside != null) ...[
                        const SizedBox(height: 3),
                        Text(aside, style: asideStyle),
                      ],
                      if (done > 0) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(2),
                                child: LinearProgressIndicator(
                                  value: done / total,
                                  minHeight: 4,
                                  color: mark,
                                  backgroundColor: p.line,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '$done/$total',
                              style: AppText.label(
                                size: 11.5,
                                weight: FontWeight.w700,
                                color: p.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (aside != null && !stack)
                  // Never more than a third of the row: the name has the rest.
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: width / 3),
                    child: Text(
                      aside,
                      textAlign: TextAlign.end,
                      maxLines: 2,
                      style: asideStyle,
                    ),
                  ),
                Icon(Icons.chevron_right_rounded, size: 22, color: p.inkFaint),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A move the area trains: its name, and the question of a card of it, set
/// as large as the card allows.
class _MoveTile extends StatelessWidget {
  const _MoveTile({
    super.key,
    required this.move,
    required this.pill,
    required this.onTap,
  });

  final Principle move;
  final Pill pill;
  final VoidCallback onTap;

  /// As tall as the reader's text needs, within reason.
  static double height(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(206).clamp(206, 420);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final Color mark = legibleOn(pill.color, p.surfaceRaised);
    return SizedBox(
      width: 236,
      child: Material(
        color: p.surfaceRaised,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: mark,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        moveName(l, move).toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.label(
                          size: 10.5,
                          weight: FontWeight.w700,
                          spacing: 1.2,
                          color: mark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: FitText(
                    pill.question,
                    maxLines: 5,
                    minSize: 13,
                    ellipsis: true,
                    wholeWords: true,
                    style: AppText.display(
                      size: 19,
                      weight: FontWeight.w600,
                      height: 1.18,
                      spacing: -0.2,
                      color: p.ink,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    SubjectIcon(subject: pill.topic, size: 13, ink: p.inkMuted),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l.subjectOf(pill.topic),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(size: 12, color: p.inkMuted),
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: p.inkFaint,
                    ),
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

/// More of the area's cards: the first few, the rest a tap away.
class _MoreCards extends StatefulWidget {
  const _MoreCards({required this.cards, required this.onOpen});

  final List<Pill> cards;
  final void Function(int at) onOpen;

  /// How many show before the reader asks for the rest.
  static const int first = 6;

  @override
  State<_MoreCards> createState() => _MoreCardsState();
}

class _MoreCardsState extends State<_MoreCards> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final List<Pill> cards = widget.cards;
    final bool folds = cards.length > _MoreCards.first + 1;
    final int shown = !folds || _all ? cards.length : _MoreCards.first;
    return Column(
      children: [
        _Group(
          inset: 62,
          children: [
            for (int i = 0; i < shown; i++)
              _CardLine(
                key: ValueKey('area-card-${cards[i].id}'),
                pill: cards[i],
                onTap: () => widget.onOpen(i),
              ),
          ],
        ),
        if (folds)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: TextButton(
              key: const ValueKey('area-cards-all'),
              onPressed: () => setState(() => _all = !_all),
              style: TextButton.styleFrom(foregroundColor: p.ink),
              child: Text(
                _all ? l.showFewer : l.showAllN(cards.length),
                style: AppText.body(
                  size: 14.5,
                  weight: FontWeight.w700,
                  color: p.ink,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A card of the area, as a line: its subject's mark and name, and its
/// question in full.
class _CardLine extends StatelessWidget {
  const _CardLine({super.key, required this.pill, required this.onTap});

  final Pill pill;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: pill.color,
                borderRadius: BorderRadius.circular(10),
              ),
              child: SubjectIcon(subject: pill.topic, size: 16, ink: pill.ink),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.subjectOf(pill.topic).toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.label(
                      size: 10.5,
                      weight: FontWeight.w700,
                      spacing: 1.1,
                      color: legibleOn(pill.color, p.surfaceRaised),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    pill.question,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(
                      size: 15,
                      weight: FontWeight.w600,
                      height: 1.35,
                      color: p.ink,
                    ),
                  ),
                ],
              ),
            ),
          ],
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
