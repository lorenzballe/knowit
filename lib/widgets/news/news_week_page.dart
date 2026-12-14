/// The week in news, inside the News page only (never on Explore).
///
/// [NewsWeekSection]: under today's paper, a quiet section, "This week":
/// the week's three biggest headlines and how long the briefing runs; a tap
/// opens the recap.
///
/// [NewsWeekPage]: the recap. At the top the headline summary ("Your week
/// in 4 minutes"), the briefing to listen to and the week's biggest
/// stories; then the week's themes, each a short paragraph made of its
/// stories' own lines and the stories themselves to open. All of it can be
/// heard as one continuous briefing through the app's player, so the mini
/// player carries it like any story ([newsListenWeek]).
///
/// Made on the phone from the week's papers (lib/data/news_week.dart).
library;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../courses/voice.dart' show VoicePlayer;
import '../../data/news_paper.dart';
import '../../data/news_week.dart';
import '../../l10n/l10n.dart';
import '../../models/pill.dart';
import '../../theme.dart';
import '../top_edge.dart' show SoftTop;
import '../ui.dart' show BackCircle;
import 'news_field.dart';
import 'news_parts.dart' show NewsDesk;
import 'news_story_page.dart';

/// Reads the week's briefing aloud as one piece. Tests replace it.
void Function(NewsWeek week, String text, String title) newsListenWeek =
    (NewsWeek week, String text, String title) {
      if (week.isEmpty) return;
      VoicePlayer.instance.play(
        'news-week-${NewsPaper.date}-${week.stories.length}',
        text,
        title: title,
        story: week.top.isEmpty ? null : week.top.first,
      );
    };

/// The words the briefing is framed with, in the reader's language.
NewsWeekWords newsWeekWords(BuildContext context) => NewsWeekWords(
  intro: context.l10n.newsWeekIntro,
  outro: context.l10n.newsWeekOutro,
  nameOf: (desk) => newsDeskOf(context, desk).name,
);

void _listen(BuildContext context, NewsWeek week) => newsListenWeek(
  week,
  week.spoken(newsWeekWords(context)),
  context.l10n.newsWeekTitle,
);

const double _gutter = 20;

/// The week's section on the News page: compact, a tap from the recap.
/// Nothing when the week holds no news.
class NewsWeekSection extends StatelessWidget {
  const NewsWeekSection({
    super.key,
    required this.isRead,
    this.onRead,
    this.week,
  });

  final bool Function(Pill) isRead;
  final void Function(String id)? onRead;

  /// The week to show; the kept paper's when null.
  final NewsWeek? week;

