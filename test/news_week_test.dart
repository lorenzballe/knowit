// The week in news (lib/data/news_week.dart, widgets/news/news_week_page.dart):
// the week's papers grouped into themes, a compact section inside the News
// page, the recap, its one-piece briefing, and the empty and partial weeks.
// Also draws the recap, dark and light, at 402x874 into SHOTS (if set) or
// the scratchpad folder named below.
//
//   flutter test test/news_week_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/news_paper.dart';
import 'package:astuto/data/news_week.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/news/news_today_page.dart';
import 'package:astuto/widgets/news/news_week_page.dart';

const String _shots = String.fromEnvironment(
  'SHOTS',
  defaultValue: '/tmp/claude-0/s/601910392173/scratchpad/shots/news_week',
);

Map<String, Object?> _card(
  String id, {
  required String date,
  required String topic,
  required String headline,
  required String summary,
  bool world = false,
  int rank = 0,
}) => {
  'id': id,
  'topic': topic,
  'kind': 'read',
  'difficulty': 'easy',
  'principle': 'none',
  'question': '$headline?',
  'answer': 'Because of how it works.',
  'move': 'A small cause, a large effect.',
  'ask': 'What does it change for me?',
  'keywords': ['news'],
  'era': 'recent',
  'region': 'global',
  'hook': 'mechanism',
  'mood': 'practical',
  'numeracy': 1,
  'abstraction': 'concrete',
  'shelf_life': 'months',
  'mature': false,
  'language': 'en',
  'figure': 'none',
  'scene': {
    'type': 'news',
    'headline': headline,
    'outlet': 'BBC News',
    'reported': ['BBC News', 'Reuters'],
    'date': date,
    'panels': [
      {'label': 'What happened', 'text': summary},
      {'label': 'Why', 'text': 'Because.'},
      {'label': 'What it means for you', 'text': 'Something.'},
    ],
    'expires': '2099-12-31',
    'world': world,
    'rank': rank,
    'summary': summary,
  },
  'source': 'BBC News',
  'source_kind': 'news_archive',
  'reference': 'https://www.bbc.co.uk/news/articles/example',
  'written': date,
};

final List<Map<String, Object?>> _week = [
  _card(
    'w1',
    date: '2026-12-14',
    topic: 'world',
    world: true,
    rank: 1,
    headline: 'Ceasefire talks resume in Geneva after a week of strikes',
    summary:
        'Envoys from both sides met for the first time in a month. '
        'A deal on prisoners is close.',
  ),
  _card(
    'w2',
    date: '2026-12-12',
    topic: 'world',
    world: true,
    rank: 1,
    headline: 'Floods force 200,000 from their homes in southern Brazil',
    summary:
        'Three days of rain broke two dams. The army is flying in '
        'supplies.',
  ),
  _card(
    'w3',
    date: '2026-12-10',
    topic: 'world',
    world: true,
    rank: 2,
    headline: 'EU agrees on a common asylum procedure',
    summary: 'Claims will be decided at the border within twelve weeks.',
  ),
  _card(
    'e1',
    date: '2026-12-14',
    topic: 'economics',
    rank: 2,
    headline: 'Central bank holds rates as inflation cools to 2.4%',
    summary:
        'Prices rose more slowly for a third month. Mortgages may '
        'get cheaper in spring.',
  ),
  _card(
    'e2',
    date: '2026-12-11',
    topic: 'economics',
    rank: 1,
    headline: 'Egg prices fall back as flocks recover',
    summary: 'A dozen now costs less than a year ago.',
  ),
  _card(
    's1',
    date: '2026-12-13',
    topic: 'science',
    rank: 1,
    headline: 'A new antibiotic class clears resistant infections in mice',
    summary: 'It breaks the outer wall bacteria use to keep drugs out.',
  ),
  _card(
    's2',
    date: '2026-12-09',
    topic: 'science',
    rank: 3,
    headline: 'Webb spots water vapour on a rocky world',
    summary:
        'The planet is forty light years away and a little bigger '
        'than Earth.',
  ),
  _card(
    't1',
    date: '2026-12-12',
    topic: 'technology',
    rank: 2,
    headline: 'Phones in Europe must take a replaceable battery by 2027',
    summary:
        'Makers have two years to redesign. Repairs should get '
        'cheaper.',
  ),
  _card(
    'old',
    date: '2026-11-30',
    topic: 'economics',
    rank: 1,
    headline: 'Too old for the week',
    summary: 'Left out.',
  ),
];

DateTime _now() => DateTime(2026, 12, 14, 9);

Widget _host(Widget home, {Brightness b = Brightness.dark}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: buildAstutoTheme(b),
  home: home,
);

Future<void> _loadFonts() async {
  for (final family in ['Fraunces', 'Figtree']) {
    final loader = FontLoader(family)
      ..addFont(rootBundle.load('assets/fonts/$family.ttf'));
    await loader.load();
  }
}

