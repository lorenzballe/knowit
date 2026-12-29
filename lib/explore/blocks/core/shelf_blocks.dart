/// The shelves Explore had before it came from the server, each a block of
/// its own name, drawn and behaving exactly as the screen drew them: today's
/// shelf, the top list, loved since the start, a question from every
/// subject, the reader's own, where they live, and the mix under them — the
/// month, numbers, a side to pick, the sharpest, origins, true stories, true
/// or false, what came back, the two moves, working it out, a chart
/// unmasked, how sure, what if, a few cards, sixty seconds, your minutes,
/// did you know, surprise me and something to use before tonight. Two lines
/// that are not shelves come with them: nothing here yet, and offline.
///
/// What each holds is the shelves' own reckoning ([ExploreShelves]); a
/// section can give any of them its own `title` and `subtitle`.
library;

import 'package:flutter/material.dart';

import '../../../analytics.dart';
import '../../../data/explore_mix.dart';
import '../../../data/pill_bank.dart' show PillBank;
import '../../../data/pills_repository.dart' show kTopTenCards, topTenTurns;
import '../../../data/themed_shelves.dart';
import '../../../data/topics.dart';
import '../../../l10n/l10n.dart';
import '../../../models/pill.dart';
import '../../../remote/knobs.dart';
import '../../../theme.dart';
import '../../../widgets/explore/card_tiles.dart';
import '../../../widgets/explore/did_you_know.dart';
import '../../../widgets/explore/first_shelves.dart';
import '../../../widgets/explore/form_shelves.dart';
import '../../../widgets/explore/month_shelf.dart';
import '../../../widgets/explore/mood_minutes.dart';
import '../../../widgets/explore/series_shelf.dart';
import '../../../widgets/explore/sixty_seconds.dart';
import '../../../widgets/explore/spot_the_false.dart';
import '../../../widgets/explore/poster_card.dart' show drawnFirst, kPosters;
import '../../../widgets/explore/surprise_me.dart';
import '../../../widgets/explore/unmask_chart.dart';
import '../../../widgets/explore/where_you_live.dart';
import '../../../widgets/explore/work_it_out.dart';
import '../../../widgets/motion.dart' show SmoothSize, SmoothSwitcher;
import '../../../widgets/place_ask.dart';
import '../../../widgets/signature_shelves.dart';
import '../../explore_block.dart';
import '../bets/bet_host.dart' show revealIn;
import 'cards_see_all.dart';
import 'layout.dart';
import 'shelves.dart';

/// The shelves' blocks, in the order Explore always showed them.
const List<ExploreBlock> shelfBlocks = [
  NothingHereBlock(),
  OfflineBlock(),
  TodayBlock(),
  TopBlock(),
  LovedBlock(),
  AskingBlock(),
  MineBlock(),
  WhereYouLiveBlock(),
  MonthBlock(),
  SignatureBlock.numbers(),
  SignatureBlock.debates(),
  ThemeBlock.sharpest(),
  ThemeBlock.origins(),
  ThemeBlock.stories(),
  TrueFalseBlock(),
  SpotFalseBlock(),
  CameBackBlock(),
  MoveBlock.sampling(),
  MoveBlock.compared(),
  WorkBlock(),
  UnmaskBlock(),
  HowSureBlock(),
  WhatIfBlock(),
  SeriesBlock(),
  SixtyBlock(),
  MoodBlock(),
  DidYouKnowBlock(),
  SurpriseBlock(),
  ThemeBlock.practical(),
];

/// The section's own words for [field], or [fallback].
String _words(
  ExploreSection section,
  ExploreHost host,
  String field,
  String fallback,
) => section.text(field, host.language) ?? fallback;

/// Opens [pill] from [section], with the rest of [shelf] a swipe away.
void Function(List<Pill>, Pill) _opener(
  ExploreHost host,
  ExploreSection section,
) =>
    (shelf, pill) => host.open(section, shelf, pill);

/// Says [pill] was shown on [section].
ValueChanged<Pill> _shower(ExploreHost host, ExploreSection section) =>
    (pill) => host.seen(section, pill);

bool _anyCard(Pill _) => true;

/// The cards of a themed row: the day's deal ([dealt]), or what the
/// section's `source` picks, filled from the deal where it picks too few
/// (ExploreShelves.themed).
List<Pill> _themed(
  ExploreHost host,
  ExploreSection section,
  List<Pill> dealt, {
  bool Function(Pill)? theme,
  bool Function(Pill) form = _anyCard,
  int least = kThemeMinimum,
  int most = kThemeCards,
}) => section.source == null
    ? dealt
    : ExploreShelves.of(host).themed(
        section,
        dealt,
        theme: theme,
        form: form,
        least: least,
        most: most,
      );

/// What a card must be for [theme]'s row to draw it at all, whoever picked
/// it: a figure to set large for numbers, a side to pick for Pick a side, a
/// claim for true or false, something to do for something to use, a story
/// to tell for true stories.
bool Function(Pill) themeForm(ShelfTheme theme) => switch (theme) {
  ShelfTheme.numbers => (p) => shelfFigure(p) != null,
  ShelfTheme.debates => (p) => p.challenge is TakeASide,
  ShelfTheme.trueOrFalse => isTrueOrFalse,
  ShelfTheme.practical => (p) => p.challenge is! TakeASide,
  ShelfTheme.stories => (p) => p.answer.isNotEmpty,
  _ => _anyCard,
};

