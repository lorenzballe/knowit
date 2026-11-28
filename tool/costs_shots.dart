// Photographs what a reader sees when a day's limit is reached (docs/COSTS.md),
// for the owner: Go deeper when what the AI may spend today is spent for
// everybody, the answers paused until tomorrow (deeper-paused); Listen's
// sheet when the day's listening is spent (listen-tomorrow); and a book's
// player the same (book-tomorrow). In Italian, at night and on paper, on a
// 390 by 844 iPhone with its notch and home bar; and each in German on the
// 320-wide phone (-de-small), to catch a line that runs over.
//
//   SHOTS=/some/folder LANG_SHOT=it flutter test tool/costs_shots.dart --update-goldens
//
// A camera, not a check: it lives outside test/ so CI never runs it. No
// server: what the server says is made up, and the audio is silent.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/books/book_player.dart';
import 'package:astuto/books/book_player_view.dart';
import 'package:astuto/data/book_summaries.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart' show dateKey;
import 'package:astuto/explore/blocks/core/books_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/listen/listen_audio.dart';
import 'package:astuto/main.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/book_audio_client.dart';
import 'package:astuto/sync/card_ask.dart';
import 'package:astuto/sync/listen_client.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/deeper_sheet.dart';
import 'package:astuto/widgets/web/card_thumb.dart';

import '../test/explore/core_harness.dart' show loadFonts, readyApp;
import '../test/listen/silent_audio.dart';

/// The server's switches the three screens stand behind, on.
void _switchesOn() => Remote.adopt(
  RemoteConfig.parse(
    jsonEncode({
      'schema': 1,
      'hash': 'costs-shots',
      'app': {
        'flags': {'cardAi': true, 'listen': true, 'bookAudio': true},
      },
      'strings': <String, Object?>{},
      'explore': null,
      'looks': null,
    }),
  ),
);

/// A card's picture, from the site's own folder rather than the network.
ImageProvider _local(Uri url) {
  final List<String> path = url.pathSegments;
  final int at = path.indexOf('cards');
  final String rel = at < 0 ? url.path : path.sublist(at + 1).join('/');
  final File file = File('web/cards/$rel');
  return MemoryImage(file.existsSync() ? file.readAsBytesSync() : Uint8List(0));
}

Future<void> _settle(WidgetTester tester, [int frames = 14]) async {
  for (int f = 0; f < frames; f++) {
    await tester.pump(const Duration(milliseconds: 90));
  }
}

/// The phones: the iPhone with its notch and home bar, and the 320-wide one.
enum _Phone { iphone, small }

void _phone(WidgetTester tester, _Phone phone) {
  const double ratio = 3;
  final bool iphone = phone == _Phone.iphone;
  tester.view.physicalSize =
      (iphone ? const Size(390, 844) : const Size(320, 568)) * ratio;
  tester.view.devicePixelRatio = ratio;
  final FakeViewPadding padding = iphone
      ? const FakeViewPadding(top: 47 * ratio, bottom: 34 * ratio)
      : const FakeViewPadding(top: 20 * ratio);
  tester.view.padding = padding;
  tester.view.viewPadding = padding;
  addTearDown(tester.view.reset);
}

void _language(WidgetTester tester, Locale locale) {
  tester.platformDispatcher.localeTestValue = locale;
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocaleTestValue);
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
}

/// Five cards in words from five subjects: a morning on Today.
List<String> _five() => [
  for (final String topic in const [
    'Science',
    'History',
    'Psychology',
    'Space',
    'Economics',
  ])
    PillBank.live
        .firstWhere(
          (p) =>
              p.topic == topic &&
              p.web == null &&
              p.scene == null &&
              p.challenge is NoChallenge &&
              p.question.length < 80,
        )
        .id,
];

