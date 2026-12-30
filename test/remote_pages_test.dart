// Whole screens and games of ours from the server (lib/remote/remote_pages.dart,
// lib/screens/remote_page_screen.dart, docs/REMOTE.md): what the document may
// say of one, what it can ask the app for and what it is told, the way in and
// the way out, and the colour it puts the whole screen in.
//
//   flutter test test/remote_pages_test.dart
import 'dart:convert';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/paths/act_screen.dart';
import 'package:astuto/paths/path_steps.dart';
import 'package:astuto/paths/paths.dart';
import 'package:astuto/paths/play/stage.dart' show ActFoot;
import 'package:astuto/remote/page_answers.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/remote/remote_pages.dart';
import 'package:astuto/screens/remote_page_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/daily_says.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/ui.dart';
import 'package:astuto/widgets/dress.dart' show standIn;
import 'package:astuto/widgets/web/fake_web_surface.dart';
import 'package:astuto/widgets/web/page_messages.dart';
import 'package:astuto/widgets/web/web_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'explore/core_harness.dart';

typedef Json = Map<String, Object?>;

const String _html =
    '<!doctype html><html><body><script>Astute.ready()</script></body></html>';

Json _page(String id, [Json more = const {}]) => {
  'title': {'en': 'Two squares', 'it': 'Due quadrati'},
  'page': 'remote/screens/$id.html?v=0123456789ab',
  ...more,
};

int _docs = 0;

/// The document of today with [pages] in it, each already on the phone, and
/// whatever else is said.
void _say(Json pages, {Json parts = const {}, Set<String> away = const {}}) {
  Remote.adopt(
    RemoteConfig(
      schema: kRemoteSchema,
      hash: 'pages-${_docs++}',
      parts: {...Remote.embedded.parts, 'pages': pages, ...parts},
    ),
  );
  RemotePages.holdForTest({
    for (final String id in pages.keys)
      if (!away.contains(id)) id: _html,
  });
}

late AppLocalizations _l10n;

Future<Object?> _ask(AppState app, String what, [Json of = const {}]) async {
  Object? given = 'nothing came back';
  await answerPage(
    app,
    _l10n,
    PageAsks(1, what, of, reply: (value) => given = value),
    page: RemotePages.ready('squares'),
  );
  // What a page is handed goes as JSON or does not go.
  return jsonDecode(jsonEncode(given));
}

List<Json> _list(Object? value) => [
  for (final Object? v in value! as List<Object?>) v! as Json,
];

Future<void> _pumpApp(
  WidgetTester tester,
  Widget home, {
  Brightness light = Brightness.dark,
}) async {
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  tester.view.padding = const FakeViewPadding(top: 141, bottom: 102);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildAstutoTheme(light),
      home: home,
    ),
  );
}

