// Astute+ on the first day, behind the server's switch `trial.firstDay`
// (the owner's model, 28 December 2026): after the questions one real card,
// then the offer whole with its way out, then, for the reader who said no or
// whom the store had nothing to offer, the gift of `trial.giftDays` days.
// Held here: the order, who is given the gift, and that its length is the
// one it was given for, on every phone, whatever the server says after.
//
//   flutter test test/first_day_model_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/analytics.dart';
import 'package:astuto/data/daily.dart' show dealDay;
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/main.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/crafting_screen.dart';
import 'package:astuto/screens/first_card_screen.dart';
import 'package:astuto/screens/paywall_screen.dart';
import 'package:astuto/screens/purchase_success_screen.dart';
import 'package:astuto/screens/today_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/state/first_offers.dart';
import 'package:astuto/state/gift.dart';
import 'package:astuto/sync/reader_snapshot.dart';
import 'package:astuto/sync/subscription.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/pill_card_stack.dart';

import 'past_the_light.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// The year as the owner sets it, with two weeks free.
Offering _onSale() {
  const context = PresentedOfferingContext('default', null, null);
  const year = Package(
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
    context,
  );
  return const Offering('default', '', {}, [year], annual: year);
}

EntitlementInfo _trial() => EntitlementInfo(
  kPlusEntitlement,
  true,
  true,
  DateTime.now().toUtc().toIso8601String(),
  DateTime.now().toUtc().toIso8601String(),
  'com.astuto.app.plus.yearly',
  true,
  periodType: PeriodType.trial,
  expirationDate: DateTime.now()
      .add(const Duration(days: 14))
      .toUtc()
      .toIso8601String(),
);

class _Store extends Subscription {
  _Store() : super(keyOverride: '');

  int buys = 0;

  @override
  Future<PurchaseOutcome> buy(Package package) async {
    buys += 1;
    holdForTest(_trial());
    return PurchaseOutcome.bought;
  }
}

int _docs = 0;

/// The server's word: the first day's model on, over the one before it,
/// which stays set for the builds that know nothing else.
void _server({bool firstDay = true, int? days = 7, int light = 3400}) =>
    Remote.adopt(
      RemoteConfig.parse(
        jsonEncode({
          'schema': 1,
          'hash': 'first-day-${_docs++}',
          'app': {
            'flags': {
              'trial.firstDay': firstDay,
              'trial.firstRun': true,
              'trial.late': true,
              'trial.reverse': true,
              'offer.firstWeek': true,
            },
            'tunables': {
              'trial.giftDays': ?days,
              'trial.offerDay': 2,
              'trial.giftDay': 7,
              'onboarding.magicMs': light,
            },
          },
          'strings': <String, Object?>{},
          'explore': null,
          'looks': null,
        }),
      ),
    );

class _Said implements AnalyticsSink {
  final List<(String, Map<String, Object>)> events = [];

  List<Map<String, Object>> of(String event) => [
    for (final e in events)
      if (e.$1 == event) e.$2,
  ];

  @override
  Future<void> capture(String event, Map<String, Object> properties) async =>
      events.add((event, properties));

  @override
  Object? noSuchMethod(Invocation invocation) => Future<void>.value();
}

Future<void> _loadRealFonts() async {
  const faces = {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
  };
  for (final face in faces.entries) {
    final loader = FontLoader(face.key);
    final bytes = await File(face.value).readAsBytes();
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
    await loader.load();
  }
}

