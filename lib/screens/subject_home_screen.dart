/// A subject's own home, from Your journey (prototype D3): how far into it
/// the reader is, their level in it and what the next level asks, the card
/// to read next a step above where they are, and every theme inside it with
/// how much of it is read.
///
/// The level is the one Explore shows (SubjectLevel, 1 to 10, from the
/// cards read and the answers right), so the two never disagree.
library;

import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../analytics.dart';
import '../courses/course_progress.dart';
import '../courses/courses.dart';
import '../courses/courses_screen.dart' show openCourse;
import '../courses/course_box.dart' show CourseMini;
import '../courses/lesson_stops.dart' show CourseObject;
import '../data/books.dart';
import '../data/genre_names.dart';
import '../data/genres.dart';
import '../data/pill_bank.dart';
import '../data/pills_repository.dart' show dateKey;
import '../data/topics.dart';
import '../explore/blocks/core/paths_block.dart';
import '../explore/blocks/core/subject_levels_block.dart' show SubjectLevel;
import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../models/place.dart';
import '../retention/levels_live.dart' show tierName, tierOf, titleShare;
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/premium.dart' show requirePlus;
import '../widgets/quick_return.dart';
import '../widgets/subject_icon.dart';
import '../widgets/ui.dart';
import 'card_path_screen.dart';
import 'deck_viewer_screen.dart';

/// What the subject's home shows, counted.
class SubjectHome {
  const SubjectHome({
    required this.key,
    required this.total,
    required this.level,
    required this.answered,
    required this.next,
    required this.themes,
  });

  final String key;

  /// The cards of the subject a reader can be dealt.
  final int total;

  /// Read, right, and the level they come to.
  final SubjectLevel level;

  /// The cards of it the reader has answered, right or wrong.
  final int answered;

  /// The card to read next: unread, one step above where the reader is.
  final Pill? next;

  /// Every theme of the subject with cards: the theme, its cards, how many
  /// of them are read.
  final List<({Genre genre, List<Pill> cards, int read})> themes;

  /// Points a new card answered right brings: one for reading it, two for
  /// the answer (SubjectLevel.points).
  static const int pointsPerRight = 3;

  /// Right answers, on new cards, from the next title; 0 at the top.
  int get rightToNext {
    final int n = level.level;
    if (tierOf(n) >= 4) return 0;
    final int need = SubjectLevel.pointsFor(tierOf(n) * 2 + 3) - level.points;
    return (need / pointsPerRight).ceil().clamp(1, 9999);
  }
}

/// Counts [key]'s home for the reader of [app].
SubjectHome subjectHomeOf(AppState app, String key) {
  final TopicStyle style = kTopics[key]!;
  final Place? home = app.place;
  final List<Pill> cards = [
    for (final Pill p in PillBank.live)
      if (p.topic == style.name &&
          p.book == null &&
          (p.place == null || placeFit(p.place!, home) != PlaceFit.none))
        p,
  ];
  int read = 0;
  int right = 0;
  int answered = 0;
  for (final Pill p in cards) {
    if (app.seenIds.contains(p.id)) read++;
    final String? said = app.answers[p.id]?.response;
    if (said == null) continue;
    answered++;
    if (p.isGraded && p.challenge.accepts(said)) right++;
  }
  // A step above where the reader is: medium for one starting out, hard
  // for one getting there or strong; a card that asks, the day's pick.
  final int dealt = app.dealtLevels[key] ?? 1;
  final Difficulty step = dealt <= 0 ? Difficulty.medium : Difficulty.hard;
  final List<Pill> fresh = [
    for (final Pill p in cards)
      if (!app.seenIds.contains(p.id) && p.asksSomething) p,
  ]..sort((a, b) => a.id.compareTo(b.id));
  fresh.shuffle(math.Random(dateKey(app.today).hashCode ^ key.hashCode));
  final Pill? next =
      fresh.where((p) => p.difficulty == step).firstOrNull ?? fresh.firstOrNull;
  final Map<String, List<Pill>> byGenre = {};
  for (final Pill p in cards) {
    if (p.genre.isEmpty) continue;
    byGenre.putIfAbsent(p.genre, () => []).add(p);
  }
  final List<({Genre genre, List<Pill> cards, int read})> themes = [
    for (final Genre g in kGenres[key] ?? const <Genre>[])
      if (byGenre[g.id] case final List<Pill> of when of.isNotEmpty)
        (
          genre: g,
          cards: of,
          read: of.where((p) => app.seenIds.contains(p.id)).length,
        ),
  ];
  return SubjectHome(
    key: key,
    total: cards.length,
    level: SubjectLevel(key: key, read: read, right: right),
    answered: answered,
    next: next,
    themes: themes,
  );
}

