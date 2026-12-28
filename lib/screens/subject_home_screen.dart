/// A subject's own home, from Your journey, Every path and the profile: how
/// far into it the reader is, their level in it and what the next level
/// asks; then its path, everybody's (lib/paths/path_view.dart), what to do
/// in order with its courses and its books as steps of it; then what they
/// did in it week by week, Astute+'s.
///
/// The level is the one Explore shows (SubjectLevel, 1 to 10, from the
/// cards read and the answers right), so the two never disagree.
library;

import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../analytics.dart';
import '../data/pill_bank.dart';
import '../data/topics.dart';
import '../explore/blocks/core/subject_levels_block.dart' show SubjectLevel;
import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../models/place.dart';
import '../paths/path_view.dart' show PathView;
import '../paths/paths.dart';
import '../retention/levels_live.dart' show tierName, tierOf, titleShare;
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/premium.dart' show requirePlus;
import '../widgets/quick_return.dart';
import '../widgets/subject_icon.dart';
import '../widgets/ui.dart';
import 'deck_viewer_screen.dart';

/// What the subject's home shows, counted.
class SubjectHome {
  const SubjectHome({
    required this.key,
    required this.total,
    required this.level,
    required this.answered,
  });

  final String key;

  /// The cards of the subject a reader can be dealt.
  final int total;

  /// Read, right, and the level they come to.
  final SubjectLevel level;

  /// The cards of it the reader has answered, right or wrong.
  final int answered;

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
  return SubjectHome(
    key: key,
    total: cards.length,
    level: SubjectLevel(key: key, read: read, right: right),
    answered: answered,
  );
}

class SubjectHomeScreen extends StatelessWidget {
  const SubjectHomeScreen({
    super.key,
    required this.app,
    required this.topicKey,
    this.chapter,
  });

  final AppState app;
  final String topicKey;

  /// The chapter of its path the page opens on (see [PathView.chapter]).
  final String? chapter;

  static Future<void> open(
    BuildContext context,
    AppState app,
    String key, {
    required String from,
    String? chapter,
  }) {
    Analytics.capture('subject home opened', {
      'subject': key,
      'from': from,
      'is_plus': app.isPlus,
    });
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            SubjectHomeScreen(app: app, topicKey: key, chapter: chapter),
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

    // What they did in it, counted: how often right, this week, what is due
    // again, and week by week.
    final List<Widget> numbers = [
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
            // What to do in it, in order: everybody's, as it is on Explore.
            if (subjectPath(topicKey) case final LearnPath path) ...[
              const SizedBox(height: 30),
              PathView(
                app: app,
                path: path,
                note: !locked,
                side: 0,
                chapter: chapter,
              ),
            ],
            const SizedBox(height: 34),
            if (!locked)
              ...numbers
            else
              // The reader's own figures, there but out of focus: their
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
                            children: numbers,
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

/// A subject's journey, counted beyond its level: the weeks and the review
/// due, from what the reader has done.
class SubjectJourney {
  const SubjectJourney({
    required this.weeks,
    required this.thisWeek,
    required this.due,
  });

  /// Cards of the subject read in each of the last eight weeks, oldest
  /// first, this week last.
  final List<int> weeks;
  final int thisWeek;

  /// Its cards due to be answered again.
  final List<Pill> due;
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
  return SubjectJourney(weeks: weeks, thisWeek: weeks.last, due: due);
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