Future<void> _settle(WidgetTester tester, [int frames = 14]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// A fresh install, up to the last question answered.
Future<AppState> _toTheLastAnswer(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  await tester.pumpWidget(const AstutoApp());
  await _settle(tester);
  await tester.tap(find.byKey(const ValueKey('intro-start')));
  await _settle(tester);
  if (find.byKey(const ValueKey('personalize-skip')).evaluate().isNotEmpty) {
    await tester.tap(find.byKey(const ValueKey('personalize-skip')));
    await _settle(tester);
  }
  await tester.tap(find.byKey(const ValueKey('loves-done')));
  await _settle(tester);
  return tester.widget<AstutoRoot>(find.byType(AstutoRoot)).app;
}

Future<void> _throwTheCard(WidgetTester tester) async {
  final Rect deck = tester.getRect(find.byType(PillCardStack));
  await tester.flingFrom(
    Offset(deck.center.dx, deck.top + 90),
    const Offset(-320, 0),
    900,
  );
  await _settle(tester);
}

AppState _make({DateTime Function()? clock}) => AppState(
  hasPermission: () async => true,
  askPermission: () async => true,
  arm: (_) async {},
  disarm: () async {},
  pushWidget: (_) async {},
  clock: clock,
);

final DateTime _first = DateTime(2027, 1, 4);
DateTime _dayOf(int n) =>
    DateTime(_first.year, _first.month, _first.day + n - 1, 10);

/// The app opened on day [n] of a gift begun on [_first].
Future<AppState> _onDay(int n, {Map<String, Object> prefs = const {}}) async {
  SharedPreferences.setMockInitialValues({
    'knowit.onboarded': true,
    'knowit.installedOn': dateKey(_first),
    'knowit.giftFrom': dateKey(_first),
    'knowit.giftGiven': true,
    ...prefs,
  });
  final AppState app = _make(clock: () => _dayOf(n));
  await app.init();
  return app;
}

void main() {
  late _Store store;
  final Subscription before = Subscription.instance;

  setUpAll(_loadRealFonts);

  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(390, 844) * 3;
    view.devicePixelRatio = 3;
    view.padding = const FakeViewPadding(top: 47 * 3, bottom: 34 * 3);
    view.viewPadding = view.padding;
    Remote.reset();
    store = _Store();
    store.answerForTest(offering: _onSale());
    store.holdForTest(null);
    Subscription.useForTest(store);
  });

  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset();
    Subscription.useForTest(before);
    Analytics.useForTest(null);
    Remote.reset();
  });

  group('the first day, in order', () {
    testWidgets('the light, one card, the offer, "Continue for free", seven '
        'days of Astute+, the five', (tester) async {
      final said = _Said();
      Analytics.useForTest(said);
      _server();
      final AppState app = await _toTheLastAnswer(tester);

      expect(find.byType(CraftingScreen), findsOneWidget);
      expect(app.onboarded, isFalse);
      await pastTheLight(tester);

      expect(find.byType(FirstCardScreen), findsOneWidget);
      await _throwTheCard(tester);

      expect(find.byType(TrialOfferScreen), findsOneWidget);
      expect(find.text('€44.99'), findsOneWidget);
      expect(find.text(_en.trialOfferFree).hitTestable(), findsOneWidget);
      expect(app.giftFrom, isNull);
      expect(app.isPlus, isFalse);

      await tester.tap(find.byKey(const ValueKey('trial-offer-free')));
      await _settle(tester);
      expect(find.byType(GiftScreen), findsOneWidget);
      expect(find.text('Astute+ is yours for 7\u00a0days.'), findsOneWidget);
      // The days it was given for, held up as cards, in place of the list
      // the offer gave a moment ago.
      expect(find.byKey(const ValueKey('gift-hand')), findsOneWidget);
      expect(find.byKey(const ValueKey('gift-show')), findsNothing);
      expect(find.byKey(const ValueKey('gift-day-6')), findsOneWidget);
      expect(find.byKey(const ValueKey('gift-day-7')), findsNothing);
      expect(find.text(_en.perkOwnFiveTitle), findsNothing);
      expect(find.text(_en.trialStepDay(8)), findsOneWidget);
      expect(find.textContaining('€'), findsNothing);
      expect(app.giftFrom, dateKey(app.today));
      expect(app.giftDays, 7);
      expect(app.isPlus, isTrue);
      expect(app.paidPlus, isFalse);
      expect(said.of('gift started').single, {
        'days': 7,
        'ends_on': dateKey(app.giftEndsOn!),
      });

      await tester.tap(find.byKey(const ValueKey('gift-start')));
      await _settle(tester);
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(app.onboarded, isTrue);
      expect(app.ownIdsToday, hasLength(kPillsPerDay));
      expect(store.buys, 0);
      // One full page of Astute+ was today's: nothing more is raised.
      expect(app.trialOfferedToday, isTrue);
      expect(firstOfferDue(app, store: store), isNull);
    });

    testWidgets('who starts the trial goes on to the five, and is given '
        'nothing besides', (tester) async {
      _server();
      final AppState app = await _toTheLastAnswer(tester);
      await pastTheLight(tester);
      await _throwTheCard(tester);
      await tester.tap(find.byKey(const ValueKey('trial-offer-start')));
      await _settle(tester, 40);
      expect(find.byType(PurchaseSuccessScreen), findsOneWidget);
      await tester.tap(find.text(_en.letsStart));
      await _settle(tester);

      expect(find.byType(TodayScreen), findsOneWidget);
      expect(find.byType(GiftScreen), findsNothing);
      expect(app.giftFrom, isNull);
      expect(app.paidPlus, isTrue);
      expect(store.buys, 1);
    });

    testWidgets('with nothing to buy in the store the gift comes at once, '
        'and says what it opens', (tester) async {
      _server();
      store = _Store()..holdForTest(null);
      Subscription.useForTest(store);
      final AppState app = await _toTheLastAnswer(tester);
      await pastTheLight(tester);
      expect(find.byType(FirstCardScreen), findsOneWidget);
      await _throwTheCard(tester);

      expect(find.byType(TrialOfferScreen), findsNothing);
      expect(find.byType(GiftScreen), findsOneWidget);
      expect(find.byKey(const ValueKey('gift-show')), findsOneWidget);
      expect(find.byKey(const ValueKey('gift-hand')), findsNothing);
      expect(find.text(_en.perkOwnFiveTitle), findsOneWidget);
      expect(app.giftDays, 7);
      expect(app.trialOfferedOn, isNull);
    });

    testWidgets('no days set, no gift: the offer, then the five', (
      tester,
    ) async {
      _server(days: 0, light: 0);
      final AppState app = await _toTheLastAnswer(tester);
      // And the light left out as well.
      expect(find.byType(CraftingScreen), findsNothing);
      expect(find.byType(FirstCardScreen), findsOneWidget);
      await _throwTheCard(tester);
      await tester.tap(find.byKey(const ValueKey('trial-offer-free')));
      await _settle(tester);
      expect(find.byType(GiftScreen), findsNothing);
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(app.giftFrom, isNull);
      expect(app.isPlus, isFalse);
    });

    testWidgets('switched off, the model before it is back: nothing of '
        'Astute+ in the first run', (tester) async {
      _server(firstDay: false);
      final AppState app = await _toTheLastAnswer(tester);
      await pastTheLight(tester);
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(app.giftFrom, isNull);
      expect(app.trialOfferedOn, isNull);
      expect(app.trialLateOn, isTrue);
    });
  });

  group('how long the gift is', () {
    test('what it was given for: seven days, the free plan on the eighth, '
        'the line in its last two', () async {
      const Map<String, Object> seven = {'knowit.giftDays': 7};
      for (final int n in [1, 6, 7]) {
        final AppState app = await _onDay(n, prefs: seven);
        expect(app.onGift, isTrue, reason: 'day $n');
        expect(app.isPlus, isTrue, reason: 'day $n');
      }
      final AppState eighth = await _onDay(8, prefs: seven);
      expect(eighth.isPlus, isFalse);
      expect(dateKey(eighth.giftEndsOn!), dateKey(_dayOf(8)));
      expect((await _onDay(5, prefs: seven)).giftDaysLeft, isNull);
      expect((await _onDay(6, prefs: seven)).giftDaysLeft, 2);
      expect((await _onDay(7, prefs: seven)).giftDaysLeft, 1);
      expect(eighth.giftDaysLeft, isNull);
    });

    test('the server\'s number after it moves no one\'s end; a gift from '
        'before the number is of fourteen', () async {
      _server(days: 3);
      final AppState seven = await _onDay(5, prefs: {'knowit.giftDays': 7});
      expect(seven.giftDays, 7);
      expect(seven.isPlus, isTrue);
      final AppState old = await _onDay(12);
      expect(old.giftDays, 14);
      expect(old.isPlus, isTrue);
      expect(dateKey(old.giftEndsOn!), dateKey(_dayOf(15)));
    });

    test('given for what the server says that day, and kept', () async {
      _server(days: 10);
      SharedPreferences.setMockInitialValues({});
      final AppState app = _make();
      await app.init();
      expect(giftDue(app, store: store, web: false), isTrue);
      await app.startGift();
      expect(app.giftDays, 10);
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('knowit.giftDays'), 10);
      _server(days: 5);
      final AppState again = _make();
      await again.init();
      expect(again.giftDays, 10);
    });

    test('with none to give, none is due and none starts', () async {
      _server(days: 0);
      SharedPreferences.setMockInitialValues({});
      final AppState app = _make();
      await app.init();
      expect(giftDue(app, store: store, web: false), isFalse);
      await app.startGift();
      expect(app.giftFrom, isNull);
      expect(app.isPlus, isFalse);
    });

    test('the account carries it: a new phone keeps the days the first one '
        'gave', () async {
      const ReaderSnapshot first = ReaderSnapshot(
        giftFrom: '2027-01-04',
        giftDays: 7,
      );
      const ReaderSnapshot second = ReaderSnapshot(
        giftFrom: '2027-01-09',
        giftDays: 10,
      );
      for (final ReaderSnapshot both in [
        mergeSnapshots(first, second),
        mergeSnapshots(second, first),
      ]) {
        expect(both.giftFrom, '2027-01-04');
        expect(both.giftDays, 7);
      }
      final ReaderSnapshot back = ReaderSnapshot.fromJson(
        jsonDecode(jsonEncode(first.toJson())) as Map<String, dynamic>,
      );
      expect(back.giftDays, 7);
      expect(const ReaderSnapshot().toJson().containsKey('giftDays'), isFalse);
      // A gift the account has with no length is one from before it.
      final AppState phone = await _onDay(3, prefs: {'knowit.giftDays': 7});
      expect(phone.giftDays, 7);
      await phone.signOut();
      expect(phone.giftFrom, isNull);
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('knowit.giftDays'), isNull);
    });
  });

  group('and after it', () {
    test('the first days\' page never comes to a reader who had the gift: '
        'the page at its end says the same of the same days', () async {
      _server();
      Map<String, Object> read(int days) => {
        'knowit.completedDates': [
          for (int i = 1; i <= days; i++) dateKey(_dayOf(i)),
        ],
        'knowit.lastCompletionDate': dateKey(_dayOf(days)),
      };
      final AppState gifted = await _onDay(
        9,
        prefs: {'knowit.giftDays': 7, ...read(3)},
      );
      expect(gifted.isPlus, isFalse);
      expect(firstOfferWindow(gifted), isNull);
    });

    test('a reader from before the switch still gets the gift at the end of '
        'their seventh day', () async {
      _server();
      final List<String> days = [
        for (int i = 1; i <= 7; i++) dateKey(_dayOf(i)),
      ];
      // The seventh day's five, read to the end.
      final List<String> five = [
        for (final p in dealDay(date: _dayOf(7)).cards.take(kPillsPerDay)) p.id,
      ];
      Map<String, Object> prefs({String? offered}) => {
        'knowit.todayDate': days.last,
        'knowit.todayDeckIds': five,
        'knowit.todayIndex': five.length,
        'knowit.onboarded': true,
        'knowit.installedOn': dateKey(_first),
        'knowit.completedDates': days,
        'knowit.lastCompletionDate': days.last,
        'knowit.streak': 7,
        'knowit.trialOfferedOn': ?offered,
      };
      SharedPreferences.setMockInitialValues(prefs());
      final AppState app = _make(clock: () => _dayOf(7));
      await app.init();
      expect(app.firstDayOn, isTrue);
      expect(app.todayCompleted, isTrue);
      expect(lateGiftDue(app, store: store, web: false), isTrue);

      // One the first day already asked, and who paid for none and was
      // given none, is not surprised with it a week later.
      SharedPreferences.setMockInitialValues(prefs(offered: days.first));
      final AppState asked = _make(clock: () => _dayOf(7));
      await asked.init();
      expect(lateGiftDue(asked, store: store, web: false), isFalse);
    });
  });

  testWidgets('the gift\'s page holds on the smallest phone, in German, with '
      'the text large, and in both of its forms', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 20);
    tester.view.viewPadding = const FakeViewPadding(top: 20);
    addTearDown(tester.view.reset);
    const Locale de = Locale('de');
    for (final bool offered in [true, false]) {
      for (final double text in [1, 1.6]) {
        _server();
        SharedPreferences.setMockInitialValues({
          if (offered) 'knowit.trialOfferedOn': dateKey(DateTime.now()),
        });
        final AppState app = _make();
        await app.init();
        await tester.pumpWidget(
          MaterialApp(
            key: UniqueKey(),
            locale: de,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: buildAstutoTheme(Brightness.dark),
            home: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(text)),
                child: GiftScreen(app: app, onDone: () {}),
              ),
            ),
          ),
        );
        await _settle(tester);
        expect(tester.takeException(), isNull, reason: '$offered $text');
        expect(
          find.byKey(const ValueKey('gift-start')).hitTestable(),
          findsOneWidget,
        );
      }
    }
  });
}