class SubjectHomeScreen extends StatelessWidget {
  const SubjectHomeScreen({
    super.key,
    required this.app,
    required this.topicKey,
  });

  final AppState app;
  final String topicKey;

  static Future<void> open(
    BuildContext context,
    AppState app,
    String key, {
    required String from,
  }) {
    Analytics.capture('subject home opened', {
      'subject': key,
      'from': from,
      'is_plus': app.isPlus,
    });
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SubjectHomeScreen(app: app, topicKey: key),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScreenView(
      name: 'subject home',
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

  void _openCards(
    BuildContext context,
    List<Pill> deck,
    int at,
    String title,
    String source,
  ) {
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

  Widget _page(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final TopicStyle style = kTopics[topicKey]!;
    final SubjectHome home = subjectHomeOf(app, topicKey);
    final SubjectJourney journey = subjectJourneyOf(app, topicKey);
    final String name = l.subjectOf(style.name);
    final bool locked = !app.isPlus;
    // The way back and the line beside it are part of the page, as
    // Instagram's are: they go up and away with it, and come straight back
    // the moment the reader goes back up ([QuickReturn]).
    final double top = MediaQuery.paddingOf(context).top;

    Widget title(String text, {String? line}) => Padding(
      padding: const EdgeInsets.only(top: 30, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: AppText.display(
              size: 22,
              weight: FontWeight.w600,
              spacing: -0.5,
              color: p.ink,
            ),
          ),
          if (line != null) ...[
            const SizedBox(height: 2),
            Text(line, style: AppText.body(size: 13.5, color: p.inkMuted)),
          ],
        ],
      ),
    );

    final List<Widget> rest = [
      const SizedBox(height: 12),
      _Stats(journey: journey, home: home, style: style),
      if (journey.due.isNotEmpty) ...[
        const SizedBox(height: 12),
        _ReviewDue(
          count: journey.due.length,
          style: style,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => DeckViewerScreen(
                app: app,
                deck: journey.due,
                title: name,
                initialIndex: 0,
                answering: true,
                source: 'subject review',
              ),
            ),
          ),
        ),
      ],
      title(l.sjWeeks, line: l.sjWeeksLine),
      _Weeks(weeks: journey.weeks, style: style, empty: l.sjWeeksEmpty(name)),
      if (home.next case final Pill next) ...[
        title(l.subjectNext, line: l.subjectNextLine),
        _NextCard(
          pill: next,
          style: style,
          onTap: () {
            Analytics.capture('subject next opened', {'subject': topicKey});
            _openCards(context, [next], 0, name, 'subject next');
          },
        ),
      ],
      if (journey.courses.isNotEmpty) ...[
        title(l.sjCourses),
        for (final c in journey.courses.take(3))
          _Row(
            key: ValueKey('subject-course-${c.course.id}'),
            cover: CourseMini(
              color: c.course.color,
              seed: c.course.id,
              object: CourseObject(course: c.course),
            ),
            title: c.course.title,
            line: l.sjLessons(c.done, c.course.lessons.length),
            share: c.course.lessons.isEmpty
                ? 0
                : c.done / c.course.lessons.length,
            action: c.done >= c.course.lessons.length && c.done > 0
                ? l.sjFinished
                : c.done > 0
                ? l.sjContinue
                : l.sjStart,
            style: style,
            onTap: () => openCourse(context, c.course),
          ),
      ],
      if (journey.books.isNotEmpty) ...[
        title(l.sjBooks),
        for (final b in journey.books.take(4))
          _Row(
            key: ValueKey('subject-book-${b.book.id}'),
            title: b.book.book.title,
            line: b.book.book.author,
            share: b.read / b.book.cards.length,
            action: b.read >= b.book.cards.length
                ? l.sjFinished
                : l.nOfM(b.read, b.book.cards.length),
            style: style,
            onTap: () {
              final List<Pill> deck = b.book.cards;
              final int at = deck.indexWhere(
                (c) => !app.seenIds.contains(c.id),
              );
              _openCards(
                context,
                deck,
                at < 0 ? 0 : at,
                b.book.book.title,
                'subject book',
              );
            },
          ),
      ],
      if (home.themes.isNotEmpty) ...[
        title(l.subjectInside(name)),
        for (final t in home.themes)
          _Theme(
            key: ValueKey('subject-theme-${t.genre.id}'),
            label: context.l10n.themeOf(t.genre),
            read: t.read,
            total: t.cards.length,
            style: style,
            onTap: () {
              final List<CardPath> parts = partsOf(
                t.genre,
                topicKey,
                PillBank.live,
              );
              if (parts.isNotEmpty) {
                CardPathScreen.open(
                  context,
                  app,
                  currentPart(parts, app.seenIds),
                  from: 'subject',
                );
                return;
              }
              final List<Pill> unread = [
                ...t.cards.where((c) => !app.seenIds.contains(c.id)),
                ...t.cards.where((c) => app.seenIds.contains(c.id)),
              ];
              _openCards(
                context,
                unread,
                0,
                context.l10n.themeOf(t.genre),
                'subject theme',
              );
            },
          ),
      ],
    ];

