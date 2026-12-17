// Cards published from the server (the `cards` part of the remote document,
// lib/remote/remote_cards.dart): new cards and new versions of the bank's,
// fetched, kept for offline, checked by their hash, falling back to the
// bank's own when anything goes wrong — and cards like any other wherever a
// card's id is used: a day played by hand, a shelf of Explore, a saved card,
// an answer recorded once.
//
//   flutter test test/remote_cards_test.dart
import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/card_json.dart';
import 'package:astuto/data/card_page_store_base.dart';
import 'package:astuto/data/card_pages.dart';
import 'package:astuto/data/explore_mix.dart' show subjectKeyOf;
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/story_day.dart';
import 'package:astuto/explore/blocks/core/shelves.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/remote/remote_cards.dart';
import 'package:astuto/remote/today_plan.dart';
import 'package:astuto/screens/today_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/served.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/full_card_screen.dart';
import 'package:astuto/widgets/today_cover.dart';
import 'package:astuto/widgets/web/card_kit.dart';
import 'package:astuto/widgets/web/card_thumb.dart';
import 'package:astuto/widgets/web/fake_web_surface.dart';
import 'package:astuto/widgets/web/page_messages.dart';
import 'package:astuto/widgets/web/web_surface.dart';

import 'explore/core_harness.dart' show loadFonts;

const String _id = 'space-sunlight-eight-minutes';

const String _page =
    '<!doctype html><html lang="en"><meta charset="utf-8">'
    '<article class="card" id="card" data-topic="space">'
    '<h2 class="q">How old is the sunlight touching your skin right now?</h2>'
    '</article><script>Kit.play.card = async () => {}; Kit.single();</script>';

String _v(String html) =>
    sha256.convert(utf8.encode(html)).toString().substring(0, 12);

String _ref(String id, [String html = _page]) =>
    'remote/$id.html?v=${_v(html)}';

/// A card as the bundler puts it in the document.
Map<String, Object?> _card({
  String id = _id,
  String? page,
  int kit = 2,
  String topic = 'space',
  String question = 'How old is the sunlight touching your skin right now?',
  Map<String, Object?> extra = const {},
}) => {
  'id': id,
  'topic': topic,
  'genre': 'space.stars_and_light',
  'strand': 'space.stars_and_light.looking_back_in_time',
  'kind': 'page',
  'difficulty': 'medium',
  'principle': 'estimation',
  'question': question,
  'answer': 'About 8 minutes and 20 seconds.',
  'move': 'Every look at the sky is a look into the past.',
  'ask': 'What else do I see only as it was, not as it is?',
  'why': 'The same delay grows with distance.',
  'keywords': ['sunlight', 'speed of light', 'light travel time'],
  'era': 'timeless',
  'region': 'none',
  'hook': 'number',
  'mood': 'wonder',
  'numeracy': 2,
  'abstraction': 'concrete',
  'shelf_life': 'evergreen',
  'mature': false,
  'language': 'en',
  'web': {
    'kit': kit,
    'touch': 'taps',
    'label': 'The Sun, the Earth, and a ray of light between them.',
    'page': page ?? _ref(id),
    'bytes': _page.length,
  },
  'source': 'NASA Science, Sun: Facts, 2024',
  ...extra,
};

int _served = 0;

void _serve({List<Object?> cards = const [], Object? today}) => Remote.adopt(
  RemoteConfig.parse(
    jsonEncode({
      'schema': 1,
      'hash': 'remote-cards-${_served++}',
      'app': <String, Object?>{},
      'strings': <String, Object?>{},
      'explore': null,
      'looks': null,
      'today': today,
      'cards': cards.isEmpty ? null : {'cards': cards},
    }),
  ),
);

/// A bank card with a page of its own, to be replaced.
Pill _bankPage() => PillBank.cards.firstWhere(
  (p) => p.web?.page != null && p.place == null && p.book == null,
);

/// The site, as a test sets it: pages by name, and what was asked.
class _Site {
  final Map<String, String> pages = {};
  final List<Uri> asked = [];
  Completer<void>? hold;

  Future<String?> fetch(Uri url) async {
    asked.add(url);
    if (hold != null) await hold!.future;
    final String path = url.path.replaceFirst('/cards/', '');
    return pages[url.hasQuery ? '$path?${url.query}' : path];
  }
}

class _InstantKit extends CardKit {
  @override
  Future<String> page(String html, PageEnv env) => Future.value(html);
}

final DateTime _day = () {
  var d = DateTime(2026, 12, 2, 9);
  while (storyDayOn(d)) {
    d = d.add(const Duration(days: 1));
  }
  return d;
}();

