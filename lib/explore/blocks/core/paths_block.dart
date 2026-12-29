/// Paths: ten cards on one theme, from the easiest to the hardest, a row of
/// them. Astute+, with a way in: a reader on the free plan opens any path
/// and reads its first two cards, and the card after them is the rest of
/// the path, with the plans behind it. A path begun is wanted whole in a
/// way a lock is not.
///
/// A path is a genre of the bank (lib/data/genres.dart) with ten cards or
/// more: its best ten, opening on two of them, then easy before hard
/// ([partsOf]). The row turns over once a week, the same for every reader, and
/// follows the subject Explore is narrowed to. Each tile says how many of
/// its ten the reader has read; a tap opens the ten at full size, a card at
/// a time, counted as read as they go.
library;

import 'package:flutter/material.dart';

import '../../../data/genre_names.dart';
import '../../../data/genres.dart';
import '../../../data/pill_bank.dart';
import '../../../data/topics.dart';
import '../../../l10n/l10n.dart';
import '../../../models/pill.dart';
import '../../../screens/card_path_screen.dart';
import '../../../remote/knobs.dart';
import '../../../remote/remote.dart';
import '../../../screens/deck_viewer_screen.dart';
import '../../../state/app_state.dart';
import '../../../theme.dart';
import '../../../widgets/explore/first_shelves.dart' show ShelfLink;
import '../../../widgets/premium.dart';
import '../../../widgets/scaled_text.dart';
import '../../../widgets/subject_icon.dart';
import '../../explore_block.dart';
import 'layout.dart';
import 'learn_block.dart' show openMiniCourses;

/// How many cards a path holds.
const int kPathLength = 10;

/// How many of a path's cards the free plan reads: the way in
/// (`path.freeCards`).
const RemoteNumber kPathFreeCards = RemoteNumber(
  'path.freeCards',
  fallback: 2,
  min: 1,
  max: 9,
);
int get kPathFree => kPathFreeCards.value;

/// How many parts a theme goes deeper in: ten cards a part, a part for
/// every whole ten it has, this many at most.
const int kPathParts = 3;

/// How many of its best cards every ten opens on, before the easy ones
/// (`path.openers`): the first card met is a beautiful one. The hard ones
/// wait for their place.
const RemoteNumber kPathOpeners = RemoteNumber(
  'path.openers',
  fallback: 2,
  min: 0,
  max: 5,
);

/// One path: a genre, its subject's key, and its ten. A theme with twenty
/// cards or more goes on in a second [part], with thirty in a third: the
/// same theme, deeper, the best of it first.
class CardPath {
  const CardPath({
    required this.genre,
    required this.topicKey,
    required this.cards,
    this.part = 1,
    this.parts = 1,
  });

  final Genre genre;
  final String topicKey;
  final List<Pill> cards;

  /// Which part of the theme this is, from 1, of [parts].
  final int part;
  final int parts;
}

/// The parts of [genre], of subject [topicKey], from [bank]: its cards in
/// tens, a part for every whole ten, [kPathParts] at most. A part opens on
/// the cards the document names for it ([openingOf]) or, where it names
/// none, on [kPathOpeners] of the theme's best that are not hard. The others
/// are chosen for what they are worth before how easy they are: the first
/// part has the ones judged good, then the ones that ask or are drawn, and a
/// page of words alone is taken when nothing else is left. Once chosen they
/// go from easy to hard ([_inTurn]). None for a theme of fewer than ten. A
/// book's ideas are read in the book, not in a path.
///
/// The cards that a step made by hand shows on the subject's own path
/// ([namedOn]) are left for the end, wherever the theme's tens are read, and
/// so are the ones in [last].
List<CardPath> partsOf(
  Genre genre,
  String topicKey,
  List<Pill> bank, {
  Set<String> last = const {},
}) {
  final Map<String, Pill> left = {
    for (final Pill p in cardsByGenre(bank)[genre.id] ?? const <Pill>[])
      p.id: p,
  };
  final int parts = (left.length ~/ kPathLength).clamp(0, kPathParts);
  if (parts == 0) return const [];
  final List<List<Pill>> opening = [
    for (int part = 1; part <= parts; part++)
      [
        for (final String id in openingOf(genre.id, part).take(kPathLength))
          ?left.remove(id),
      ],
  ];
  final List<Pill> shown = [
    for (final String id in {..._shownFirst(topicKey), ...last})
      ?left.remove(id),
  ];
  final List<Pill> best = [
    for (final Pill p in left.values)
      if (p.pick > 0 && p.difficulty != Difficulty.hard) p,
  ]..sort((a, b) => _first([_byWorth(a, b), _byLevel(a, b), _byId(a, b)]));
  for (final List<Pill> ten in opening) {
    if (ten.isNotEmpty) continue;
    for (final Pill p in best.take(kPathOpeners.value).toList()) {
      ten.add(left.remove(p.id)!);
      best.remove(p);
    }
  }
  final List<Pill> rest = left.values.toList()
    ..sort(
      (a, b) => _first([
        _kind(a).compareTo(_kind(b)),
        _byLevel(a, b),
        _byWorth(a, b),
        _byId(a, b),
      ]),
    );
  final List<CardPath> out = [];
  for (final (int i, List<Pill> open) in opening.indexed) {
    final List<Pill> ten = _taken(rest, kPathLength - open.length, open);
    // A small theme may need the cards already shown to make its ten: they
    // close it.
    final List<Pill> again = shown
        .take(kPathLength - open.length - ten.length)
        .toList();
    shown.removeRange(0, again.length);
    out.add(
      CardPath(
        genre: genre,
        topicKey: topicKey,
        cards: [..._inTurn(open, ten), ...again],
        part: i + 1,
        parts: parts,
      ),
    );
  }
  return out;
}

