/// A story of Explore's latest news, on a page of its own: written to be
/// read, top to bottom, the way a good paper lays out one story.
///
/// Under the line that says where it is filed, how long ago and in how many
/// outlets, the headline, two lines under it, and then three ways into it,
/// a segmented control in glass:
///
/// - Overview: the number the story turns on, large, in its subject's
///   colour, when it has one and is not the world desk's (a death toll is
///   never set large); the key points; behind the news, the question the
///   story raises and its answer; what it means, or the time it happened
///   before.
/// - Explain simply: the story told for a reader new to it, in a few
///   everyday sentences (a paper written before it has the answer behind
///   the news instead).
/// - Two sides: when it is contested, each side in its own words, side by
///   side and alike. A story that is not has no such tab.
///
/// Then, whichever is open: how we got here, the steps that led to the
/// news, on a line of dots (none on a paper written before them); what to
/// keep and a question to ask yourself, as the cards end; the reports it
/// was made from, as chips, each opened in the browser; and, discreetly,
/// more or fewer stories like it.
///
/// The way back is part of the page, as Instagram's is: it goes up and away
/// with the story, and comes straight back the moment the reader goes back
/// up ([QuickReturn]). At the foot, in glass and always there, Listen and
/// Share.
library;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/news_paper.dart';
import '../../l10n/l10n.dart';
import '../../models/pill.dart';
import '../../theme.dart';
import '../../utils/share_text.dart';
import '../hand_glass.dart' show LiquidGlass;
import '../quick_return.dart';
import '../ui.dart' show BackCircle;
import 'news_field.dart';
import 'news_parts.dart';

/// How a report is opened. Tests replace it.
typedef OpenLink = Future<void> Function(Uri link);

/// The three ways into a story.
enum NewsTab { overview, simply, sides }

class NewsStoryPage extends StatelessWidget {
  const NewsStoryPage({
    super.key,
    required this.pill,
    this.openLink,
    this.onMoreLess,
  });

  final Pill pill;

  /// How a report is opened: the browser inside the app where there is one.
  final OpenLink? openLink;

  /// More stories like it (true) or fewer, at the page's foot; none when
  /// null.
  final ValueChanged<bool>? onMoreLess;

  /// How the app answers more or less of a story's subject, for every story
  /// page it opens. Null leaves the question off.
  // Set in main.dart to PersonalAnswers.moreLess.
  static void Function(BuildContext context, Pill pill, bool more)? moreLess;

