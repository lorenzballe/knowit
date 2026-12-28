import 'package:astuto/widgets/time_sheet.dart';
import 'package:flutter/cupertino.dart';

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader, MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/analytics.dart';
import 'package:astuto/data/daily.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/data/topics.dart' show inkOn;
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/main.dart';
import 'package:astuto/models/reminder.dart';
import 'package:astuto/models/trial.dart';
import 'package:astuto/screens/paywall_screen.dart';
import 'package:astuto/screens/profile_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/account.dart';
import 'package:astuto/sync/board.dart';
import 'package:astuto/sync/push.dart';
import 'package:astuto/sync/subscription.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/fit_text.dart';
import 'package:astuto/widgets/pill_card_stack.dart';
import 'package:astuto/widgets/reminder_ask.dart';

import 'profile_settings_door.dart';

/// The question about notifications, asked the app's way: a sheet that asks
/// when, at a quiet moment, before the system's one prompt asks whether —
/// and the warning before a free trial charges, which the sheet can promise.

/// Stands in for the system's prompt: counts the times it is put, and
/// answers yes, with a token.
class _Asker extends Push {
  int asked = 0;

  /// Whether it was refused before: the system answers no at once, and
  /// shows nothing.
  bool refused = false;

  @override
  bool get canAsk => true;

  @override
  Future<String?> ask() async {
    asked++;
    if (refused) {
      allowed = false;
      blocked = true;
      return null;
    }
    return 'token-a';
  }

  @override
  Future<String?> refresh() async => null;
}

/// The store, with nothing behind it but what a test says it holds, and its
/// screen for managing a plan counted rather than opened.
class _Store extends Subscription {
  _Store() : super(keyOverride: '');

  int managed = 0;

  @override
  Future<void> presentCustomerCenter() async => managed++;
}

/// What the app said, kept, so a test can read its measurement back.
class _Said implements AnalyticsSink {
  final List<(String, Map<String, Object>)> events = [];

  Iterable<Map<String, Object>> of(String event) =>
      events.where((e) => e.$1 == event).map((e) => e.$2);

  @override
  Future<void> capture(String event, Map<String, Object> properties) async =>
      events.add((event, properties));

  @override
  Future<void> screen(String name) async {}

  @override
  Future<void> identify(String id, Map<String, Object> properties) async {}

  @override
  Future<void> reset() async {}

  @override
  Future<void> register(String key, Object value) async {}

  @override
  Future<void> setCollecting(bool on) async {}

  @override
  Future<void> setPerson(
    Map<String, Object> set,
    Map<String, Object> setOnce,
  ) async {}

  @override
  Future<void> error(
    Object error,
    StackTrace? stack,
    Map<String, Object> properties,
  ) async {}
}

/// The year on sale, as the store would hand it over: €29,99 and two weeks
/// free.
const String _yearId = 'com.astuto.app.plus.yearly';

Offering _yearOnSale() {
  const context = PresentedOfferingContext('default', null, null);
  final year = Package(
    r'$rc_annual',
    PackageType.annual,
    const StoreProduct(
      _yearId,
      'Astute+',
      'Astute+',
      29.99,
      '€29,99',
      'EUR',
      introductoryPrice: IntroductoryPrice(
        0,
        '€0,00',
        'P2W',
        1,
        PeriodUnit.week,
        2,
      ),
    ),
    context,
  );
  return Offering('default', '', const {}, [year], annual: year);
}

/// Astute+ as RevenueCat describes it: in its free trial by default,
/// ending [ends], set to renew.
EntitlementInfo _plus({
  required DateTime ends,
  bool willRenew = true,
  PeriodType period = PeriodType.trial,
  String product = _yearId,
}) => EntitlementInfo(
  kPlusEntitlement,
  true,
  willRenew,
  DateTime.now().toUtc().toIso8601String(),
  DateTime.now().toUtc().toIso8601String(),
  product,
  true,
  periodType: period,
  expirationDate: ends.toUtc().toIso8601String(),
);

final Finder _sheet = find.byKey(const ValueKey('reminder-ask'));

/// The time the notification at the head of the sheet comes at, as written
/// where the phone says "now".
String? _previewTime(WidgetTester tester) => tester
    .widget<Text>(find.byKey(const ValueKey('reminder-preview-time')))
    .data;

String _key(DateTime d) => dateKey(d);

DateTime _daysFromToday(int days) {
  final DateTime now = DateTime.now();
  return DateTime(now.year, now.month, now.day + days);
}

/// An install past the first run, on the free plan.
Map<String, Object> _installed() => {
  'knowit.onboarded': true,
  'knowit.plus': false,
};

/// A reader back for a second day: yesterday's five were read and kept.
Map<String, Object> _readYesterday() => {
  'knowit.streak': 1,
  'knowit.bestStreak': 1,
  'knowit.lastCompletionDate': _key(_daysFromToday(-1)),
  'knowit.completedDates': [_key(_daysFromToday(-1))],
};

/// Today's five, already read: the app opens on the finished day.
Map<String, Object> _todayRead() => {
  'knowit.todayDate': _key(DateTime.now()),
  'knowit.todayDeckIds': dealDay(date: DateTime.now()).cards
      .map((p) => p.id)
      .toList(),
  'knowit.todayIndex': 5,
};

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Throws the card on top of the deck, from its question.
Future<void> _throw(WidgetTester tester) async {
  final Rect deck = tester.getRect(find.byType(PillCardStack));
  await tester.flingFrom(
    Offset(deck.center.dx, deck.top + 90),
    const Offset(-320, 0),
    900,
  );
  await _settle(tester);
}

/// Long enough for the sheet's beat and its rise, frame by frame: what
/// starts the beat — a route closing, the shelf coming up — happens in a
/// frame, and one long jump of the clock would start it only at the end.
Future<void> _wait(WidgetTester tester, {int seconds = 3}) async {
  for (var i = 0; i < seconds * 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await _settle(tester);
}

/// The home-screen widgets' channel, answered as a phone with none placed.
/// The app listens to the store only once it has asked about them, and a
/// channel nobody answers is a question that never comes back under test.
void _noWidgets(WidgetTester tester) {
  const channel = MethodChannel('astut/widget');
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    channel,
    (call) async => call.method == 'installed' ? const <Object?>[] : null,
  );
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
}

/// The app's state, read off the tabs — which may be under a pushed screen.
AppState _appOf(WidgetTester tester) => tester
    .widget<AstutoShell>(find.byType(AstutoShell, skipOffstage: false))
    .app;

/// An app with the platform stood in for: what it was asked to arm, and
/// whether the system lets it notify.
({AppState app, List<List<Reminder>> armed}) _bare({
  bool granted = true,
  Map<String, Object> prefs = const {},
}) {
  SharedPreferences.setMockInitialValues({..._installed(), ...prefs});
  final armed = <List<Reminder>>[];
  final app = AppState(
    hasPermission: () async => granted,
    askPermission: () async => granted,
    arm: (plan) async => armed.add(plan),
    disarm: () async => armed.add(const []),
  );
  return (app: app, armed: armed);
}

Reminder? _warningIn(List<Reminder> plan) =>
    plan.where((r) => r.id == AppState.kTrialWarningId).firstOrNull;

