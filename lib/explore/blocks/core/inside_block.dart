import 'package:flutter/material.dart';

import '../../../analytics.dart';
import '../../../data/pills_repository.dart' show headlineCost, kHeadlineWorst;
import '../../../data/genre_names.dart';
import '../../../data/genres.dart';
import '../../../data/pill_bank.dart';
import '../../../data/topics.dart';
import '../../../l10n/l10n.dart';
import '../../../models/pill.dart';
import '../../../paths/path_steps.dart' show openStep, stepTitle;
import '../../../paths/paths.dart'
    show CardsStep, LearnPath, PathStep, subjectPath;
import '../../../remote/knobs.dart';
import '../../../screens/card_path_screen.dart';
import '../../../screens/deck_viewer_screen.dart';
import '../../../state/app_state.dart';
import '../../../theme.dart';
import '../../../widgets/explore/card_tiles.dart';
import '../../../widgets/explore/first_shelves.dart';
import '../../../widgets/subject_icon.dart';
import '../../explore_block.dart';
import 'layout.dart';
import 'paths_block.dart' show CardPath, currentPart, partsOf;
import 'shelves.dart' show ExploreShelves;

/// What is inside the reader's subjects: the themes a subject is made of
/// (Physics, Chemistry at home, Light and colour: lib/data/genres.dart), a
/// tile each in the subject's colour, opening the theme where the reader
/// left it (owner, 20 December 2026: the larger sub-subjects, on Explore).
///
/// On all of Explore, the themes of the subjects in the reader's mix, a
/// subject at a time so no colour runs twice, those with most left to read
/// first, turned a place each day; narrowed to a subject, every theme of
/// it. A theme the reader turned off (Which parts) is left out.
class InsideBlock extends ExploreBlock with SectionLayout {
  const InsideBlock();

  /// How many themes the shelf shows on all of Explore.
  static const RemoteNumber kCount = RemoteNumber(
    'inside.count',
    fallback: 10,
    min: 3,
    max: 24,
  );

  /// A tile's width and height, in points.
  static const RemoteNumber kWidth = RemoteNumber(
    'inside.tileWidth',
    fallback: 150,
    min: 110,
    max: 240,
  );

  /// How far a tile's colour may turn from its subject's own, in degrees
  /// of hue either way, so the themes of one subject do not all look the
  /// same. 0: every tile in the subject's plain colour.
  static const RemoteNumber kTurn = RemoteNumber(
    'inside.turn',
    fallback: 26,
    min: 0,
    max: 60,
  );

  /// A theme's own shade of its subject's colour: the hue turned a little,
  /// and the light falling from a corner of its own, both fixed by the
  /// theme's name so a tile looks the same every day.
  static LinearGradient _shade(Color base, String id) {
    int h = 7;
    for (final int c in id.codeUnits) {
      h = (h * 31 + c) & 0x7fffffff;
    }
    final double turn = ((h % 201) / 100 - 1) * kTurn.value;
    final HSLColor hsl = HSLColor.fromColor(base);
    final HSLColor a = hsl
        .withHue((hsl.hue + turn + 360) % 360)
        .withLightness((hsl.lightness + 0.07).clamp(0.0, 0.62));
    final HSLColor b = hsl
        .withHue((hsl.hue - turn * 0.6 + 360) % 360)
        .withLightness((hsl.lightness - 0.12).clamp(0.16, 1.0));
    const List<(Alignment, Alignment)> ways = [
      (Alignment.topLeft, Alignment.bottomRight),
      (Alignment.topRight, Alignment.bottomLeft),
      (Alignment.topCenter, Alignment.bottomCenter),
      (Alignment.bottomLeft, Alignment.topRight),
    ];
    final (Alignment from, Alignment to) = ways[(h ~/ 211) % ways.length];
    return LinearGradient(
      begin: from,
      end: to,
      colors: [a.toColor(), b.toColor()],
    );
  }

  static const RemoteNumber kHeight = RemoteNumber(
    'inside.tileHeight',
    fallback: 104,
    min: 80,
    max: 200,
  );

  @override
  String get name => 'inside';

