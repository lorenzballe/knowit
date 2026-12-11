// The news proposal, in one picture (docs/explore/NEWS.md): three phones
// side by side, 390 by 844 each, at night.
//
//   1. Explore with the news as a row of story cards to swipe ("Today in the
//      world"): the real news-today block, look `pager`, fed the fixture
//      paper (tool/news/paper.json).
//   2. A story's front: the real story page (lib/widgets/news/
//      news_story_page.dart), the lead story at its top.
//   3. The back the proposal adds, drawn here and not yet in the app: how we
//      got here (a timeline), where the coverage comes from, and the two sides
//      at their strongest, with the sources counted.
//
//   flutter test tool/news_proposal_shots.dart --update-goldens
//
// Lands at assets/brand/review/news-proposal.png. A camera, not a check: it
// lives outside test/ so CI never runs it.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/news_paper.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/explore/explore_engine.dart';
import 'package:astuto/widgets/news/news_story_page.dart';

import '../test/explore/core_harness.dart';

final DateTime _morning = DateTime.utc(2026, 11, 26, 7, 30);

const Size _phoneSize = Size(390, 844);
const double _gap = 40;
const double _top = 150;
const Size _canvas = Size(390 * 3 + _gap * 4, 844 + _top + 60);

Future<void> _settle(WidgetTester tester, [int frames = 14]) async {
  for (int f = 0; f < frames; f++) {
    await tester.pump(const Duration(milliseconds: 90));
  }
}

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: buildAstutoTheme(Brightness.dark),
  debugShowCheckedModeBanner: false,
  home: home,
);

/// One phone: its own screen, status bar and home bar, rounded.
Widget _phone(Widget home) => Container(
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(46),
    border: Border.all(color: const Color(0xFF2A2A2E), width: 2),
  ),
  child: ClipRRect(
    borderRadius: BorderRadius.circular(44),
    child: SizedBox.fromSize(
      size: _phoneSize,
      child: MediaQuery(
        data: const MediaQueryData(
          size: _phoneSize,
          padding: EdgeInsets.only(top: 47, bottom: 34),
          viewPadding: EdgeInsets.only(top: 47, bottom: 34),
        ),
        child: _app(home),
      ),
    ),
  ),
);

Widget _caption(String n, String title, String line) => SizedBox(
  width: _phoneSize.width,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        '$n  $title',
        style: const TextStyle(
          fontFamily: 'Fraunces',
          fontSize: 26,
          color: Color(0xFFF2EFE8),
          height: 1.1,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        line,
        style: const TextStyle(
          fontFamily: 'Figtree',
          fontSize: 15,
          color: Color(0xFF9C978E),
          height: 1.35,
        ),
      ),
    ],
  ),
);

/// Explore with the news row only.
Widget _explore(AppState app, List<ExploreSection> sections) => Builder(
  builder: (context) {
    final host = CoreHost(app);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(height: MediaQuery.paddingOf(context).top + 16),
          ),
          ExploreSliver(
            host: host,
            slots: exploreSlots(
              context,
              host,
              sections,
              host.app.remoteContext(host.language),
            ),
          ),
          const SliverToBoxAdapter(child: _Listen()),
        ],
      ),
    );
  },
);