/// The cards [theme] deals by itself, which a section's `query` narrows.
bool Function(Pill) themeFits(ShelfTheme theme) => switch (theme) {
  ShelfTheme.stories => tellsAStory,
  _ => (p) => fitsTheme(theme, p) && themeForm(theme)(p),
};

/// [dealt], the mix's shelf for [theme], or the one [section]'s `source`
/// makes: null when it holds fewer than [kThemeMinimum].
ThemedShelf? _themedShelf(
  ExploreHost host,
  ExploreSection section,
  ShelfTheme theme,
  ThemedShelf? dealt,
) {
  if (section.source == null) return dealt;
  final List<Pill> cards = _themed(
    host,
    section,
    dealt?.pills ?? const [],
    theme: themeFits(theme),
    form: themeForm(theme),
  );
  return cards.length < kThemeMinimum
      ? null
      : ThemedShelf(theme, dealt?.variant ?? 0, cards);
}

// ── Two lines that are not shelves ──────────────────────────────────────

/// "Nothing in Cinema yet": said at the top of a subject the bank holds no
/// card of, and only then. It used to look at two shelves the page no longer
/// draws, and stood over a page with a path, a top ten and a feed.
class NothingHereBlock extends ExploreBlock with SectionLayout {
  const NothingHereBlock();

  @override
  String get name => 'nothing-here';

  @override
  double get gap => 0;

  @override
  bool get isShelf => false;

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    if (ExploreShelves.of(host).only(PillBank.cards).isNotEmpty) return null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 0),
      child: Text(
        context.l10n.nothingInYet(host.subject ?? context.l10n.here),
        style: AppText.body(size: 14, color: context.p.inkMuted),
      ),
    );
  }
}

/// Said while Explore is the copy the phone kept from the last time it had
/// signal.
class OfflineBlock extends ExploreBlock with SectionLayout {
  const OfflineBlock();

  @override
  String get name => 'offline';

  @override
  double get gap => 0;

  @override
  bool get isShelf => false;

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    if (!ExploreShelves.of(host).offline) return null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
      child: Text(
        context.l10n.exploreOffline,
        key: const ValueKey('explore-offline'),
        style: AppText.body(size: 12.5, color: context.p.inkMuted),
      ),
    );
  }
}

// ── The shelves that were always there ──────────────────────────────────

/// Today's shelf: the same for everybody and only today, at a size you can
/// read across the room. `limit` shows more of it than eight.
class TodayBlock extends ExploreBlock with SectionLayout {
  const TodayBlock();

  @override
  String get name => 'today';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final List<Pill> cards = ExploreShelves.of(host).todayAll
        .take(section.limit ?? 8)
        .toList();
    if (cards.isEmpty) return null;
    final l = context.l10n;
    final String title = _words(section, host, 'title', l.todaysShelf);
    final String line = _words(section, host, 'subtitle', l.sameForEveryone);
    return ShelfFrame(
      title: title,
      line: line,
      trailing: CardsSeeAll(
        host: host,
        section: section,
        title: title,
        line: line,
        shown: cards,
        all: () => ExploreShelves.of(host).todayAll,
      ),
      child: TileRow(
        size: TileSize.l,
        pills: cards,
        isRead: host.isRead,
        onOpen: _opener(host, section),
        onShown: _shower(host, section),
      ),
    );
  }
}

/// The top list, of the week or of the month, as the reader switches it:
/// what readers liked, saved and said, counted across everyone, each card
/// standing on its number. Real readers only, and only once they make a
/// list worth showing ([Tallies.worthShowing]): five cards, three readers
/// each.
///
/// Until they do, a window has Astute's own ten ([ExploreShelves.topTen],
/// [ExploreShelves.topTenMonth]): ten cards on their numbers, in the same
/// frame and the same row, at the same height, so nothing moves when the
/// readers' list takes its place. Its name says whose it is, and nothing on
/// it speaks of readers. (Numbered since 29 December 2026: the owner had
/// missed the list three times, and ten cards with no numbers did not look
/// like one. The same evening they missed the week and the month, which only
/// the readers' lists had: Astute's has both, two lists with no card in
/// common.) A window with nothing of its own is not offered: a subject with
/// few cards marked has the week's ten and no switch.
class TopBlock extends ExploreBlock with SectionLayout {
  const TopBlock();

  /// Whether Astute's own cards stand on numbers, in the readers' list's
  /// place, until there is one.
  static const RemoteFlag kTopTen = RemoteFlag(
    'explore.topTen',
    fallback: true,
  );

  /// Whether Astute's own ten have a month beside the week.
  static const RemoteFlag kTopTenMonth = RemoteFlag(
    'explore.topTenMonth',
    fallback: true,
  );

  @override
  String get name => 'top';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final ExploreShelves shelves = ExploreShelves.of(host);
    final List<Pill> readersWeek = [
      for (final (Pill p, _) in shelves.top(month: false)) p,
    ];
    final List<Pill> readersMonth = [
      for (final (Pill p, _) in shelves.top(month: true)) p,
    ];
    final bool ten = kTopTen.on(host.app.remoteContext(host.language));
    List<Pill> ours(List<Pill> cards, List<Pill> readers) =>
        ten && readers.isEmpty && cards.length == kTopTenCards
        ? cards
        : const [];
    final List<Pill> oursWeek = ours(shelves.topTen, readersWeek);
    final List<Pill> oursMonth = kTopTenMonth.on(host.app.remoteHere)
        ? ours(shelves.topTenMonth, readersMonth)
        : const [];
    final bool week = readersWeek.isNotEmpty || oursWeek.isNotEmpty;
    final bool month = readersMonth.isNotEmpty || oursMonth.isNotEmpty;
    if (!week && !month) return _picks(context, host, section, shelves);
    // Said here, and both windows: the list under the switch is built after
    // the feed is dealt, and a card in either must not come again there.
    shelves.lay(section, [
      ...readersWeek,
      ...readersMonth,
      ...oursWeek,
      ...oursMonth,
    ]);
    Widget window({required bool month, bool both = false}) {
      final Widget? turn = both
          ? WindowSwitch(
              month: month,
              onPick: (month) {
                Analytics.capture('explore top window', {
                  'window': month ? 'month' : 'week',
                  'subject': host.subject ?? 'all',
                });
                shelves.topMonth.value = month;
              },
            )
          : null;
      final List<Pill> own = month ? oursMonth : oursWeek;
      return own.isEmpty
          ? _list(context, host, section, shelves, month: month, turn: turn)
          : _topTen(context, host, section, own, month: month, turn: turn);
    }