  /// The themes to show for [app], narrowed to [subject] or for the whole
  /// mix, each with its subject's key and its cards.
  static List<({String topic, Genre genre, List<Pill> cards, int read})> pick(
    AppState app,
    String? subject,
    List<Pill> bank,
    int limit,
  ) {
    final Map<String, List<Pill>> byGenre = {};
    for (final Pill p in bank) {
      if (p.genre.isEmpty) continue;
      byGenre.putIfAbsent(p.genre, () => []).add(p);
    }
    List<({String topic, Genre genre, List<Pill> cards, int read})> of(
      String key,
    ) => [
      for (final Genre g in kGenres[key] ?? const <Genre>[])
        if (!app.genresOff.contains(g.id))
          if (byGenre[g.id] case final List<Pill> cards when cards.isNotEmpty)
            (
              topic: key,
              genre: g,
              cards: cards,
              read: cards.where((p) => app.seenIds.contains(p.id)).length,
            ),
    ];
    if (subject != null) return of(subject);
    // A subject at a time, each subject's themes with most left first.
    final List<String> keys = [
      for (final String k in kTopics.keys)
        if (app.pickedTopics.contains(k)) k,
    ];
    if (keys.isEmpty) return const [];
    final int day = app.today.difference(DateTime(2026)).inDays;
    final int turn = day % keys.length;
    final List<List<({String topic, Genre genre, List<Pill> cards, int read})>>
    rows = [
      for (int i = 0; i < keys.length; i++)
        of(keys[(i + turn) % keys.length])..sort(
          (a, b) =>
              (b.cards.length - b.read).compareTo(a.cards.length - a.read),
        ),
    ];
    final List<({String topic, Genre genre, List<Pill> cards, int read})> out =
        [];
    for (int depth = 0; out.length < limit; depth++) {
      bool any = false;
      for (final row in rows) {
        if (depth >= row.length) continue;
        any = true;
        out.add(row[depth]);
        if (out.length >= limit) break;
      }
      if (!any) break;
    }
    return out;
  }

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    // A subject's own page only (owner, 21 December 2026): on all of
    // Explore it was one more shelf. The document's `"everywhere": true`
    // brings it back there.
    if (host.subject == null && section.json['everywhere'] != true) {
      return null;
    }
    final AppState app = host.app;
    // The page gives the subject by its name, `Economics`; the themes are
    // filed under its key, `economics`.
    final String? subject = host.subject == null
        ? null
        : kTopics.containsKey(host.subject)
        ? host.subject
        : topicKeyForName(host.subject!);
    if (host.subject != null && subject == null) return null;
    final themes = pick(
      app,
      subject,
      PillBank.live,
      section.limit ?? kCount.value,
    );
    if (themes.length < 2) return null;
    final l = context.l10n;
    final double w = kWidth.value.toDouble();
    final double h = kHeight.value.toDouble();
    return ShelfFrame(
      // Narrowed to a subject, the shelf is named after it, as on the
      // subject's own page; the section's name is for all of Explore.
      title: subject == null
          ? section.title(host.language) ?? 'Inside your subjects'
          : l.subjectInside(l.subjectOf(kTopics[subject]!.name)),
      line:
          section.subtitle(host.language) ??
          'Pick a theme and go deep, a few cards at a time.',
      child: SizedBox(
        height: h,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: margins(context, const EdgeInsets.symmetric(horizontal: 20)),
          itemCount: themes.length,
          separatorBuilder: (_, _) => const Gap.across(10),
          itemBuilder: (context, i) {
            final t = themes[i];
            final TopicStyle style = kTopics[t.topic]!;
            final String name = l.themeOf(t.genre);
            final int left = t.cards.length - t.read;
            return Semantics(
              button: true,
              label: name,
              child: GestureDetector(
                key: ValueKey('inside-${t.genre.id}'),
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  Analytics.capture('inside theme opened', {
                    'theme': t.genre.id,
                    'subject': subject ?? 'all',
                  });
                  _openTheme(
                    context,
                    app,
                    t.genre,
                    t.topic,
                    t.cards,
                    from: 'inside',
                    source: 'inside theme',
                  );
                },
                child: Container(
                  width: w,
                  padding: margins(
                    context,
                    const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  ),
                  decoration: BoxDecoration(
                    borderRadius: rounded(22),
                    gradient: _shade(style.color, t.genre.id),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          SubjectIcon(
                            subject: t.topic,
                            size: 16,
                            ink: style.ink,
                          ),
                          // On all of Explore the tile says whose theme it
                          // is; narrowed to a subject, the shelf has said.
                          if (subject == null) ...[
                            const Gap.across(6),
                            Expanded(
                              child: Text(
                                l.subjectOf(style.name).toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.body(
                                  size: 12,
                                  weight: FontWeight.w700,
                                  spacing: 0.9,
                                  color: style.ink.withValues(alpha: 0.8),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const Spacer(),
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.display(
                          size: 17,
                          height: 1.08,
                          color: style.ink,
                        ),
                      ),
                      const Gap(4),
                      Text(
                        l.nCards(left == 0 ? t.cards.length : left),
                        style: AppText.body(
                          size: 12,
                          weight: FontWeight.w600,
                          color: style.ink.withValues(alpha: 0.72),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Opens [genre] whole: its path of ten cards at the part the reader has got
/// to, or, for a theme of fewer than ten, its [cards] one after the other,
/// the ones not read first.
void _openTheme(
  BuildContext context,
  AppState app,
  Genre genre,
  String topic,
  List<Pill> cards, {
  required String from,
  required String source,
}) {
  final List<CardPath> parts = partsOf(genre, topic, PillBank.live);
  if (parts.isNotEmpty) {
    CardPathScreen.open(
      context,
      app,
      currentPart(parts, app.seenIds),
      from: from,
    );
    return;
  }
  Navigator.of(context).push(
    AstuteRoute<void>(
      builder: (_) => DeckViewerScreen(
        app: app,
        deck: [
          ...cards.where((c) => !app.seenIds.contains(c.id)),
          ...cards.where((c) => app.seenIds.contains(c.id)),
        ],
        title: context.l10n.themeOf(genre),
        initialIndex: 0,
        countsAsRead: true,
        source: source,
      ),
    ),
  );
}

/// A theme as the theme of the day has it: its name, its cards, and what
/// opens it whole.
typedef _Theme = ({
  String id,
  String name,
  List<Pill> cards,
  VoidCallback open,
});

/// A subject's theme of the day (owner, 21 December 2026): one more row on
/// a subject's page, named after one of its themes and holding that theme's
/// cards, the next theme tomorrow. The cards not yet read come first.
class ThemeDayBlock extends ExploreBlock with SectionLayout {
  const ThemeDayBlock();

  /// How many cards the row holds.
  static const RemoteNumber kCount = RemoteNumber(
    'themeDay.count',
    fallback: 8,
    min: 3,
    max: 14,
  );

  /// The step of its tiles: 1 xs, 2 s, 3 m, 4 l.
  static const RemoteNumber kSize = RemoteNumber(
    'themeDay.size',
    fallback: 3,
    min: 1,
    max: 4,
  );

  @override
  String get name => 'theme-day';

  /// The theme [day] falls on, of [themes] in their own order.
  static T turnOf<T>(List<T> themes, int day) => themes[day % themes.length];

  /// The themes [subject]'s page takes turns on: the subject's own and, for
  /// one whose cards have none (Thinking: a move of the mind is not a part of
  /// a subject), the steps its path names card by card, where the cards are
  /// all the subject's. Only those with a row in them: a turn that fell on
  /// one of a card or two left the page with no theme that day.
  static List<_Theme> _themesOf(
    BuildContext context,
    AppState app,
    String subject,
  ) {
    final List<_Theme> own = [
      for (final t in InsideBlock.pick(app, subject, PillBank.live, 99))
        if (t.cards.length >= 3)
          (
            id: t.genre.id,
            name: context.l10n.themeOf(t.genre),
            cards: t.cards,
            open: () => _openTheme(
              context,
              app,
              t.genre,
              t.topic,
              t.cards,
              from: 'theme-day',
              source: 'theme of the day',
            ),
          ),
    ];
    if (own.isNotEmpty) return own;
    final LearnPath? path = subjectPath(subject);
    if (path == null) return const [];
    return [
      for (final PathStep step in path.steps)
        if (step is CardsStep &&
            step.title != null &&
            step.cards.length >= 3 &&
            step.cards.every((p) => topicKeyForName(p.topic) == subject))
          (
            id: step.id,
            name: stepTitle(context, step),
            cards: step.cards,
            // The path is on this same page: going back is going back to it.
            open: () => openStep(
              context,
              app,
              path,
              step,
              from: 'theme-day',
              home: true,
            ),
          ),
    ];
  }

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    if (host.subject == null) return null;
    final AppState app = host.app;
    final String? subject = kTopics.containsKey(host.subject)
        ? host.subject
        : topicKeyForName(host.subject!);
    if (subject == null) return null;
    final List<_Theme> themes = _themesOf(context, app, subject);
    if (themes.isEmpty) return null;
    final int day = app.today.difference(DateTime(2026)).inDays;
    final _Theme t = turnOf(themes, day);
    // The ones not read yet first (as the page was dealt, so that a card
    // read keeps its place), of them those judged best, and of those the
    // ones whose question is a headline; before them all, those the list
    // over this one has not shown.
    final ExploreShelves shelves = ExploreShelves.of(host);
    final Set<String> beside = shelves.laidBeside(section);
    final List<Pill> cards = [
      for (final bool above in const [false, true])
        for (final bool fresh in const [true, false])
          for (int pick = 2; pick >= 0; pick--)
            for (int cost = 0; cost <= kHeadlineWorst; cost++)
              ...t.cards.where(
                (c) =>
                    beside.contains(c.id) == above &&
                    shelves.unread(c) == fresh &&
                    c.pick == pick &&
                    headlineCost(c.question) == cost,
              ),
    ].take(section.limit ?? kCount.value).toList();
    shelves.lay(section, cards);
    final l = context.l10n;
    return ShelfFrame(
      title: t.name,
      line: section.subtitle(host.language) ?? "Today's theme",
      trailing: ShelfLink(
        key: ValueKey('theme-day-all-${t.id}'),
        label: l.learnSeeAll,
        onTap: () {
          host.note(section, 'theme of the day opened', {'theme': t.id});
          t.open();
        },
      ),
      child: TileRow(
        size: const [
          TileSize.xs,
          TileSize.s,
          TileSize.m,
          TileSize.l,
        ][kSize.value - 1],
        pills: cards,
        isRead: host.isRead,
        onOpen: (shelf, pill) => host.open(section, shelf, pill),
        onShown: (pill) => host.seen(section, pill),
      ),
    );
  }
}
