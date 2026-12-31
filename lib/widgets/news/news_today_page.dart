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
import 'package:intl/intl.dart' show DateFormat;

import '../../courses/voice.dart' show VoicePlayer;
import '../../sync/voice_clip_client.dart' show VoiceAsk;
import '../../data/news_paper.dart';
import '../../l10n/l10n.dart';
import '../../models/pill.dart';
import '../../data/topics.dart' show legibleOn;
import '../../theme.dart';
import '../top_edge.dart' show SoftTop;
import '../ui.dart' show BackCircle;
import 'news_field.dart';
import 'news_listen_mark.dart';
import 'news_parts.dart' show NewsDesk;
import 'news_story_page.dart';
import 'news_week_page.dart' show NewsWeekSection;
import '../../courses/mini_dock.dart' show voiceDockRoom;

/// The player's id for [stories] read one after another.
String newsAllId(List<Pill> stories) =>
    'news-${NewsPaper.date}-${stories.length}';

/// Reads [stories] aloud, one after another. Tests replace it.
void Function(List<Pill> stories) newsListenAll = (List<Pill> stories) {
  if (stories.isEmpty || NewsListenMark.toggle(newsAllId(stories))) return;
  VoicePlayer.instance.play(
    newsAllId(stories),
    stories.map(newsSpoken).join('\n\n'),
    title: stories.first.scene is NewsScene
        ? (stories.first.scene! as NewsScene).headline
        : null,
    story: stories.first,
    ask: VoiceAsk.news([
      for (final Pill p in stories.take(VoiceAsk.mostStories)) p.id,
    ]),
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
    this.controller,
    required this.stories,
    required this.listenLabel,
    required this.children,
  });

  final Key listKey;
  final ScrollController? controller;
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
            rest: safe.top,
            depth: barTop + _barHeight + 8,
            child: ListView(
              key: listKey,
              controller: controller,
              padding: margins(context, EdgeInsets.fromLTRB(
                0,
                barTop + _barHeight + 18,
                0,
                safe.bottom + voiceDockRoom(context) + 48,
              )),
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
                const Gap.across(12),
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
          padding: margins(context, const EdgeInsets.only(left: 6, right: 14)),
          decoration: BoxDecoration(
            color: p.surfaceRaised,
            borderRadius: rounded(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(color: p.ink, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: NewsListenMark(
                  id: newsAllId(stories),
                  size: 19,
                  color: p.surface,
                ),
              ),
              const Gap.across(8),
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
  const _Masthead({this.eyebrow, required this.title, this.under});

  final Widget? eyebrow;
  final String title;
  final String? under;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Pad(
      padding: const EdgeInsets.fromLTRB(_gutter, 0, _gutter, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (eyebrow != null) ...[eyebrow!, const Gap(8)],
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
            const Gap(6),
            Text(
              under!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(size: 15, color: p.inkMuted),
            ),
          ],
        ],
      ),
    );
  }
}

/// The day's whole paper, as Explore's "See all" opens it: the title and
/// the day under it, the desks as chips, then the day itself. A chip (or a
/// desk's See all) narrows the page in place, as Explore's subject row
/// does: no new page, the content below changes over, "All" brings back
/// everything. Its sections come one after another ([_today], then
/// [after]), so the week's news can follow as a section of its own ("This
/// week") without the page changing shape.
class NewsTodayPage extends StatefulWidget implements NamedScreen {
  const NewsTodayPage({
    super.key,
    required this.isRead,
    this.onRead,
    this.after = const [],
  });

  final bool Function(Pill) isRead;
  final NewsReadAt? onRead;

  /// Sections laid after today's, each with its own head: where "This
  /// week" goes. Shown under "All"; a desk narrows the page to its day.
  final List<Widget> after;

  static Future<void> open(
    BuildContext context, {
    required bool Function(Pill) isRead,
    NewsReadAt? onRead,
  }) => Navigator.of(context).push(
    AstuteRoute<void>(
      builder: (_) => NewsTodayPage(isRead: isRead, onRead: onRead),
    ),
  );

  @override
  String get screenName => 'news today';

  @override
  State<NewsTodayPage> createState() => _NewsTodayPageState();
}

