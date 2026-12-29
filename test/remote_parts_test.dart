// The parts of each screen, as the server can set them (RemoteParts in
// lib/remote/knobs.dart, the looks of lib/remote/remote_screens.dart): in
// another order, or with some left out, and always as built while the
// document says nothing, or nothing this build can take.
//
//   flutter test test/remote_parts_test.dart
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/daily.dart' show dealDay;
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/debug_flags.dart';
import 'package:astuto/l10n/l10n.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/remote/remote_screens.dart';
import 'package:astuto/screens/paywall_screen.dart';
import 'package:astuto/screens/today_done_view.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/state/debug_looks.dart';
import 'package:astuto/sync/subscription.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/deeper/editorial.dart';
import 'package:astuto/widgets/flip_card.dart';
import 'package:astuto/widgets/profile_top.dart';
import 'package:astuto/widgets/shelf_ask.dart';
import 'package:astuto/widgets/source_foot.dart';

/// The document the server gives: [parts], and the numbers, lists and
/// switches of `app`.
void _serve({
  Map<String, Object?> parts = const {},
  Map<String, Object?> tunables = const {},
  Map<String, Object?> flags = const {},
}) => Remote.adopt(
  RemoteConfig.parse(
    jsonEncode({
      'schema': 1,
      'hash': 'parts',
      'app': {'tunables': tunables, 'flags': flags},
      ...parts,
    }),
  ),
);

String _day(int back) {
  final DateTime now = DateTime.now();
  return dateKey(DateTime(now.year, now.month, now.day - back));
}

/// A reader twelve days in, today's five read.
Future<AppState> _finished({
  bool plus = false,
  Map<String, Object> more = const {},
}) async {
  final List<String> deck = dealDay(
    date: DateTime.now(),
  ).cards.take(kPillsPerDay).map((p) => p.id).toList();
  SharedPreferences.setMockInitialValues({
    'knowit.onboarded': true,
    'knowit.plus': plus,
    'knowit.todayDate': _day(0),
    'knowit.todayDeckIds': deck,
    'knowit.todayIndex': deck.length,
    'knowit.streak': 12,
    'knowit.lastCompletionDate': _day(0),
    'knowit.completedDates': [for (int back = 11; back >= 0; back--) _day(back)],
    'knowit.seenIds': deck,
    ...more,
  });
  final AppState app = AppState();
  await app.init();
  return app;
}

/// A store with a year on sale, two weeks free before it.
Subscription _selling() {
  const Package year = Package(
    r'$rc_annual',
    PackageType.annual,
    StoreProduct(
      'com.astuto.app.plus.yearly',
      'Astute+',
      'Astute+',
      44.99,
      '€44.99',
      'EUR',
      introductoryPrice: IntroductoryPrice(
        0,
        '€0.00',
        'P2W',
        1,
        PeriodUnit.week,
        2,
      ),
    ),
    PresentedOfferingContext('default', null, null),
  );
  return Subscription(keyOverride: '')
    ..answerForTest(
      offering: const Offering('default', '', {}, [year], annual: year),
    )
    ..holdForTest(null);
}

Widget _page(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: buildAstutoTheme(Brightness.dark),
  home: child,
);