void main() {
  late _Asker asker;
  late _Said said;

  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(402, 874) * 3;
    view.devicePixelRatio = 3;
    asker = _Asker();
    Push.useForTest(asker);
    said = _Said();
    Analytics.useForTest(said);
  });

  tearDown(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
    Push.useForTest(Push());
    Analytics.useForTest(null);
    Subscription.useForTest(Subscription());
  });

  group('on the first day', () {
    testWidgets('the five are read and the day celebrated: the question is '
        'offered there, and if passed over, not put again that evening', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      for (var i = 0; i < 5; i++) {
        await _throw(tester);
      }
      // The first day's celebration (test/first_day_test.dart) offers the
      // reminder: the first day finished is the moment, never the start.
      await _settle(tester);
      expect(find.byKey(const ValueKey('first-day')), findsOneWidget);
      expect(find.byKey(const ValueKey('first-day-remind')), findsOneWidget);
      expect(asker.asked, 0, reason: 'nothing asked at the start');
      await tester.tap(find.byKey(const ValueKey('first-day-close')));
      await _settle(tester);
      await _throw(tester);
      expect(_appOf(tester).dayClosed, isTrue);
      expect(find.byType(PillCardStack), findsNothing);
      await _wait(tester, seconds: 6);
      // Passed over there: the evening has asked its two things, the
      // reminder and the card after the fifth. The sheet is still due, and
      // comes with the next finished day.
      expect(_sheet, findsNothing);
      expect(asker.asked, 0);
      expect(_appOf(tester).shouldOfferAccount, isFalse);
      expect(_appOf(tester).shouldAskForPush, isTrue);
    });
  });

  group('back for another day, once it is finished', () {
    testWidgets('the sheet comes instead of the system\'s prompt, once the '
        'card after the fifth is off the table', (tester) async {
      SharedPreferences.setMockInitialValues({
        ..._installed(),
        ..._readYesterday(),
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);

      for (var i = 0; i < 5; i++) {
        await _throw(tester);
      }
      // The day is finished, and the evening's offer is on the table: no
      // question over it, and nothing of the system's spent.
      expect(_appOf(tester).dayClosed, isTrue);
      expect(find.byKey(const ValueKey('magic-card')), findsOneWidget);
      await _wait(tester);
      expect(_sheet, findsNothing);
      expect(asker.asked, 0);

      // Thrown, the shelf comes up — and a beat later, the sheet.
      await _throw(tester);
      expect(find.byType(PillCardStack), findsNothing);
      await _wait(tester);
      expect(_sheet, findsOneWidget);
      expect(find.text('Your five, right on time'), findsOneWidget);
      expect(find.text('Turn on'), findsOneWidget);
      expect(find.text('Not now'), findsOneWidget);
      // No trial, so no word of one.
      expect(find.byKey(const ValueKey('reminder-ask-trial')), findsNothing);
      expect(asker.asked, 0, reason: 'the system is not asked yet');
      // Started on the time today's first card was read at, and said so.
      final int startedAt = _appOf(tester).usualReadMinute!;
      expect(said.of('push preprompt shown'), [
        {
          'reason': 'day done',
          'starts_on': reminderTimeFor(startedAt),
          'from_habit': true,
        },
      ]);
      expect(said.of('push permission asked'), isEmpty);
    });

    testWidgets('not over the paywall that card opens either, nor until the '
        'card is thrown', (tester) async {
      SharedPreferences.setMockInitialValues({
        ..._installed(),
        ..._readYesterday(),
        // One of its evenings to offer Astute+ (lib/state/sixth_line.dart).
        'knowit.sixthEvening': '${_key(DateTime.now())}|1',
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      for (var i = 0; i < 5; i++) {
        await _throw(tester);
      }

      // The card after the fifth, taken up on its offer.
      await tester.tap(find.text('Try 14 days free'));
      await _settle(tester);
      expect(find.byType(PaywallScreen), findsOneWidget);
      await _wait(tester);
      expect(_sheet, findsNothing);

      // Closed without the trial: the card is back on the table, so still
      // nothing, until it is thrown.
      await tester.tap(
        find.descendant(
          of: find.byType(PaywallScreen),
          matching: find.byIcon(Icons.close_rounded),
        ),
      );
      await _wait(tester);
      expect(find.byType(PaywallScreen), findsNothing);
      expect(_sheet, findsNothing);

      await _throw(tester);
      await _wait(tester);
      expect(_sheet, findsOneWidget);
    });

    testWidgets('a time chosen is kept, and then the system is asked, once', (
      tester,
    ) async {
      // The day was read on an earlier launch: this one opens on the shelf,
      // which is the day's moment too.
      SharedPreferences.setMockInitialValues({
        ..._installed(),
        ..._todayRead(),
        'knowit.streak': 2,
        'knowit.lastCompletionDate': _key(DateTime.now()),
        'knowit.completedDates': [
          _key(_daysFromToday(-1)),
          _key(DateTime.now()),
        ],
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _wait(tester);
      expect(_sheet, findsOneWidget);

      // The notification at the head of the sheet comes at the time the
      // reminder is already set to; it can be moved in Profile.
      expect(_previewTime(tester), '8:00 AM');

      await tester.tap(find.byKey(const ValueKey('reminder-yes')));
      await _settle(tester);

      expect(_sheet, findsNothing);
      expect(asker.asked, 1);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('knowit.notifyHour'), '08:00');
      expect(prefs.getBool('knowit.pushAsked'), isTrue);
      expect(prefs.getStringList('knowit.pushTokens'), ['token-a']);
      expect(said.of('push preprompt answered'), [
        {'choice': '08:00'},
      ]);
      expect(said.of('push permission asked'), hasLength(1));
      expect(said.of('push permission answered'), [
        {'granted': true, 'blocked': false},
      ]);

      // Asked is asked: the sheet does not come again.
      await _wait(tester);
      expect(_sheet, findsNothing);
      expect(asker.asked, 1);
    });

    testWidgets('refused before, so the phone shows nothing: the way to its '
        'settings is offered', (tester) async {
      SharedPreferences.setMockInitialValues({
        ..._installed(),
        ..._todayRead(),
        'knowit.lastCompletionDate': _key(DateTime.now()),
        'knowit.completedDates': [
          _key(_daysFromToday(-1)),
          _key(DateTime.now()),
        ],
      });
      asker.refused = true;
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _wait(tester);
      await tester.tap(find.byKey(const ValueKey('reminder-yes')));
      await _settle(tester);
      expect(asker.asked, 1);
      expect(find.text('Notifications are off for Astute'), findsOneWidget);
      expect(find.text('Open Settings'), findsOneWidget);
      if (Platform.environment['SHOT_OFF'] case final String out) {
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(Uri.file(out)),
        );
      }
    });

    testWidgets('a time of the reader\'s own is shown, and kept', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        ..._installed(),
        ..._todayRead(),
        'knowit.notifyHour': '07:15',
        'knowit.lastCompletionDate': _key(DateTime.now()),
        'knowit.completedDates': [
          _key(_daysFromToday(-1)),
          _key(DateTime.now()),
        ],
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _wait(tester);

      expect(_previewTime(tester), '7:15 AM');
      await tester.tap(find.byKey(const ValueKey('reminder-yes')));
      await _settle(tester);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('knowit.notifyHour'), '07:15');
      expect(said.of('push preprompt answered'), [
        {'choice': '07:15'},
      ]);
      expect(asker.asked, 1);
    });
  });

  group('the time it starts on', () {
    test('just before the reader would open the app anyway', () {
      for (final (String reads, String at) in [
        ('21:10', '20:30'),
        ('20:20', '20:30'),
        ('21:30', '20:30'),
        ('07:50', '08:00'),
        ('08:45', '08:00'),
        ('08:00', '08:00'),
        ('07:10', '07:00'),
        ('12:40', '12:30'),
        ('13:20', '12:30'),
        ('16:05', '16:00'),
        ('21:50', '21:45'),
        ('23:10', '23:00'),
      ]) {
        final List<int> hm = reads.split(':').map(int.parse).toList();
        expect(reminderTimeFor(hm[0] * 60 + hm[1]), at, reason: reads);
      }
    });

    test('the time the first card of each day was read at, kept', () async {
      SharedPreferences.setMockInitialValues(_installed());
      final DateTime at = DateTime(2026, 10, 20, 21, 40);
      final app = AppState(
        clock: () => at,
        hasPermission: () async => false,
        askPermission: () async => false,
        arm: (_) async {},
        disarm: () async {},
        pushWidget: (_) async {},
      );
      await app.init();
      expect(app.usualReadMinute, isNull);
      await app.advance();
      await app.advance();
      expect(app.readStarts, {'2026-10-20': 21 * 60 + 40});
      expect(app.usualReadMinute, 21 * 60 + 40);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('knowit.readStarts'), '{"2026-10-20":1300}');
    });

    test('the day\'s own at first, then the middle of the last five, the '
        'small hours counted with the night before', () async {
      Future<int?> usual(Map<String, int> starts) async {
        final state = _bare(
          prefs: {
            'knowit.readStarts':
                '{${[for (final e in starts.entries) '"${e.key}":${e.value}'].join(',')}}',
          },
        ).app;
        await state.init();
        return state.usualReadMinute;
      }

      expect(
        await usual({'2026-10-19': 8 * 60, '2026-10-20': 21 * 60}),
        21 * 60,
      );
      expect(
        await usual({
          '2026-10-14': 7 * 60,
          '2026-10-15': 22 * 60,
          '2026-10-16': 21 * 60,
          '2026-10-17': 21 * 60 + 30,
          '2026-10-18': 13 * 60,
          '2026-10-19': 20 * 60 + 50,
        }),
        21 * 60,
      );
      expect(
        await usual({
          '2026-10-18': 23 * 60 + 50,
          '2026-10-19': 30,
          '2026-10-20': 50,
        }),
        30,
      );
    });

    Future<void> open(WidgetTester tester, AppState app) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(Brightness.dark),
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: ReminderAsk(app: app),
            ),
          ),
        ),
      );
      await _settle(tester);
    }

    bool chosen(WidgetTester tester, String key) => tester
        .widget<Semantics>(
          find
              .descendant(
                of: find.byKey(ValueKey(key)),
                matching: find.byType(Semantics),
              )
              .first,
        )
        .properties
        .selected!;

    testWidgets('an evening reader\'s sheet starts on the evening, and says '
        'why', (tester) async {
      final AppState app = _bare(
        prefs: {
          'knowit.readStarts':
              '{"${_key(_daysFromToday(-1))}":1260,"${_key(DateTime.now())}":1275}',
        },
      ).app;
      await app.init();
      await open(tester, app);
      expect(chosen(tester, 'reminder-at-20:30'), isTrue);
      expect(chosen(tester, 'reminder-at-08:00'), isFalse);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('reminder-at-20:30')),
          matching: find.text('When you usually read'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a late reader\'s, on their own time', (tester) async {
      final AppState app = _bare(
        prefs: {
          'knowit.readStarts':
              '{"${_key(_daysFromToday(-1))}":1300,"${_key(DateTime.now())}":1310}',
        },
      ).app;
      await app.init();
      await open(tester, app);
      expect(chosen(tester, 'reminder-at-own'), isTrue);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('reminder-at-own')),
          matching: find.text('9:45 PM'),
        ),
        findsOneWidget,
      );
      expect(_previewTime(tester), '9:45 PM');
      expect(find.text('When you usually read'), findsOneWidget);
    });

    testWidgets('a time the reader picked wins over the habit', (tester) async {
      final AppState app = _bare(
        prefs: {
          'knowit.notifyHour': '12:30',
          'knowit.readStarts': '{"${_key(DateTime.now())}":1310}',
        },
      ).app;
      await app.init();
      await open(tester, app);
      expect(chosen(tester, 'reminder-at-12:30'), isTrue);
      expect(find.text('When you usually read'), findsNothing);
    });
  });

  group('the time, moved from the profile', () {
    Future<void> open(WidgetTester tester, AppState app) async {
      tester.view.physicalSize = const Size(402, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(Brightness.dark),
          // The app's root rebuilds the tabs whenever the state moves.
          home: Scaffold(
            body: ListenableBuilder(
              listenable: app,
              builder: (_, _) => ProfileScreen(
                app: app,
                account: Account(
                  uidOverride: 'me',
                  boardsOverride: MemoryBoardStore(),
                ),
                onSignedOut: () {},
              ),
            ),
          ),
        ),
      );
      await _settle(tester);
      // The nudge is on the page behind the gear.
      await openProfileSettings(tester);
    }

    testWidgets('a tap on it opens the clock, and the time picked is kept', (
      tester,
    ) async {
      final t = _bare(prefs: {'knowit.pushAsked': true});
      await t.app.init();
      await open(tester, t.app);
      expect(find.text('Every day at 8:00 AM'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('nudge-time')));
      await _settle(tester);
      expect(find.byType(TimeSheet), findsOneWidget);
      await _pickOnSheet(tester, 9, 15);

      expect(t.app.notifyTime, '09:15');
      expect(t.app.notifyTimeChosen, isTrue);
      expect(find.text('Daily nudge moved to 9:15 AM.'), findsOneWidget);
      expect(find.text('Every day at 9:15 AM'), findsOneWidget);
      // Armed for the new time.
      expect(t.armed.last.where((r) => r.when.hour == 9), isNotEmpty);
    });

    testWidgets('not while the nudge is off', (tester) async {
      final t = _bare(prefs: {'knowit.notifications': false});
      await t.app.init();
      await open(tester, t.app);
      await tester.tap(find.byKey(const ValueKey('nudge-time')));
      await _settle(tester);
      expect(find.byType(TimeSheet), findsNothing);
    });
  });

  group('"Not now"', () {
    testWidgets('spends nothing of the system\'s', (tester) async {
      SharedPreferences.setMockInitialValues({
        ..._installed(),
        ..._todayRead(),
        'knowit.lastCompletionDate': _key(DateTime.now()),
        'knowit.completedDates': [
          _key(_daysFromToday(-1)),
          _key(DateTime.now()),
        ],
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _wait(tester);
      await tester.tap(find.byKey(const ValueKey('reminder-not-now')));
      await _settle(tester);

      expect(_sheet, findsNothing);
      expect(asker.asked, 0);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('knowit.pushAsked'), isNot(isTrue));
      expect(prefs.getInt('knowit.pushDeferrals'), 1);
      expect(prefs.getString('knowit.pushDeferredAfter'), _key(DateTime.now()));
      expect(said.of('push preprompt answered'), [
        {'choice': 'not now'},
      ]);

      // Not again today, however long the shelf is looked at.
      await _wait(tester, seconds: 6);
      expect(_sheet, findsNothing);
    });

    for (final (int ago, bool again) in [(2, false), (3, true)]) {
      testWidgets('said $ago days ago, with today read: '
          '${again ? 'it comes back' : 'not yet'}', (tester) async {
        SharedPreferences.setMockInitialValues({
          ..._installed(),
          ..._todayRead(),
          'knowit.lastCompletionDate': _key(DateTime.now()),
          'knowit.completedDates': [
            _key(_daysFromToday(-ago)),
            _key(DateTime.now()),
          ],
          'knowit.pushDeferrals': 1,
          'knowit.pushDeferredAfter': _key(_daysFromToday(-ago)),
        });
        await tester.pumpWidget(const AstutoApp());
        await _settle(tester);
        await _wait(tester, seconds: again ? 3 : 6);
        expect(_sheet, again ? findsOneWidget : findsNothing);
        expect(asker.asked, 0);
      });
    }

    testWidgets('and stops after the third', (tester) async {
      SharedPreferences.setMockInitialValues({
        ..._installed(),
        ..._todayRead(),
        'knowit.lastCompletionDate': _key(DateTime.now()),
        'knowit.completedDates': [
          _key(_daysFromToday(-1)),
          _key(DateTime.now()),
        ],
        'knowit.pushDeferrals': 3,
        'knowit.pushDeferredAfter': _key(_daysFromToday(-3)),
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _wait(tester, seconds: 6);
      expect(_sheet, findsNothing);
      expect(asker.asked, 0);
    });

    test('waits three days, three times at most', () async {
      final String today = _key(DateTime.now());
      final String yesterday = _key(_daysFromToday(-1));
      String ago(int days) => _key(_daysFromToday(-days));
      Future<AppState> app(Map<String, Object> prefs) async {
        final state = _bare(prefs: prefs).app;
        await state.init();
        return state;
      }

      final AppState fresh = await app({
        'knowit.lastCompletionDate': today,
        'knowit.completedDates': [yesterday, today],
      });
      expect(fresh.shouldAskForPush, isTrue);
      await fresh.notedPushDeferred();
      expect(fresh.pushDeferrals, 1);
      expect(fresh.pushDeferredOn, today);
      expect(fresh.shouldAskForPush, isFalse, reason: 'not the same day');

      // The first, and twice more, each a day finished three days on.
      for (final (int said, bool again) in [(1, true), (2, true), (3, false)]) {
        final AppState later = await app({
          'knowit.lastCompletionDate': today,
          'knowit.completedDates': [ago(3), today],
          'knowit.pushDeferrals': said,
          'knowit.pushDeferredAfter': ago(3),
        });
        expect(later.shouldAskForPush, again, reason: '$said said');
      }
      final AppState soon = await app({
        'knowit.lastCompletionDate': today,
        'knowit.completedDates': [ago(2), today],
        'knowit.pushDeferrals': 1,
        'knowit.pushDeferredAfter': ago(2),
      });
      expect(soon.shouldAskForPush, isFalse, reason: 'two days is not three');

      // Said on the first day, on the sheet a trial brings: it waits as
      // long, and for a day finished.
      final AppState early = await app({
        'knowit.pushDeferrals': 1,
        'knowit.pushDeferredAfter': ago(3),
        'knowit.completedDates': [ago(3)],
        'knowit.lastCompletionDate': ago(3),
      });
      expect(early.shouldAskForPush, isFalse);
      final AppState thenRead = await app({
        'knowit.pushDeferrals': 1,
        'knowit.pushDeferredAfter': ago(3),
        'knowit.lastCompletionDate': today,
        'knowit.completedDates': [ago(3), today],
      });
      expect(thenRead.shouldAskForPush, isTrue);

      // A reader who switched the nudge off has answered already.
      final AppState off = await app({
        'knowit.notifications': false,
        'knowit.lastCompletionDate': today,
        'knowit.completedDates': [yesterday, today],
      });
      expect(off.shouldAskForPush, isFalse);
    });

    test('on the first day once the five are finished, never before', () async {
      final String today = _key(DateTime.now());
      final String yesterday = _key(_daysFromToday(-1));
      Future<AppState> app(Map<String, Object> prefs) async {
        final state = _bare(prefs: prefs).app;
        await state.init();
        return state;
      }

      // Nothing finished yet: not asked at the start.
      final AppState fresh = await app(const {});
      expect(fresh.shouldAskForPush, isFalse);

      // The first five, finished: asked (the account still waits).
      final AppState first = await app({
        'knowit.lastCompletionDate': today,
        'knowit.completedDates': [today],
      });
      expect(first.cameBack, isFalse);
      expect(first.shouldAskForPush, isTrue);
      expect(first.shouldOfferAccount, isFalse);

      // A card or two yesterday, and today finished: back, so asked.
      final AppState back = await app({
        'knowit.lastCompletionDate': today,
        'knowit.completedDates': [today],
        'knowit.readDays': '{"$yesterday": ["x-1"]}',
      });
      expect(back.cameBack, isTrue);
      expect(back.shouldAskForPush, isTrue);
      expect(back.shouldOfferAccount, isTrue);
    });

    test('is forgotten on signing out, like the prompt itself', () async {
      final state = _bare(
        prefs: {
          'knowit.pushDeferrals': 2,
          'knowit.pushDeferredAfter': '2026-10-01',
        },
      ).app;
      await state.init();
      await state.signOut();
      expect(state.pushDeferrals, 0);
      expect(state.pushDeferredOn, isNull);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('knowit.pushDeferrals'), isNull);
    });
  });

  testWidgets('no rating prompt in the session the sheet rose', (tester) async {
    // A seventh day in a row about to be read, by a reader who said "Not
    // now" three days ago: the sheet is due tonight, and so, by the streak,
    // would the stars be.
    final List<String> six = [
      for (var i = 6; i >= 1; i--) _key(_daysFromToday(-i)),
    ];
    SharedPreferences.setMockInitialValues({
      ..._installed(),
      'knowit.streak': 6,
      'knowit.lastCompletionDate': six.last,
      'knowit.completedDates': six,
      'knowit.pushDeferrals': 1,
      'knowit.pushDeferredAfter': _key(_daysFromToday(-3)),
    });
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);
    for (var i = 0; i < 6; i++) {
      await _throw(tester);
    }
    await _wait(tester);
    expect(_appOf(tester).liveStreak, 7);
    expect(_sheet, findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('reminder-not-now')));
    await _wait(tester);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('knowit.reviewAsked'), isNot(isTrue));

    // The next session may ask: the question about notifications has had
    // its say, on an earlier one.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);
    await _wait(tester);
    expect(_sheet, findsNothing);
    expect(prefs.getBool('knowit.reviewAsked'), isTrue);
  });

  group('the warning before a trial charges', () {
    test('two days before the end, at the reader\'s hour, at the store\'s '
        'price', () async {
      final t = _bare(granted: false, prefs: {'knowit.notifyHour': '19:00'});
      await t.app.init();
      final DateTime now = DateTime.now();
      final DateTime ends = DateTime(now.year, now.month, now.day + 10, 14, 23);
      await t.app.applyTrial(FreeTrial(endsAt: ends, price: '€29,99'));

      final Reminder warning = _warningIn(t.app.reminderPlan(now: now))!;
      expect(warning.when, DateTime(ends.year, ends.month, ends.day - 2, 19));
      expect(warning.title, 'Your Astute+ trial ends in 2 days.');
      expect(
        warning.body,
        'On ${DateFormat.MMMMd('en').format(ends)} your year starts at '
        '€29,99. To keep going, do nothing. To stop: Profile → Manage '
        'subscription.',
      );
      // The daily nudge is still all there beside it.
      expect(t.app.reminderPlan(now: now).where((r) => r.id <= 15), isNotEmpty);
    });

    test('a minute from now when that hour has passed and the trial has '
        'not', () async {
      final t = _bare();
      await t.app.init();
      final DateTime now = DateTime.now();
      final DateTime ends = now.add(const Duration(hours: 30));
      await t.app.applyTrial(FreeTrial(endsAt: ends, price: '€29,99'));

      // Armed the moment the trial was heard of: late, but before the
      // charge, and saying how late.
      final Reminder armed = _warningIn(t.armed.last)!;
      expect(armed.when.difference(now).inSeconds, closeTo(60, 5));
      expect(armed.when.isBefore(ends), isTrue);
      final int left = DateTime.utc(ends.year, ends.month, ends.day)
          .difference(
            DateTime.utc(armed.when.year, armed.when.month, armed.when.day),
          )
          .inDays;
      expect(
        armed.title,
        left == 1
            ? 'Your Astute+ trial ends tomorrow.'
            : 'Your Astute+ trial ends in $left days.',
      );
    });

    test('once given, never again: not at the next launch, nor for a time '
        'changed after it', () async {
      final DateTime now = DateTime.now();
      final DateTime ends = now.add(const Duration(hours: 40));
      String at(DateTime d) => d.toUtc().toIso8601String();
      // Armed an hour ago, for this trial: it has been given.
      final t = _bare(
        prefs: {
          'knowit.trialEnds': at(ends),
          'knowit.trialPrice': '€29,99',
          'knowit.trialWarnedFor': at(ends),
          'knowit.trialWarnedAt': at(now.subtract(const Duration(hours: 1))),
        },
      );
      await t.app.init();
      await Future<void>.delayed(Duration.zero);
      expect(t.app.trial, FreeTrial(endsAt: ends, price: '€29,99'));
      expect(_warningIn(t.armed.last), isNull, reason: 're-armed without it');
      await t.app.setNotifyTime('23:59');
      expect(_warningIn(t.armed.last), isNull);

      // A trial of its own is a warning of its own.
      final DateTime next = now.add(const Duration(days: 20));
      await t.app.applyTrial(FreeTrial(endsAt: next, price: '€29,99'));
      expect(_warningIn(t.armed.last), isNotNull);
    });

    test('absent with no trial, with one that will not renew, one turned '
        'into the year, and one the store has not priced', () async {
      final DateTime ends = DateTime.now().add(const Duration(days: 9));
      final store = _Store()..answerForTest(offering: _yearOnSale());

      final t = _bare(granted: false);
      await t.app.init();
      expect(_warningIn(t.app.reminderPlan()), isNull, reason: 'no trial');

      store.holdForTest(_plus(ends: ends));
      expect(store.trial?.price, '€29,99');
      await t.app.applyTrial(store.trial);
      expect(_warningIn(t.app.reminderPlan()), isNotNull);

      // Cancelled: it runs to its end and charges nothing.
      store.holdForTest(_plus(ends: ends, willRenew: false));
      expect(store.trial, isNull);
      await t.app.applyTrial(store.trial);
      expect(_warningIn(t.app.reminderPlan()), isNull);

      // Turned into the year: nothing left to warn about.
      store.holdForTest(_plus(ends: ends, period: PeriodType.normal));
      expect(store.trial, isNull);

      // A trial of something that is not the year on sale: the warning
      // names the year, so it says nothing rather than something untrue.
      store.holdForTest(_plus(ends: ends, product: 'something.else'));
      expect(store.trial, isNotNull);
      expect(store.trial!.price, isNull);
      await t.app.applyTrial(store.trial);
      expect(_warningIn(t.app.reminderPlan()), isNull);
    });

    test('re-armed whenever the trial moves, kept when the store is slow, '
        'and kept with the nudge off', () async {
      final t = _bare(prefs: {'knowit.notifications': false});
      await t.app.init();
      final DateTime ends = DateTime.now().add(const Duration(days: 9));

      await t.app.applyTrial(FreeTrial(endsAt: ends, price: '€29,99'));
      // The switch is the nudge's: what is armed is the warning, alone.
      expect(t.armed.last.map((r) => r.id), [AppState.kTrialWarningId]);

      // The same trial described before the offering arrived keeps its
      // price, and with it the warning.
      await t.app.applyTrial(FreeTrial(endsAt: ends));
      expect(t.app.trial?.price, '€29,99');

      // Kept on the phone, so a launch with no answer from the store still
      // warns.
      final again = AppState(
        hasPermission: () async => true,
        arm: (_) async {},
        disarm: () async {},
      );
      await again.init();
      expect(again.trial, FreeTrial(endsAt: ends, price: '€29,99'));
      expect(_warningIn(again.reminderPlan()), isNotNull);

      // Cancelled: re-armed without it.
      await t.app.applyTrial(null);
      expect(_warningIn(t.armed.last), isNull);
    });
  });

  group('after a trial starts', () {
    testWidgets('the sheet is offered once the purchase\'s screens close, '
        'with the warning on it', (tester) async {
      final store = _Store()..answerForTest(offering: _yearOnSale());
      Subscription.useForTest(store);
      _noWidgets(tester);
      SharedPreferences.setMockInitialValues({
        ..._installed(),
        ..._readYesterday(),
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);

      // The plans, from the profile, and the store confirming a trial while
      // they are still on screen — as it does under a purchase.
      await tester.tap(find.byKey(const ValueKey('tab-Profile')));
      await _settle(tester);
      await tester.tap(find.text('See the plans'));
      await _settle(tester);
      expect(find.byType(PaywallScreen), findsOneWidget);
      store.holdForTest(
        _plus(ends: DateTime.now().add(const Duration(days: 14))),
      );
      await _wait(tester);
      expect(_appOf(tester).trial, isNotNull);
      expect(_sheet, findsNothing, reason: 'never over the paywall');

      await tester.tap(
        find.descendant(
          of: find.byType(PaywallScreen),
          matching: find.byIcon(Icons.close_rounded),
        ),
      );
      await _wait(tester);
      expect(_sheet, findsOneWidget);
      expect(
        find.text('We’ll remind you two days before your trial ends.'),
        findsOneWidget,
      );
      // No card read yet, so nothing to go by: the default time.
      expect(said.of('push preprompt shown'), [
        {'reason': 'trial', 'starts_on': '08:00', 'from_habit': false},
      ]);

      await tester.tap(find.byKey(const ValueKey('reminder-yes')));
      await _settle(tester);
      expect(asker.asked, 1);
    });
  });

  group('the line on the profile', () {
    Future<AppState> inTrial(Duration left, {bool granted = false}) async {
      final t = _bare(granted: granted);
      await t.app.init();
      await t.app.applyTrial(
        FreeTrial(endsAt: DateTime.now().add(left), price: '€29,99'),
      );
      return t.app;
    }

    test('only in the last two days, and only for a reader no warning '
        'reaches', () async {
      expect(
        (await inTrial(const Duration(days: 5))).trialNoticeDays(),
        isNull,
      );
      expect(
        (await inTrial(const Duration(hours: 47))).trialNoticeDays(),
        isNotNull,
      );
      expect(
        (await inTrial(
          const Duration(hours: 47),
          granted: true,
        )).trialNoticeDays(),
        isNull,
        reason: 'the notification is armed for them',
      );
      final AppState ended = await inTrial(const Duration(hours: -1));
      expect(ended.trialNoticeDays(), isNull);
    });

    Widget host(AppState app) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildAstutoTheme(Brightness.dark),
      home: Scaffold(
        body: ProfileScreen(
          app: app,
          account: Account(
            uidOverride: 'me',
            boardsOverride: MemoryBoardStore(),
          ),
          onSignedOut: () {},
        ),
      ),
    );

    testWidgets('says when, and opens the store\'s own screen', (tester) async {
      final store = _Store();
      Subscription.useForTest(store);
      final DateTime now = DateTime.now();
      final AppState app = await inTrial(
        DateTime(now.year, now.month, now.day + 1, 18).difference(now),
      );
      await tester.pumpWidget(host(app));
      await _settle(tester);

      final Finder notice = find.byKey(const ValueKey('trial-notice'));
      expect(notice, findsOneWidget);
      expect(
        find.text('Your trial ends tomorrow  ·  Manage', findRichText: true),
        findsOneWidget,
      );
      await tester.tap(notice);
      await _settle(tester);
      expect(store.managed, 1);
      expect(
        said.of('manage subscription opened').single['from'],
        'trial notice',
      );
    });

    testWidgets('and is not there earlier in the trial', (tester) async {
      final AppState app = await inTrial(const Duration(days: 6));
      await tester.pumpWidget(host(app));
      await _settle(tester);
      expect(find.byKey(const ValueKey('trial-notice')), findsNothing);
    });
  });

  testWidgets('the sheet and the line fit in every language', (tester) async {
    await tester.runAsync(_loadRealFonts);
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    // Every line the sheet can show: a trial just started, and a time of
    // the reader's own.
    Future<AppState> inTrial(DateTime ends, {String at = '08:30'}) async {
      final AppState app = _bare(
        granted: false,
        prefs: {'knowit.notifyHour': at},
      ).app;
      await app.init();
      await app.applyTrial(FreeTrial(endsAt: ends, price: '€29,99'));
      await app.applyEntitlement(true);
      return app;
    }

    final AppState started = await inTrial(
      DateTime.now().add(const Duration(days: 14)),
      at: '07:15',
    );
    expect(started.warnsBeforeTrialEnds, isTrue);
    // And the note on the time a reader's habit chose: their own, late.
    final AppState habit = _bare(
      prefs: {'knowit.readStarts': '{"${_key(DateTime.now())}":1310}'},
    ).app;
    await habit.init();
    // And every line the profile can: a trial ending tomorrow, with no
    // notifications. Its warning can only come late now, so the sheet no
    // longer promises one two days ahead.
    final DateTime now = DateTime.now();
    final AppState ending = await inTrial(
      DateTime(now.year, now.month, now.day + 1, 18),
    );
    expect(ending.warnsBeforeTrialEnds, isFalse);
    expect(ending.trialWarning(), isNotNull, reason: 'given late, still');

    final findings = <String>[];
    for (final Locale locale in AppLocalizations.supportedLocales) {
      Widget host(Widget child) => MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        home: child,
      );
      await tester.pumpWidget(
        host(
          Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: ReminderAsk(app: started),
            ),
          ),
        ),
      );
      await _settle(tester);
      findings.addAll(_cut(tester).map((s) => '[$locale] sheet: $s'));
      expect(find.byKey(const ValueKey('reminder-ask-trial')), findsOneWidget);

      await tester.pumpWidget(
        host(
          Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: ReminderAsk(app: habit),
            ),
          ),
        ),
      );
      await _settle(tester);
      findings.addAll(_cut(tester).map((s) => '[$locale] habit: $s'));

      await tester.pumpWidget(
        host(
          Scaffold(
            body: ProfileScreen(
              app: ending,
              account: Account(
                uidOverride: 'me',
                boardsOverride: MemoryBoardStore(),
              ),
              onSignedOut: () {},
            ),
          ),
        ),
      );
      await _settle(tester);
      expect(find.byKey(const ValueKey('trial-notice')), findsOneWidget);
      findings.addAll(_cut(tester).map((s) => '[$locale] profile: $s'));
    }
    expect(findings, isEmpty, reason: findings.join('\n'));
  });

  group('the notification at the head of the sheet', () {
    test('lands where the plan puts the first nudge, and says what it '
        'says', () async {
      SharedPreferences.setMockInitialValues(_installed());
      // A Wednesday, at six in the evening: tomorrow is no Monday, so no
      // week's book takes the place of the question.
      final DateTime at = DateTime(2026, 10, 21, 18);
      final app = AppState(
        clock: () => at,
        hasPermission: () async => true,
        askPermission: () async => true,
        arm: (_) async {},
        disarm: () async {},
        pushWidget: (_) async {},
      );
      await app.init();
      // The day still to read: a time still to come lands today, one gone
      // by tomorrow.
      expect(app.firstNudgeAt('19:00', now: at), DateTime(2026, 10, 21, 19));
      expect(app.firstNudgeAt('08:30', now: at), DateTime(2026, 10, 22, 8, 30));
      Future<void> samePlan(String why) async {
        for (final String time in ['08:30', '12:30', '19:00', '21:45']) {
          await app.setNotifyTime(time, quietly: true);
          final Reminder first = app.reminderPlan(now: at).first;
          expect(
            first.when,
            app.firstNudgeAt(time, now: at),
            reason: '$why, $time',
          );
          expect(first.title, 'Your five are ready', reason: '$why, $time');
          expect(
            first.body,
            app.leadOn(first.when).question,
            reason: '$why, $time',
          );
        }
      }

      await samePlan('to read');
      // The day read: tomorrow, whatever the time.
      while (!app.todayCompleted) {
        await app.advance();
      }
      expect(app.firstNudgeAt('19:00', now: at), DateTime(2026, 10, 22, 19));
      await samePlan('read');
    });

    testWidgets('comes at the time picked, and moves the moment another is '
        'picked', (tester) async {
      final AppState app = _bare(
        prefs: {
          'knowit.readStarts':
              '{"${_key(_daysFromToday(-1))}":1260,"${_key(DateTime.now())}":1275}',
        },
      ).app;
      await app.init();
      await _show(tester, app);
      final l = lookupAppLocalizations(const Locale('en'));

      ReminderPreview preview() =>
          tester.widget<ReminderPreview>(find.byType(ReminderPreview));
      String? every() => tester
          .widget<Text>(find.byKey(const ValueKey('reminder-preview-every')))
          .data;
      String question() => tester
          .widget<FitText>(
            find.byKey(const ValueKey('reminder-preview-question')),
          )
          .text;

      // Started on the evening the reader reads at: the notification is
      // the nudge, at half past eight, with the question it will carry.
      expect(_previewTime(tester), '8:30 PM');
      expect(every(), 'EVERY DAY AT 8:30 PM');
      expect(preview().moment, ReminderMoment.evening);
      expect(
        find.descendant(
          of: find.byType(ReminderPreview),
          matching: find.text(l.nudgeTitle),
        ),
        findsOneWidget,
      );
      expect(question(), app.leadOn(app.firstNudgeAt('20:30')).question);
      expect(find.text('Astute'), findsOneWidget);

      // The morning picked: at once, the notification comes at eight on
      // the morning's ground.
      await tester.tap(find.byKey(const ValueKey('reminder-at-08:00')));
      await tester.pump();
      expect(_previewTime(tester), '8:00 AM');
      expect(every(), 'EVERY DAY AT 8:00 AM');
      expect(preview().moment, ReminderMoment.morning);
      expect(question(), app.leadOn(app.firstNudgeAt('08:00')).question);
      await _settle(tester);

      // Lunchtime, and back to the evening.
      await tester.tap(find.byKey(const ValueKey('reminder-at-12:30')));
      await tester.pump();
      expect(_previewTime(tester), '12:30 PM');
      expect(preview().moment, ReminderMoment.lunch);
      await tester.tap(find.byKey(const ValueKey('reminder-at-20:30')));
      await tester.pump();
      expect(_previewTime(tester), '8:30 PM');
      expect(preview().moment, ReminderMoment.evening);

      // A time of the reader's own, picked on the phone's clock.
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('reminder-at-own')));
      await _settle(tester);
      await _pickOnSheet(tester, 21, 15);
      expect(_previewTime(tester), '9:15 PM');
      expect(every(), 'EVERY DAY AT 9:15 PM');
      expect(preview().moment, ReminderMoment.other);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('reminder-at-own')),
          matching: find.text('9:15 PM'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('an iPhone\'s notification on an iPhone, Android\'s on '
        'Android', (tester) async {
      final AppState app = _bare().app;
      await app.init();
      Finder circles() => find.descendant(
        of: find.byType(ReminderPreview),
        matching: find.byType(ClipOval),
      );
      try {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        await _show(tester, app);
        // The icon a rounded square, as on an iPhone.
        expect(circles(), findsNothing);
        expect(_previewTime(tester), '8:00 AM');
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        await _show(tester, app);
        // Cut to a circle, as Android does.
        expect(circles(), findsOneWidget);
        expect(_previewTime(tester), '8:00 AM');
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  });

  group('the four times as tiles', () {
    test('night and paper: four colours apart, each a mark that reads on '
        'its tile, its glyph on its disc', () {
      for (final Palette p in [Palette.dark, Palette.light]) {
        final String page = p.isDark ? 'night' : 'paper';
        final Set<int> tones = {
          for (final ReminderMoment m in ReminderMoment.values)
            m.tone(p).toARGB32(),
        };
        expect(tones, hasLength(4), reason: page);
        for (final ReminderMoment m in ReminderMoment.values) {
          final Color tone = m.tone(p);
          expect(
            _contrast(tone, p.surfaceRaised),
            greaterThanOrEqualTo(3),
            reason: '${m.name} on $page',
          );
          expect(
            _contrast(inkOn(tone), tone),
            greaterThanOrEqualTo(3),
            reason: '${m.name} glyph on $page',
          );
        }
      }
      // The hours: amber, yellow and violet at night, the ink of the page
      // for a time of the reader's own.
      expect(
        ReminderMoment.morning.tone(Palette.dark),
        const Color(0xFFFFB000),
      );
      expect(ReminderMoment.lunch.tone(Palette.dark), const Color(0xFFFFE600));
      expect(
        ReminderMoment.evening.tone(Palette.dark),
        const Color(0xFF6E3AFF),
      );
      expect(ReminderMoment.other.tone(Palette.dark), Palette.dark.ink);
      expect(ReminderMoment.other.tone(Palette.light), Palette.light.ink);
    });

    testWidgets('night and paper: each edged in its colour, and only the one '
        'picked edged in it whole, lit by it and ticked', (tester) async {
      final AppState app = _bare(prefs: {'knowit.notifyHour': '07:15'}).app;
      await app.init();
      const Map<String, ReminderMoment> tiles = {
        'reminder-at-08:00': ReminderMoment.morning,
        'reminder-at-12:30': ReminderMoment.lunch,
        'reminder-at-20:30': ReminderMoment.evening,
        'reminder-at-own': ReminderMoment.other,
      };
      for (final bool paper in [false, true]) {
        final Palette p = paper ? Palette.light : Palette.dark;
        final String page = paper ? 'paper' : 'night';
        await _show(tester, app, paper: paper);
        // The picked one, in turn each of the four: the reader's own time
        // first, as it is the time set.
        for (final String pick in [
          'reminder-at-own',
          'reminder-at-08:00',
          'reminder-at-12:30',
          'reminder-at-20:30',
        ]) {
          if (pick != 'reminder-at-own') {
            await tester.tap(find.byKey(ValueKey(pick)));
            await _settle(tester);
          }
          for (final MapEntry<String, ReminderMoment> t in tiles.entries) {
            final Finder tile = find.byKey(ValueKey(t.key));
            final bool on = t.key == pick;
            final Color tone = t.value.tone(p);
            final String why = '${t.key} on $page, ${on ? 'picked' : 'not'}';
            // Its glyph on a disc of its colour.
            final Container disc = tester.widget<Container>(
              find
                  .descendant(
                    of: find.descendant(
                      of: tile,
                      matching: find.byType(ReminderDisc),
                    ),
                    matching: find.byType(Container),
                  )
                  .first,
            );
            expect(
              (disc.decoration! as BoxDecoration).color,
              tone,
              reason: why,
            );
            final BoxDecoration body =
                tester
                        .widget<AnimatedContainer>(
                          find
                              .descendant(
                                of: tile,
                                matching: find.byType(AnimatedContainer),
                              )
                              .first,
                        )
                        .decoration!
                    as BoxDecoration;
            // The tile is the page's own, picked or not: never a block
            // of colour, nor a wash of it.
            expect(body.color, p.surfaceRaised, reason: why);
            final Border edge = body.border! as Border;
            expect(
              edge.top.color,
              on ? tone : tone.withValues(alpha: paper ? 0.4 : 0.34),
              reason: why,
            );
            expect(edge.top.width, on ? 1.6 : 1, reason: why);
            // Lit from under in its own colour, and only when picked.
            final Color glow = body.boxShadow!.first.color;
            expect(glow.a, on ? greaterThan(0) : 0, reason: why);
            expect(glow.withValues(alpha: 1), tone.withValues(alpha: 1));
            expect(
              find.descendant(
                of: tile,
                matching: find.byIcon(Icons.check_rounded),
              ),
              on ? findsOneWidget : findsNothing,
              reason: why,
            );
            final Semantics semantics = tester.widget<Semantics>(
              find.descendant(of: tile, matching: find.byType(Semantics)).first,
            );
            expect(semantics.properties.selected, on, reason: why);
          }
        }
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('a time of the reader\'s own not yet picked says so, and its '
        'tile opens the clock', (tester) async {
      final AppState app = _bare().app;
      await app.init();
      await _show(tester, app);
      final Finder own = find.byKey(const ValueKey('reminder-at-own'));
      expect(
        find.descendant(of: own, matching: find.text('You choose')),
        findsOneWidget,
      );
      await tester.tap(own);
      await _settle(tester);
      expect(find.byType(TimeSheet), findsOneWidget);
    });

    testWidgets('two to a row where the words fit, one to a row where they '
        'do not', (tester) async {
      final AppState app = _bare(prefs: {'knowit.notifyHour': '07:15'}).app;
      await app.init();
      Rect at(String key) => tester.getRect(find.byKey(ValueKey(key)));
      await _show(tester, app);
      // Side by side: the morning beside lunchtime, the evening beside
      // the reader's own, the two rows one over the other.
      expect(at('reminder-at-08:00').top, at('reminder-at-12:30').top);
      expect(
        at('reminder-at-08:00').right,
        lessThan(at('reminder-at-12:30').left),
      );
      expect(at('reminder-at-20:30').top, at('reminder-at-own').top);
      expect(
        at('reminder-at-20:30').top,
        greaterThan(at('reminder-at-08:00').bottom),
      );
      // A phone too narrow for two at the text asked for: one under
      // another, each across the sheet.
      await _show(tester, app, size: const Size(250, 1400), text: 2);
      final List<Rect> four = [
        for (final String key in [
          'reminder-at-08:00',
          'reminder-at-12:30',
          'reminder-at-20:30',
          'reminder-at-own',
        ])
          at(key),
      ];
      for (int i = 1; i < four.length; i++) {
        expect(four[i].top, greaterThan(four[i - 1].bottom));
        expect(four[i].left, four[0].left);
        expect(four[i].width, four[0].width);
      }
      expect(_broken(tester, _sheet), isEmpty);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('whole on the 320-wide phone, in German, at 1.6 times the '
      'text: nothing runs off, and no word breaks in two', (tester) async {
    await tester.runAsync(_loadRealFonts);
    // Every line the sheet can show: the note on a habit, a time of the
    // reader's own, the trial's line; and "You choose" where there is no
    // time of the reader's own yet.
    final AppState habit = _bare(
      prefs: {
        'knowit.readStarts':
            '{"${_key(_daysFromToday(-1))}":1260,"${_key(DateTime.now())}":1275}',
      },
    ).app;
    await habit.init();
    final AppState own = _bare(
      granted: false,
      prefs: {'knowit.notifyHour': '21:45'},
    ).app;
    await own.init();
    await own.applyTrial(
      FreeTrial(
        endsAt: DateTime.now().add(const Duration(days: 14)),
        price: '€29,99',
      ),
    );
    await own.applyEntitlement(true);
    expect(own.warnsBeforeTrialEnds, isTrue);

    for (final double text in [1, 1.6]) {
      for (final (String what, AppState app) in [
        ('habit', habit),
        ('own', own),
      ]) {
        final String why = '$what ×$text';
        await _show(
          tester,
          app,
          language: 'de',
          size: const Size(320, 568),
          text: text,
        );
        expect(tester.takeException(), isNull, reason: why);
        expect(_broken(tester, _sheet), isEmpty, reason: why);
        expect(_cut(tester), isEmpty, reason: why);
        for (final Element e
            in find
                .descendant(of: _sheet, matching: find.byType(RichText))
                .evaluate()) {
          final Rect r = (e.renderObject! as RenderBox).paintBounds.shift(
            (e.renderObject! as RenderBox).localToGlobal(Offset.zero),
          );
          expect(r.left, greaterThanOrEqualTo(0), reason: why);
          expect(r.right, lessThanOrEqualTo(320.5), reason: why);
        }
        // The two answers in view, whatever scrolls above them.
        for (final String key in ['reminder-yes', 'reminder-not-now']) {
          final Rect r = tester.getRect(find.byKey(ValueKey(key)));
          expect(r.bottom, lessThanOrEqualTo(568), reason: '$why: $key');
        }
        // The reader's own tile says its time, or that there is one to
        // choose.
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('reminder-at-own')),
            matching: find.text(what == 'own' ? '21:45' : 'Du wählst'),
          ),
          findsOneWidget,
          reason: why,
        );
      }
    }
    // And in every language the narrow phone at 1.6× breaks no word.
    for (final Locale locale in AppLocalizations.supportedLocales) {
      await _show(
        tester,
        habit,
        language: locale.languageCode,
        size: const Size(320, 568),
        text: 1.6,
      );
      expect(tester.takeException(), isNull, reason: '$locale');
      expect(_broken(tester, _sheet), isEmpty, reason: '$locale');
    }
  });
}

/// The sheet alone, risen over a page: at night or on paper, in [language],
/// on a phone [size] in logical pixels, at [text] times the text.
Future<void> _show(
  WidgetTester tester,
  AppState app, {
  bool paper = false,
  String language = 'en',
  Size size = const Size(402, 874),
  double text = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      // A tree of its own each time, so nothing picked carries over.
      key: UniqueKey(),
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildAstutoTheme(paper ? Brightness.light : Brightness.dark),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(text)),
        child: child!,
      ),
      home: Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: ReminderAsk(app: app),
        ),
      ),
    ),
  );
  await _settle(tester);
}

/// Every paragraph under [box] with a word wider than the paragraph, in
/// the style it is drawn in — what the page's own letter spacing adds
/// included: a word that the paragraph breaks in two.
List<String> _broken(WidgetTester tester, Finder box) {
  final out = <String>[];
  for (final Element e
      in find.descendant(of: box, matching: find.byType(RichText)).evaluate()) {
    final RenderObject? ro = e.renderObject;
    if (ro is! RenderParagraph || !ro.attached || !ro.hasSize) continue;
    final InlineSpan span = ro.text;
    final String plain = span.toPlainText();
    if (plain.trim().isEmpty || span is! TextSpan || span.style == null) {
      continue;
    }
    if (!FitText.wordsFit(
      plain,
      span.style!,
      ro.textScaler,
      ro.textDirection,
      ro.size.width + 0.5,
    )) {
      out.add('"$plain" in ${ro.size.width.toStringAsFixed(1)}');
    }
  }
  return out;
}

/// WCAG's contrast between two colours, 1 to 21.
double _contrast(Color a, Color b) {
  final double x = a.computeLuminance(), y = b.computeLuminance();
  return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
}

/// The faces the app ships, so a layout is measured in the text a reader
/// sees.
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

/// Every paragraph on screen that did not get all of its text out, and any
/// overflow the layout reported.
List<String> _cut(WidgetTester tester) {
  final out = <String>[];
  final Object? error = tester.takeException();
  if (error != null) out.add('overflow — ${'$error'.split('\n').first}');
  for (final element in find.byType(RichText).evaluate()) {
    final ro = element.renderObject;
    if (ro is! RenderParagraph || !ro.attached || !ro.hasSize) continue;
    final String plain = ro.text.toPlainText();
    if (plain.trim().isEmpty) continue;
    final Color? colour = ro.text.style?.color;
    if (colour != null && colour.a == 0) continue;
    String? how;
    if (ro.didExceedMaxLines) how = 'lines';
    final painter = TextPainter(
      text: ro.text,
      textDirection: ro.textDirection,
      textScaler: ro.textScaler,
      textAlign: ro.textAlign,
      maxLines: ro.maxLines,
    )..layout(maxWidth: ro.softWrap ? ro.size.width : double.infinity);
    if (how == null && painter.height > ro.size.height + 0.5) how = 'height';
    if (how == null && !ro.softWrap && painter.width > ro.size.width + 0.5) {
      how = 'width';
    }
    painter.dispose();
    if (how != null) out.add('"$plain" ($how)');
  }
  return out;
}

/// Turns the time sheet's wheel to [hour]:[minute] and taps its Done.
Future<void> _pickOnSheet(WidgetTester tester, int hour, int minute) async {
  final CupertinoDatePicker wheel = tester.widget<CupertinoDatePicker>(
    find.byType(CupertinoDatePicker),
  );
  wheel.onDateTimeChanged(DateTime(2026, 1, 1, hour, minute));
  await tester.pump();
  await tester.tap(find.byKey(const ValueKey('time-sheet-set')));
  await _settle(tester);
}