Future<void> _settle(WidgetTester tester, [int times = 8]) async {
  for (int i = 0; i < times; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Color _groundOf(WidgetTester tester) =>
    tester.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor!;

void main() {
  setUpAll(() async {
    _l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });
  setUp(() {
    WebSurfaces.debugUse(() => FakeWebSurface());
    FakeWebSurface.reset();
  });
  tearDown(() {
    RemotePages.holdForTest();
    Remote.reset();
    standIn = null;
  });

  group('what the document says of one', () {
    test('a page, its ground and what it asks everybody', () {
      final RemotePage page = RemotePage.read(
        'squares',
        _page('squares', {
          'bar': false,
          'ground': {'light': '#FFB000', 'dark': '#000000'},
          'asks': {'square': 3, 'line': 40, 'disc': 'two'},
        }),
      )!;
      expect(page.bar, isFalse);
      expect(page.light, const Color(0xFFFFB000));
      expect(page.dark, const Color(0xFF000000));
      expect(page.titleIn('it'), 'Due quadrati');
      expect(page.titleIn('pl'), 'Two squares');
      // A question with more answers than anybody can tap is none.
      expect(page.asks, {'square': 3});
    });

    test('a page without an address, or at another site, is none', () {
      expect(RemotePage.read('x', 'page'), isNull);
      expect(RemotePage.read('x', <String, Object?>{'title': 'x'}), isNull);
      expect(
        RemotePage.read('x', _page('x', {'page': 'https://example.com/x'})),
        isNull,
      );
    });

    test('nothing opens it before it is on the phone', () {
      _say({'squares': _page('squares')}, away: {'squares'});
      expect(RemotePages.now.keys, ['squares']);
      expect(RemotePages.ready('squares'), isNull);
      expect(RemotePages.ready(null), isNull);
      RemotePages.holdForTest({'squares': _html});
      expect(RemotePages.ready('squares')?.id, 'squares');
      expect(RemotePages.ready('nowhere'), isNull);
    });

    test('what it asks to have kept is there the next time', () async {
      SharedPreferences.setMockInitialValues({});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      RemotePages.restore(prefs);
      RemotePages.keep('squares', {'best': 7});
      expect(RemotePages.keptBy('squares'), {'best': 7});
      RemotePages.restore(prefs);
      expect(RemotePages.keptBy('squares'), {'best': 7});
      // A page is no place for a book: past 4,000 letters nothing is kept,
      // and what was there stays.
      RemotePages.keep('squares', 'x' * 5000);
      expect(RemotePages.keptBy('squares'), {'best': 7});
    });
  });

  group('what it says', () {
    PageMessage? read(Json raw) => PageMessage.parse(jsonEncode(raw));

    test('the colour of the whole screen, and how long the turn is', () {
      final PageGround ground =
          read({'t': 'ground', 'colour': '#ffb000', 'ms': 140})! as PageGround;
      expect(ground.colour, const Color(0xFFFFB000));
      expect(ground.turn, const Duration(milliseconds: 140));
      final PageGround none =
          read({'t': 'ground', 'colour': 'red', 'ms': 1e9})! as PageGround;
      expect(none.colour, isNull);
      expect(none.turn, const Duration(milliseconds: 1200));
    });

    test('that it is over, and whose the way on is', () {
      expect((read({'t': 'done', 'right': 2})! as PageDone).right, 2);
      expect((read({'t': 'done'})! as PageDone).foot, isTrue);
      expect((read({'t': 'done', 'foot': false})! as PageDone).foot, isFalse);
    });
  });

  group('what it is given', () {
    late AppState app;
    late List<String> cards;

    setUp(() async {
      cards = [
        for (final p in PillBank.live)
          if (p.topic == 'Space') p.id,
      ].take(6).toList();
      _say({
        'squares': _page('squares', {
          'asks': {'square': 3},
        }),
      });
      app = await readyApp({
        'knowit.savedIds': [cards[0], cards[1]],
        'knowit.seenIds': cards.take(3).toList(),
      });
    });

    test(
      'the reader’s cards, the newest first, and no answer unread',
      () async {
        final List<Json> saved = _list(
          await _ask(app, 'cards', {'of': 'saved'}),
        );
        expect([for (final Json c in saved) c['id']], app.savedIds);
        expect(saved.first['subject'], 'space');
        expect(saved.first['colour'], '#2b5cff');
        expect(saved.first['answer'], isNotEmpty);
        final List<Json> fresh = _list(
          await _ask(app, 'cards', {
            'of': 'new',
            'subject': 'space',
            'count': 5,
          }),
        );
        expect(fresh, hasLength(5));
        expect(fresh.every((c) => !c.containsKey('answer')), isTrue);
        expect(fresh.any((c) => app.seenIds.contains(c['id'])), isFalse);
        // Never the whole bank in one breath.
        expect(
          _list(await _ask(app, 'cards', {'of': 'new', 'count': 9999})),
          hasLength(kPageCards),
        );
      },
    );

    test('every subject in the app’s order, with its mark', () async {
      final List<Json> all = _list(await _ask(app, 'subjects'));
      expect([for (final Json s in all) s['id']], kTopicOrder);
      expect(all.every((s) => (s['mark']! as String).isNotEmpty), isTrue);
      final Json space = all.firstWhere((s) => s['id'] == 'space');
      expect(space['name'], 'Space');
      expect(space['read'], 3);
    });

    test('books, courses, paths, and the reader’s own numbers', () async {
      final List<Json> week = _list(await _ask(app, 'books', {'of': 'week'}));
      expect(week, isNotEmpty);
      expect(week.every((b) => b['free'] == true), isTrue);
      expect(_list(await _ask(app, 'books', {'of': 'done'})), isEmpty);
      final List<Json> courses = _list(await _ask(app, 'courses'));
      expect(courses, isNotEmpty);
      expect((courses.first['lessons']! as List<Object?>), isNotEmpty);
      final List<Json> path = _list(
        await _ask(app, 'paths', {'id': everySubjectPath().first.id}),
      );
      expect(path.single['steps'], everySubjectPath().first.steps.length);
      expect(path.single['next'], isNotNull);
      final Json record = (await _ask(app, 'record'))! as Json;
      expect(record['read'], 3);
      expect(record['saved'], 2);
      expect((record['skills']! as List<Object?>), isNotEmpty);
      expect(await _ask(app, 'people'), isA<List<Object?>>());
    });

    test('nothing for what this build does not know', () async {
      expect(await _ask(app, 'weather'), isNull);
      expect(await _ask(app, 'picture', {'card': 'no-such-card'}), isNull);
      expect(await _ask(app, 'picture'), isNull);
    });

    test('what everybody else said, of its own questions only', () async {
      DailySays.useForTest(
        MemorySaysStore({
          DailySays.keyOf('poll', pageAskName('squares', 'square')):
              const SayCounts({0: 60, 2: 40}),
        }),
      );
      final Json said =
          (await _ask(app, 'others', {'id': 'square', 'answer': 2}))! as Json;
      expect(said['n'], greaterThanOrEqualTo(100));
      expect(said['at'], hasLength(3));
      expect(said['enough'], isTrue);
      expect(await _ask(app, 'others', {'id': 'line', 'answer': 0}), isNull);
    });
  });

  group('as a screen', () {
    late AppState app;
    final GlobalKey<NavigatorState> nav = GlobalKey();

    Future<void> open(WidgetTester tester, [Json more = const {}]) async {
      _say({'squares': _page('squares', more)});
      app = await readyApp();
      await _pumpApp(
        tester,
        Navigator(
          key: nav,
          onGenerateRoute: (_) => AstuteRoute<void>(
            builder: (_) => const Scaffold(body: Text('under')),
          ),
        ),
      );
      nav.currentState!.push(
        AstuteRoute<void>(
          builder: (_) => RemotePageScreen(
            app: app,
            page: RemotePages.ready('squares')!,
            from: 'test',
          ),
        ),
      );
      await _settle(tester);
    }

    testWidgets('is told where it is and how far its reader is', (
      tester,
    ) async {
      await open(tester);
      final FakeWebSurface page = FakeWebSurface.made.single;
      expect(page.html, contains('Astute.ready()'));
      final String told = '${page.html}${jsonEncode(page.told)}';
      expect(told, contains('"place":"screen"'));
      expect(told, contains('"streak"'));
      expect(told, isNot(contains('knowit.')));
      expect(find.bySemanticsLabel('Two squares'), findsOneWidget);
    });

    testWidgets('over, and closed, it takes nothing else along', (
      tester,
    ) async {
      await open(tester);
      FakeWebSurface.made.single.say(const PageDone());
      await tester.pump(const Duration(milliseconds: 30));
      FakeWebSurface.made.single.say(const PageClose());
      await _settle(tester);
      expect(find.text('under'), findsOneWidget);
      expect(nav.currentState!.canPop(), isFalse);
    });

    testWidgets('stays, where its own button is the way on', (tester) async {
      await open(tester);
      FakeWebSurface.made.single.say(const PageDone(foot: false));
      await _settle(tester);
      expect(find.text('under'), findsNothing);
      FakeWebSurface.made.single.say(const PageClose());
      await _settle(tester);
      expect(find.text('under'), findsOneWidget);
    });

    testWidgets('puts the screen in its colour, to the edges', (tester) async {
      await open(tester, {
        'ground': {'light': '#FFB000', 'dark': '#FFB000'},
      });
      expect(_groundOf(tester), const Color(0xFFFFB000));
      FakeWebSurface.made.single.say(
        const PageGround(Color(0xFF00E5A0), Duration(milliseconds: 200)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(_groundOf(tester), isNot(const Color(0xFF00E5A0)));
      await _settle(tester, 3);
      expect(_groundOf(tester), const Color(0xFF00E5A0));
      FakeWebSurface.made.single.say(const PageGround(null, Duration.zero));
      await _settle(tester, 2);
      expect(_groundOf(tester), Palette.dark.surface);
    });

    testWidgets('has the app’s own way out unless it draws one', (
      tester,
    ) async {
      await open(tester);
      expect(find.byType(BackCircle), findsOneWidget);
      await tester.tap(find.byType(BackCircle));
      await _settle(tester);
      expect(find.text('under'), findsOneWidget);
      FakeWebSurface.reset();
      await open(tester, {'bar': false});
      expect(find.byType(BackCircle), findsNothing);
    });
  });

  group('in a screen’s place', () {
    Json screens(String name) => {
      'style': {
        'screens': {
          name: {'page': 'squares'},
        },
      },
    };

    Future<void> show(WidgetTester tester, String name) async {
      final AppState app = await readyApp();
      await _pumpApp(
        tester,
        StandIn(app: app, name: name, child: const Text('built')),
      );
      await _settle(tester);
    }

    testWidgets('stands once it is on the phone', (tester) async {
      _say({'squares': _page('squares')}, parts: screens('saved'));
      await show(tester, 'saved');
      expect(find.text('built'), findsNothing);
      expect(FakeWebSurface.made, hasLength(1));
    });

    testWidgets('and until then the build’s own is there', (tester) async {
      _say(
        {'squares': _page('squares')},
        parts: screens('saved'),
        away: {'squares'},
      );
      await show(tester, 'saved');
      expect(find.text('built'), findsOneWidget);
    });

    testWidgets('never where something is bought or changed', (tester) async {
      for (final String name in ['paywall', 'settings', 'gift end']) {
        _say({'squares': _page('squares')}, parts: screens(name));
        await show(tester, name);
        expect(find.text('built'), findsOneWidget, reason: name);
      }
    });
  });

  group('as a step of a path', () {
    late AppState app;

    /// The step this build's own document has: three things to set by eye.
    Future<void> open(WidgetTester tester) async {
      Remote.adopt(Remote.embedded);
      RemotePages.holdForTest({'trust-your-eyes': _html});
      app = await readyApp({'knowit.plus': true});
      final LearnPath path = everySubjectPath().firstWhere(
        (p) => p.steps.whereType<ActStep>().any(
          (s) => s.act.id == 'bo-brain-eyes',
        ),
      );
      await _pumpApp(
        tester,
        ActScreen(
          app: app,
          path: path,
          step: path.steps.whereType<ActStep>().firstWhere(
            (s) => s.act.id == 'bo-brain-eyes',
          ),
        ),
      );
      await _settle(tester);
    }

    FakeWebSurface page() => FakeWebSurface.made.single;

    testWidgets('the whole screen is in the page’s colour, bar and all', (
      tester,
    ) async {
      await open(tester);
      expect(_groundOf(tester), const Color(0xFFFFB000));
      page().say(
        const PageGround(Color(0xFF000000), Duration(milliseconds: 140)),
      );
      await _settle(tester, 4);
      expect(_groundOf(tester), const Color(0xFF000000));
    });

    testWidgets('the app’s own way on comes up when it is over', (
      tester,
    ) async {
      await open(tester);
      // Nothing to press before that, and a page may not leave by itself.
      expect(find.byType(ActFoot), findsNothing);
      page().say(const PageClose());
      await _settle(tester);
      expect(find.byKey(const ValueKey('act-end')), findsNothing);
      page().say(const PageDone());
      await _settle(tester);
      expect(find.byType(ActFoot), findsOneWidget);
    });

    testWidgets('or is the page’s own, and then it leaves', (tester) async {
      await open(tester);
      page().say(const PageAt(3));
      page().say(const PageDone(foot: false));
      await _settle(tester);
      expect(find.byType(ActFoot), findsNothing);
      page().say(const PageClose());
      await _settle(tester, 12);
      expect(find.byKey(const ValueKey('act-end')), findsOneWidget);
      // What stands after every step is the app's own again.
      expect(_groundOf(tester), Palette.dark.surface);
    });
  });
}
