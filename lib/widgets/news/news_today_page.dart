/// All of today's news (docs/explore/NEWS.md), opened from "All of today"
/// on Explore's news row: the day of the paper, the desks as chips, the
/// lead story large, then a row per desk to swipe, each with See all.
///
/// A desk's page ([NewsDeskPage]), "Economy today": every story of that
/// desk of the day, one under another, the chips still there to move to
/// another desk. Listen, in glass at the top, reads the page's stories.
///
/// Every story is the paper's own (lib/data/news_paper.dart,
/// [NewsPaper.today]); a tap opens its page, which counts it as read.
library;

import 'package:flutter/material.dart';

import '../../courses/voice.dart' show VoicePlayer;
import '../../data/news_paper.dart';
import '../../l10n/l10n.dart';
import '../../models/pill.dart';
import '../../theme.dart';
import '../ui.dart' show BackCircle;
import 'news_field.dart';
import 'news_parts.dart' show NewsDesk;
import 'news_story_page.dart';

/// Reads [stories] aloud, one after another. Tests replace it.
void Function(List<Pill> stories) newsListenAll = (List<Pill> stories) {
  if (stories.isEmpty) return;
  VoicePlayer.instance.play(
    'news-${NewsPaper.date}-${stories.length}',
    stories.map(newsSpoken).join('\n\n'),
    title: stories.first.scene is NewsScene
        ? (stories.first.scene! as NewsScene).headline
        : null,
  );
};

/// What a page of the news is told when a story is opened.
typedef NewsReadAt = void Function(String id);

void _openStory(BuildContext context, Pill pill, NewsReadAt? onRead) {
  onRead?.call(pill.id);
  NewsStoryPage.open(context, pill);
}

/// The top of a page of the news: back, and Listen in glass.
class _Top extends StatelessWidget {
  const _Top({required this.stories, required this.label});

  final List<Pill> stories;
  final String label;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Row(
      children: [
        BackCircle(onPressed: () => Navigator.of(context).maybePop()),
        const SizedBox(width: 12),
        const Spacer(),
        Flexible(
          flex: 8,
          child: NewsGlassPill(
            key: const ValueKey('news-listen-all'),
            label: '$label  ·  ${l.newsMinutes(newsMinutes(stories))}',
            icon: Icons.headphones_rounded,
            height: 40,
            onTap: () => newsListenAll(stories),
          ),
        ),
      ],
    );
  }
}

class NewsTodayPage extends StatelessWidget {
  const NewsTodayPage({super.key, required this.isRead, this.onRead});

  final bool Function(Pill) isRead;
  final NewsReadAt? onRead;

  static Future<void> open(
    BuildContext context, {
    required bool Function(Pill) isRead,
    NewsReadAt? onRead,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => NewsTodayPage(isRead: isRead, onRead: onRead),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final List<Pill> stories = NewsPaper.today();
    final List<String> desks = NewsPaper.desksOf(stories);
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final Pill? lead = stories.isEmpty ? null : stories.first;
    final DateTime? day = lead == null ? null : (lead.scene! as NewsScene).date;
    final MaterialLocalizations ml = MaterialLocalizations.of(context);
    return Scaffold(
      backgroundColor: p.surface,
      body: ListView(
        key: const ValueKey('news-today'),
        padding: EdgeInsets.fromLTRB(0, safe.top + 6, 0, safe.bottom + 40),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: _Top(stories: stories, label: l.newsListenAll),
          ),
          const SizedBox(height: 14),
          if (day != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                ml.formatFullDate(day).toUpperCase(),
                style: AppText.label(
                  size: 11.5,
                  spacing: 1.3,
                  color: p.inkMuted,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
            child: Text(
              l.newsTodaysNews,
              style: AppText.display(
                size: 36,
                weight: FontWeight.w600,
                height: 1.08,
                spacing: -0.9,
                color: p.ink,
              ),
            ),
          ),
          NewsDeskChips(
            desks: desks,
            at: null,
            onPick: (desk) {
              if (desk != null) {
                NewsDeskPage.open(
                  context,
                  desk: desk,
                  isRead: isRead,
                  onRead: onRead,
                );
              }
            },
          ),
          if (lead != null) ...[
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                height: 300,
                child: NewsRowCard(
                  pill: lead,
                  read: isRead(lead),
                  lead: true,
                  title: 26,
                  onTap: () => _openStory(context, lead, onRead),
                ),
              ),
            ),
          ],
          for (final String desk in desks)
            if (_ofDesk(stories, desk, skip: lead) case final List<Pill> row
                when row.isNotEmpty) ...[
              const SizedBox(height: 26),
              _DeskHead(
                desk: desk,
                count: row.length,
                onSeeAll: () => NewsDeskPage.open(
                  context,
                  desk: desk,
                  isRead: isRead,
                  onRead: onRead,
                ),
              ),
              const SizedBox(height: 10),
              NewsCarousel(
                name: 'news-desk-$desk',
                stories: row,
                isRead: isRead,
                dots: false,
                height: 200,
                onOpen: (pill) => _openStory(context, pill, onRead),
              ),
            ],
        ],
      ),
    );
  }

  static List<Pill> _ofDesk(List<Pill> stories, String desk, {Pill? skip}) => [
    for (final Pill p in stories)
      if (p != skip && NewsPaper.deskOf(p) == desk) p,
  ];
}

