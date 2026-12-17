import 'package:flutter/material.dart';

import '../../../analytics.dart';
import '../../../data/news_paper.dart';
import '../../../models/pill.dart';
import '../../../theme.dart';
import '../../../l10n/l10n.dart';
import '../../../widgets/news/news_field.dart';
import '../../../widgets/news/news_front.dart';
import '../../../widgets/news/news_looks.dart';
import '../../../widgets/news/news_story_page.dart';
import '../../../widgets/news/news_today_page.dart';
import '../../explore_block.dart';
import '../../../widgets/explore/first_shelves.dart' show ShelfLink;
import 'layout.dart';

/// The latest news, reasoned (lib/data/news_paper.dart), in the look the
/// section names with `look` (lib/widgets/news/news_looks.dart): `front`,
/// the default, set as a paper sets its front page
/// (lib/widgets/news/news_front.dart), the lead story on a panel of its own
/// and the rest listed under it, each a headline, two lines under it and the
/// outlets that report it; `lead`, one story large with why it matters, and
/// two more as compact rows; `pager`, a story to a card across the page, the
/// next a swipe away; `row`, compact cards on their desk's colour that
/// swipe, the next peeking, with "All of today ›" by the name, as every shelf's "See all", which
/// opens the day's whole paper (lib/widgets/news/news_today_page.dart). A
/// tap opens the story's page
/// (lib/widgets/news/news_story_page.dart), which counts it as read.
///
/// On Explore for every subject, the newest paper's front page: the world's
/// most important stories of the morning ([NewsPaper.front]). On a
/// subject's page, the subject's own stories of the week
/// ([NewsPaper.ofSubject]). No story, no section: never an empty one.
class NewsBlock extends ExploreBlock with SectionLayout {
  const NewsBlock();

  @override
  String get name => 'news-today';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final String? subject = host.subject;
    final NewsLook look = NewsLook.of(section.get<String>('look'));
    // On Explore the row swipes through every story of the day, the
    // subjects dealt so neighbours differ ([NewsPaper.mixed]); the other
    // looks set the front page ([NewsPaper.front], the world's stories
    // only, which could be a single card on a day with one).
    final List<Pill> stories = subject != null
        ? NewsPaper.ofSubject(subject)
        : look == NewsLook.row
        ? NewsPaper.mixed()
        : NewsPaper.front();
    if (stories.isEmpty) return null;
    final DateTime paper = (stories.first.scene as NewsScene).date;
    void open(Pill pill) {
      Analytics.capture('news opened', {
        'pill_id': pill.id,
        'place': stories.indexOf(pill),
        'paper': NewsPaper.date,
      });
      host.app.markReadElsewhere(pill.id);
      NewsStoryPage.open(context, pill);
    }

    void shown(Pill pill) => host.seen(section, pill);
    final bool all = look == NewsLook.row && NewsPaper.today().isNotEmpty;
    final Widget date = Text(
      MaterialLocalizations.of(context)
          .formatShortMonthDay(paper)
          .toUpperCase(),
      style: AppText.label(size: 12, spacing: 1.1, color: context.p.inkFaint),
    );
    return SectionFrame(
      title: section.title(host.language),
      line: section.subtitle(host.language),
      // The day of the paper, as a paper dates its front; on the row, the
      // way to all of the day's news.
      // The day of the paper, as a paper dates its front; on the row, by
      // it, See all: the day's whole paper.
      trailing: all
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                date,
                const SizedBox(width: 6),
                ShelfLink(
                  key: const ValueKey('news-all-of-today'),
                  label: context.l10n.newsSeeAll,
                  onTap: () {
                    Analytics.capture('news all of today', {
                      'paper': NewsPaper.date,
                    });
                    NewsTodayPage.open(
                      context,
                      isRead: host.isRead,
                      onRead: host.app.markReadElsewhere,
                    );
                  },
                ),
              ],
            )
          : date,
      child: switch (look) {
        NewsLook.front => NewsFront(
          stories: stories,
          isRead: host.isRead,
          onShown: shown,
          onOpen: open,
        ),
        NewsLook.lead => NewsLead(
          stories: stories,
          isRead: host.isRead,
          onShown: shown,
          onOpen: open,
        ),
        NewsLook.pager => NewsPager(
          stories: stories,
          isRead: host.isRead,
          onShown: shown,
          onOpen: open,
        ),
        NewsLook.row => NewsCarousel(
          stories: stories,
          dots: true,
          isRead: host.isRead,
          onShown: shown,
          onOpen: open,
        ),
      },
    );
  }
}