Future<void> _shot(WidgetTester tester, String name) async {
  final RenderRepaintBoundary rb = tester.renderObject(
    find.byKey(const ValueKey('shot')),
  );
  await tester.runAsync(() async {
    final ui.Image img = await rb.toImage(pixelRatio: 3);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory(_shots).createSync(recursive: true);
    File('$_shots/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    NewsPaper.reset();
    NewsPaper.clock = _now;
  });
  tearDown(NewsPaper.reset);

  test('the week: the last seven days, grouped into themes, the biggest '
      'desk first, each a paragraph of its stories\' first lines', () {
    NewsPaper.adopt('2026-12-14', _week);
    final NewsWeek w = NewsWeek.current();
    expect(w.stories.map((p) => p.id), isNot(contains('old')));
    expect(w.stories, hasLength(8));
    expect(w.themes, hasLength(4));
    expect(w.themes.first.desk, NewsPaper.worldDesk);
    expect(w.themes[1].total, 2);
    final NewsTheme world = w.themes.first;
    expect(world.total, 3);
    expect(world.stories.first.id, anyOf('w1', 'w2'));
    expect(world.stories, hasLength(3));
    final String w1 = NewsWeek.takeaway(
      world.stories.firstWhere((p) => p.id == 'w1'),
    );
    expect(w1, contains('Envoys from both sides met'));
    expect(w1, isNot(contains('A deal on prisoners')));
    expect(w.top.first.id, 'w1');
    expect(w.top, hasLength(3));
    expect(w.days, hasLength(6));
    expect(w.isPartial, isFalse);
    final String spoken = w.spoken(
      NewsWeekWords(intro: 'Hello.', outro: 'Bye.', nameOf: (d) => d),
    );
    expect(spoken, startsWith('Hello.'));
    expect(spoken, endsWith('Bye.'));
    expect(spoken, contains('Webb spots water vapour'));
  });

  test('a thin week is partial; no news is empty', () {
    NewsPaper.adopt('2026-12-14', [_week.first]);
    final NewsWeek w = NewsWeek.current();
    expect(w.isPartial, isTrue);
    expect(w.days, hasLength(1));
    expect(NewsWeek.of(const []).isEmpty, isTrue);
    expect(NewsWeek.firstSentence('One. Two.'), 'One.');
    expect(NewsWeek.firstSentence('No end'), 'No end');
  });

  testWidgets('the News page has a compact This week section that opens the '
      'recap; Listen plays the whole recap as one piece', (tester) async {
    NewsPaper.adopt('2026-12-14', _week);
    final List<String> heard = [];
    final was = newsListenWeek;
    newsListenWeek = (w, text, title) => heard.add(text);
    addTearDown(() => newsListenWeek = was);
    tester.view.physicalSize = const Size(402, 2400) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_host(NewsTodayPage(isRead: (_) => false)));
    await tester.pump();
    final Finder section = find.byKey(const ValueKey('news-week-section'));
    await tester.scrollUntilVisible(
      section,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('This week'), findsOneWidget);
    await tester.tap(section);
    await tester.pumpAndSettle();
    expect(find.byType(NewsWeekPage), findsOneWidget);
    expect(find.byKey(const ValueKey('news-week-title')), findsOneWidget);
    expect(find.byKey(const ValueKey('news-week-theme-world')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('news-week-listen')));
    expect(heard, hasLength(1));
    expect(heard.single, startsWith('Your week in the news.'));
    expect(heard.single, contains('Egg prices fall back'));
  });

  testWidgets('an empty week says so quietly; the section is not shown', (
    tester,
  ) async {
    await tester.pumpWidget(_host(NewsWeekPage(isRead: (_) => false)));
    expect(find.byKey(const ValueKey('news-week-empty')), findsOneWidget);
    expect(find.text('Your week is still being written'), findsOneWidget);
    await tester.pumpWidget(_host(NewsTodayPage(isRead: (_) => false)));
    expect(find.byKey(const ValueKey('news-week-section')), findsNothing);
  });

  group('screenshots', () {
    setUpAll(_loadFonts);
    for (final Brightness b in Brightness.values) {
      final String mode = b == Brightness.dark ? 'dark' : 'light';
      Future<void> frame(WidgetTester tester, Widget page) async {
        tester.view.physicalSize = const Size(402, 874) * 3;
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          RepaintBoundary(
            key: const ValueKey('shot'),
            child: _host(page, b: b),
          ),
        );
        await tester.pumpAndSettle();
      }

      testWidgets('recap $mode', (tester) async {
        NewsPaper.adopt('2026-12-14', _week);
        await frame(tester, NewsWeekPage(isRead: (p) => p.id == 'e2'));
        await _shot(tester, 'recap_top_$mode');
        await tester.drag(
          find.byKey(const ValueKey('news-week')),
          const Offset(0, -700),
        );
        await tester.pumpAndSettle();
        await _shot(tester, 'recap_themes_$mode');
      });

      testWidgets('partial $mode', (tester) async {
        NewsPaper.adopt('2026-12-14', _week.take(1).toList()..add(_week[3]));
        await frame(tester, NewsWeekPage(isRead: (_) => false));
        await _shot(tester, 'recap_partial_$mode');
      });

      testWidgets('empty $mode', (tester) async {
        await frame(tester, NewsWeekPage(isRead: (_) => false));
        await _shot(tester, 'recap_empty_$mode');
      });

      testWidgets('section $mode', (tester) async {
        NewsPaper.adopt('2026-12-14', _week);
        await frame(tester, NewsTodayPage(isRead: (_) => false));
        final Finder section = find.byKey(const ValueKey('news-week-section'));
        await tester.scrollUntilVisible(
          section,
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
        await tester.pumpAndSettle();
        await _shot(tester, 'section_$mode');
      });
    }
  });
}