int _first(List<int> marks) => marks.firstWhere((m) => m != 0, orElse: () => 0);

int _byLevel(Pill a, Pill b) =>
    a.difficulty.index.compareTo(b.difficulty.index);

int _byWorth(Pill a, Pill b) =>
    _first([_worth(b).compareTo(_worth(a)), b.pick.compareTo(a.pick)]);

int _byId(Pill a, Pill b) => a.id.compareTo(b.id);

/// What a card is chosen by before anything else: 0 for one judged good, 1
/// for one that asks or is drawn, 2 for a page of words alone.
int _kind(Pill p) => p.pick > 0
    ? 0
    : isWordsAlone(p)
    ? 2
    : 1;

/// Whether [p] is a page of words and nothing else: it asks nothing and
/// nothing is drawn on it.
bool isWordsAlone(Pill p) =>
    !p.asksSomething &&
    !p.hasPage &&
    p.scene == null &&
    p.diagram == null &&
    p.watch == null;

/// Takes [count] cards off [rest], which has the best first: the next one,
/// or another as good and as hard on the thing the part (from [open] on) has
/// said least about.
List<Pill> _taken(List<Pill> rest, int count, List<Pill> open) {
  final Map<String, int> said = {};
  void say(Pill p) => said[p.strand] = (said[p.strand] ?? 0) + 1;
  open.forEach(say);
  final List<Pill> out = [];
  while (out.length < count && rest.isNotEmpty) {
    final Pill next = rest.first;
    int at = 0;
    for (int i = 1; i < rest.length; i++) {
      final Pill p = rest[i];
      if (_kind(p) != _kind(next) || p.difficulty != next.difficulty) break;
      if ((said[p.strand] ?? 0) < (said[rest[at].strand] ?? 0)) at = i;
    }
    final Pill taken = rest.removeAt(at);
    say(taken);
    out.add(taken);
  }
  return out;
}

/// A part in the order it is read: [open] first, then [others] from easy to
/// hard. Two pages of words alone never come in a row while a card that asks
/// or is drawn is waiting, nor two on the same thing while another as hard
/// is.
List<Pill> _inTurn(List<Pill> open, List<Pill> others) {
  final List<Pill> out = [...open];
  final List<Pill> rest = [...others]
    ..sort((a, b) => _first([_byLevel(a, b), _byWorth(a, b), _byId(a, b)]));
  while (rest.isNotEmpty) {
    final int words = rest.where(isWordsAlone).length;
    final Pill? before = out.lastOrNull;
    // One of words is due when more of them wait than of the others.
    final bool? wanted = before != null && isWordsAlone(before)
        ? (words < rest.length ? false : null)
        : words > rest.length - words
        ? true
        : null;
    final List<Pill> can = [
      for (final Pill p in rest)
        if (wanted == null || isWordsAlone(p) == wanted) p,
    ];
    final Pill next = can.firstWhere(
      (p) =>
          p.difficulty == can.first.difficulty &&
          (before == null ||
              before.strand.isEmpty ||
              p.strand != before.strand),
      orElse: () => can.first,
    );
    out.add(next);
    rest.remove(next);
  }
  return out;
}

/// What a card is worth at the head of a part: how good it was judged
/// ([Pill.pick]), and a drawing, the more so when the whole card is one.
int _worth(Pill p) =>
    p.pick +
    (p.hasPage
        ? 2
        : p.scene != null || p.diagram != null || p.watch != null
        ? 1
        : 0);