void main() {
  setUp(() {
    Remote.reset();
    Remote.fetch = (url) async => null;
    Remote.seedForTest = 'seed-parts';
  });

  tearDown(() {
    Remote.reset();
    TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset();
  });

  void phone(WidgetTester tester, [Size size = const Size(390, 844)]) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
  }

  group('the finished looks', () {
    test('four more are the server\'s, each as built until it says so', () {
      expect(sourceFoot, builtSourceFoot);
      expect(deeperStyle, DeeperStyle.app);
      expect(DebugLooks.profileTopPicked, ProfileTopPick.auto);
      expect(TodayDoneView.head, kDoneHead);
      _serve(
        parts: {
          'looks': {
            'cardFoot': 'b',
            'deeper': 'magazine',
            'profileTop': 'b',
            'doneHead': {'look': 'title'},
          },
        },
      );
      expect(sourceFoot, SourceFoot.stack);
      expect(deeperStyle, DeeperStyle.magazine);
      expect(DebugLooks.profileTopPicked, ProfileTopPick.b);
      expect(TodayDoneView.head, DoneHead.title);
      _serve(
        parts: {
          'looks': {
            'cardFoot': 'e',
            'deeper': 'glossy',
            'profileTop': 3,
            'doneHead': {'look': 'hat'},
          },
        },
      );
      expect(sourceFoot, builtSourceFoot);
      expect(deeperStyle, DeeperStyle.app);
      expect(DebugLooks.profileTopPicked, ProfileTopPick.auto);
      expect(TodayDoneView.head, kDoneHead);
    });

    test('the developer tools\' pick wins over the server\'s', () {
      final bool before = debugToolsOn;
      debugToolsOn = true;
      addTearDown(() {
        debugToolsOn = before;
        DebugLooks.cardFoot.value = null;
        DebugLooks.profileTop.value = ProfileTopPick.auto;
      });
      _serve(
        parts: {
          'looks': {'cardFoot': 'b', 'profileTop': 'b'},
        },
      );
      // Nothing picked with the tools on is the server's.
      expect(DebugLooks.cardFootPicked, CardFootPick.b);
      DebugLooks.cardFoot.value = CardFootPick.c;
      DebugLooks.profileTop.value = ProfileTopPick.c;
      expect(DebugLooks.cardFootPicked, CardFootPick.c);
      expect(DebugLooks.profileTopPicked, ProfileTopPick.c);
    });

    testWidgets('Profile opens on the top the server names', (tester) async {
      final AppState app = await _finished();
      expect(profileTopOf(app), ProfileTop.score);
      _serve(
        parts: {
          'looks': {'profileTop': 'c'},
        },
      );
      expect(profileTopOf(app), ProfileTop.board);
    });
  });

  group('the finished day', () {
    final Finder shelf = find.byKey(const ValueKey('shelf-layer-0'));
    final Finder tomorrow = find.byType(TomorrowLine);
    final Finder ask = find.byType(ShelfAsk);

    Future<void> open(WidgetTester tester) async {
      phone(tester);
      final AppState app = await _finished();
      await tester.pumpWidget(
        _page(
          Scaffold(
            body: SafeArea(
              child: TodayDoneView(
                app: app,
                at: 0,
                onPick: (_) {},
                heading: (line: 'Day 12', aside: null),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    }

    testWidgets('as built, the shelf and under it tomorrow, the ways on and '
        'what is asked', (tester) async {
      await open(tester);
      final double line = tester.getTopLeft(tomorrow).dy;
      expect(tester.getCenter(shelf).dy, lessThan(line));
      expect(line, lessThan(tester.getTopLeft(find.text('Your journey')).dy));
      expect(ask, findsOneWidget);
    });

    testWidgets('in the server\'s order, over the shelf or under it', (
      tester,
    ) async {
      _serve(
        tunables: {
          'done.parts': ['actions', 'shelf', 'tomorrow'],
        },
      );
      await open(tester);
      final Rect journey = tester.getRect(find.text('Your journey'));
      final Rect card = tester.getRect(find.byType(FlipCard));
      expect(journey.bottom, lessThan(card.top), reason: 'nothing covered');
      expect(card.bottom, lessThan(tester.getTopLeft(tomorrow).dy));
      expect(ask, findsNothing, reason: 'left out');
    });

    testWidgets('never without its shelf', (tester) async {
      _serve(
        tunables: {
          'done.parts': ['tomorrow'],
        },
      );
      await open(tester);
      expect(shelf, findsOneWidget);
      expect(tomorrow, findsOneWidget);
      expect(find.text('Your journey'), findsNothing);
    });

    testWidgets('its head as the server picks it, the card under it', (
      tester,
    ) async {
      _serve(
        parts: {
          'looks': {'doneHead': 'title'},
        },
      );
      await open(tester);
      final Rect name = tester.getRect(find.byKey(const ValueKey('shelf-day')));
      expect(
        name.bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(FlipCard)).top),
      );
    });
  });

  group('the paywall', () {
    final Subscription before = Subscription.instance;
    setUp(() => Subscription.useForTest(_selling()));
    tearDown(() => Subscription.useForTest(before));

    Finder part(String name) => find.byKey(ValueKey('paywall-$name'));

    Future<void> open(WidgetTester tester) async {
      phone(tester, const Size(390, 3600));
      final AppState app = await _finished();
      await tester.pumpWidget(
        _page(PaywallScreen(app: app, source: 'see the plans')),
      );
      for (int i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull);
    }

    /// The parts on the page, from the top.
    List<String> standing(WidgetTester tester) => [
      for (final String name in PaywallRemote.under)
        if (part(name).evaluate().isNotEmpty) name,
    ]..sort(
      (a, b) => tester
          .getTopLeft(part(a))
          .dy
          .compareTo(tester.getTopLeft(part(b)).dy),
    );

    testWidgets('as built, everything under the first screen in the build\'s '
        'order', (tester) async {
      await open(tester);
      expect(standing(tester), PaywallRemote.under);
    });

    testWidgets('in the server\'s order, and never without the price, the way '
        'back to a purchase and the terms', (tester) async {
      _serve(
        parts: {
          'paywall': {
            'below': ['faq', 'compare', 'a part of next year'],
          },
        },
      );
      await open(tester);
      expect(standing(tester), ['faq', 'compare']);
      expect(find.textContaining('€44.99'), findsWidgets);
      final AppLocalizations l = lookupAppLocalizations(const Locale('en'));
      expect(find.text(l.restoreShort), findsOneWidget);
      expect(part('terms'), findsOneWidget);
    });

    testWidgets('an empty list is the page as built', (tester) async {
      _serve(
        parts: {
          'paywall': {'below': <String>[]},
        },
      );
      await open(tester);
      expect(standing(tester), PaywallRemote.under);
    });

    test('a review has its stars, its words, its name and its store, or is '
        'passed over', () {
      expect(PaywallRemote.reviews('en'), isEmpty);
      _serve(
        parts: {
          'paywall': {
            'reviews': [
              {
                'stars': 4,
                'quote': {'it': 'x', 'en': 'y'},
                'name': 'N.',
                'store': 'google',
                'original': 'it',
              },
              {'stars': 6, 'quote': 'x', 'name': 'N.', 'store': 'google'},
              {'stars': 5, 'quote': 'x', 'store': 'google'},
              {'stars': 5, 'quote': 'x', 'name': 'N.', 'store': 'amazon'},
              {'stars': 5, 'name': 'N.', 'store': 'apple'},
              'x',
            ],
          },
        },
      );
      final reviews = PaywallRemote.reviews('en');
      expect(reviews, hasLength(1));
      expect(reviews.single.stars, 4);
      expect(reviews.single.quote, 'y');
      expect(PaywallRemote.reviews('it').single.quote, 'x');
      expect(reviews.single.original, 'it');
      expect(reviews.single.placeholder, isFalse);
    });

    testWidgets('a review shows on its own store\'s phones, its store named', (
      tester,
    ) async {
      _serve(
        parts: {
          'paywall': {
            'reviews': [
              {'stars': 5, 'quote': 'x', 'name': 'Left there', 'store': 'google'},
              {'stars': 5, 'quote': 'x', 'name': 'Left here', 'store': 'apple'},
            ],
          },
        },
      );
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        await open(tester);
        expect(find.text('Left here'), findsOneWidget);
        expect(find.text('App Store'), findsOneWidget);
        expect(find.text('Left there'), findsNothing);
        expect(find.text('Google Play'), findsNothing);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('the free days\' offer names the server\'s things, never one '
        'switched off, and the build\'s when none is left', (tester) async {
      final AppLocalizations l = lookupAppLocalizations(const Locale('en'));
      Future<List<String>> said() async {
        phone(tester);
        final AppState app = await _finished();
        await tester.pumpWidget(
          _page(TrialOfferScreen(key: UniqueKey(), app: app, onDone: () {})),
        );
        for (int i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(tester.takeException(), isNull);
        final List<(double, String)> rows = [
          for (final String title in [
            l.perkOwnFiveTitle,
            l.perkAskTitle,
            l.perkShelvesTitle,
            l.perkListenTitle,
            l.perkGapTitle,
            l.perkReadTitle,
          ])
            if (find.text(title).evaluate().isNotEmpty)
              (tester.getTopLeft(find.text(title)).dy, title),
        ]..sort((a, b) => a.$1.compareTo(b.$1));
        return [for (final (_, String title) in rows) title];
      }

      // The answers by Claude are off in these tests: `ask` is not named.
      expect(await said(), [l.perkOwnFiveTitle, l.perkShelvesTitle]);
      _serve(
        tunables: {
          'trial.perks': ['read', 'ask', 'gap', 'five'],
        },
      );
      expect(await said(), [
        l.perkReadTitle,
        l.perkGapTitle,
        l.perkOwnFiveTitle,
      ]);
      _serve(
        tunables: {
          'trial.perks': ['ask', 'listen'],
        },
      );
      expect(await said(), [l.perkOwnFiveTitle, l.perkShelvesTitle]);
    });
  });
}
