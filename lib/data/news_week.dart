/// The week in news, made on the phone from the papers it already keeps
/// ([NewsPaper.week]): the week's top stories filed into a few themes (the
/// desks that carried the most), each listing its stories with their own
/// one-line takeaways, and the whole as one text to listen to.
///
/// Nothing is asked of the server: every takeaway is a story's own line; the framing words are the caller's ([NewsWeekWords]).
library;

import '../models/pill.dart';
import 'news_paper.dart';

/// One theme of the week: a desk and its top stories, best first.
class NewsTheme {
  const NewsTheme({
    required this.desk,
    required this.stories,
    required this.total,
  });

  /// The desk's key ([NewsPaper.deskOf]).
  final String desk;

  /// Every story the desk carried this week, best first.
  final List<Pill> stories;

  /// How many stories the desk carried this week, all told.
  final int total;

  /// The stories shown before "Show more".
  List<Pill> get shown => stories.take(NewsWeek.perTheme).toList();

  /// The stories behind "Show more".
  int get more => stories.length - shown.length;
}

/// The words a spoken briefing is framed with, in the reader's language.
class NewsWeekWords {
  const NewsWeekWords({
    required this.intro,
    required this.outro,
    required this.nameOf,
  });

  final String intro;
  final String outro;

  /// A desk's name, as the page shows it.
  final String Function(String desk) nameOf;
}

class NewsWeek {
  const NewsWeek({
    required this.stories,
    required this.themes,
    required this.top,
    required this.days,
  });

  /// Themes at most, and stories a theme links to at most.
  static const int mostThemes = 4;
  static const int perTheme = 3;

  /// Stories the summary at the top names.
  static const int topCount = 3;

  /// A week with fewer days of news than this is told it is partial.
  static const int fullDays = 5;

  /// Every story of the week.
  final List<Pill> stories;
  final List<NewsTheme> themes;

  /// The week's biggest stories, one per theme first.
  final List<Pill> top;

  /// The days of news the week holds, newest first.
  final List<DateTime> days;

  bool get isEmpty => stories.isEmpty;
  bool get isPartial => days.length < fullDays;

  /// The week from the paper the app keeps.
  factory NewsWeek.current() => NewsWeek.of(NewsPaper.week());

  /// The week of [stories], the newest paper first, each in its rank.
  factory NewsWeek.of(List<Pill> stories) {
    final List<Pill> news = [
      for (final Pill p in stories)
        if (p.scene is NewsScene) p,
    ];
    final Map<String, List<Pill>> byDesk = {};
    for (final Pill p in news) {
      (byDesk[NewsPaper.deskOf(p)] ??= []).add(p);
    }
    final List<MapEntry<String, List<Pill>>> desks = byDesk.entries.toList()
      ..sort((a, b) {
        final int byCount = b.value.length.compareTo(a.value.length);
        if (byCount != 0) return byCount;
        // The world desk leads a tie; then the desk with the better story.
        if (a.key == NewsPaper.worldDesk) return -1;
        if (b.key == NewsPaper.worldDesk) return 1;
        return _best(a.value).compareTo(_best(b.value));
      });
    final List<NewsTheme> themes = [
      for (final MapEntry<String, List<Pill>> e in desks.take(mostThemes))
        _theme(e.key, e.value),
    ];
    final List<Pill> top = topOf(news);
    final Set<DateTime> days = {
      for (final Pill p in news) _dayOf((p.scene! as NewsScene).date),
    };
    return NewsWeek(
      stories: news,
      themes: themes,
      top: top,
      days: days.toList()..sort((a, b) => b.compareTo(a)),
    );
  }

  static NewsTheme _theme(String desk, List<Pill> all) {
    final List<Pill> best = [...all]
      ..sort((a, b) {
        final int byRank = _rank(a).compareTo(_rank(b));
        if (byRank != 0) return byRank;
        return (b.scene! as NewsScene).date.compareTo(
          (a.scene! as NewsScene).date,
        );
      });
    return NewsTheme(desk: desk, stories: best, total: all.length);
  }

  /// The week's most important stories: the newest paper's lead first,
  /// then the other days' leads, then the rest; within each, the story
  /// more outlets carried, then the better rank, then the newer.
  static List<Pill> topOf(List<Pill> news, {int count = topCount}) {
    if (news.isEmpty) return const [];
    NewsScene sc(Pill p) => p.scene! as NewsScene;
    final DateTime newest = news
        .map((p) => _dayOf(sc(p).date))
        .reduce((a, b) => a.isAfter(b) ? a : b);
    int tier(Pill p) {
      if (sc(p).rank != 1) return 2;
      return _dayOf(sc(p).date) == newest ? 0 : 1;
    }

    final List<Pill> all = [...news]
      ..sort((a, b) {
        final int t = tier(a).compareTo(tier(b));
        if (t != 0) return t;
        final int o = sc(b).outlets.length.compareTo(sc(a).outlets.length);
        if (o != 0) return o;
        final int r = _rank(a).compareTo(_rank(b));
        if (r != 0) return r;
        return sc(b).date.compareTo(sc(a).date);
      });
    return all.take(count).toList();
  }

  /// A story's one-line takeaway: the first sentence of its own line.
  static String takeaway(Pill p) => firstSentence(lineOf(p));

  static int _rank(Pill p) {
    final int r = (p.scene! as NewsScene).rank;
    return r > 0 ? r : 1000;
  }

  static int _best(List<Pill> ps) =>
      ps.map(_rank).reduce((a, b) => a < b ? a : b);

  static DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

  /// A story's own line: its summary, or its first step.
  static String lineOf(Pill p) {
    final NewsScene s = p.scene! as NewsScene;
    if (s.summary.isNotEmpty) return s.summary;
    return s.panels.isEmpty ? '' : s.panels.first.text;
  }

  /// The first sentence of [text], whole when it has no end.
  static String firstSentence(String text) {
    final String t = text.trim();
    final RegExpMatch? m = RegExp(r'^.+?[.!?。！？](?=\s|$)').firstMatch(t);
    return m == null ? t : m.group(0)!;
  }

  /// The briefing as one text to read aloud: [words]' intro, each theme by
  /// name with its stories' headlines and lines, and the outro.
  String spoken(NewsWeekWords words) {
    final List<String> parts = [words.intro];
    for (final NewsTheme t in themes) {
      parts.add('${words.nameOf(t.desk)}.');
      for (final Pill p in t.shown) {
        final NewsScene s = p.scene! as NewsScene;
        parts.add(
          [s.headline, lineOf(p)].where((x) => x.isNotEmpty).join('. '),
        );
      }
    }
    parts.add(words.outro);
    return parts.join('\n\n');
  }

  /// About a minute a hundred and sixty words, at least one.
  int minutes(NewsWeekWords words) {
    final int n = spoken(words).split(RegExp(r'\s+')).length;
    final int m = (n / 160).round();
    return m < 1 ? 1 : m;
  }
}