    // One window with a list: that one, and no switch to an empty other.
    if (!week || !month) return window(month: month);
    return ValueListenableBuilder<bool?>(
      valueListenable: shelves.topMonth,
      // Until the reader picks: the week, or the month where readers have
      // made a list of it and not one of the week yet.
      builder: (context, picked, _) => window(
        month: picked ?? (readersWeek.isEmpty && readersMonth.isNotEmpty),
        both: true,
      ),
    );
  }

  /// The readers' list for the week or the [month], with the switch to the
  /// other window ([turn]) when both have a list.
  Widget _list(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
    ExploreShelves shelves, {
    required bool month,
    Widget? turn,
  }) {
    final l = context.l10n;
    final String? subject = host.subject;
    final List<(Pill, int)> top = shelves.top(month: month);
    final List<Pill> cards = [for (final t in top) t.$1];
    return ShelfFrame(
      key: const ValueKey('top-readers'),
      title: _words(
        section,
        host,
        'title',
        subject != null
            // In the reader's language: the name is the key.
            ? l.topIn(l.subjectOf(subject))
            : month
            ? l.topOfTheMonth
            : l.topOfTheWeek,
      ),
      line: section.quiet
          ? ''
          : _words(
              section,
              host,
              'subtitle',
              month ? l.topLineMonth : l.topLineWeek,
            ),
      trailing: turn,
      child: TopRow(
        // Another window is another list: it opens on its number one.
        key: ValueKey('top-row-${month ? 'month' : 'week'}'),
        pills: cards,
        named: subject == null,
        posters: kPosters.on(host.app.remoteHere),
        isRead: host.isRead,
        onShown: _shower(host, section),
        onOpen: (i) {
          Analytics.capture('explore top opened', {
            'rank': i + 1,
            'readers': top[i].$2,
            'window': month ? 'month' : 'week',
            'subject': subject ?? 'all',
          });
          host.open(section, cards, cards[i]);
        },
      ),
    );
  }

  /// Astute's ten of the week or of the [month], each on its number. Always
  /// in its own words: a section's `title` and `subtitle` name the readers'
  /// list, and must never stand over this one. At the right the switch to
  /// the other window ([turn]), or, where there is one list alone, how many
  /// of the ten are read once one is; the line says when the next ten come,
  /// where others do.
  Widget _topTen(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
    List<Pill> cards, {
    required bool month,
    Widget? turn,
  }) {
    final bool posters = kPosters.on(host.app.remoteHere);
    final List<Pill> ten = posters ? drawnFirst(cards) : cards;
    final bool monday = !month && topTenTurns(topic: host.subject);
    final int read = ten.where(host.isRead).length;
    final l = context.l10n;
    final String line = read == ten.length
        ? (monday ? l.topTenAllReadMonday : l.topTenAllRead)
        : (monday ? l.topTenLineMonday : l.topTenLine);
    return ShelfFrame(
      key: const ValueKey('top-picks'),
      title: l.topTenTitle,
      line: section.quiet ? '' : line,
      trailing:
          turn ??
          (read == 0
              ? null
              : Semantics(
                  label: l.doneOf(read, ten.length),
                  excludeSemantics: true,
                  child: Text(
                    '$read/${ten.length}',
                    key: const ValueKey('top-ten-read'),
                    style: AppText.label(
                      size: 12,
                      spacing: 1.1,
                      color: context.p.inkFaint,
                    ),
                  ),
                )),
      child: TopRow(
        key: ValueKey('top-row-${month ? 'month' : 'week'}'),
        pills: ten,
        kind: 'picks',
        named: host.subject == null,
        posters: posters,
        isRead: host.isRead,
        onShown: _shower(host, section),
        onOpen: (i) {
          Analytics.capture('explore top opened', {
            'rank': i + 1,
            'window': month ? 'month' : 'week',
            'subject': host.subject ?? 'all',
          });
          host.open(section, ten, ten[i]);
        },
      ),
    );
  }

  /// Astute's picks in the list's place with no numbers, or nothing when
  /// the reader has read them all. In their own words too.
  Widget? _picks(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
    ExploreShelves shelves,
  ) {
    final List<Pill> picked = shelves.picked;
    if (picked.isEmpty) return null;
    final l = context.l10n;
    shelves.lay(section, picked);
    return ShelfFrame(
      key: const ValueKey('top-picks'),
      title: l.topPicksTitle,
      line: l.topPicksLine,
      trailing: CardsSeeAll(
        host: host,
        section: section,
        title: l.topPicksTitle,
        line: l.topPicksLine,
        shown: picked,
        all: () => shelves.pickedAll,
      ),
      child: TopRow(
        pills: picked,
        numbered: false,
        kind: 'picks',
        named: host.subject == null,
        isRead: host.isRead,
        onShown: _shower(host, section),
        onOpen: (i) => host.open(section, picked, picked[i]),
      ),
    );
  }
}