/// A reader on Astute+ a few days in, with today's five dealt.
Map<String, Object> _reader(String theme) {
  final DateTime now = DateTime.now();
  String back(int days) =>
      dateKey(DateTime(now.year, now.month, now.day - days));
  final List<String> deck = _five();
  return {
    'knowit.onboarded': true,
    'knowit.plus': true,
    'knowit.theme': theme,
    'knowit.pushAsked': true,
    'knowit.widgetAsked': true,
    'knowit.accountOffered': true,
    'knowit.reviewAsked': true,
    'knowit.goalAsked': true,
    'knowit.placeAsks': 9,
    'knowit.todayDate': back(0),
    'knowit.todayDeckIds': deck,
    'knowit.todayIndex': 0,
    'knowit.streak': 4,
    'knowit.bestStreak': 4,
    'knowit.lastCompletionDate': back(1),
    'knowit.completedDates': [for (int d = 4; d >= 1; d--) back(d)],
    'knowit.seenIds': [deck.first],
    'knowit.pillsRead': 30,
  };
}

/// The card behind Go deeper, as the reader left it.
class _Behind extends StatelessWidget {
  const _Behind({required this.pill});

  final Pill pill;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.p.surface,
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Container(
          decoration: BoxDecoration(
            color: pill.color,
            borderRadius: BorderRadius.circular(34),
          ),
          padding: const EdgeInsets.fromLTRB(28, 26, 28, 26),
          alignment: Alignment.topLeft,
          child: Text(
            pill.question,
            style: AppText.display(
              size: 30,
              weight: FontWeight.w700,
              height: 1.12,
              color: pill.ink,
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  late SilentListenAudio audio;
  final String out = Platform.environment['SHOTS'] ?? 'tool/shots/costs';
  final Locale italian = Locale(Platform.environment['LANG_SHOT'] ?? 'it');
  const Locale german = Locale('de');

  setUpAll(() async {
    await loadFonts();
    CardThumb.image = _local;
    PillBank.fetch = (url) async => null;
  });

  setUp(() {
    _switchesOn();
    audio = SilentListenAudio();
    ListenAudio.make = () => audio;
    // The server, as it answers once the day's limits are reached.
    CardAsk.call = (card, mode, {text = '', required language}) async =>
        const AskNone(AskWhyNot.paused);
    // ignore: invalid_use_of_visible_for_testing_member
    ListenClient.resetForTest();
    ListenClient.reachable = () => true;
    ListenClient.call = (card, {required date, required tz}) async =>
        const ListenNone(ListenWhyNot.tomorrow);
    // ignore: invalid_use_of_visible_for_testing_member
    BookAudioClient.resetForTest();
    BookAudioClient.reachable = () => true;
    BookAudioClient.call = (book, part, {required date, required tz}) async =>
        const BookAudioNone(BookAudioWhyNot.tomorrow);
    // ignore: invalid_use_of_visible_for_testing_member
    BookPlayerRoom.reset();
  });

  tearDown(() async {
    await BookPlayer.stopAll();
    // ignore: invalid_use_of_visible_for_testing_member
    Remote.reset();
    CardAsk.call = (c, m, {text = '', required language}) async =>
        const AskNone(AskWhyNot.later);
    // ignore: invalid_use_of_visible_for_testing_member
    ListenClient.resetForTest();
    // ignore: invalid_use_of_visible_for_testing_member
    BookAudioClient.resetForTest();
    ListenAudio.make = JustAudioListen.new;
    // ignore: invalid_use_of_visible_for_testing_member
    BookPlayerRoom.reset();
  });

  /// The picture, its shadows soft as a phone draws them (the test's own
  /// binding draws them hard), and the app let go before the test ends, so
  /// nothing of it outlives the shot.
  Future<void> take(WidgetTester tester, String name) async {
    expect(tester.takeException(), isNull);
    debugDisableShadows = false;
    try {
      // A frame drawn with them, before it is taken.
      await tester.pump(const Duration(milliseconds: 90));
      await expectLater(
        find.byType(MaterialApp).first,
        matchesGoldenFile('$out/$name.png'),
      );
    } finally {
      await BookPlayer.stopAll();
      await tester.pumpWidget(const SizedBox());
      debugDisableShadows = true;
    }
  }

  // Go deeper on a card with nothing written below it, so Claude would write
  // it: asked to say it simply on a day whose answers are spent.
  Future<void> deeper(
    WidgetTester tester, {
    required String theme,
    required _Phone phone,
    required Locale locale,
  }) async {
    _phone(tester, phone);
    final AppState app = await readyApp({'knowit.plus': true});
    final Pill pill = PillBank.cards.firstWhere(
      (p) => !p.goesDeeper && p.question.length < 70,
    );
    final GlobalKey<NavigatorState> nav = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(
          theme == 'dark' ? Brightness.dark : Brightness.light,
        ),
        debugShowCheckedModeBanner: false,
        home: _Behind(pill: pill),
      ),
    );
    await tester.pump();
    unawaited(showDeeperSheet(nav.currentContext!, app, pill));
    await _settle(tester, 26);
    final AppLocalizations l = await AppLocalizations.delegate.load(locale);
    await tester.tap(find.text(l.deeperSimpleGo));
    await _settle(tester, 20);
    expect(find.text(l.deeperPaused), findsOneWidget);
  }

  // Listen's sheet, opened from Today, on a day whose listening is spent.
  Future<void> listen(
    WidgetTester tester, {
    required String theme,
    required _Phone phone,
    required Locale locale,
  }) async {
    _phone(tester, phone);
    _language(tester, locale);
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues(_reader(theme));
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('listen-entry')));
    await _settle(tester);
    expect(find.byKey(const ValueKey('listen-tomorrow')), findsOneWidget);
  }

  // A book's player, on a day whose listening is spent.
  Future<void> book(
    WidgetTester tester, {
    required String theme,
    required _Phone phone,
    required Locale locale,
  }) async {
    _phone(tester, phone);
    final AppState app = await readyApp({'knowit.plus': true});
    const String weekly = 'the-structure-of-scientific-revolutions';
    final CardBook card = booksOf(
      PillBank.live,
      today: app.today,
    ).firstWhere((b) => b.id == weekly);
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(
          theme == 'dark' ? Brightness.dark : Brightness.light,
        ),
        debugShowCheckedModeBanner: false,
        navigatorKey: BookPlayerRoom.navigator,
        navigatorObservers: [BookPlayerRoom.routes],
        builder: (context, child) =>
            BookPlayerHost(app: app, child: child ?? const SizedBox.shrink()),
        home: BookScreen(app: app, book: card, weekly: weekly),
      ),
    );
    await _settle(tester);
    final BookPlayer player = BookPlayer(
      book: card,
      summary: BookSummaries.instance.inHand(PillBank.summaryOf(weekly)!)!,
      date: dateKey(app.today),
      tz: 60,
      whole: true,
      shelf: app.summaries,
    );
    await BookPlayer.play(player);
    await _settle(tester, 4);
    showBookPlayer(tester.element(find.byType(BookScreen)), app, player);
    await _settle(tester, 14);
    // On a small phone the player's foot is below its parts: scrolled to.
    final Finder said = find.byKey(const ValueKey('book-player-tomorrow'));
    expect(said, findsOneWidget);
    await tester.ensureVisible(said);
    await _settle(tester, 6);
  }

  final Map<
    String,
    Future<void> Function(
      WidgetTester, {
      required String theme,
      required _Phone phone,
      required Locale locale,
    })
  >
  screens = {
    'deeper-paused': deeper,
    'listen-tomorrow': listen,
    'book-tomorrow': book,
  };

  for (final MapEntry<
        String,
        Future<void> Function(
          WidgetTester, {
          required String theme,
          required _Phone phone,
          required Locale locale,
        })
      >
      screen
      in screens.entries) {
    for (final String theme in ['dark', 'light']) {
      testWidgets('${screen.key}-$theme', (tester) async {
        await screen.value(
          tester,
          theme: theme,
          phone: _Phone.iphone,
          locale: italian,
        );
        await take(tester, '${screen.key}-$theme');
      });
    }
    testWidgets('${screen.key}-de-small', (tester) async {
      await screen.value(
        tester,
        theme: 'dark',
        phone: _Phone.small,
        locale: german,
      );
      await take(tester, '${screen.key}-de-small');
    });
  }
}