  /// [pill]'s page, over whatever is showing.
  static Future<void> open(BuildContext context, Pill pill) {
    final answer = moreLess;
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => NewsStoryPage(
          pill: pill,
          onMoreLess: answer == null
              ? null
              : (more) => answer(context, pill, more),
        ),
      ),
    );
  }

  static Future<void> _launch(Uri link) async {
    try {
      if (await launchUrl(link, mode: LaunchMode.inAppBrowserView)) return;
    } catch (_) {
      // No browser inside the app here: the phone's own.
    }
    await launchUrl(link, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: p.surface,
      // The story runs on under the status bar, and goes soft and dark there
      // rather than being cut at a line ([QuickReturn]).
      body: Stack(
        children: [
          Positioned.fill(
            child: QuickReturn(
              clip: false,
              header: Padding(
                padding: EdgeInsets.fromLTRB(14, safe.top + 6, 14, 0),
                child: Row(
                  children: [
                    BackCircle(
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ],
                ),
              ),
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: SingleChildScrollView(
                  key: ValueKey('news-story-${pill.id}'),
                  // Under the way back, as tall as it stands; over the bar.
                  padding: EdgeInsets.fromLTRB(
                    0,
                    safe.top + 6 + 44 + 18,
                    0,
                    safe.bottom + 110,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        child: _Story(
                          pill: pill,
                          openLink: openLink ?? _launch,
                          onMoreLess: onMoreLess,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: NewsSoftBottom(height: safe.bottom + 96),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: safe.bottom + 14,
            child: Center(child: _Bar(pill: pill)),
          ),
        ],
      ),
    );
  }
}

/// The bar at the foot, in glass: Listen, how long, and Share.
class _Bar extends StatelessWidget {
  const _Bar({required this.pill});

  final Pill pill;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final NewsScene s = pill.scene! as NewsScene;
    final Uri? link = s.sources.isEmpty ? null : s.sources.first.link;
    return LiquidGlass(
      radius: 28,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              button: true,
              child: GestureDetector(
                key: const ValueKey('news-listen'),
                behavior: HitTestBehavior.opaque,
                onTap: () => newsListen(pill),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: p.ink,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.play_arrow_rounded,
                        size: 22,
                        color: p.surface,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${l.newsListen}  ·  ${l.newsMinutes(newsMinutes([pill]))}',
                        style: AppText.body(
                          size: 15,
                          weight: FontWeight.w600,
                          height: 1.1,
                          color: p.surface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            Semantics(
              button: true,
              label: l.share,
              child: GestureDetector(
                key: const ValueKey('news-share'),
                behavior: HitTestBehavior.opaque,
                onTap: () => shareText(
                  [
                    s.headline,
                    if (s.summary.isNotEmpty) s.summary,
                    ?link?.toString(),
                  ].join('\n\n'),
                ),
                child: SizedBox.square(
                  dimension: 44,
                  child: Icon(Icons.ios_share_rounded, size: 21, color: p.ink),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Story extends StatefulWidget {
  const _Story({
    required this.pill,
    required this.openLink,
    required this.onMoreLess,
  });

  final Pill pill;
  final OpenLink openLink;
  final ValueChanged<bool>? onMoreLess;

  @override
  State<_Story> createState() => _StoryState();
}

class _StoryState extends State<_Story> {
  NewsTab _tab = NewsTab.overview;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final Pill pill = widget.pill;
    final NewsScene s = pill.scene! as NewsScene;
    final NewsDesk desk = NewsDesk.of(context, pill);
    final NewsPanel lead = s.panels.first;
    final String summary = s.summary.isNotEmpty ? s.summary : lead.text;
    final List<NewsTab> tabs = [
      NewsTab.overview,
      NewsTab.simply,
      if (s.sides.length == 2) NewsTab.sides,
    ];
    final NewsTab tab = tabs.contains(_tab) ? _tab : NewsTab.overview;

    final TextStyle body = AppText.body(
      size: 16.5,
      height: 1.52,
      color: p.ink.withValues(alpha: 0.9),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NewsEyebrow(pill: pill, size: 11.5, outlets: true),
        const SizedBox(height: 14),
        Text(
          s.headline,
          style: AppText.display(
            size: 30,
            weight: FontWeight.w600,
            height: 1.13,
            spacing: -0.7,
            color: p.ink,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          summary,
          style: AppText.body(
            size: 17.5,
            height: 1.45,
            color: p.ink.withValues(alpha: 0.74),
          ),
        ),
        const SizedBox(height: 22),
        _Segments(tabs: tabs, at: tab, onPick: (t) => setState(() => _tab = t)),
        const SizedBox(height: 8),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: KeyedSubtree(
            key: ValueKey('news-tab-${tab.name}'),
            child: switch (tab) {
              NewsTab.overview => _Overview(pill: pill, desk: desk, body: body),
              NewsTab.simply => _Simply(pill: pill, body: body),
              NewsTab.sides => _Sides(sides: s.sides),
            },
          ),
        ),
        if (s.context.isNotEmpty) ...[
          const _Gap(),
          _Label(l.newsHowWeGotHere),
          const SizedBox(height: 14),
          _Timeline(steps: s.context, color: desk.mark(context)),
        ],
        const _Gap(),
        _Keep(move: pill.barMove, ask: pill.ask),
        if (s.sources.isNotEmpty) ...[
          const _Gap(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              _Label(l.newsSources),
              const Spacer(),
              Flexible(
                flex: 3,
                child: Text(
                  l.newsSourcesChecked,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: AppText.body(size: 12, color: p.inkFaint),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (int i, NewsSource source) in s.sources.indexed)
                _SourceChip(
                  key: ValueKey('news-source-$i'),
                  source: source,
                  onTap: () => widget.openLink(source.link),
                ),
            ],
          ),
        ],
        const SizedBox(height: 18),
        Text(
          l.newsMadeFrom,
          style: AppText.body(size: 12.5, height: 1.45, color: p.inkFaint),
        ),
        if (widget.onMoreLess case final ValueChanged<bool> answer) ...[
          const SizedBox(height: 26),
          _MoreLess(onPick: answer),
        ],
      ],
    );
  }
}

/// Overview, Explain simply, Two sides: a segmented control in glass.
class _Segments extends StatelessWidget {
  const _Segments({required this.tabs, required this.at, required this.onPick});

  final List<NewsTab> tabs;
  final NewsTab at;
  final ValueChanged<NewsTab> onPick;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    String name(NewsTab t) => switch (t) {
      NewsTab.overview => l.newsOverview,
      NewsTab.simply => l.newsExplainSimply,
      NewsTab.sides => l.newsTwoSides,
    };
    return LiquidGlass(
      radius: 24,
      shadow: false,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (final NewsTab t in tabs)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: t == at,
                  child: GestureDetector(
                    key: ValueKey('news-tab-button-${t.name}'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onPick(t),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: t == at
                            ? p.ink.withValues(alpha: 0.14)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            name(t),
                            maxLines: 1,
                            style: AppText.body(
                              size: 14,
                              weight: t == at
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              height: 1.1,
                              color: t == at ? p.ink : p.inkMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Overview: the number, the key points, behind the news, what it means.
class _Overview extends StatelessWidget {
  const _Overview({required this.pill, required this.desk, required this.body});

  final Pill pill;
  final NewsDesk desk;
  final TextStyle body;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final NewsScene s = pill.scene! as NewsScene;
    final NewsPanel lead = s.panels.first;
    // The number the story turns on, set large: not for the world desk,
    // whose numbers are too often of the dead, nor for a story whose card
    // needs no number.
    final bool figure =
        lead.hasFigure && !NewsPaper.isWorld(pill) && pill.numeracy > 0;
    final NewsPanel? meaning = s.then == null && s.panels.length > 2
        ? s.panels[2]
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (figure) ...[
          const SizedBox(height: 18),
          _Figure(panel: lead, color: desk.mark(context)),
        ],
        if (s.points.isNotEmpty) ...[
          const _Gap(),
          _Label(l.newsKeyPoints),
          const SizedBox(height: 12),
          for (final String point in s.points)
            _Point(text: point, color: desk.mark(context), style: body),
        ],
        const _Gap(),
        _Label(l.newsBehind),
        const SizedBox(height: 12),
        Text(
          pill.question,
          style: AppText.display(
            size: 21,
            weight: FontWeight.w500,
            height: 1.28,
            spacing: -0.3,
            color: p.ink,
          ),
        ),
        const SizedBox(height: 12),
        Text(pill.answer, style: body),
        // The step's name is the page's own, in the reader's language like
        // every other on it: the story's words name it in English.
        if (s.then case final NewsThen then) ...[
          const _Gap(),
          _Label(l.newsHappenedBefore),
          const SizedBox(height: 12),
          _Then(then: then, color: desk.mark(context)),
        ] else if (meaning != null) ...[
          const _Gap(),
          _Label(
            meaning.label.toLowerCase().contains('for you')
                ? l.newsMeansForYou
                : l.newsMeans,
          ),
          const SizedBox(height: 10),
          Text(meaning.text, style: body),
        ],
      ],
    );
  }
}

/// Explain simply: the story for a reader new to it; on a paper written
/// before it, the answer behind the news.
class _Simply extends StatelessWidget {
  const _Simply({required this.pill, required this.body});

  final Pill pill;
  final TextStyle body;

  @override
  Widget build(BuildContext context) {
    final NewsScene s = pill.scene! as NewsScene;
    return Padding(
      padding: const EdgeInsets.only(top: 26),
      child: Text(
        s.simply.isNotEmpty ? s.simply : pill.answer,
        style: AppText.display(
          size: 21,
          weight: FontWeight.w400,
          height: 1.42,
          spacing: -0.2,
          color: context.p.ink,
        ),
      ),
    );
  }
}

/// Two sides: each in its own words, side by side and alike.
class _Sides extends StatelessWidget {
  const _Sides({required this.sides});

  final List<NewsSide> sides;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    Widget side(NewsSide side) => Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      decoration: BoxDecoration(
        color: p.surfaceRaised,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            side.who,
            style: AppText.body(
              size: 13.5,
              weight: FontWeight.w700,
              height: 1.3,
              color: p.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            side.view,
            style: AppText.body(
              size: 15,
              height: 1.42,
              color: p.ink.withValues(alpha: 0.86),
            ),
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: side(sides[0])),
            const SizedBox(width: 10),
            Expanded(child: side(sides[1])),
          ],
        ),
      ),
    );
  }
}

/// How we got here: each step's date beside it, on a line of dots, the last
/// (the nearest the news) in the desk's colour.
class _Timeline extends StatelessWidget {
  const _Timeline({required this.steps, required this.color});

  final List<NewsStep> steps;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Column(
      children: [
        for (final (int i, NewsStep step) in steps.indexed)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 70,
                  child: Text(
                    step.when,
                    style: AppText.body(
                      size: 13.5,
                      weight: FontWeight.w600,
                      height: 1.4,
                      color: i == steps.length - 1 ? color : p.inkMuted,
                    ),
                  ),
                ),
                SizedBox(
                  width: 22,
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      if (i < steps.length - 1)
                        Positioned(
                          top: 8,
                          bottom: 0,
                          child: Container(width: 1, color: p.lineStrong),
                        ),
                      if (i > 0)
                        Positioned(
                          top: 0,
                          height: 8,
                          child: Container(width: 1, color: p.lineStrong),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i == steps.length - 1 ? color : p.surface,
                            border: Border.all(color: color, width: 1.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      step.text,
                      style: AppText.body(
                        size: 15,
                        height: 1.4,
                        color: p.ink.withValues(alpha: 0.88),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// One report the story was made from, as a chip with its outlet's name,
/// opened in the browser.
class _SourceChip extends StatelessWidget {
  const _SourceChip({super.key, required this.source, required this.onTap});

  final NewsSource source;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Semantics(
      link: true,
      label: '${source.outlet}: ${source.title}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: p.surfaceRaised,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: p.line),
          ),
          child: Text(
            source.outlet,
            style: AppText.body(
              size: 13.5,
              weight: FontWeight.w600,
              height: 1.2,
              color: p.ink.withValues(alpha: 0.88),
            ),
          ),
        ),
      ),
    );
  }
}

/// More stories like this? Less or More, quiet, at the very foot.
class _MoreLess extends StatefulWidget {
  const _MoreLess({required this.onPick});

  final ValueChanged<bool> onPick;

  @override
  State<_MoreLess> createState() => _MoreLessState();
}

class _MoreLessState extends State<_MoreLess> {
  bool? _picked;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    Widget button(bool more) => Semantics(
      button: true,
      selected: _picked == more,
      child: GestureDetector(
        key: ValueKey(more ? 'news-more' : 'news-less'),
        behavior: HitTestBehavior.opaque,
        onTap: _picked != null
            ? null
            : () {
                setState(() => _picked = more);
                widget.onPick(more);
              },
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: _picked == more ? p.inkMuted : p.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                more ? Icons.add_rounded : Icons.remove_rounded,
                size: 15,
                color: p.inkMuted,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  more ? l.moreLikeThis : l.lessLikeThis,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(size: 13, height: 1.1, color: p.inkMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Column(
      children: [
        Text(
          l.newsMoreLikeThis,
          style: AppText.body(size: 12.5, color: p.inkFaint),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(child: button(false)),
            const SizedBox(width: 10),
            Flexible(child: button(true)),
          ],
        ),
      ],
    );
  }
}

/// The room between two parts of the story.
class _Gap extends StatelessWidget {
  const _Gap();

  @override
  Widget build(BuildContext context) => const SizedBox(height: 34);
}

/// A part's name, in small capitals.
class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: AppText.label(size: 11.5, spacing: 1.2, color: context.p.inkFaint),
  );
}

/// The number the story turns on, and what it is: the first sentence of
/// its step, as the key points under it go on with the rest.
class _Figure extends StatelessWidget {
  const _Figure({required this.panel, required this.color});

  final NewsPanel panel;
  final Color color;

  static final RegExp _sentence = RegExp(r'^(.+?[.!?])(?=\s|$)');

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final String what =
        _sentence.firstMatch(panel.text)?.group(1) ?? panel.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            panel.figure,
            maxLines: 1,
            style: AppText.display(
              size: 56,
              weight: FontWeight.w600,
              height: 1,
              spacing: -1.6,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          what,
          style: AppText.body(
            size: 15.5,
            height: 1.45,
            color: p.ink.withValues(alpha: 0.74),
          ),
        ),
      ],
    );
  }
}

/// One of the key points.
class _Point extends StatelessWidget {
  const _Point({required this.text, required this.color, required this.style});

  final String text;
  final Color color;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final double line = (style.fontSize ?? 16) * (style.height ?? 1.5);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 18,
            height: line,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ),
          ),
          Expanded(child: Text(text, style: style)),
        ],
      ),
    );
  }
}