/// Loved since the start, and not read yet.
class LovedBlock extends ExploreBlock with SectionLayout {
  const LovedBlock();

  @override
  String get name => 'loved';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final List<Pill> loved = ExploreShelves.of(host).loved;
    if (loved.isEmpty) return null;
    final l = context.l10n;
    final String? subject = host.subject;
    final String title = _words(
      section,
      host,
      'title',
      subject != null ? l.lovedIn(subject) : l.lovedSinceTheStart,
    );
    final String line = _words(section, host, 'subtitle', l.lovedLine);
    return ShelfFrame(
      title: title,
      line: line,
      trailing: CardsSeeAll(
        host: host,
        section: section,
        title: title,
        line: line,
        shown: loved,
        all: () => ExploreShelves.of(host).lovedAll,
      ),
      child: TileRow(
        size: TileSize.m,
        pills: loved,
        isRead: host.isRead,
        onShown: _shower(host, section),
        onOpen: (shelf, pill) {
          Analytics.capture('explore loved opened', {
            'rank': shelf.indexOf(pill) + 1,
            'subject': subject ?? 'all',
          });
          host.open(section, shelf, pill);
        },
      ),
    );
  }
}

/// A question from every subject, as rows.
class AskingBlock extends ExploreBlock with SectionLayout {
  const AskingBlock();

  @override
  String get name => 'asking';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final List<Pill> asking = ExploreShelves.of(host).askingAll
        .take(section.limit ?? 6)
        .toList();
    if (asking.isEmpty) return null;
    final l = context.l10n;
    final String? subject = host.subject;
    final String title = _words(
      section,
      host,
      'title',
      subject != null ? l.askingIn(subject) : l.askingTitle,
    );
    final String line = _words(section, host, 'subtitle', l.askingLine);
    return ShelfFrame(
      key: const ValueKey('shelf-asking'),
      title: title,
      line: line,
      trailing: CardsSeeAll(
        host: host,
        section: section,
        title: title,
        line: line,
        shown: asking,
        all: () => ExploreShelves.of(host).askingAll,
      ),
      child: RowList(
        pills: asking,
        isRead: host.isRead,
        onOpen: _opener(host, section),
        onShown: _shower(host, section),
      ),
    );
  }
}

/// The reader's own shelf: the subject they pushed up, or the one they have
/// read most of. Before either exists there is no such shelf.
class MineBlock extends ExploreBlock with SectionLayout {
  const MineBlock();

  @override
  String get name => 'mine';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final ExploreShelves shelves = ExploreShelves.of(host);
    final (MineReason, String)? third = shelves.third;
    final List<Pill> mine = shelves.mine;
    if (third == null || mine.isEmpty) return null;
    final l = context.l10n;
    final (MineReason why, String subject) = third;
    final String title = _words(
      section,
      host,
      'title',
      why == MineReason.because
          ? l.becauseSitsAtFull(subject)
          : l.moreOn(subject),
    );
    final String line = _words(
      section,
      host,
      'subtitle',
      why == MineReason.because ? l.olderFromTurnedUp : l.subjectReadMost,
    );
    return ShelfFrame(
      title: title,
      line: line,
      trailing: CardsSeeAll(
        host: host,
        section: section,
        title: title,
        line: line,
        shown: mine,
        all: () => shelves.mineAll,
      ),
      child: TileRow(
        size: TileSize.m,
        pills: mine,
        isRead: host.isRead,
        onOpen: _opener(host, section),
        onShown: _shower(host, section),
      ),
    );
  }
}

/// Where you live: the cards about the reader's place, nearest first.
/// Without a place the shelf is one tile that offers to switch it on, on
/// the whole of Explore only; with a place nobody has written about yet, it
/// is not there.
class WhereYouLiveBlock extends ExploreBlock with SectionLayout {
  const WhereYouLiveBlock();

  @override
  String get name => 'where-you-live';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final l = context.l10n;
    final String title = _words(section, host, 'title', l.whereYouLive);
    final String line = _words(section, host, 'subtitle', l.whereYouLiveLine);
    if (host.app.place == null && host.subject == null) {
      return ShelfFrame(
        key: const ValueKey('shelf-where-you-live'),
        title: title,
        line: line,
        child: _placeSwap(
          WhereYouLiveAsk(
            key: const ValueKey('where-you-live-asking'),
            // The place capture's own sheet, as from Profile: the system's
            // prompt only after a yes on it.
            onSwitchOn: () => askForPlace(context, host.app, from: 'explore'),
          ),
        ),
      );
    }
    final List<Pill> local = ExploreShelves.of(host).local;
    if (local.isEmpty) return null;
    return ShelfFrame(
      key: const ValueKey('shelf-where-you-live'),
      title: title,
      line: line,
      trailing: CardsSeeAll(
        host: host,
        section: section,
        title: title,
        line: line,
        shown: local,
      ),
      child: _placeSwap(
        TileRow(
          key: const ValueKey('where-you-live-cards'),
          size: TileSize.m,
          pills: local,
          isRead: host.isRead,
          onOpen: _opener(host, section),
          onShown: _shower(host, section),
        ),
      ),
    );
  }

  /// The offer giving way to the cards once the place is known: the
  /// shelf's height eases to the row's and the cards fade up into it,
  /// rather than the one swapped for the other in a frame.
  static Widget _placeSwap(Widget child) =>
      SmoothSize(child: SmoothSwitcher(child: child));
}