/// The cards part [part] of theme [genre] opens on, by id and in order: the
/// ones the document names (`first` in remote/paths.json), or the build's
/// where the document names none for any theme.
List<String> openingOf(String genre, int part) {
  for (final RemoteConfig c in {Remote.config, Remote.embedded}) {
    if (c.part('paths')['first'] case final Map<Object?, Object?> all) {
      final Object? ids = all[part == 1 ? genre : '$genre/$part'];
      return [if (ids is List) ...ids.whereType<String>()];
    }
  }
  return const [];
}

/// The cards that the steps made by hand of [path], a subject's or a skill's
/// as the document writes it, name one by one.
Set<String> namedOn(Object? path) => {
  if (path case {'chapters': final List<Object?> chapters})
    for (final Object? chapter in chapters)
      if (chapter case {'steps': final List<Object?> steps})
        for (final Object? step in steps)
          if (step case {'cards': final List<Object?> cards})
            ...cards.whereType<String>(),
};

/// [namedOn] of subject [topicKey]'s path, in the document in use.
Set<String> _shownFirst(String topicKey) {
  for (final RemoteConfig c in {Remote.config, Remote.embedded}) {
    if (c.part('paths')['subjects'] case final Map<Object?, Object?> all) {
      if (all[topicKey] case final Object path) return namedOn(path);
    }
  }
  return const {};
}

/// [bank]'s cards by theme, a book's ideas left out: counted once a bank.
Map<String, List<Pill>> cardsByGenre(List<Pill> bank) {
  if (identical(bank, _byGenreOf) && _byGenre != null) return _byGenre!;
  final Map<String, List<Pill>> out = {};
  for (final Pill p in bank) {
    if (p.genre.isEmpty || p.book != null) continue;
    out.putIfAbsent(p.genre, () => []).add(p);
  }
  _byGenreOf = bank;
  return _byGenre = out;
}

List<Pill>? _byGenreOf;
Map<String, List<Pill>>? _byGenre;

/// The part of a theme a reader who has [read] those cards has got to: the
/// first not read through, or the last when every one is.
CardPath currentPart(List<CardPath> parts, Set<String> read) {
  for (final CardPath part in parts) {
    if (!part.cards.every((p) => read.contains(p.id))) return part;
  }
  return parts.last;
}

/// Part [n] of [path]'s theme, or null where there is none.
CardPath? partOf(CardPath path, int n) {
  final List<CardPath> parts = partsOf(
    path.genre,
    path.topicKey,
    PillBank.live,
  );
  return n >= 1 && n <= parts.length ? parts[n - 1] : null;
}

/// The paths of [bank], [limit] of them, turning over weekly from [today],
/// narrowed to [subject] (a subject's name) when there is one: each theme
/// at the part a reader who has [read] those cards has got to.
List<CardPath> pathsOf(
  List<Pill> bank, {
  required DateTime today,
  String? subject,
  int limit = 8,
  Set<String> read = const {},
}) {
  final List<CardPath> all = [];
  for (final MapEntry<String, List<Genre>> subjectGenres in kGenres.entries) {
    if (subject != null && kTopics[subjectGenres.key]?.name != subject) {
      continue;
    }
    for (final Genre genre in subjectGenres.value) {
      final List<CardPath> parts = partsOf(genre, subjectGenres.key, bank);
      if (parts.isEmpty) continue;
      // Each theme at the part the reader has got to: a theme read through
      // goes on, deeper, where it has more.
      all.add(currentPart(parts, read));
    }
  }
  if (all.isEmpty) return const [];
  // One subject at a time round the wheel, so two paths side by side are
  // never of the same subject: the first of every subject, then the second.
  final Map<String, List<CardPath>> bySubject = {};
  for (final CardPath path in all) {
    bySubject.putIfAbsent(path.topicKey, () => []).add(path);
  }
  final List<CardPath> woven = [];
  for (int round = 0; woven.length < all.length; round++) {
    for (final List<CardPath> paths in bySubject.values) {
      if (round < paths.length) woven.add(paths[round]);
    }
  }
  all
    ..clear()
    ..addAll(woven);
  // The week's turn: the same start for every reader, a step on each week.
  final int week = today.difference(DateTime(2026)).inDays ~/ 7;
  final int start = (week * 5) % all.length;
  return [
    for (int i = 0; i < all.length && i < limit; i++)
      all[(start + i) % all.length],
  ];
}

/// The block: see the library's own words.
class PathsBlock extends ExploreBlock with SectionLayout {
  const PathsBlock();