  @override
  Widget build(BuildContext context) {
    final NewsWeek w = week ?? NewsWeek.current();
    if (w.isEmpty) return const SizedBox.shrink();
    final l = context.l10n;
    final Palette p = context.p;
    final int minutes = w.minutes(newsWeekWords(context));
    void open() => NewsWeekPage.open(context, isRead: isRead, onRead: onRead);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 36, 16, 0),
      child: Semantics(
        button: true,
        hint: l.newsWeekOpen,
        child: GestureDetector(
          key: const ValueKey('news-week-section'),
          behavior: HitTestBehavior.opaque,
          onTap: open,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 14, 10),
            decoration: BoxDecoration(
              color: p.surfaceRaised,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.newsWeek,
                            style: AppText.display(
                              size: 24,
                              weight: FontWeight.w600,
                              height: 1.1,
                              spacing: -0.4,
                              color: p.ink,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${l.newsWeekCount(w.stories.length, w.themes.length)}  ·  ${l.newsMinutes(minutes)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(size: 13, color: p.inkMuted),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 22,
                      color: p.inkMuted,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                for (int i = 0; i < w.top.length; i++)
                  _Numbered(index: i, pill: w.top[i], dense: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A numbered headline: the number in the desk's colour, the headline,
/// the desk under it.
class _Numbered extends StatelessWidget {
  const _Numbered({
    required this.index,
    required this.pill,
    this.dense = false,
    this.onTap,
    this.read = false,
  });

  final int index;
  final Pill pill;
  final bool dense;
  final bool read;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final NewsScene s = pill.scene! as NewsScene;
    final NewsDesk desk = newsDeskOf(context, NewsPaper.deskOf(pill));
    final Widget row = Padding(
      padding: EdgeInsets.symmetric(vertical: dense ? 8 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 30,
            child: Text(
              '${index + 1}',
              style: AppText.display(
                size: dense ? 20 : 24,
                weight: FontWeight.w500,
                height: 1.05,
                color: desk.mark(context),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.headline,
                  maxLines: dense ? 2 : 3,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.display(
                    size: dense ? 16.5 : 18.5,
                    weight: FontWeight.w600,
                    height: 1.22,
                    spacing: -0.2,
                    color: read ? p.inkMuted : p.ink,
                  ),
                ),
                if (!dense) ...[
                  const SizedBox(height: 6),
                  NewsDeskTag(desk: desk, size: 10),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      child: GestureDetector(
        key: ValueKey('news-week-top-${pill.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: row,
      ),
    );
  }
}

/// The recap of the week.
class NewsWeekPage extends StatelessWidget {
  const NewsWeekPage({super.key, required this.isRead, this.onRead, this.week});

  final bool Function(Pill) isRead;
  final void Function(String id)? onRead;

  /// The week to show; the kept paper's when null.
  final NewsWeek? week;

  static Future<void> open(
    BuildContext context, {
    required bool Function(Pill) isRead,
    void Function(String id)? onRead,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => NewsWeekPage(isRead: isRead, onRead: onRead),
    ),
  );

  void _openStory(BuildContext context, Pill pill) {
    onRead?.call(pill.id);
    NewsStoryPage.open(context, pill);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final NewsWeek w = week ?? NewsWeek.current();
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final double barTop = safe.top + 6;
    final int minutes = w.isEmpty ? 0 : w.minutes(newsWeekWords(context));
    final String locale = Localizations.localeOf(context).toLanguageTag();
    String range = '';
    if (w.days.isNotEmpty) {
      final DateFormat f = DateFormat.MMMd(locale);
      final String a = f.format(w.days.last);
      final String b = f.format(w.days.first);
      range = a == b ? a : '$a – $b';
    }
    return Scaffold(
      backgroundColor: p.surface,
      body: Stack(
        children: [
          SoftTop(
            depth: barTop + 44 + 56,
            child: ListView(
              key: const ValueKey('news-week'),
              padding: EdgeInsets.fromLTRB(
                0,
                barTop + 44 + 18,
                0,
                safe.bottom + 48,
              ),
              children: w.isEmpty
                  ? [_Empty(title: l.newsWeekTitle)]
                  : [
                      _head(context, w, minutes, range),
                      const SizedBox(height: 22),
                      _ListenPanel(
                        minutes: minutes,
                        onTap: () => _listen(context, w),
                      ),
                      const SizedBox(height: 28),
                      _eyebrow(context, l.newsWeekTop),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: _gutter,
                        ),
                        child: Column(
                          children: [
                            for (int i = 0; i < w.top.length; i++)
                              _Numbered(
                                index: i,
                                pill: w.top[i],
                                read: isRead(w.top[i]),
                                onTap: () => _openStory(context, w.top[i]),
                              ),
                          ],
                        ),
                      ),
                      for (int i = 0; i < w.themes.length; i++)
                        _Theme(
                          index: i,
                          theme: w.themes[i],
                          isRead: isRead,
                          onOpen: (s) => _openStory(context, s),
                        ),
                    ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: NewsSoftBottom(height: safe.bottom + 28),
          ),
          Positioned(
            top: barTop,
            left: 14,
            right: 14,
            height: 44,
            child: Row(
              children: [
                BackCircle(
                  floating: true,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _head(BuildContext context, NewsWeek w, int minutes, String range) {
    final l = context.l10n;
    final Palette p = context.p;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [
              l.newsWeek,
              if (range.isNotEmpty) range,
            ].join('  ·  ').toUpperCase(),
            style: AppText.label(size: 11, spacing: 1.1, color: p.inkMuted),
          ),
          const SizedBox(height: 10),
          Text(
            l.newsWeekInMinutes(minutes),
            key: const ValueKey('news-week-title'),
            style: AppText.display(
              size: 36,
              weight: FontWeight.w600,
              height: 1.08,
              spacing: -0.9,
              color: p.ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            w.isPartial
                ? '${l.newsWeekCount(w.stories.length, w.themes.length)}  ·  ${l.newsWeekSoFar(w.days.length)}'
                : l.newsWeekCount(w.stories.length, w.themes.length),
            style: AppText.body(size: 15, height: 1.35, color: p.inkMuted),
          ),
        ],
      ),
    );
  }
}

Widget _eyebrow(BuildContext context, String text) => Padding(
  padding: const EdgeInsets.fromLTRB(_gutter, 0, _gutter, 4),
  child: Text(
    text.toUpperCase(),
    style: AppText.label(size: 11, spacing: 1.1, color: context.p.inkMuted),
  ),
);

/// The briefing to listen to: a play button and how long.
class _ListenPanel extends StatelessWidget {
  const _ListenPanel({required this.minutes, required this.onTap});

  final int minutes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Semantics(
        button: true,
        label: '${l.newsWeekListen}, ${l.newsMinutes(minutes)}',
        excludeSemantics: true,
        child: GestureDetector(
          key: const ValueKey('news-week-listen'),
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.fromLTRB(10, 10, 20, 10),
            decoration: BoxDecoration(
              color: p.surfaceRaised,
              borderRadius: BorderRadius.circular(40),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: p.ink,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.play_arrow_rounded,
                    size: 26,
                    color: p.surface,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    l.newsWeekListen,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(
                      size: 16,
                      weight: FontWeight.w600,
                      color: p.ink,
                    ),
                  ),
                ),
                Text(
                  l.newsMinutes(minutes),
                  style: AppText.body(size: 14, color: p.inkMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One theme: its number and desk, a paragraph, and its stories to open.
class _Theme extends StatelessWidget {
  const _Theme({
    required this.index,
    required this.theme,
    required this.isRead,
    required this.onOpen,
  });

  final int index;
  final NewsTheme theme;
  final bool Function(Pill) isRead;
  final void Function(Pill) onOpen;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final NewsDesk desk = newsDeskOf(context, theme.desk);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final DateFormat day = DateFormat.E(locale);
    return Padding(
      key: ValueKey('news-week-theme-${theme.desk}'),
      padding: const EdgeInsets.fromLTRB(_gutter, 40, _gutter, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                (index + 1).toString().padLeft(2, '0'),
                style: AppText.display(
                  size: 15,
                  weight: FontWeight.w500,
                  color: desk.mark(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  desk.name,
                  style: AppText.display(
                    size: 26,
                    weight: FontWeight.w600,
                    height: 1.1,
                    spacing: -0.5,
                    color: p.ink,
                  ),
                ),
              ),
              Text(
                l.newsStories(theme.total),
                style: AppText.body(size: 13, color: p.inkMuted),
              ),
            ],
          ),
          if (theme.summary.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              theme.summary,
              style: AppText.body(
                size: 16,
                height: 1.5,
                color: p.ink.withValues(alpha: 0.78),
              ),
            ),
          ],
          const SizedBox(height: 10),
          for (final Pill s in theme.stories)
            Semantics(
              button: true,
              child: GestureDetector(
                key: ValueKey('news-week-story-${s.id}'),
                behavior: HitTestBehavior.opaque,
                onTap: () => onOpen(s),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 3,
                        height: 34,
                        decoration: BoxDecoration(
                          color: desk.mark(context).withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (s.scene! as NewsScene).headline,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.body(
                                size: 15,
                                weight: FontWeight.w600,
                                height: 1.3,
                                color: isRead(s) ? p.inkMuted : p.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              day.format((s.scene! as NewsScene).date),
                              style: AppText.body(
                                size: 12.5,
                                color: p.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: p.inkMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// No news this week yet: said quietly.
class _Empty extends StatelessWidget {
  const _Empty({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    return Padding(
      key: const ValueKey('news-week-empty'),
      padding: const EdgeInsets.fromLTRB(28, 120, 28, 0),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: p.surfaceRaised,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.auto_stories_outlined, size: 28, color: p.ink),
          ),
          const SizedBox(height: 22),
          Text(
            l.newsWeekEmptyTitle,
            textAlign: TextAlign.center,
            style: AppText.display(
              size: 26,
              weight: FontWeight.w600,
              height: 1.15,
              spacing: -0.5,
              color: p.ink,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l.newsWeekEmptyBody,
            textAlign: TextAlign.center,
            style: AppText.body(size: 15, height: 1.45, color: p.inkMuted),
          ),
        ],
      ),
    );
  }
}