    return QuickReturn(
      clip: false,
      header: Padding(
        padding: EdgeInsets.fromLTRB(20, top + 8, 20, 4),
        child: SizedBox(
          height: 44,
          child: Row(
            children: [
              BackCircle(onPressed: () => Navigator.of(context).maybePop()),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l.subjectKicker.toUpperCase(),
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
          physics: locked ? const ClampingScrollPhysics() : null,
          padding: EdgeInsets.fromLTRB(20, top + 8 + 44 + 4 + 12, 20, 32),
          children: [
            _Head(home: home, style: style, name: name),
            if (!locked)
              ...rest
            else
              // The reader's own page, there but out of focus: their
              // number is in the clear above, the rest is what Astute+
              // opens.
              Stack(
                key: const ValueKey('subject-locked'),
                children: [
                  ExcludeSemantics(
                    child: IgnorePointer(
                      child: ImageFiltered(
                        imageFilter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
                        child: Opacity(
                          opacity: 0.85,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: rest.take(9).toList(),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 28),
                    child: _Unlock(
                      name: name,
                      style: style,
                      onTap: () => requirePlus(
                        context,
                        app,
                        () {},
                        source: 'subject journey',
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// A subject's journey, counted beyond its level: the weeks, the review
/// due, its courses and its books, all from what the reader has done.
class SubjectJourney {
  const SubjectJourney({
    required this.weeks,
    required this.thisWeek,
    required this.due,
    required this.courses,
    required this.books,
  });

  /// Cards of the subject read in each of the last eight weeks, oldest
  /// first, this week last.
  final List<int> weeks;
  final int thisWeek;

  /// Its cards due to be answered again.
  final List<Pill> due;

  /// Its courses, the begun first, with the lessons done.
  final List<({Course course, int done})> courses;

  /// Its books, the begun first, with the ideas read.
  final List<({CardBook book, int read})> books;
}

/// Counts [key]'s journey for the reader of [app].
SubjectJourney subjectJourneyOf(AppState app, String key) {
  final TopicStyle style = kTopics[key]!;
  final Map<String, Pill> byId = {for (final p in PillBank.live) p.id: p};
  final DateTime today = DateTime(
    app.today.year,
    app.today.month,
    app.today.day,
  );
  final List<int> weeks = List<int>.filled(8, 0);
  final Set<String> counted = {};
  for (final MapEntry<String, List<String>> e in app.readDays.entries) {
    final DateTime? d = DateTime.tryParse(e.key);
    if (d == null) continue;
    final int ago =
        today.difference(DateTime(d.year, d.month, d.day)).inDays ~/ 7;
    if (ago < 0 || ago >= 8) continue;
    for (final String id in e.value) {
      if (byId[id]?.topic != style.name || !counted.add(id)) continue;
      weeks[7 - ago]++;
    }
  }
  final List<Pill> due = [
    for (final String id in app.answers.keys)
      if (byId[id] case final Pill p
          when p.topic == style.name && app.isDueForReview(id))
        p,
  ];
  final List<({Course course, int done})> courses = [
    for (final Course c in coursesOf(key))
      (
        course: c,
        done: CourseProgress.instance.doneIn(c.lessons.map((l) => l.id)),
      ),
  ]..sort((a, b) => (b.done > 0 ? 1 : 0).compareTo(a.done > 0 ? 1 : 0));
  final List<({CardBook book, int read})> books = [
    for (final CardBook b in booksOf(
      PillBank.live,
      today: app.today,
      subject: style.name,
    ))
      (book: b, read: b.cards.where((c) => app.seenIds.contains(c.id)).length),
  ]..sort((a, b) => b.read.compareTo(a.read));
  return SubjectJourney(
    weeks: weeks,
    thisWeek: weeks.last,
    due: due,
    courses: courses,
    books: books,
  );
}

/// The head, in the subject's colour: the journey's one big number, the
/// ideas learned in it, its level in a ring, and what the next level asks.
class _Head extends StatelessWidget {
  const _Head({required this.home, required this.style, required this.name});

  final SubjectHome home;
  final TopicStyle style;
  final String name;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Color ink = style.ink;
    final SubjectLevel level = home.level;
    final int toNext = home.rightToNext;
    return Container(
      key: const ValueKey('subject-head'),
      padding: const EdgeInsets.fromLTRB(22, 20, 18, 20),
      decoration: BoxDecoration(
        color: style.color,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                        SubjectIcon(subject: style.name, size: 16, ink: ink),
                        const SizedBox(width: 7),
                        Flexible(
                          child: Semantics(
                            header: true,
                            child: Text(
                              l.sjKicker(name).toUpperCase(),
                              style: AppText.label(
                                size: 11.5,
                                weight: FontWeight.w800,
                                spacing: 1.2,
                                color: ink.withValues(alpha: 0.85),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${level.read}',
                      key: const ValueKey('subject-headline'),
                      style: AppText.display(
                        size: 68,
                        weight: FontWeight.w600,
                        height: 0.95,
                        spacing: -2.5,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l.sjIdeasIn(level.read, name),
                      style: AppText.display(
                        size: 18,
                        weight: FontWeight.w500,
                        height: 1.15,
                        spacing: -0.3,
                        color: ink,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _Ring(level: level, ink: ink),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: home.total == 0 ? 0 : level.read / home.total,
              minHeight: 6,
              backgroundColor: ink.withValues(alpha: 0.16),
              valueColor: AlwaysStoppedAnimation(ink),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l.subjectReadOf(level.read, home.total),
            key: const ValueKey('subject-read'),
            style: AppText.body(
              size: 12.5,
              weight: FontWeight.w600,
              color: ink.withValues(alpha: 0.78),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            level.level >= 10
                ? l.topLevel
                : l.levelAnswersTo(
                    toNext,
                    tierName(context, tierOf(level.level) * 2 + 3),
                  ),
            key: const ValueKey('subject-next-level'),
            style: AppText.body(
              size: 13.5,
              weight: FontWeight.w700,
              color: ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// Three small figures under the head: how often right, this week, due.
class _Stats extends StatelessWidget {
  const _Stats({
    required this.journey,
    required this.home,
    required this.style,
  });

  final SubjectJourney journey;
  final SubjectHome home;
  final TopicStyle style;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.p;
    final int? pct = home.answered == 0
        ? null
        : (100 * home.level.right / home.answered).round();
    Widget tile(String value, String label, Key key) => Expanded(
      child: Container(
        key: key,
        padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
        decoration: BoxDecoration(
          color: p.surfaceRaised,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              maxLines: 1,
              style: AppText.display(
                size: 26,
                weight: FontWeight.w600,
                height: 1,
                spacing: -0.8,
                color: p.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label.toUpperCase(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.label(
                size: 10,
                weight: FontWeight.w700,
                spacing: 0.9,
                color: p.inkMuted,
              ),
            ),
          ],
        ),
      ),
    );
    // One height for the three, whichever's words take two lines.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          tile(
            pct == null ? '–' : '$pct%',
            l.sjRight,
            const ValueKey('subject-stat-right'),
          ),
          const SizedBox(width: 8),
          tile(
            '${journey.thisWeek}',
            l.sjThisWeek,
            const ValueKey('subject-stat-week'),
          ),
          const SizedBox(width: 8),
          tile(
            '${journey.due.length}',
            l.sjToReview,
            const ValueKey('subject-stat-due'),
          ),
        ],
      ),
    );
  }
}

/// The cards due again, as one line to go and answer them.
class _ReviewDue extends StatelessWidget {
  const _ReviewDue({
    required this.count,
    required this.style,
    required this.onTap,
  });

  final int count;
  final TopicStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.p;
    return Material(
      key: const ValueKey('subject-review'),
      color: p.inverse,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: style.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.sjReviewDue(count),
                      style: AppText.body(
                        size: 15,
                        weight: FontWeight.w700,
                        color: p.onInverse,
                      ),
                    ),
                    Text(
                      l.sjReviewLine,
                      style: AppText.body(
                        size: 12.5,
                        color: p.onInverse.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_rounded, color: p.onInverse, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

/// Eight weeks of the subject, a bar each, this week in its colour.
class _Weeks extends StatelessWidget {
  const _Weeks({required this.weeks, required this.style, required this.empty});

  final List<int> weeks;
  final TopicStyle style;
  final String empty;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final int most = weeks.fold(0, math.max);
    return Container(
      key: const ValueKey('subject-weeks'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: p.surfaceRaised,
        borderRadius: BorderRadius.circular(20),
      ),
      child: most == 0
          ? Text(empty, style: AppText.body(size: 13.5, color: p.inkMuted))
          : SizedBox(
              height: 96,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (int i = 0; i < weeks.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (weeks[i] > 0)
                            Text(
                              '${weeks[i]}',
                              style: AppText.label(
                                size: 10.5,
                                weight: FontWeight.w700,
                                color: i == weeks.length - 1
                                    ? p.ink
                                    : p.inkMuted,
                              ),
                            ),
                          const SizedBox(height: 4),
                          Container(
                            height: math.max(4, 70 * weeks[i] / most),
                            decoration: BoxDecoration(
                              color: i == weeks.length - 1
                                  ? style.color
                                  : p.ink.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

/// A course or a book of the subject: its name, a line, how far, and what
/// to do next.
class _Row extends StatelessWidget {
  const _Row({
    super.key,
    this.cover,
    required this.title,
    required this.line,
    required this.share,
    required this.action,
    required this.style,
    required this.onTap,
  });

  /// Its cover, small, before its name.
  final Widget? cover;
  final String title;
  final String line;
  final double share;
  final String action;
  final TopicStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: p.surfaceRaised,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (cover case final Widget cover) ...[
                      cover,
                      const SizedBox(width: 14),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.display(
                              size: 17,
                              weight: FontWeight.w600,
                              height: 1.15,
                              spacing: -0.3,
                              color: p.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            line,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(size: 12.5, color: p.inkMuted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: share > 0
                            ? style.color
                            : p.ink.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        action,
                        style: AppText.label(
                          size: 11.5,
                          weight: FontWeight.w800,
                          color: share > 0 ? style.ink : p.ink,
                        ),
                      ),
                    ),
                  ],
                ),
                if (share > 0) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: share.clamp(0.0, 1.0),
                      minHeight: 4,
                      backgroundColor: p.ink.withValues(alpha: 0.08),
                      valueColor: AlwaysStoppedAnimation(style.color),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Over the blurred page on the free plan: what is under it, and the one
/// way to it.
class _Unlock extends StatelessWidget {
  const _Unlock({required this.name, required this.style, required this.onTap});

  final String name;
  final TopicStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.p;
    return Container(
      key: const ValueKey('subject-unlock'),
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
      decoration: BoxDecoration(
        color: p.inverse,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_rounded, size: 18, color: style.color),
          const SizedBox(height: 10),
          Text(
            l.sjLockedTitle(name),
            style: AppText.display(
              size: 24,
              weight: FontWeight.w600,
              height: 1.1,
              spacing: -0.6,
              color: p.onInverse,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l.sjLockedLine(name),
            style: AppText.body(
              size: 14,
              height: 1.4,
              color: p.onInverse.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const ValueKey('subject-unlock-cta'),
              onPressed: onTap,
              style: FilledButton.styleFrom(
                backgroundColor: style.color,
                foregroundColor: style.ink,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              child: Text(
                l.sjUnlock,
                style: AppText.body(
                  size: 15,
                  weight: FontWeight.w800,
                  color: style.ink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The way into a subject's journey from Explore, when that subject is
/// the one in view: its own number in its colour, and on the free plan a
/// lock that says the page is Astute+'s.
class SubjectJourneyEntry extends StatelessWidget {
  const SubjectJourneyEntry({
    super.key,
    required this.app,
    required this.topicKey,
  });

  final AppState app;
  final String topicKey;

  /// The key of the subject named [name] (`Economics`), or null.
  static String? keyOf(String name) {
    for (final e in kTopics.entries) {
      if (e.value.name == name) return e.key;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final TopicStyle style = kTopics[topicKey]!;
    final SubjectHome home = subjectHomeOf(app, topicKey);
    final String name = l.subjectOf(style.name);
    final int read = home.level.read;
    final int? pct = home.answered == 0
        ? null
        : (100 * home.level.right / home.answered).round();
    final Color ink = style.ink;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
      child: Material(
        key: const ValueKey('subject-journey-entry'),
        color: style.color,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () =>
              SubjectHomeScreen.open(context, app, topicKey, from: 'explore'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
            child: Row(
              children: [
                Text(
                  '$read',
                  style: AppText.display(
                    size: 40,
                    weight: FontWeight.w600,
                    height: 1,
                    spacing: -1.5,
                    color: ink,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        read == 0 ? l.sjEntryStart(name) : l.sjKicker(name),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          size: 15,
                          weight: FontWeight.w800,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [
                          l.sjEntryLevel(home.level.level),
                          if (pct != null) l.sjEntryRight(pct),
                        ].join('  ·  '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          size: 12.5,
                          weight: FontWeight.w600,
                          color: ink.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: ink.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    app.isPlus
                        ? Icons.arrow_forward_rounded
                        : Icons.lock_rounded,
                    key: ValueKey(
                      app.isPlus ? 'subject-entry-open' : 'subject-entry-lock',
                    ),
                    size: 17,
                    color: ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The reader's title in the subject, in a ring that fills toward the next.
class _Ring extends StatelessWidget {
  const _Ring({required this.level, required this.ink});

  final SubjectLevel level;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: tierName(context, level.level),
      excludeSemantics: true,
      child: SizedBox(
        key: const ValueKey('subject-ring'),
        width: 72,
        height: 72,
        child: CustomPaint(
          painter: _RingPainter(progress: titleShare(level), ink: ink),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  tierName(context, level.level),
                  style: AppText.display(
                    size: 17,
                    weight: FontWeight.w600,
                    height: 1,
                    color: ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.ink});

  final double progress;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2 - 4;
    final Paint track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..color = ink.withValues(alpha: 0.18);
    final Paint arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..color = ink;
    canvas.drawCircle(c, r, track);
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.02, 1.0),
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.ink != ink;
}

/// The card to read next, framed in the subject's colour.
class _NextCard extends StatelessWidget {
  const _NextCard({
    required this.pill,
    required this.style,
    required this.onTap,
  });

  final Pill pill;
  final TopicStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    return Material(
      key: const ValueKey('subject-next'),
      color: p.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: style.color, width: 1.6),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.themeById(pill.genre).toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.label(
                        size: 10.5,
                        weight: FontWeight.w700,
                        spacing: 1.1,
                        color: p.isDark
                            ? style.color
                            : p.ink.withValues(alpha: 0.62),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: style.color,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      l.difficultyLabel(pill.difficulty.name).toUpperCase(),
                      style: AppText.label(
                        size: 9.5,
                        weight: FontWeight.w800,
                        spacing: 0.6,
                        color: style.ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                pill.question,
                style: AppText.display(
                  size: 21,
                  weight: FontWeight.w600,
                  height: 1.15,
                  spacing: -0.4,
                  color: p.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A theme of the subject: its name, how much of it is read, as a bar.
class _Theme extends StatelessWidget {
  const _Theme({
    super.key,
    required this.label,
    required this.read,
    required this.total,
    required this.style,
    required this.onTap,
  });

  final String label;
  final int read;
  final int total;
  final TopicStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: p.surfaceRaised,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: AppText.body(
                          size: 14.5,
                          weight: FontWeight.w700,
                          color: p.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l.nOfM(read, total),
                      style: AppText.body(size: 12.5, color: p.inkMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : read / total,
                    minHeight: 5,
                    backgroundColor: p.ink.withValues(alpha: 0.08),
                    valueColor: AlwaysStoppedAnimation(style.color),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