  @override
  String get name => 'paths';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final AppState app = host.app;
    final List<CardPath> paths = pathsOf(
      PillBank.live,
      today: app.today,
      subject: host.subject,
      limit: section.limit ?? 8,
      read: app.seenIds,
    );
    if (paths.isEmpty) return null;
    return SectionFrame(
      title: section.title(host.language),
      line: section.subtitle(host.language),
      trailing: ShelfLink(
        key: const ValueKey('paths-all'),
        label: context.l10n.learnSeeAll,
        onTap: () => openMiniCourses(context, app, subject: host.subject),
      ),
      child: SizedBox(
        height: _PathTile.height,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: paths.length,
          separatorBuilder: (_, _) => const SizedBox(width: 10),
          itemBuilder: (context, i) => _PathTile(
            path: paths[i],
            read: paths[i].cards
                .where((p) => app.seenIds.contains(p.id))
                .length,
            locked: !app.isPlus,
            // The path's own page first: its ten, which are read, which
            // the plan opens, and the way on (card_path_screen.dart).
            onTap: () =>
                CardPathScreen.open(context, app, paths[i], from: 'paths'),
          ),
        ),
      ),
    );
  }
}

/// Opens [path] at full size, a card at a time, counted as read as they go,
/// from [from]: all ten on Astute+; on the free plan its first [kPathFree],
/// then the card that offers the rest.
Future<void> openPath(
  BuildContext context,
  AppState app,
  CardPath path, {
  int from = 0,
}) {
  app
    ..notePathOpened(path.genre.id, path.topicKey, path.part)
    // A theme met anywhere is a step of its subject's path, which is taken
    // up with it.
    ..followPath(path.topicKey);
  final bool whole = app.isPlus;
  return Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => DeckViewerScreen(
        app: app,
        deck: whole ? path.cards : path.cards.take(kPathFree).toList(),
        title: context.l10n.themeOf(path.genre),
        initialIndex: whole ? from : from.clamp(0, kPathFree - 1),
        countsAsRead: true,
        source: 'path',
        of: path.cards.length,
        end: whole ? null : PathMore(app: app, path: path),
      ),
    ),
  );
}

/// The card after a path's free cards: how many are left, and the way to
/// them. Through the plans, and on with the path where it was left.
class PathMore extends StatelessWidget {
  const PathMore({
    super.key,
    required this.app,
    required this.path,
    this.name,
    this.title,
    this.line,
    this.go,
    this.onOpen,
    this.shade,
  });

  final AppState app;
  final CardPath path;

  /// The shade the cards before it wore (lib/paths/path_steps.dart), where
  /// it is not their subject's own colour.
  final Color? shade;

  /// The words of whoever opened the cards, when they are not a course on
  /// its own but a step of a path (lib/paths/path_steps.dart): the step's
  /// name, how many cards are left in it, what Astute+ opens, and the way on
  /// once it is open.
  final String? name;
  final String? title;
  final String? line;
  final String? go;
  final void Function(BuildContext context)? onOpen;