// ── The mix ─────────────────────────────────────────────────────────────

/// A month of one subject, round every subject one month at a time.
class MonthBlock extends ExploreBlock with SectionLayout {
  const MonthBlock();

  @override
  String get name => 'month';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final ExploreMix mix = ExploreShelves.of(host).mix;
    if (mix.month.length < 3) return null;
    final l = context.l10n;
    final String title = _words(
      section,
      host,
      'title',
      l.monthOf(kTopics[mix.monthSubjectKey]?.name ?? ''),
    );
    final String line = _words(section, host, 'subtitle', l.monthShelfLine);
    return ShelfFrame(
      key: const ValueKey('mix-month'),
      title: title,
      line: line,
      trailing: CardsSeeAll(
        host: host,
        section: section,
        title: title,
        line: line,
        shown: mix.month,
        where: (p) => p.topic == mix.monthSubjectKey,
      ),
      child: MonthShelf(
        pills: mix.month,
        isRead: host.isRead,
        onOpen: _opener(host, section),
        onShown: _shower(host, section),
      ),
    );
  }
}

/// A shelf with one drawing for its kind (132): numbers that surprise, the
/// figure itself set large; pick a side, two halves and the "or" to slide.
class SignatureBlock extends ExploreBlock with SectionLayout {
  const SignatureBlock.numbers() : theme = ShelfTheme.numbers;
  const SignatureBlock.debates() : theme = ShelfTheme.debates;

  /// Which of the two.
  final ShelfTheme theme;

  @override
  String get name => theme == ShelfTheme.numbers ? 'numbers' : 'debates';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final ExploreMix mix = ExploreShelves.of(host).mix;
    final ThemedShelf? t = _themedShelf(
      host,
      section,
      theme,
      theme == ShelfTheme.numbers ? mix.numbers : mix.debates,
    );
    if (t == null) return null;
    final String title = _words(section, host, 'title', themeTitle(context, t));
    final String line = _words(
      section,
      host,
      'subtitle',
      themeLine(context, t),
    );
    return ShelfFrame(
      key: ValueKey('signature-${t.theme.name}'),
      title: title,
      line: line,
      trailing: CardsSeeAll(
        host: host,
        section: section,
        title: title,
        line: line,
        shown: t.pills,
        where: themeFits(theme),
      ),
      child: SignatureRow(
        shelf: t,
        isRead: host.isRead,
        onOpen: _opener(host, section),
        answerOf: (p) => host.app.answerFor(p.id),
        onLean: host.lean,
        onShown: _shower(host, section),
      ),
    );
  }
}

/// A themed shelf of the mix with a form of its own: the sharpest, where it
/// came from, true stories played a beat at a time, something to use before
/// tonight.
class ThemeBlock extends ExploreBlock with SectionLayout {
  const ThemeBlock.sharpest() : theme = ShelfTheme.sharpest;
  const ThemeBlock.origins() : theme = ShelfTheme.origins;
  const ThemeBlock.stories() : theme = ShelfTheme.stories;
  const ThemeBlock.practical() : theme = ShelfTheme.practical;

  /// Which shelf.
  final ShelfTheme theme;

  @override
  String get name => switch (theme) {
    ShelfTheme.sharpest => 'sharpest',
    ShelfTheme.origins => 'origins',
    ShelfTheme.stories => 'stories',
    _ => 'practical',
  };

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final ExploreMix mix = ExploreShelves.of(host).mix;
    final ThemedShelf? t = _themedShelf(host, section, theme, switch (theme) {
      ShelfTheme.sharpest => mix.sharpest,
      ShelfTheme.origins => mix.origins,
      ShelfTheme.stories => mix.stories,
      _ => mix.practical,
    });
    if (t == null) return null;
    final void Function(List<Pill>, Pill) open = _opener(host, section);
    final ValueChanged<Pill> shown = _shower(host, section);
    final String title = _words(section, host, 'title', themeTitle(context, t));
    final String line = _words(
      section,
      host,
      'subtitle',
      themeLine(context, t),
    );
    return ShelfFrame(
      key: ValueKey('theme-${t.key}'),
      title: title,
      line: line,
      trailing: CardsSeeAll(
        host: host,
        section: section,
        title: title,
        line: line,
        shown: t.pills,
        where: themeFits(theme),
      ),
      child: switch (theme) {
        ShelfTheme.sharpest => SharpRow(
          pills: t.pills,
          isRead: host.isRead,
          onOpen: open,
          onShown: shown,
        ),
        ShelfTheme.origins => OriginRow(
          pills: t.pills,
          isRead: host.isRead,
          onOpen: open,
          onShown: shown,
        ),
        ShelfTheme.stories => StoryRow(
          pills: t.pills,
          isRead: host.isRead,
          onPlay: (shelf, pill, from) =>
              host.playStory(section, shelf, pill, from),
          onShown: shown,
        ),
        _ => UseTodayList(
          pills: t.pills,
          isRead: host.isRead,
          onOpen: open,
          onShown: shown,
        ),
      },
    );
  }
}

/// The game of three true claims and a false one, played as a set: under
/// the true-or-false row, or anywhere as its own section.
Widget _spot(ExploreHost host, ExploreSection section, SpotTheFalse spot) =>
    SpotTheFalseBlock(
      spot: spot,
      onOpen: _opener(host, section),
      onCommit: spotCommitter(host, spot),
      onShown: spotShower(host, section),
    );