/// Proposed under the row: today's five as one listening queue, and the
/// tuner by subject.
class _Listen extends StatelessWidget {
  const _Listen();

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    Widget chip(String t) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.lineStrong),
      ),
      child: Text(
        t,
        style: TextStyle(fontFamily: 'Figtree', fontSize: 13.5, color: p.ink),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(10, 10, 18, 10),
            decoration: BoxDecoration(
              color: p.surfaceRaised,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: p.line),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: p.ink,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: p.surface,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Listen to today\'s five',
                        style: TextStyle(
                          fontFamily: 'Figtree',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: p.ink,
                        ),
                      ),
                      Text(
                        '6 min · next: AI fears drag Wall Street',
                        style: TextStyle(
                          fontFamily: 'Figtree',
                          fontSize: 12.5,
                          color: p.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          Text(
            'MOST WRITTEN ABOUT',
            style: TextStyle(
              fontFamily: 'Figtree',
              fontSize: 11.5,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w700,
              color: p.inkFaint,
            ),
          ),
          const SizedBox(height: 8),
          for (final (n, t, k) in const [
            ('1', 'US proposes new tariffs on 14 partners', '7 outlets'),
            (
              '2',
              'Israeli judges doubt the case against Netanyahu',
              '6 outlets',
            ),
            ('3', 'AI fears drag Wall Street lower', '5 outlets'),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 26,
                    child: Text(
                      n,
                      style: TextStyle(
                        fontFamily: 'Fraunces',
                        fontSize: 20,
                        color: p.inkFaint,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t,
                          style: TextStyle(
                            fontFamily: 'Fraunces',
                            fontSize: 16,
                            height: 1.25,
                            color: p.ink,
                          ),
                        ),
                        Text(
                          k,
                          style: TextStyle(
                            fontFamily: 'Figtree',
                            fontSize: 12.5,
                            color: p.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          Text(
            'More or less of these?',
            style: TextStyle(
              fontFamily: 'Figtree',
              fontSize: 13,
              color: p.inkMuted,
            ),
          ),
          const SizedBox(height: 8),
          Row(children: [chip('Less'), const SizedBox(width: 8), chip('More')]),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The proposed back of a story: context, coverage, two sides.

class _Back extends StatelessWidget {
  const _Back({required this.pill});
  final Pill pill;

  static const List<(String, String)> _steps = [
    ('2018', 'First Section 301 duties on Chinese goods'),
    ('Apr 2025', '"Liberation Day": duties on almost every partner'),
    ('2026', 'The Supreme Court strikes those duties down'),
    ('Today', 'New duties proposed, now under Section 301'),
  ];

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final Color accent = kTopics['economics']!.color;
    TextStyle label() => TextStyle(
      fontFamily: 'Figtree',
      fontSize: 11.5,
      letterSpacing: 1.4,
      fontWeight: FontWeight.w700,
      color: p.inkFaint,
    );
    return Scaffold(
      backgroundColor: p.surface,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 47 + 16, 22, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'THE BACK OF THE CARD',
              style: label().copyWith(color: accent),
            ),
            const SizedBox(height: 8),
            Text(
              'Tariffs: how we got here',
              style: TextStyle(
                fontFamily: 'Fraunces',
                fontSize: 27,
                height: 1.12,
                color: p.ink,
              ),
            ),
            const SizedBox(height: 22),
            for (int i = 0; i < _steps.length; i++)
              _Step(
                when: _steps[i].$1,
                what: _steps[i].$2,
                accent: accent,
                last: i == _steps.length - 1,
              ),
            const SizedBox(height: 18),
            Text('WHO REPORTS IT', style: label()),
            const SizedBox(height: 10),
            _Coverage(accent: accent),
            const SizedBox(height: 24),
            Text('TWO SIDES, AT THEIR STRONGEST', style: label()),
            const SizedBox(height: 12),
            const _SideCard(
              who: 'Washington',
              view:
                  'Partners subsidise industry and hold down wages to win '
                  'trade; duties level the field for US workers.',
            ),
            const SizedBox(height: 10),
            const _SideCard(
              who: 'The EU and economists',
              view:
                  'The premise is wrong; tariffs are paid by importers and '
                  'end up in shoppers\' prices.',
            ),
            const SizedBox(height: 18),
            Text(
              'From 7 outlets · every claim checked against them',
              style: TextStyle(
                fontFamily: 'Figtree',
                fontSize: 13,
                color: p.inkMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.when,
    required this.what,
    required this.accent,
    required this.last,
  });
  final String when;
  final String what;
  final Color accent;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 18,
            child: Column(
              children: [
                const SizedBox(height: 4),
                Container(
                  width: last ? 11 : 8,
                  height: last ? 11 : 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: last ? accent : p.surface,
                    border: Border.all(color: accent, width: 1.6),
                  ),
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 1.4,
                      color: accent.withValues(alpha: 0.4),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    when,
                    style: TextStyle(
                      fontFamily: 'Figtree',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: last ? accent : p.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    what,
                    style: TextStyle(
                      fontFamily: 'Figtree',
                      fontSize: 15,
                      height: 1.3,
                      color: p.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Where the story's reports come from, by region: a bar, not a left/right
/// verdict on outlets.
class _Coverage extends StatelessWidget {
  const _Coverage({required this.accent});
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    const parts = [('Europe', 4), ('UK', 1), ('US', 1), ('Middle East', 1)];
    final shades = [
      accent,
      accent.withValues(alpha: 0.7),
      accent.withValues(alpha: 0.48),
      accent.withValues(alpha: 0.3),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: SizedBox(
            height: 10,
            child: Row(
              children: [
                for (int i = 0; i < parts.length; i++)
                  Expanded(
                    flex: parts[i].$2,
                    child: Container(
                      margin: EdgeInsets.only(
                        right: i == parts.length - 1 ? 0 : 2,
                      ),
                      color: shades[i],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 14,
          runSpacing: 4,
          children: [
            for (int i = 0; i < parts.length; i++)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: shades[i],
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${parts[i].$1} ${parts[i].$2}',
                    style: TextStyle(
                      fontFamily: 'Figtree',
                      fontSize: 13,
                      color: p.inkMuted,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _SideCard extends StatelessWidget {
  const _SideCard({required this.who, required this.view});
  final String who;
  final String view;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 14),
      decoration: BoxDecoration(
        color: p.surfaceRaised,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            who,
            style: TextStyle(
              fontFamily: 'Figtree',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: p.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            view,
            style: TextStyle(
              fontFamily: 'Fraunces',
              fontSize: 15.5,
              height: 1.32,
              color: p.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

void main() {
  late AppState app;

  setUpAll(() async {
    await loadFonts();
    PillBank.fetch = (url) async => null;
    Remote.fetch = (url) async => null;
  });

  setUp(() async {
    final Map<String, Object?> paper = jsonDecode(
      File('tool/news/paper.json').readAsStringSync(),
    ) as Map<String, Object?>;
    // ignore: invalid_use_of_visible_for_testing_member
    NewsPaper.reset();
    NewsPaper.clock = () => _morning;
    NewsPaper.adopt(paper['date'] as String?, paper['cards']! as List<Object?>);
    app = await readyApp({'knowit.pushAsked': true});
  });

  testWidgets('the news proposal', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      final sections = sectionsOf([
        {
          'id': 'news-today',
          'block': 'news-today',
          'look': 'pager',
          'title': {'en': 'Today in the world'},
          'subtitle': {'en': 'Five stories, explained. Swipe for the next.'},
        },
      ]);
      final Pill lead = NewsPaper.front().first;

      final view = tester.view;
      view.physicalSize = _canvas * 2;
      view.devicePixelRatio = 2;
      addTearDown(view.reset);

      Widget column(Widget caption, Widget phone, double left) => Positioned(
        left: left,
        top: 40,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: _top - 40, child: caption),
            phone,
          ],
        ),
      );

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: RepaintBoundary(
            key: const ValueKey('canvas'),
            child: Container(
              color: const Color(0xFF0B0B0D),
              child: Stack(
                children: [
                  column(
                    _caption(
                      '1',
                      'A row in Explore',
                      'Today in the world: the morning\'s stories as cards to swipe.',
                    ),
                    _phone(_explore(app, sections)),
                    _gap,
                  ),
                  column(
                    _caption(
                      '2',
                      'The story card',
                      'What happened, why it matters, the outlets that report it.',
                    ),
                    _phone(NewsStoryPage(pill: lead)),
                    _gap * 2 + _phoneSize.width,
                  ),
                  column(
                    _caption(
                      '3',
                      'Its back (new)',
                      'How we got here, who reports it, both sides at their best.',
                    ),
                    _phone(_Back(pill: lead)),
                    _gap * 3 + _phoneSize.width * 2,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await _settle(tester);
      await expectLater(
        find.byKey(const ValueKey('canvas')),
        matchesGoldenFile('../assets/brand/review/news-proposal.png'),
      );
    } finally {
      debugDefaultTargetPlatformOverride = null;
      // ignore: invalid_use_of_visible_for_testing_member
      NewsPaper.reset();
    }
  });
}