class _NewsTodayPageState extends State<NewsTodayPage> {
  /// The desk the page is narrowed to; null is every desk.
  String? _desk;
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _pick(String? desk, {bool toTop = false}) {
    if (desk == _desk) return;
    setState(() => _desk = desk);
    if (toTop && _scroll.hasClients && _scroll.offset > 0) {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final List<Pill> stories = NewsPaper.today();
    final List<String> desks = NewsPaper.desksOf(stories);
    final String? desk = desks.contains(_desk) ? _desk : null;
    final List<Pill> shown = desk == null ? stories : _ofDesk(stories, desk);
    final Pill? lead = stories.isEmpty ? null : stories.first;
    final DateTime? day = lead == null ? null : (lead.scene! as NewsScene).date;
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final String date = day == null
        ? ''
        : DateFormat.MMMMEEEEd(locale).format(day);
    return _NewsScaffold(
      listKey: const ValueKey('news-today'),
      controller: _scroll,
      stories: shown,
      listenLabel: desk == null ? l.newsListenAll : l.newsListen,
      children: [
        _Masthead(title: l.newsTodaysNews, under: date.isEmpty ? null : date),
        NewsDeskChips(desks: desks, at: desk, onPick: _pick),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topCenter,
            children: [...previous, ?current],
          ),
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.015),
                end: Offset.zero,
              ).animate(anim),
              child: child,
            ),
          ),
          child: Column(
            key: ValueKey('news-today-${desk ?? 'all'}'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: desk == null
                ? [..._today(context, stories, desks, lead), ...widget.after]
                : _ofOne(context, desk, shown),
          ),
        ),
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
      const Gap(18),
      Pad(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SizedBox(
          height: _grown(context, 300) + NewsField.liftOf([lead]),
          child: NewsRowCard(
            pill: lead,
            read: widget.isRead(lead),
            lead: true,
            title: 26,
            onTap: () => _openStory(context, lead, widget.onRead),
          ),
        ),
      ),
      if (_weekAfter(stories, desks, lead) < 0)
        NewsWeekSection(isRead: widget.isRead, onRead: widget.onRead),
    ],
    for (final (int i, String desk) in desks.indexed)
      if (_ofDesk(stories, desk, skip: lead) case final List<Pill> row
          when row.isNotEmpty) ...[
        // The week's recap, seen early: after the lead and the first desk
        // (the owner's "1, 2, then the week"), and only inside News.
        if (i == _weekAfter(stories, desks, lead))
          NewsWeekSection(isRead: widget.isRead, onRead: widget.onRead),
        const Gap(30),
        _DeskHead(
          desk: desk,
          count: row.length,
          onSeeAll: () => _pick(desk, toTop: true),
        ),
        const Gap(12),
        NewsCarousel(
          name: 'news-desk-$desk',
          stories: row,
          isRead: widget.isRead,
          height: _grown(context, 200),
          onOpen: (pill) => _openStory(context, pill, widget.onRead),
        ),
      ],
  ];

  /// The index of the desk the week's recap stands before: the second
  /// desk with stories, or the first when there is only one.
  int _weekAfter(List<Pill> stories, List<String> desks, Pill? lead) {
    final List<int> shown = [
      for (final (int i, String d) in desks.indexed)
        if (_ofDesk(stories, d, skip: lead).isNotEmpty) i,
    ];
    if (shown.isEmpty) return -1;
    return shown.length > 1 ? shown[1] : shown.first;
  }

  /// One desk's day: its name and count, then every story of it.
  List<Widget> _ofOne(BuildContext context, String desk, List<Pill> stories) {
    final l = context.l10n;
    final Palette p = context.p;
    final NewsDesk d = newsDeskOf(context, desk);
    return [
      const Gap(22),
      Pad(
        padding: const EdgeInsets.symmetric(horizontal: _gutter),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l.newsDeskToday(d.name),
                style: AppText.display(
                  size: 24,
                  weight: FontWeight.w600,
                  height: 1.1,
                  spacing: -0.4,
                  color: p.ink,
                ),
              ),
            ),
            Text(
              l.newsStories(stories.length),
              style: AppText.body(size: 13, color: p.inkMuted),
            ),
          ],
        ),
      ),
      const Gap(14),
      for (final Pill s in stories)
        Pad(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: SizedBox(
            height: _grown(context, 210) + NewsField.liftOf([s]),
            child: NewsRowCard(
              pill: s,
              read: widget.isRead(s),
              onTap: () => _openStory(context, s, widget.onRead),
            ),
          ),
        ),
    ];
  }
}

/// [stories] of [desk], in the paper's order, less [skip].
List<Pill> _ofDesk(List<Pill> stories, String desk, {Pill? skip}) => [
  for (final Pill p in stories)
    if (p != skip && NewsPaper.deskOf(p) == desk) p,
];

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
    return Pad(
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
                const Gap(3),
                Text(
                  l.newsStories(count),
                  style: AppText.body(size: 13, color: p.inkMuted),
                ),
              ],
            ),
          ),
          const Gap.across(8),
          Semantics(
            button: true,
            child: GestureDetector(
              key: ValueKey('news-see-all-$desk'),
              behavior: HitTestBehavior.opaque,
              onTap: onSeeAll,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Pad(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l.newsSeeAll,
                        style: AppText.body(
                          size: 14,
                          weight: FontWeight.w600,
                          color: legibleOn(d.color, context.p.surface, min: 4.5),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: legibleOn(d.color, context.p.surface, min: 4.5),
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
class NewsDeskPage extends StatefulWidget implements NamedScreen {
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
    AstuteRoute<void>(
      builder: (_) => NewsDeskPage(desk: desk, isRead: isRead, onRead: onRead),
    ),
  );

  @override
  String get screenName => 'news desk';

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
        const Gap(16),
        for (final Pill s in stories)
          Pad(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SizedBox(
              height: _grown(context, 210) + NewsField.liftOf([s]),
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