/// How a pick in the game of spotting the false one is recorded, on its
/// shelf or on its own screen: the pick is the one answer given; the reveal
/// tells all four, so the other three are shown, never answered: read, and
/// closed to an answer for credit afterwards.
void Function(Pill, String) spotCommitter(
  ExploreHost host,
  SpotTheFalse spot,
) => (pill, response) async {
  await host.commit(pill, response);
  for (final Pill other in spot.cards) {
    if (other.id != pill.id) await host.app.markRevealed(other.id);
  }
};

/// How a claim of the game is said to be shown on [section].
ValueChanged<Pill> spotShower(ExploreHost host, ExploreSection section) =>
    (p) => host is ExploreShelfHost
    ? host.seenAs(section, 'spot-false', p)
    : host.seen(section, p);

/// True or false: decided before the card is turned, on the shelf itself,
/// with the game of spotting the false one under the row (`spot`: false
/// leaves it out).
class TrueFalseBlock extends ExploreBlock with SectionLayout {
  const TrueFalseBlock();

  @override
  String get name => 'true-false';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final ExploreMix mix = ExploreShelves.of(host).mix;
    final ThemedShelf? t = _themedShelf(
      host,
      section,
      ShelfTheme.trueOrFalse,
      mix.trueFalse,
    );
    if (t == null) return null;
    final bool withSpot = section.json['spot'] != false;
    final String title = _words(section, host, 'title', themeTitle(context, t));
    final String line = _words(
      section,
      host,
      'subtitle',
      themeLine(context, t),
    );
    return ShelfFrame(
      key: ValueKey('theme-${t.key}'),
      title: title,
      line: line,
      trailing: CardsSeeAll(
        host: host,
        section: section,
        title: title,
        line: line,
        shown: t.pills,
        where: isTrueOrFalse,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TrueFalseRow(
            pills: t.pills,
            isRead: host.isRead,
            onOpen: _opener(host, section),
            answerOf: (p) => host.app.answerFor(p.id)?.response,
            onCommit: host.commit,
            onShown: _shower(host, section),
          ),
          // Three true and one false, under the row: the same kind of card,
          // played as a set.
          if (withSpot)
            if (mix.spot case final SpotTheFalse spot) ...[
              const SizedBox(height: 16),
              _spot(host, section, spot),
            ],
        ],
      ),
    );
  }
}

/// Spot the false one, on its own: four claims, three true.
class SpotFalseBlock extends ExploreBlock with SectionLayout {
  const SpotFalseBlock();

  @override
  String get name => 'spot-false';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final SpotTheFalse? spot = ExploreShelves.of(host).mix.spot;
    if (spot == null) return null;
    return _spot(host, section, spot);
  }
}

/// The cards that came back, to be answered again.
class CameBackBlock extends ExploreBlock with SectionLayout {
  const CameBackBlock();

  @override
  String get name => 'came-back';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final List<CameBackCard> cameBack = ExploreShelves.of(host).cameBack;
    if (cameBack.isEmpty) return null;
    final l = context.l10n;
    return ShelfFrame(
      key: const ValueKey('mix-came-back'),
      title: _words(section, host, 'title', l.cameBack),
      line: _words(section, host, 'subtitle', l.cardsCameBack(cameBack.length)),
      child: CameBackRow(
        cards: cameBack,
        onOpen: (shelf, pill) => host is ExploreShelfHost
            ? host.openDue(section, shelf, pill)
            : host.open(section, shelf, pill),
        onShown: _shower(host, section),
      ),
    );
  }
}

/// One of two questions to ask of a number, each named like any other
/// shelf, with what the reader has done with the move beside it.
class MoveBlock extends ExploreBlock with SectionLayout {
  const MoveBlock.sampling() : principle = Principle.sampling;
  const MoveBlock.compared() : principle = Principle.counterfactual;

  /// The move.
  final Principle principle;

  @override
  String get name =>
      principle == Principle.sampling ? 'move-sampling' : 'move-compared';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final ExploreMix mix = ExploreShelves.of(host).mix;
    final bool sampling = principle == Principle.sampling;
    final List<Pill> cards = sampling ? mix.sampling : mix.compared;
    if (cards.length < 3) return null;
    final l = context.l10n;
    final String title = _words(
      section,
      host,
      'title',
      sampling ? l.moveSampling : l.moveComparedToWhat,
    );
    final String line = _words(
      section,
      host,
      'subtitle',
      sampling ? l.moveSamplingLine : l.moveComparedToWhatLine,
    );
    return ShelfFrame(
      key: ValueKey(sampling ? 'mix-move-sampling' : 'mix-move-compared'),
      title: title,
      line: line,
      trailing: CardsSeeAll(
        host: host,
        section: section,
        title: title,
        line: line,
        shown: cards,
        where: (p) => p.principle == principle,
      ),
      child: MoveRow(
        pills: cards,
        isRead: host.isRead,
        onOpen: _opener(host, section),
        onShown: _shower(host, section),
      ),
    );
  }
}

/// Work it out: one row of every way to play a number, with the points left
/// to bet beside the name.
class WorkBlock extends ExploreBlock with SectionLayout {
  const WorkBlock();

  @override
  String get name => 'work';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final ExploreMix mix = ExploreShelves.of(host).mix;
    if (mix.work.isEmpty) return null;
    final l = context.l10n;
    return ShelfFrame(
      key: const ValueKey('mix-work'),
      title: _words(section, host, 'title', l.themeWorkItOut),
      line: _words(section, host, 'subtitle', l.themeWorkItOutLine),
      trailing: const WorkWallet(),
      child: WorkItOut(
        deal: mix.work,
        isRead: host.isRead,
        onOpen: _opener(host, section),
        answerOf: (p) => host.app.answerFor(p.id)?.response,
        onCommit: host.commit,
        onShown: _shower(host, section),
        onRevealed: (p) => host.app.markRevealed(p.id),
      ),
    );
  }
}