  @override
  Widget build(BuildContext context) {
    final TopicStyle style = kTopics[path.topicKey]!;
    final Color ink = style.ink;
    final int left = path.cards.length - kPathFree;
    return Container(
      key: const ValueKey('path-more'),
      decoration: BoxDecoration(
        color: shade ?? style.color,
        borderRadius: BorderRadius.circular(34),
      ),
      padding: const EdgeInsets.fromLTRB(28, 28, 28, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SubjectIcon(subject: style.name, size: 22, ink: ink),
              const Spacer(),
              Icon(
                Icons.lock_rounded,
                size: 18,
                color: ink.withValues(alpha: 0.7),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // The next card's question: what the rest of the path is, put
          // the way the card itself will put it.
          Text(
            context.l10n
                .pathCardOf(kPathFree + 1, path.cards.length)
                .toUpperCase(),
            style: AppText.label(
              size: 12,
              weight: FontWeight.w700,
              spacing: 1.2,
              color: ink.withValues(alpha: 0.72),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ScaledText(
              key: const ValueKey('path-more-next'),
              text: path.cards[kPathFree].question,
              min: 18,
              max: 46,
              alignment: Alignment.topLeft,
              styleFor: (size) => AppText.display(
                size: size,
                weight: FontWeight.w600,
                height: 1.1,
                spacing: -0.6,
                color: ink,
              ),
            ),
          ),
          const SizedBox(height: 22),
          // The path: the two read, the rest still to come.
          ExcludeSemantics(
            child: Row(
              children: [
                for (int i = 0; i < path.cards.length; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  Expanded(
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: ink.withValues(alpha: i < kPathFree ? 0.9 : 0.2),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            (name ?? context.l10n.themeOf(path.genre)).toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.label(
              size: 12,
              weight: FontWeight.w700,
              spacing: 1.2,
              color: ink.withValues(alpha: 0.72),
            ),
          ),
          const SizedBox(height: 6),
          Semantics(
            header: true,
            child: Text(
              title ?? context.l10n.pathMoreTitle(left),
              style: AppText.display(
                size: 24,
                weight: FontWeight.w600,
                height: 1.1,
                spacing: -0.6,
                color: ink,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            line ?? context.l10n.pathMoreLine,
            style: AppText.body(
              size: 14.5,
              height: 1.4,
              color: ink.withValues(alpha: 0.82),
            ),
          ),
          const SizedBox(height: 22),
          _InkButton(
            key: const ValueKey('path-more-go'),
            label: go ?? context.l10n.pathMoreGo,
            ink: ink,
            ground: shade ?? style.color,
            onTap: () => requirePlus(context, app, () {
              // Back through the plans with Astute+: the rest of the path,
              // where the free cards left it.
              final NavigatorState nav = Navigator.of(context);
              nav.pop();
              final open = onOpen;
              open == null
                  ? openPath(nav.context, app, path, from: kPathFree)
                  : open(nav.context);
            }, source: 'paths'),
          ),
        ],
      ),
    );
  }
}

/// A full-width button in the subject's ink on its colour.
class _InkButton extends StatelessWidget {
  const _InkButton({
    super.key,
    required this.label,
    required this.ink,
    required this.ground,
    required this.onTap,
  });

  final String label;
  final Color ink;
  final Color ground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 54,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: ink,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            label,
            style: AppText.body(
              size: 16,
              weight: FontWeight.w700,
              color: ground,
            ),
          ),
        ),
      ),
    );
  }
}

/// One path: its subject's colour and mark, its name, its ten, and how far
/// the reader has gone in it.
class _PathTile extends StatelessWidget {
  const _PathTile({
    required this.path,
    required this.read,
    required this.locked,
    required this.onTap,
  });

  final CardPath path;
  final int read;
  final bool locked;
  final VoidCallback onTap;

  static const double height = 196;
  static const double width = 150;

  @override
  Widget build(BuildContext context) {
    final TopicStyle style = kTopics[path.topicKey]!;
    final Color ink = style.ink;
    return Semantics(
      button: true,
      label: [
        context.l10n.themeOf(path.genre),
        if (path.part > 1) context.l10n.pathPartOf(path.part, path.parts),
        context.l10n.nCards(path.cards.length),
        if (locked) context.l10n.pathFree(kPathFree),
      ].join(', '),
      child: GestureDetector(
        key: ValueKey('path-${path.genre.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: width,
          height: height,
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          decoration: BoxDecoration(
            color: style.color,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SubjectIcon(subject: style.name, size: 18, ink: ink),
                  const Spacer(),
                  if (locked) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: ink.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        context.l10n.pathFree(kPathFree),
                        style: AppText.label(
                          size: 12,
                          weight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Icon(
                      Icons.lock_rounded,
                      size: 15,
                      color: ink.withValues(alpha: 0.7),
                    ),
                  ],
                ],
              ),
              const Spacer(),
              Text(
                context.l10n.themeOf(path.genre),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppText.display(
                  size: 19,
                  weight: FontWeight.w700,
                  height: 1.08,
                  spacing: -0.4,
                  color: ink,
                ),
              ),
              const SizedBox(height: 10),
              // A theme gone deeper says which part it is at: 2/3.
              Text(
                (path.part > 1
                        ? '${context.l10n.subjectOf(style.name)} · '
                              '${path.part}/${path.parts}'
                        : context.l10n.subjectOf(style.name))
                    .toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.label(
                  size: 12,
                  weight: FontWeight.w700,
                  spacing: 1.1,
                  color: ink.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 8),
              // Ten steps, the read ones filled: the path at a glance.
              Row(
                children: [
                  for (int i = 0; i < path.cards.length; i++) ...[
                    if (i > 0) const SizedBox(width: 3),
                    Expanded(
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: ink.withValues(
                            alpha: i < read
                                ? 0.9
                                : locked && i >= kPathFree
                                ? 0.12
                                : 0.22,
                          ),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What a theme's cover is made from: its theme and its level, so two of a
/// subject differ.
String courseSeed(CardPath path) => 'mini/${path.genre.id}/${path.part}';
