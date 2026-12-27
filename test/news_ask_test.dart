// Ask on a story of the news (widgets/news/news_ask.dart): the panel under
// the story, the button at its foot, and the conversation both open.
//
//   flutter test test/news_ask_test.dart
// With SHOT_ASK=<dir> it also writes the screens, light and dark.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/news_paper.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/paywall_screen.dart';
import 'package:astuto/screens/tune_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/card_ask.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/news/news_ask.dart';
import 'package:astuto/widgets/news/news_story_page.dart';

import 'explore/core_harness.dart' show loadFonts;

/// A story's page as the paper writes it (functions/src/news.ts).
const Map<String, Object?> _page = {
  'summary':
      'A dozen cost a record \$6.23 in March. Farms lost tens of '
      'millions of hens.',
  'points': [
    'The average dozen of eggs in US cities reached a record \$6.23.',
    'When one bird tests positive, the whole flock is culled.',
    'Tens of millions of laying hens were culled in early 2025.',
    42,
  ],
  'sides': [
    {
      'who': 'Egg farmers',
      'view':
          'Culling whole flocks is the only way to stop the disease spreading.',
    },
    {
      'who': 'Shoppers',
      'view': 'Prices doubled in a year for something nobody can do without.',
    },
  ],
  'sources': [
    {
      'outlet': 'BBC News',
      'title': 'Egg prices hit a record as bird flu empties henhouses',
      'link': 'https://www.bbc.co.uk/news/articles/eggs',
    },
    {
      'outlet': 'The Guardian',
      'title': 'Why eggs cost twice what they did',
      'link': 'https://www.theguardian.com/business/eggs',
    },
    {'outlet': 'Nowhere', 'title': 'Not a page', 'link': 'javascript:alert(1)'},
  ],
  'simply':
      'Bird flu is killing many hens, so there are fewer eggs. People '
      'buy them anyway, so the price doubled.',
  'context': [
    {'when': '2022', 'text': 'Bird flu reaches farms across the US.'},
    {'when': 'Mar', 'text': 'A dozen eggs costs a record \$6.23.'},
    {'when': '', 'text': 'A step with no date is left out.'},
  ],
  'at': '2026-11-16T05:00:00Z',
};

Map<String, Object?> _card(
  String id, {
  required String date,
  required String expires,
  String topic = 'economics',
  String headline = 'Egg prices hit a record as bird flu empties henhouses',
  bool world = false,
  int rank = 0,
  Map<String, Object?> page = const {},
}) => {
  'id': id,
  'topic': topic,
  'kind': 'read',
  'difficulty': 'easy',
  'principle': 'none',
  'question': 'Bird flu cost American farms a slice of their hens. Why did the price of eggs double?',
  'answer': 'Because almost nobody stops buying eggs. When one bird in a barn tests positive, the whole flock is culled. Demand barely moved, so a shortfall of under a tenth was settled by price.',
  'move': "When people can't do without something, a small shortage makes a big price.",
  'ask': 'What do I buy whatever it costs?',
  'keywords': ['egg prices', 'bird flu'],
  'era': 'recent',
  'region': 'americas',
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
    'reported': ['BBC News', 'The Guardian', 'DW'],
    'date': date,
    'panels': [
      {
        'label': 'What happened',
        'figure': r'$6.23',
        'text': 'The average dozen of eggs in US cities in March, a record.',
      },
      {
        'label': 'Why',
        'text': 'When one hen tests positive for bird flu, the whole barn is culled.',
      },
      {
        'label': 'What it means for you',
        'text':
            "When buyers can't cut back, a small shortage doubles the price.",
      },
    ],
    'expires': expires,
    'world': world,
    'rank': rank,
    ...page,
  },
  'source': 'BBC News',
  'source_kind': 'news_archive',
  'reference': 'https://www.bbc.co.uk/news/articles/example',
  'written': date,
};

final Map<String, Object?> _fresh = _card(
  'news-2026-11-16-eggs',
  date: '2026-11-16',
  expires: '2099-12-31',
  world: true,
  rank: 1,
  page: _page,
);

const String _answer =
    'Eggs are in almost everything we eat, and few people can do without '
    'them. So when hens are lost, prices move fast and everyone feels it.\n\n'
    'It also shows how thin the margin is: under a tenth fewer eggs was '
    'enough to double the price.';

int _docs = 0;

void _flags(Map<String, Object> flags) => Remote.adopt(
  RemoteConfig.parse(
    jsonEncode({
      'schema': 1,
      'hash': 'news-ask-${_docs++}',
      'app': {'flags': flags},
      'strings': <String, Object?>{},
      'explore': null,
      'looks': null,
    }),
  ),
);

Future<AppState> _app({required bool plus}) async {
  SharedPreferences.setMockInitialValues({
    'knowit.onboarded': true,
    if (plus) 'knowit.plus': true,
    // Asked and answered already (test/ai_words_test.dart asks).
    'knowit.aiWords': true,
  });
  final app = AppState();
  await app.init();
  return app;
}

final String? _shots = Platform.environment['SHOT_ASK'];

Future<void> _shot(WidgetTester tester, String name) async {
  if (_shots == null) return;
  await expectLater(
    find.byType(MaterialApp).first,
    matchesGoldenFile('$_shots/$name.png'),
  );
}