/// Charts that mislead: a chart that lies in its drawing, the question of
/// how, and the same numbers drawn fairly. The section's `look` picks how
/// the cards show it (UnmaskLook): `before-after` when it names none,
/// `in-place`, or `current`, the first version under "Unmask the chart".
class UnmaskBlock extends ExploreBlock with SectionLayout {
  const UnmaskBlock();

  @override
  String get name => 'unmask';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final ExploreMix mix = ExploreShelves.of(host).mix;
    final List<Pill> cards = _themed(
      host,
      section,
      mix.unmask,
      form: canUnmask,
      least: 1,
      most: 6,
    );
    if (cards.isEmpty) return null;
    final l = context.l10n;
    final UnmaskLook look = UnmaskLook.named(section.get<String>('look'));
    final bool first = look == UnmaskLook.current;
    final String title = _words(
      section,
      host,
      'title',
      first ? l.unmaskTitle : l.unmaskMisleadTitle,
    );
    final String line = _words(
      section,
      host,
      'subtitle',
      first ? l.unmaskLine : l.unmaskMisleadLine,
    );
    return ShelfFrame(
      key: const ValueKey('mix-unmask'),
      title: title,
      line: line,
      trailing: CardsSeeAll(
        host: host,
        section: section,
        title: title,
        line: line,
        shown: cards,
        where: canUnmask,
      ),
      child: UnmaskRow(
        look: look,
        pills: cards,
        onOpen: _opener(host, section),
        onShown: _shower(host, section),
      ),
    );
  }
}

/// How sure am I, and why: the cards about how a mind gets to a belief, in
/// a frame of their own.
class HowSureBlock extends ExploreBlock with SectionLayout {
  const HowSureBlock();

  @override
  String get name => 'how-sure';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final ExploreMix mix = ExploreShelves.of(host).mix;
    final List<Pill> cards = _themed(
      host,
      section,
      mix.howSure,
      theme: asksHowSure,
      least: 3,
      most: 6,
    );
    if (cards.length < 3) return null;
    return HowSureShelf(
      key: const ValueKey('mix-how-sure'),
      title: section.title(host.language),
      kicker: section.subtitle(host.language),
      trailing: CardsSeeAll(
        host: host,
        section: section,
        title: section.title(host.language) ?? context.l10n.howSure,
        shown: cards,
        where: asksHowSure,
      ),
      pills: cards,
      isRead: host.isRead,
      onOpen: _opener(host, section),
      onShown: _shower(host, section),
    );
  }
}

/// What if it's true: ideas that keep working after the card is closed.
class WhatIfBlock extends ExploreBlock with SectionLayout {
  const WhatIfBlock();

  @override
  String get name => 'what-if';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final ExploreMix mix = ExploreShelves.of(host).mix;
    final List<Pill> cards = _themed(
      host,
      section,
      mix.whatIf,
      theme: keepsWorking,
      form: (p) => p.ask.isNotEmpty && p.challenge is! TakeASide,
      least: 3,
      most: 6,
    );
    if (cards.length < 3) return null;
    final l = context.l10n;
    final String title = _words(section, host, 'title', l.whatIfTrue);
    final String line = _words(section, host, 'subtitle', l.whatIfTrueLine);
    return ShelfFrame(
      key: const ValueKey('mix-what-if'),
      title: title,
      line: line,
      trailing: CardsSeeAll(
        host: host,
        section: section,
        title: title,
        line: line,
        shown: cards,
        where: (p) =>
            keepsWorking(p) && p.ask.isNotEmpty && p.challenge is! TakeASide,
      ),
      child: WhatIfRow(
        pills: cards,
        isRead: host.isRead,
        onOpen: _opener(host, section),
        onShown: _shower(host, section),
      ),
    );
  }
}

/// A few cards that only make the point together, easiest first.
class SeriesBlock extends ExploreBlock with SectionLayout {
  const SeriesBlock();

  @override
  String get name => 'series';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final ExploreMix mix = ExploreShelves.of(host).mix;
    if (mix.series.isEmpty) return null;
    final l = context.l10n;
    return ShelfFrame(
      key: const ValueKey('mix-series'),
      title: _words(section, host, 'title', l.fewCards),
      line: _words(section, host, 'subtitle', l.fewCardsLine),
      child: SeriesRow(
        series: mix.series,
        onOpen: _opener(host, section),
        onShown: _shower(host, section),
      ),
    );
  }
}

/// Sixty seconds: eight claims against the clock. A round that beats the
/// reader's record keeps it (`AppState.sixtyBest`), for the quick games to
/// show.
class SixtyBlock extends ExploreBlock with SectionLayout {
  const SixtyBlock();

  @override
  String get name => 'sixty';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final ExploreMix mix = ExploreShelves.of(host).mix;
    final List<Pill> round = _themed(
      host,
      section,
      mix.sixty,
      form: isTrueOrFalse,
      least: 8,
      most: 8,
    ).take(8).toList();
    if (round.length != 8) return null;
    final l = context.l10n;
    return ShelfFrame(
      key: const ValueKey('mix-sixty'),
      title: _words(section, host, 'title', l.sixtyTitle),
      line: _words(section, host, 'subtitle', l.sixtyLine),
      child: SixtySeconds(
        pills: round,
        onOpen: _opener(host, section),
        onShown: _shower(host, section),
        onFinished: host.app.noteSixtyRound,
        onCommit: host.commit,
        onRevealed: (pill) => revealIn(host, section, pill),
      ),
    );
  }
}

