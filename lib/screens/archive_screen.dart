import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../l10n/l10n.dart';

import '../data/pill_bank.dart';
import '../data/pills_repository.dart';
import '../data/topics.dart';
import '../models/pill.dart';
import '../remote/knobs.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/motion.dart';
import '../widgets/premium.dart';
import '../widgets/top_edge.dart' show SoftTop;
import '../widgets/ui.dart';
import 'pill_detail_screen.dart';
import '../analytics.dart';
import '../widgets/card_edge.dart';
import '../widgets/hard_ring.dart';
import '../widgets/subject_icon.dart';
import '../widgets/web/card_thumb.dart';
import '../l10n/dates.dart';
import '../widgets/balanced_text.dart' show countsHeld;

/// How many days back the free plan's archive goes (`free.archiveDays`). A
/// week: long enough to find the card from Tuesday, short enough that the
/// day before it is visibly behind a lock. Astute+ keeps every day.
///
/// Three sentences say it is a week (`paywallReadLine`, `lastSevenDays`,
/// `archiveBeforeThisWeek`): they are changed with it, on the server.
const RemoteNumber kFreeArchiveDays = RemoteNumber(
  'free.archiveDays',
  fallback: 7,
  min: 1,
  max: 60,
);

/// How many days [day] is before [today], counted on the calendar rather
/// than the clock. Two midnights a week apart across a change of the
/// clocks are six days and twenty-three hours apart, which `inDays` calls
/// six: the free week held eight days, and yesterday read as today.
int _daysBefore(DateTime today, DateTime day) => DateTime.utc(
  today.year,
  today.month,
  today.day,
).difference(DateTime.utc(day.year, day.month, day.day)).inDays;

/// Opens the reader's archive over what is there.
Future<void> openArchive(BuildContext context, AppState app) =>
    Navigator.of(context).push(
      AstuteRoute<void>(
        builder: (page) =>
            ArchiveScreen(app: app, onBack: () => Navigator.of(page).pop()),
      ),
    );

/// Everything the reader has seen — artboard 70e, with the search that was
/// already here kept over it.
///
/// Only what they have seen. It used to search the whole bank, so a reader
/// looking for the card from Tuesday got thousands they had never been
/// dealt, and a subject's chip opened every card of it: an archive of the
/// app, not of the reader. Now it is theirs — the days they read, and in
/// the search and the chips, the cards they read.
///
/// Left alone it is the days: every one the reader has finished, most
/// recent first, five cards each, and today at the top already open. Ask
/// it something — type, or pick a subject — and it becomes the list of
/// what matched. A search field over an empty screen is a question with
/// no reason to be asked; the days give it one.
///
/// On the free plan the days stop a week back, and the row after them
/// names what is behind the lock rather than pretending the archive ends
/// there.
class ArchiveScreen extends StatefulWidget implements NamedScreen {
  final AppState app;
  final VoidCallback onBack;

  const ArchiveScreen({super.key, required this.app, required this.onBack});

  @override
  String get screenName => 'archive';

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends State<ArchiveScreen> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  String _query = '';
  String? _topicFilter;

  /// The field is behind the lens, as it is on the canvas. A field sitting
  /// open over a screen that already has something on it is a prompt to
  /// type where nothing needs typing.
  bool _searching = false;

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Every card the reader has seen: read on a day, opened in Explore, or
  /// shown on the days the archive lists.
  late final Set<String> _seen = {
    ...widget.app.seenIds,
    for (final day in _days)
      for (final pill in _deckOf(day)) pill.id,
  };

  /// The subjects of the cards seen, by name.
  late final Set<String> _seenTopics = {
    for (final pill in PillBank.cards)
      if (_seen.contains(pill.id)) pill.topic,
  };

  List<Pill> get _results {
    var found = searchPills(
      _query,
      home: widget.app.place,
    ).where((p) => _seen.contains(p.id)).toList();
    if (_topicFilter != null) {
      final name = kTopics[_topicFilter]!.name;
      found = found.where((p) => p.topic == name).toList();
    }
    return found;
  }