/// A desk's name over its row, how many stories, and See all.
class _DeskHead extends StatelessWidget {
  const _DeskHead({
    required this.desk,
    required this.count,
    required this.onSeeAll,
  });

  final String desk;
  final int count;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final NewsDesk d = newsDeskOf(context, desk);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Flexible(
            child: Text(
              d.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.display(
                size: 24,
                weight: FontWeight.w600,
                height: 1.1,
                spacing: -0.4,
                color: p.ink,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            l.newsStories(count),
            style: AppText.body(size: 13, color: p.inkMuted),
          ),
          const Spacer(),
          Semantics(
            button: true,
            child: GestureDetector(
              key: ValueKey('news-see-all-$desk'),
              behavior: HitTestBehavior.opaque,
              onTap: onSeeAll,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  '${l.newsSeeAll} ›',
                  style: AppText.body(
                    size: 14,
                    weight: FontWeight.w600,
                    color: d.color,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One desk of the day: "Economy today", every story of it.
class NewsDeskPage extends StatefulWidget {
  const NewsDeskPage({
    super.key,
    required this.desk,
    required this.isRead,
    this.onRead,
  });

  /// The desk's key ([NewsPaper.deskOf]).
  final String desk;
  final bool Function(Pill) isRead;
  final NewsReadAt? onRead;

  static Future<void> open(
    BuildContext context, {
    required String desk,
    required bool Function(Pill) isRead,
    NewsReadAt? onRead,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => NewsDeskPage(desk: desk, isRead: isRead, onRead: onRead),
    ),
  );

  @override
  State<NewsDeskPage> createState() => _NewsDeskPageState();
}

class _NewsDeskPageState extends State<NewsDeskPage> {
  late String _desk = widget.desk;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final List<Pill> all = NewsPaper.today();
    final List<String> desks = NewsPaper.desksOf(all);
    final List<Pill> stories = [
      for (final Pill s in all)
        if (NewsPaper.deskOf(s) == _desk) s,
    ];
    final NewsDesk desk = newsDeskOf(context, _desk);
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: p.surface,
      body: ListView(
        key: ValueKey('news-desk-$_desk'),
        padding: EdgeInsets.fromLTRB(0, safe.top + 6, 0, safe.bottom + 40),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: _Top(stories: stories, label: l.newsListen),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: NewsDeskTag(desk: desk),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 4),
            child: Text(
              l.newsDeskToday(desk.name),
              style: AppText.display(
                size: 36,
                weight: FontWeight.w600,
                height: 1.08,
                spacing: -0.9,
                color: p.ink,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Text(
              l.newsStories(stories.length),
              style: AppText.body(size: 13.5, color: p.inkMuted),
            ),
          ),
          NewsDeskChips(
            desks: desks,
            at: _desk,
            onPick: (d) {
              if (d == null) {
                Navigator.of(context).maybePop();
              } else {
                setState(() => _desk = d);
              }
            },
          ),
          const SizedBox(height: 16),
          for (final Pill s in stories)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: SizedBox(
                height: 210,
                child: NewsRowCard(
                  pill: s,
                  read: widget.isRead(s),
                  onTap: () => _openStory(context, s, widget.onRead),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
