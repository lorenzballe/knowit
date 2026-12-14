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
import '../top_edge.dart' show SoftTop;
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
    story: stories.first,
  );
};

/// What a page of the news is told when a story is opened.
typedef NewsReadAt = void Function(String id);

void _openStory(BuildContext context, Pill pill, NewsReadAt? onRead) {
  onRead?.call(pill.id);
  NewsStoryPage.open(context, pill);
}

/// How far a page of the news keeps its words from the screen's edges.
const double _gutter = 20;

/// How high the bar pinned at the top of a page of the news is.
const double _barHeight = 44;

/// [height] grown with the reader's text size, so a card's words still fit.
double _grown(BuildContext context, double height, {double most = 1.5}) =>
    MediaQuery.textScalerOf(context).scale(height).clamp(height, height * most);

/// A page of the news: [children] scrolling under a bar pinned at the top,
/// back on its left and Listen, compact, on its right; the bar fades the
/// page out under it so the two never cross.
class _NewsScaffold extends StatelessWidget {
  const _NewsScaffold({
    required this.listKey,
    required this.stories,
    required this.listenLabel,
    required this.children,
  });

  final Key listKey;
  final List<Pill> stories;
  final String listenLabel;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final double barTop = safe.top + 6;
    return Scaffold(
      backgroundColor: p.surface,
      body: Stack(
        children: [
          SoftTop(
            depth: barTop + _barHeight + 56,
            child: ListView(
              key: listKey,
              padding: EdgeInsets.fromLTRB(
                0,
                barTop + _barHeight + 18,
                0,
                safe.bottom + 48,
              ),
              children: children,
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
            height: _barHeight,
            child: Row(
              children: [
                BackCircle(
                  floating: true,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: 12),
                const Spacer(),
                if (stories.isNotEmpty)
                  _ListenButton(stories: stories, label: listenLabel),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Listen to the page's stories: a headphones mark and how long, read out
/// in full to a screen reader.
class _ListenButton extends StatelessWidget {
  const _ListenButton({required this.stories, required this.label});

  final List<Pill> stories;
  final String label;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final String minutes = context.l10n.newsMinutes(newsMinutes(stories));
    return Semantics(
      button: true,
      label: '$label, $minutes',
      excludeSemantics: true,
      child: GestureDetector(
        key: const ValueKey('news-listen-all'),
        behavior: HitTestBehavior.opaque,
        onTap: () => newsListenAll(stories),
        child: Container(
          height: 40,
          constraints: const BoxConstraints(maxWidth: 200),
          padding: const EdgeInsets.only(left: 6, right: 14),
          decoration: BoxDecoration(
            color: p.surfaceRaised,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: p.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(color: p.ink, shape: BoxShape.circle),
                child: Icon(
                  Icons.play_arrow_rounded,
                  size: 19,
                  color: p.surface,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  minutes,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(
                    size: 14,
                    weight: FontWeight.w600,
                    height: 1.1,
                    color: p.ink,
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

/// The eyebrow and the big title at the head of a page of the news.
class _Masthead extends StatelessWidget {
  const _Masthead({required this.eyebrow, required this.title, this.under});

  final Widget eyebrow;
  final String title;
  final String? under;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Padding(
      padding: const EdgeInsets.fromLTRB(_gutter, 0, _gutter, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          eyebrow,
          const SizedBox(height: 8),
          Text(
            title,
            style: AppText.display(
              size: 36,
              weight: FontWeight.w600,
              height: 1.08,
              spacing: -0.9,
              color: p.ink,
            ),
          ),
          if (under != null) ...[
            const SizedBox(height: 6),
            Text(under!, style: AppText.body(size: 14, color: p.inkMuted)),
          ],
        ],
      ),
    );
  }
}

/// The day's whole paper, as Explore's "See all" opens it: the masthead,
/// the desks, the lead and a row per desk. Its sections come one after
/// another ([_today], then [after]), so the week's news can follow as a
/// section of its own ("This week") without the page changing shape.
class NewsTodayPage extends StatelessWidget {
  const NewsTodayPage({
    super.key,
    required this.isRead,
    this.onRead,
    this.after = const [],
  });

  final bool Function(Pill) isRead;
  final NewsReadAt? onRead;

  /// Sections laid after today's, each with its own head: where "This
  /// week" goes.
  final List<Widget> after;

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
    final Pill? lead = stories.isEmpty ? null : stories.first;
    final DateTime? day = lead == null ? null : (lead.scene! as NewsScene).date;
    final MaterialLocalizations ml = MaterialLocalizations.of(context);
    return _NewsScaffold(
      listKey: const ValueKey('news-today'),
      stories: stories,
      listenLabel: l.newsListenAll,
      children: [
        _Masthead(
          eyebrow: Text(
            day == null ? '' : ml.formatFullDate(day).toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.label(size: 11.5, spacing: 1.3, color: p.inkMuted),
          ),
          title: l.newsTodaysNews,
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
        ..._today(context, stories, desks, lead),
        ...after,
      ],
    );
  }

  /// Today's section: the lead large, then a row per desk.
  List<Widget> _today(
    BuildContext context,
    List<Pill> stories,
    List<String> desks,
    Pill? lead,
  ) => [
    if (lead != null) ...[
      const SizedBox(height: 18),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SizedBox(
          height: _grown(context, 300),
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
        const SizedBox(height: 30),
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
        const SizedBox(height: 12),
        NewsCarousel(
          name: 'news-desk-$desk',
          stories: row,
          isRead: isRead,
          height: _grown(context, 200),
          onOpen: (pill) => _openStory(context, pill, onRead),
        ),
      ],
  ];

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
      padding: const EdgeInsets.only(left: _gutter, right: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  d.name,
                  maxLines: 2,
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
                  l.newsStories(count),
                  style: AppText.body(size: 13, color: p.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            child: GestureDetector(
              key: ValueKey('news-see-all-$desk'),
              behavior: HitTestBehavior.opaque,
              onTap: onSeeAll,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l.newsSeeAll,
                        style: AppText.body(
                          size: 14,
                          weight: FontWeight.w600,
                          color: d.color,
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: d.color,
                      ),
                    ],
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
    final List<Pill> all = NewsPaper.today();
    final List<String> desks = NewsPaper.desksOf(all);
    final List<Pill> stories = [
      for (final Pill s in all)
        if (NewsPaper.deskOf(s) == _desk) s,
    ];
    final NewsDesk desk = newsDeskOf(context, _desk);
    return _NewsScaffold(
      listKey: ValueKey('news-desk-$_desk'),
      stories: stories,
      listenLabel: l.newsListen,
      children: [
        _Masthead(
          eyebrow: NewsDeskTag(desk: desk),
          title: l.newsDeskToday(desk.name),
          under: l.newsStories(stories.length),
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
              height: _grown(context, 210),
              child: NewsRowCard(
                pill: s,
                read: widget.isRead(s),
                onTap: () => _openStory(context, s, widget.onRead),
              ),
            ),
          ),
      ],
    );
  }
}