  /// Which day is open, as a date key. Today, until something else is
  /// asked for.
  String? _openDay;

  /// The days there are to show: today, then every day finished before it.
  ///
  /// Only days the reader was actually here for. A run of empty rows going
  /// back to the launch date would be a longer list saying less. On the
  /// free plan the list stops [kFreeArchiveDays] back; [_hidden] counts
  /// what it stopped short of.
  List<DateTime> get _days {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final seen = <String>{dateKey(today)};
    final out = <DateTime>[today];
    // Newest first by the dates themselves, which sort as strings, and not
    // by where they sit in the list: after a sign-in it is this phone's
    // days with the other phone's added at the end.
    final keys = widget.app.completedDates.toList()..sort();
    for (final key in keys.reversed) {
      if (!seen.add(key)) continue;
      final parts = key.split('-').map(int.tryParse).toList();
      if (parts.length != 3 || parts.contains(null)) continue;
      final day = DateTime(parts[0]!, parts[1]!, parts[2]!);
      if (!widget.app.isPlus &&
          _daysBefore(today, day) >= kFreeArchiveDays.value) {
        continue;
      }
      out.add(day);
    }
    return out;
  }

  /// How many finished days the free plan is not showing.
  int get _hidden {
    if (widget.app.isPlus) return 0;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    var hidden = 0;
    for (final key in widget.app.completedDates.toSet()) {
      final parts = key.split('-').map(int.tryParse).toList();
      if (parts.length != 3 || parts.contains(null)) continue;
      final day = DateTime(parts[0]!, parts[1]!, parts[2]!);
      if (_daysBefore(today, day) >= kFreeArchiveDays.value) hidden++;
    }
    return hidden;
  }

  /// What that day held: today's real deck, or what the phone wrote down
  /// the day it was dealt, or the calendar's word for it.
  List<Pill> _deckOf(DateTime day) => widget.app.deckOn(day);