String _key(DateTime d) =>
    '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';

Future<AppState> _open(DateTime at, {Map<String, Object>? prefs}) async {
  SharedPreferences.setMockInitialValues(prefs ?? {'knowit.onboarded': true});
  final AppState app = AppState(clock: () => at);
  await app.init();
  return app;
}

Future<void> _settle() async {
  for (int i = 0; i < 6; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late _Site site;
  late MemoryPageStore store;

  setUpAll(loadFonts);
  setUp(() {
    Remote.reset();
    PillBank.reset();
    RemoteCards.reset();
    site = _Site();
    store = MemoryPageStore();
    CardPages.instance = CardPages(fetch: site.fetch, store: store);
    CardPages.fallbackAfter = const Duration(seconds: 4);
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() {
    RemoteCards.reset();
    Remote.reset();
    PillBank.reset();
  });

  Future<void> install() async {
    RemoteCards.restore(await SharedPreferences.getInstance());
  }

  group('the layer', () {
    test('a new card answers by id and is among the cards met, but is not '
        'dealt unless it says so', () async {
      await install();
      RemoteCards.fetchPages = false;
      _serve(cards: [_card()]);
      final Pill card = PillBank.byId(_id)!;
      expect(card.question, startsWith('How old is the sunlight'));
      expect(card.web!.page, _ref(_id));
      expect(card.web!.remote, isTrue);
      expect(card.hasPage, isTrue);
      expect(PillBank.live.map((p) => p.id), contains(_id));
      expect(PillBank.cards.map((p) => p.id), isNot(contains(_id)));
      expect(PillBank.isRetired(_id), isFalse);

      _serve(
        cards: [
          _card(extra: {'deal': true}),
        ],
      );
      expect(PillBank.cards.map((p) => p.id), contains(_id));
    });

    test('its pictures, taken of its page, show it on the shelves', () async {
      await install();
      RemoteCards.fetchPages = false;
      final Map<String, Object?> card = _card();
      final String v = _v(_page);
      card['web'] = {
        ...card['web']! as Map<String, Object?>,
        'thumbs': {
          'front': 'remote/$_id-front.webp?v=$v',
          'back': 'remote/$_id-back.webp?v=$v',
        },
      };
      _serve(cards: [card]);
      final Pill p = PillBank.byId(_id)!;
      expect(
        CardThumb.urlOf(CardThumb.refOf(p, CardSide.front)!).toString(),
        'https://astutetheapp.com/cards/remote/$_id-front.webp?v=$v',
      );
      expect(CardThumb.has(p, CardSide.back), isTrue);
    });

    test('what this build cannot read is passed over, alone', () async {
      await install();
      RemoteCards.fetchPages = false;
      final Pill own = _bankPage();
      _serve(
        cards: [
          _card(id: 'later-kit-card', kit: kCardKit + 1),
          _card(id: 'no-hash-card', page: 'remote/no-hash-card.html'),
          _card(id: 'bank-page-card', page: 'pages/bank-page-card.html'),
          _card(id: 'other-site', page: 'https://example.com/x.html'),
          _card(id: 'later-topic', topic: 'astrology'),
          _card(id: own.id), // the bank's, not said to replace it
          _card(id: 'nothing-to-replace', extra: {'override': true}),
          'not a card',
          _card(),
        ],
      );
      expect(PillBank.byId(_id), isNotNull);
      for (final String id in [
        'later-kit-card',
        'no-hash-card',
        'bank-page-card',
        'other-site',
        'later-topic',
        'nothing-to-replace',
      ]) {
        expect(PillBank.byId(id), isNull, reason: id);
      }
      expect(PillBank.byId(own.id)!.question, own.question);
    });

    test('a document with no cards, or a part it cannot read, is the bank '
        'as the build has it', () async {
      await install();
      final int before = PillBank.live.length;
      _serve();
      expect(PillBank.live.length, before);
      Remote.adopt(
        RemoteConfig.parse(
          jsonEncode({
            'schema': 1,
            'hash': 'odd',
            'cards': ['what', 'is', 'this'],
          }),
        ),
      );
      expect(PillBank.live.length, before);
      expect(PillBank.layer.isEmpty, isTrue);
    });

    test('no more than the most at once', () async {
      await install();
      RemoteCards.fetchPages = false;
      _serve(
        cards: [
          for (int i = 0; i < kRemoteCardsMost + 5; i++) _card(id: 'card-$i'),
        ],
      );
      expect(PillBank.byId('card-${kRemoteCardsMost - 1}'), isNotNull);
      expect(PillBank.byId('card-$kRemoteCardsMost'), isNull);
    });

    test('a card no longer published still opens where it was kept, and is '
        'offered no more', () async {
      await install();
      RemoteCards.fetchPages = false;
      _serve(cards: [_card()]);
      expect(PillBank.byId(_id), isNotNull);
      _serve();
      expect(PillBank.byId(_id)!.question, startsWith('How old'));
      expect(PillBank.isRetired(_id), isTrue);
      expect(PillBank.live.map((p) => p.id), isNot(contains(_id)));

      // And after a restart, from what the phone kept.
      RemoteCards.reset();
      await install();
      expect(PillBank.byId(_id), isNotNull);
    });
  });

  group('in place of the bank\'s', () {
    test('takes its place once its page is on the phone, in the same place '
        'in every list, with the bank\'s page to fall back on', () async {
      await install();
      final Pill own = _bankPage();
      const String html = '<article class="card">New</article>';
      site.pages[_ref(own.id, html)] = html;
      final Map<String, Object?> card =
          _card(
              id: own.id,
              topic: subjectKeyOf(own),
              question: 'A rewritten question for an old card?',
              page: _ref(own.id, html),
              extra: {'override': true},
            )
            ..remove('genre')
            ..remove('strand');
      final int at = PillBank.cards.indexWhere((p) => p.id == own.id);

      _serve(cards: [card]);
      // Not yet: the page is still on its way.
      expect(PillBank.byId(own.id)!.question, own.question);
      int told = RemoteCards.revision.value;
      await _settle();
      expect(RemoteCards.revision.value, greaterThan(told));
      expect(RemoteCards.ready, contains(_ref(own.id, html)));

      final Pill now = PillBank.byId(own.id)!;
      expect(now.question, 'A rewritten question for an old card?');
      expect(now.web!.fallback!.page, own.web!.page);
      expect(PillBank.cards[at].id, own.id);
      expect(PillBank.cards[at].question, now.question);
      expect(PillBank.live.where((p) => p.id == own.id).single, same(now));
      expect(await CardPages.instance.html(now.web!), html);

      // A restart: in place from the first card dealt.
      told = RemoteCards.revision.value;
      RemoteCards.reset();
      CardPages.instance = CardPages(fetch: site.fetch, store: store);
      await install();
      expect(PillBank.byId(own.id)!.question, now.question);
    });

    test('a page that will not come, or is not what its name promises, or '
        'is slow, shows the bank\'s own', () async {
      final Pill own = _bankPage();
      const String bankHtml = '<article class="card">Old</article>';
      const String newHtml = '<article class="card">New</article>';
      final WebFace face = WebFace(
        page: _ref(own.id, newHtml),
        fallback: WebFace(page: 'pages/${own.id}.html'),
      );
      site.pages['pages/${own.id}.html'] = bankHtml;

      // Not on the site.
      expect(await CardPages.instance.html(face), bankHtml);

      // Something else under its name.
      site.pages[face.page!] = '<article>tampered</article>';
      CardPages.instance.forget();
      expect(await CardPages.instance.html(face), bankHtml);
      await expectLater(
        CardPages.instance.html(WebFace(page: face.page)),
        throwsStateError,
      );

      // Slow: the bank's, and the new one there the next time.
      site.pages[face.page!] = newHtml;
      CardPages.fallbackAfter = const Duration(milliseconds: 20);
      site.hold = Completer<void>();
      expect(await CardPages.instance.html(face), bankHtml);
      site.hold!.complete();
      site.hold = null;
      await _settle();
      expect(await CardPages.instance.html(face), newHtml);
      expect(await store.read(face.page!), newHtml);

      // Kept: offline, it opens.
      site.pages.clear();
      CardPages.instance.forget();
      expect(await CardPages.instance.html(face), newHtml);
    });

    test('kept with today\'s deck, its fallback comes back with it', () {
      final Pill own = _bankPage();
      final Map<String, Object?> json = _card(
        id: own.id,
        extra: {'override': true},
      );
      json['web'] = {
        ...json['web']! as Map<String, Object?>,
        'fallback': webToJson(own.web!, challenge: own.challenge),
      };
      final Pill card = cardFromJson(json);
      final Pill again = cardFromJson(cardToJson(card));
      expect(again.web!.page, card.web!.page);
      expect(again.web!.fallback!.page, own.web!.page);
    });
  });

  group('everywhere a card is', () {
    test('a day played by hand names it, and its answer counts once', () async {
      site.pages[_ref(_id)] = _page;
      _serve(
        cards: [_card()],
        today: {
          'days': [
            {
              'date': _key(_day),
              'cards': [
                {'id': _id, 'present': 'full'},
                {'dealt': true},
                {'dealt': true},
              ],
            },
          ],
        },
      );
      final AppState app = await _open(_day);
      expect(app.plannedDay, isTrue);
      expect(app.todaysDeck.first.id, _id);
      expect(app.presentsToday[_id]!.mode, CardPresent.full);

      final int judged = app.judgements.length;
      await app.recordAnswer(_id, '1|8 minutes', confidence: 80);
      await app.recordAnswer(_id, '0|8 hours', confidence: 90);
      expect(app.answers[_id]!.response, '1|8 minutes');
      expect(app.judgements.length, judged + 1);
      expect(app.judgements.last.correct, isTrue);

      // Saved and liked, it is on the reader's own shelves.
      await app.toggleSaved(_id);
      expect(app.savedIds, contains(_id));
    });

    test('a shelf of Explore by id shows it, and so does the reader\'s '
        'saved', () async {
      RemoteCards.fetchPages = false;
      Served.useForTest(Served());
      _serve(cards: [_card()]);
      SharedPreferences.setMockInitialValues({
        'knowit.onboarded': true,
        'knowit.savedIds': [_id],
      });
      final AppState app = AppState(clock: () => _day);
      await app.init();
      final ExploreShelves shelves = ExploreShelves(app)..begin();
      ExploreSection section(Object? source) => ExploreSection.fromJson({
        'id': 's',
        'block': 'carousel',
        'source': source,
      });
      final Pill first = PillBank.cards.first;
      expect(
        shelves
            .cardsFor(
              section({
                'ids': [_id, first.id],
              }),
            )
            .map((p) => p.id),
        [_id, first.id],
      );
      expect(
        shelves.cardsFor(section({'mine': 'saved'})).map((p) => p.id),
        contains(_id),
      );
    });
  });

  group('on Today', () {
    setUp(() {
      FakeWebSurface.reset();
      WebSurfaces.debugUse(FakeWebSurface.new);
      CardKit.instance = _InstantKit();
    });
    tearDown(() {
      WebSurfaces.debugUse(null);
      CardKit.instance = CardKit();
    });

    testWidgets('a cover, then its page on the whole screen; the page\'s '
        'answer is recorded once, through the app\'s own road', (tester) async {
      site.pages[_ref(_id)] = _page;
      final AppState app = await tester.runAsync(() async {
        _serve(
          cards: [_card()],
          today: {
            'days': [
              {
                'date': _key(_day),
                'cards': [
                  {
                    'id': _id,
                    'present': 'full',
                    'cover': {
                      'kicker': {'en': 'New today'},
                    },
                  },
                  {'dealt': true},
                  {'dealt': true},
                ],
              },
            ],
          },
        );
        final AppState app = await _open(_day);
        await _settle();
        return app;
      }) as AppState;
      tester.view.physicalSize = const Size(402, 874) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(Brightness.dark),
          home: Scaffold(
            body: SafeArea(child: TodayScreen(app: app)),
          ),
        ),
      );
      await _frames(tester, 10);
      expect(find.byType(TodayCover), findsOneWidget);
      expect(find.text('NEW TODAY'), findsWidgets);

      await tester.tap(find.byType(TodayCover));
      await _frames(tester, 10);
      expect(find.byType(FullCardScreen), findsOneWidget);
      await tester.runAsync(_settle);
      await _frames(tester, 6);
      final FakeWebSurface page = FakeWebSurface.made.lastWhere(
        (s) => s.html != null && s.html!.contains('sunlight'),
      );
      expect(page.html, contains('Kit.play.card'));
      // A stray tap does not turn a page, and nothing goes on before it is
      // answered.
      await tester.tapAt(const Offset(201, 300));
      await _frames(tester, 4);
      expect(find.byKey(const ValueKey('full-card-continue')), findsNothing);

      page.say(const PageAnswer(choice: '8 minutes', correct: true, sure: 80));
      await _frames(tester, 4);
      page.say(const PageAnswer(choice: '8 hours', correct: false, sure: 90));
      await _frames(tester, 4);
      expect(app.answers[_id], isNotNull);
      expect(app.judgements.where((j) => j.pillId == _id).length, 1);
      expect(app.judgements.lastWhere((j) => j.pillId == _id).correct, isTrue);

      // Answered, it goes on, read.
      expect(find.byKey(const ValueKey('full-card-continue')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('full-card-continue')));
      await _frames(tester, 20);
      expect(find.byType(FullCardScreen), findsNothing);
      expect(app.todayIndex, 1);
      expect(tester.takeException(), isNull);
    });
  });
}

Future<void> _frames(WidgetTester tester, int n) async {
  for (int i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