Future<void> _pump(WidgetTester tester, Widget page, Brightness light) async {
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  tester.view.padding = const FakeViewPadding(top: 47 * 3, bottom: 34 * 3);
  tester.view.viewPadding = tester.view.padding;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildAstutoTheme(light),
      home: page,
    ),
  );
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> _settle(WidgetTester tester) async {
  for (int i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(loadFonts);

  final List<(String, String?, int)> asked = [];
  AskResult next = const AskAnswer(_answer);

  setUp(() {
    asked.clear();
    next = const AskAnswer(_answer);
    NewsPaper.reset();
    NewsPaper.clock = () => DateTime(2026, 11, 16, 9);
    NewsPaper.adopt('2026-11-16', [_fresh]);
    CardAsk.story =
        (story, text, {preset, before = const [], required language}) async {
          asked.add((text, preset, before.length));
          await Future<void>.delayed(const Duration(milliseconds: 300));
          return next;
        };
    _flags({'news.ask': true, 'cardAi': true});
  });
  tearDown(() {
    NewsPaper.reset();
    NewsAsk.reader = null;
    Remote.reset();
  });

  NewsStoryPage page() =>
      NewsStoryPage(pill: PillBank.byId('news-2026-11-16-eggs')!);
  final Finder panel = find.byKey(const ValueKey('news-ask-panel'));
  final Finder own = find.byKey(const ValueKey('news-ask'));

  testWidgets('no Ask while the switch is off', (tester) async {
    _flags({'cardAi': true});
    NewsAsk.reader = await _app(plus: true);
    await _pump(tester, page(), Brightness.dark);
    expect(panel, findsNothing);
    expect(own, findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  for (final Brightness light in Brightness.values) {
    testWidgets('a question offered, then one of the reader\'s own that '
        'carries what was said, ${light.name}', (tester) async {
      NewsAsk.reader = await _app(plus: true);
      await _pump(tester, page(), light);
      await tester.ensureVisible(panel);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, 170),
      );
      await _settle(tester);
      await _shot(tester, 'panel-${light.name}');
      await tester.tap(find.byKey(const ValueKey('news-ask-matters')));
      await _settle(tester);
      expect(asked, [('Why does it matter?', 'matters', 0)]);
      expect(find.text(_answer), findsOneWidget);
      await _shot(tester, 'answer-${light.name}');

      await tester.enterText(
        find.byKey(const ValueKey('news-ask-box')),
        'And in Italy?',
      );
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.byKey(const ValueKey('news-ask-send')));
      await _settle(tester);
      expect(asked.last, ('And in Italy?', null, 1));
      expect(find.text(_answer), findsNWidgets(2));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('opened from the foot, empty, ${light.name}', (tester) async {
      NewsAsk.reader = await _app(plus: true);
      await _pump(tester, page(), light);
      await tester.tap(own);
      await _settle(tester);
      expect(asked, isEmpty);
      expect(find.byKey(const ValueKey('news-ask-sheet')), findsOneWidget);
      await _shot(tester, 'empty-${light.name}');
      await tester.pumpWidget(const SizedBox());
    });

    if (_shots != null) {
      testWidgets('the mix, ${light.name}', (tester) async {
        final AppState app = await _app(plus: true);
        await _pump(
          tester,
          TuneScreen(app: app, picked: app.pickedTopics),
          light,
        );
        await _settle(tester);
        final Finder bars = find.byKey(const ValueKey('tune-economics'));
        for (final (String key, double dx) in [
          ('economics', -60.0),
          ('sport', -80.0),
          ('language', -70.0),
          ('space', -20.0),
          ('psychology', -90.0),
          ('food', -110.0),
        ]) {
          final Finder tile = find.byKey(ValueKey('tune-$key'));
          await tester.dragFrom(
            tester.getCenter(tile) + const Offset(60, 0),
            Offset(dx, 0),
          );
        }
        await tester.tap(find.byKey(const ValueKey('tune-music')));
        expect(bars, findsOneWidget);
        await _settle(tester);
        await _shot(tester, 'mix-${light.name}');
        await tester.drag(
          find.byKey(const ValueKey('tune-page')),
          const Offset(0, -520),
        );
        await _settle(tester);
        await _shot(tester, 'mix-parts-${light.name}');
        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  testWidgets('no answer says why, and asks again', (tester) async {
    NewsAsk.reader = await _app(plus: true);
    next = const AskNone(AskWhyNot.later);
    await _pump(tester, page(), Brightness.dark);
    await tester.tap(own);
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('news-ask-next')).last);
    await _settle(tester);
    next = const AskAnswer(_answer);
    await tester.tap(find.byKey(const ValueKey('news-ask-again')));
    await _settle(tester);
    expect(find.text(_answer), findsOneWidget);
    expect(asked, hasLength(2));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('on the free plan a question leads to Astute+, and is not '
      'asked', (tester) async {
    NewsAsk.reader = await _app(plus: false);
    await _pump(tester, page(), Brightness.dark);
    await tester.tap(own);
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('news-ask-matters')).last);
    await _settle(tester);
    expect(find.byType(PaywallScreen), findsOneWidget);
    expect(asked, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });
}