  @override
  Widget build(BuildContext context) {
    final results = _results;
    final bool asking = _query.trim().isNotEmpty || _topicFilter != null;

    return ScreenView(
      name: 'archive',
      child: Scaffold(
        backgroundColor: context.p.surface,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Pad(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Head(
                      searching: _searching,
                      controller: _controller,
                      focus: _focus,
                      onBack: widget.onBack,
                      onOpenSearch: () {
                        setState(() => _searching = true);
                        _focus.requestFocus();
                      },
                      onCloseSearch: () {
                        _controller.clear();
                        setState(() {
                          _searching = false;
                          _query = '';
                        });
                      },
                      onChanged: (v) => setState(() => _query = v),
                    ),
                    const Gap(5),
                    Text(
                      asking
                          ? context.l10n.results(results.length)
                          : context.l10n.cardsTapADay(_seen.length),
                      style: AppText.body(
                        size: 12.5,
                        height: 1.35,
                        color: context.p.ink.withValues(alpha: 0.42),
                      ),
                    ),
                    const Gap(14),
                    // Only the subjects of cards the reader has seen: a
                    // chip that opens nothing is a chip to be let down by.
                    TopicFilterRow(
                      topics: [
                        for (final key in kTopicOrder)
                          if (_seenTopics.contains(kTopics[key]!.name)) key,
                      ],
                      picked: _topicFilter,
                      onPick: (key) {
                        Analytics.capture('archive filtered', {
                          'subject': key ?? 'all',
                        });
                        setState(() => _topicFilter = key);
                      },
                      keyPrefix: 'archive-filter',
                    ),
                    const Gap(14),
                  ],
                ),
              ),
              Expanded(
                child: asking
                    ? (results.isEmpty
                          ? _NoResults(query: _query)
                          : SoftTop(
                              child: ListView.builder(
                                keyboardDismissBehavior:
                                    ScrollViewKeyboardDismissBehavior.onDrag,
                                padding: margins(
                                  context,
                                  const EdgeInsets.fromLTRB(22, 6, 22, 24),
                                ),
                                itemCount: results.length,
                                itemBuilder: (context, i) => RiseIn.staggered(
                                  i,
                                  step: const Duration(milliseconds: 34),
                                  child: _ResultRow(
                                    pill: results[i],
                                    saved: widget.app.isSaved(results[i].id),
                                    onTap: () => Navigator.of(context).push(
                                      AstuteRoute(
                                        builder: (_) => PillDetailScreen(
                                          pill: results[i],
                                          app: widget.app,
                                          among: results,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ))
                    : SoftTop(
                        child: ListView(
                          padding: margins(
                            context,
                            const EdgeInsets.fromLTRB(20, 10, 20, 28),
                          ),
                          children: [
                            for (final day in _days)
                              Pad(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: _Day(
                                  day: day,
                                  cards: _deckOf(day),
                                  open:
                                      (_openDay ?? dateKey(_days.first)) ==
                                      dateKey(day),
                                  onToggle: () => setState(() {
                                    _openDay =
                                        (_openDay ?? dateKey(_days.first)) ==
                                            dateKey(day)
                                        ? ''
                                        : dateKey(day);
                                  }),
                                  onOpen: (pill) => Navigator.of(context).push(
                                    AstuteRoute(
                                      builder: (_) => PillDetailScreen(
                                        pill: pill,
                                        app: widget.app,
                                        among: _deckOf(day),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            // The days the free plan is not showing, named,
                            // with the lock on them. The archive does not end
                            // a week back; the plan does.
                            if (_hidden > 0)
                              _LockedDays(
                                count: _hidden,
                                onTap: () => requirePlus(
                                  context,
                                  widget.app,
                                  () => setState(() {}),
                                  source: 'archive',
                                ),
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

/// The way back, the name of the screen, and the lens — artboard 70e, plus
/// the arrow it had no need for. The archive is reached from the profile,
/// so it needs a way back; beside the title is where a way back goes, and
/// it costs the title nothing.
class _Head extends StatelessWidget {
  const _Head({
    required this.searching,
    required this.controller,
    required this.focus,
    required this.onBack,
    required this.onOpenSearch,
    required this.onCloseSearch,
    required this.onChanged,
  });

  final bool searching;
  final TextEditingController controller;
  final FocusNode focus;
  final VoidCallback onBack;
  final VoidCallback onOpenSearch;
  final VoidCallback onCloseSearch;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        BackCircle(onPressed: onBack),
        const Gap.across(12),
        if (searching) ...[
          Expanded(
            child: Container(
              height: 38,
              padding: margins(
                context,
                const EdgeInsets.symmetric(horizontal: 13),
              ),
              decoration: BoxDecoration(
                color: context.p.ink.withValues(alpha: 0.07),
                borderRadius: rounded(13),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    size: 16,
                    color: context.p.ink.withValues(alpha: 0.6),
                  ),
                  const Gap.across(9),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      focusNode: focus,
                      onChanged: onChanged,
                      textInputAction: TextInputAction.search,
                      style: AppText.body(size: 14.5, color: context.p.ink),
                      cursorColor: context.p.ink,
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: context.l10n.searchNCards(
                          PillBank.cards.length,
                        ),
                        hintStyle: AppText.body(
                          size: 14.5,
                          color: context.p.inkFaint,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onCloseSearch,
            child: Pad(
              padding: const EdgeInsets.only(left: 12),
              child: Text(
                context.l10n.cancel,
                style: AppText.body(
                  size: 14,
                  weight: FontWeight.w500,
                  color: context.p.inkMuted,
                ),
              ),
            ),
          ),
        ] else ...[
          Expanded(
            child: Text(
              context.l10n.theArchive,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.display(
                size: 27,
                weight: FontWeight.w600,
                height: 1,
                spacing: -0.8,
                color: context.p.ink,
              ),
            ),
          ),
          Semantics(
            key: const ValueKey('archive-search'),
            button: true,
            label: context.l10n.archiveSearchEvery,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onOpenSearch,
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: context.p.ink.withValues(alpha: 0.07),
                  borderRadius: rounded(13),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.search_rounded,
                  size: 16,
                  color: context.p.ink.withValues(alpha: 0.6),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// One day in the archive: its name, the five colours it held, and — when
/// it is the open one — the cards themselves.
class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.cards,
    required this.open,
    required this.onToggle,
    required this.onOpen,
  });

  final DateTime day;
  final List<Pill> cards;
  final bool open;
  final VoidCallback onToggle;
  final ValueChanged<Pill> onOpen;

  /// Today, yesterday, or the day's short name in the reader's language:
  /// "Sat 15 Nov", "sab 15 nov".
  String _label(BuildContext context) {
    final now = DateTime.now();
    final gap = _daysBefore(now, day);
    if (gap == 0) return context.l10n.tabToday;
    if (gap == 1) return context.l10n.yesterday;
    return formatDay(
      DateFormat('EEE d MMM', Localizations.localeOf(context).toString()),
      day,
    ).replaceAll('.', '');
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: open
            ? context.p.ink.withValues(alpha: 0.06)
            : Colors.transparent,
        borderRadius: rounded(18),
      ),
      child: Column(
        children: [
          Semantics(
            button: true,
            expanded: open,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onToggle,
              child: Pad(
                padding: const EdgeInsets.fromLTRB(15, 14, 15, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _label(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          size: 14.5,
                          weight: FontWeight.w600,
                          height: 1,
                          spacing: -0.2,
                          color: context.p.ink,
                        ),
                      ),
                    ),
                    // The day's subjects, which is what a day is at a
                    // glance: five marks on their colours, in the order the
                    // cards came.
                    for (final pill in cards.take(5))
                      Pad(
                        padding: const EdgeInsets.only(left: 3),
                        child: SubjectBadge(
                          subject: pill.topic,
                          color: pill.color,
                          ink: pill.ink,
                          size: 18,
                        ),
                      ),
                    SizedBox(
                      width: 44,
                      child: Text(
                        context.l10n.nCards(cards.length),
                        textAlign: TextAlign.right,
                        style: AppText.body(
                          size: 11,
                          weight: FontWeight.w500,
                          height: 1,
                          color: context.p.ink.withValues(alpha: 0.3),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (open)
            Pad(
              padding: const EdgeInsets.fromLTRB(15, 0, 15, 14),
              child: Column(
                children: [
                  for (final pill in cards)
                    Pad(
                      padding: EdgeInsets.only(
                        bottom: pill == cards.last ? 0 : 7,
                      ),
                      child: RiseIn(
                        duration: const Duration(milliseconds: 300),
                        distance: 8,
                        child: _DayCard(pill: pill, onTap: () => onOpen(pill)),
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

/// A card inside an open day: the card in small with its drawing, its
/// question, and its subject.
class _DayCard extends StatelessWidget {
  const _DayCard({required this.pill, required this.onTap});

  final Pill pill;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: margins(context, const EdgeInsets.all(8)),
        decoration: BoxDecoration(
          color: context.p.panel(0.05),
          borderRadius: rounded(14),
        ),
        child: Row(
          children: [
            // As tall as the question's two lines and its subject: a day
            // opened is no longer than it was when its cards were bars.
            _Small(pill: pill, height: 54),
            const Gap.across(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Three lines, so a long question is read whole rather
                  // than cut short with an ellipsis.
                  Text(
                    countsHeld(pill.question),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(
                      size: 13,
                      weight: FontWeight.w600,
                      height: 1.28,
                      color: context.p.ink.withValues(alpha: 0.92),
                    ),
                  ),
                  const Gap(5),
                  Text(
                    context.l10n.subjectOf(pill.topic),
                    style: AppText.body(
                      size: 10.5,
                      weight: FontWeight.w500,
                      height: 1,
                      color: context.p.ink.withValues(alpha: 0.4),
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

/// A card in small: the picture of its back, with its drawing, or where
/// there is none its colour and its mark.
class _Small extends StatelessWidget {
  const _Small({required this.pill, required this.height});

  final Pill pill;
  final double height;

  @override
  Widget build(BuildContext context) {
    // A hard card, its picture the one taken ringed or its colour and mark,
    // is in its ring: on the ring's ground, the mark in the ring's colour.
    final Palette p = context.p;
    final Color? ring = HardRing.ringOf(pill, p);
    final Widget plain = ColoredBox(
      color: ring == null ? pill.color : HardRing.groundOf(p),
      child: Center(
        child: SubjectIcon(
          subject: pill.topic,
          size: height * 0.26,
          ink: ring ?? pill.ink,
        ),
      ),
    );
    final bool pictured = CardThumb.has(pill, CardSide.back);
    return ExcludeSemantics(
      child: Container(
        width: height * WebThumbs.aspect,
        height: height,
        decoration: cardFace(
          context,
          CardThumb.groundFor(pill, p),
          radius: 7,
          ring: ring,
          ringWidth: 1,
        ),
        child: ClipRRect(
          borderRadius: rounded(7),
          child: pictured
              ? CardThumb(pill: pill, side: CardSide.back, fallback: plain)
              : plain,
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  final Pill pill;
  final VoidCallback onTap;
  final bool saved;
  const _ResultRow({
    required this.pill,
    required this.onTap,
    required this.saved,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: margins(context, const EdgeInsets.symmetric(vertical: 16)),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: context.p.line)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Small(pill: pill, height: 58),
            const Gap.across(13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    countsHeld(pill.question),
                    style: AppText.body(
                      size: 15,
                      weight: FontWeight.w500,
                      height: 1.32,
                      color: context.p.ink,
                    ),
                  ),
                  const Gap(6),
                  Text(
                    // As the card's back says it: a video by its channel,
                    // not a title that runs to a sentence.
                    '${context.l10n.subjectOf(pill.topic)} · ${pill.sourceShort}',
                    style: AppText.body(size: 11.5, color: context.p.inkFaint),
                  ),
                ],
              ),
            ),
            if (saved)
              Pad(
                padding: const EdgeInsets.only(left: 10, top: 3),
                child: Icon(
                  Icons.favorite_rounded,
                  size: 14,
                  color: pill.color,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  final String query;
  const _NoResults({required this.query});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Pad(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Text(
          query.isEmpty
              ? context.l10n.noPillsMatchFilter
              : context.l10n.nothingForTryTopic(query),
          textAlign: TextAlign.center,
          style: AppText.body(size: 14, height: 1.5, color: context.p.inkMuted),
        ),
      ),
    );
  }
}

/// The row after the free plan's week: what is behind the lock, and the
/// lock. Tapping it is the paywall; coming back with the trial, the days
/// are simply there.
class _LockedDays extends StatelessWidget {
  const _LockedDays({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      key: const ValueKey('archive-locked'),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: margins(context, const EdgeInsets.fromLTRB(15, 14, 15, 14)),
          // Filled like the day above it rather than outlined.
          decoration: BoxDecoration(
            color: context.p.surfaceRaised,
            borderRadius: rounded(18),
          ),
          child: Row(
            children: [
              Icon(Icons.lock_rounded, size: 15, color: context.p.inkFaint),
              const Gap.across(10),
              Expanded(
                child: Text(
                  context.l10n.archiveBeforeThisWeek,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(
                    size: 14.5,
                    weight: FontWeight.w600,
                    height: 1.2,
                    spacing: -0.2,
                    color: context.p.ink,
                  ),
                ),
              ),
              Text(
                context.l10n.streakDays(count),
                style: AppText.body(
                  size: 11,
                  weight: FontWeight.w500,
                  height: 1,
                  color: context.p.ink.withValues(alpha: 0.3),
                ),
              ),
              const PlusLock(locked: true),
            ],
          ),
        ),
      ),
    );
  }
}