/// Your mood, your minutes: cards for the tone and the time there is, in a
/// frame of its own.
class MoodBlock extends ExploreBlock with SectionLayout {
  const MoodBlock();

  @override
  String get name => 'mood';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final ExploreShelves shelves = ExploreShelves.of(host);
    final ExploreMix mix = shelves.mix;
    if (mix.moodPool.isEmpty) return null;
    final int day = shelves.mixDay;
    return MoodMinutes(
      key: const ValueKey('mix-mood'),
      cardsFor: (tone, minutes) => shelves.moodMemo.putIfAbsent(
        '${tone.name}-$minutes',
        () => forTheTime(mix.moodPool, tone: tone, minutes: minutes, day: day),
      ),
      isRead: host.isRead,
      onOpen: _opener(host, section),
      onShown: _shower(host, section),
    );
  }
}

/// Did you know: facts met one at a time and judged new or known, in a
/// frame of their own. Judging one reads it.
class DidYouKnowBlock extends ExploreBlock with SectionLayout {
  const DidYouKnowBlock();

  @override
  String get name => 'did-you-know';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final ExploreMix mix = ExploreShelves.of(host).mix;
    final List<Pill> cards = _themed(
      host,
      section,
      mix.didYouKnow,
      form: isPlainRead,
    );
    if (cards.length < 4) return null;
    return DidYouKnow(
      key: const ValueKey('mix-did-you-know'),
      title: section.title(host.language),
      line: section.subtitle(host.language),
      pills: cards,
      onOpen: _opener(host, section),
      onRead: (p) => host.app.markReadElsewhere(p.id),
      onShown: _shower(host, section),
    );
  }
}

/// Not sure where to start: one card from anywhere, at a tap.
class SurpriseBlock extends ExploreBlock with SectionLayout {
  const SurpriseBlock();

  @override
  String get name => 'surprise';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final ExploreMix mix = ExploreShelves.of(host).mix;
    // A source narrows "one card from anywhere" to its own anywhere.
    final List<Pill> pool = _themed(
      host,
      section,
      mix.surprise,
      least: 1,
      most: 120,
    );
    if (pool.isEmpty) return null;
    final l = context.l10n;
    return ShelfFrame(
      key: const ValueKey('mix-surprise'),
      title: _words(section, host, 'title', l.notSureTitle),
      line: _words(section, host, 'subtitle', l.notSureLine),
      child: SurpriseMe(pool: pool, onOpen: _opener(host, section)),
    );
  }
}

/// A themed shelf's name, in the reader's language.
String themeTitle(BuildContext context, ThemedShelf t) {
  final l = context.l10n;
  return switch (t.theme) {
    ShelfTheme.myths => l.themeMyths,
    ShelfTheme.paradoxes => l.themeParadoxes,
    ShelfTheme.numbers => l.themeNumbers,
    ShelfTheme.practical => l.themePractical,
    ShelfTheme.origins => l.themeOrigins,
    ShelfTheme.stories => l.themeStories,
    ShelfTheme.debates => l.themeDebates,
    ShelfTheme.workItOut => l.themeWorkItOut,
    ShelfTheme.seen => l.themeSeen,
    ShelfTheme.sharpest => l.themeSharpest,
    ShelfTheme.puzzles => l.themePuzzles,
    ShelfTheme.howItWorks => l.themeHowItWorks,
    ShelfTheme.moving => l.themeMoving,
    ShelfTheme.curious => l.themeCurious,
    ShelfTheme.ideas => l.themeIdeas,
    ShelfTheme.reasoning => l.themeReasoning,
    ShelfTheme.trueOrFalse => l.themeTrueOrFalse,
    ShelfTheme.past => [l.themePast0, l.themePast1, l.themePast2][t.variant],
    ShelfTheme.place => [
      l.themePlace0,
      l.themePlace1,
      l.themePlace2,
    ][t.variant],
  };
}

/// The line under a themed shelf's name.
String themeLine(BuildContext context, ThemedShelf t) {
  final l = context.l10n;
  return switch (t.theme) {
    ShelfTheme.myths => l.themeMythsLine,
    ShelfTheme.paradoxes => l.themeParadoxesLine,
    ShelfTheme.numbers => l.themeNumbersLine,
    ShelfTheme.practical => l.themePracticalLine,
    ShelfTheme.origins => l.themeOriginsLine,
    ShelfTheme.stories => l.themeStoriesLine,
    ShelfTheme.debates => l.themeDebatesLine,
    ShelfTheme.workItOut => l.themeWorkItOutLine,
    ShelfTheme.seen => l.themeSeenLine,
    ShelfTheme.sharpest => l.themeSharpestLine,
    ShelfTheme.puzzles => l.themePuzzlesLine,
    ShelfTheme.howItWorks => l.themeHowItWorksLine,
    ShelfTheme.moving => l.themeMovingLine,
    ShelfTheme.curious => l.themeCuriousLine,
    ShelfTheme.ideas => l.themeIdeasLine,
    ShelfTheme.reasoning => l.themeReasoningLine,
    ShelfTheme.trueOrFalse => l.themeTrueOrFalseLine,
    ShelfTheme.past => l.themePastLine,
    ShelfTheme.place => l.themePlaceLine,
  };
}