/// The time it happened before: its year, large, beside that time's news.
class _Then extends StatelessWidget {
  const _Then({required this.then, required this.color});

  final NewsThen then;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${then.year}',
          style: AppText.display(
            size: 34,
            weight: FontWeight.w600,
            height: 1,
            spacing: -0.8,
            color: color,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                then.headline,
                style: AppText.display(
                  size: 18,
                  weight: FontWeight.w600,
                  height: 1.25,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                then.line,
                style: AppText.body(
                  size: 15.5,
                  height: 1.45,
                  color: p.ink.withValues(alpha: 0.74),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// What to keep, and a question to ask yourself: how the cards end.
class _Keep extends StatelessWidget {
  const _Keep({required this.move, required this.ask});

  final String move;
  final String ask;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: BoxDecoration(
        color: p.surfaceRaised,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Label(l.barMoveCaps),
          const SizedBox(height: 10),
          Text(
            move,
            style: AppText.display(
              size: 20,
              weight: FontWeight.w500,
              height: 1.3,
              spacing: -0.2,
              color: p.ink,
            ),
          ),
          if (ask.isNotEmpty) ...[
            const SizedBox(height: 18),
            Container(height: 1, color: p.line),
            const SizedBox(height: 16),
            _Label(l.askYourselfCaps),
            const SizedBox(height: 8),
            Text(
              ask,
              style: AppText.body(
                size: 15.5,
                height: 1.45,
                color: p.ink.withValues(alpha: 0.8),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
