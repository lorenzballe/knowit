import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/analytics.dart';
import 'package:astuto/debug_flags.dart';
import 'package:astuto/data/daily.dart' show kOwnCardsFree;
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/legal.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/archive_screen.dart' show kFreeArchiveDays;
import 'package:astuto/screens/paywall_screen.dart';
import 'package:astuto/screens/purchase_success_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/state/debug_looks.dart';
import 'package:astuto/sync/subscription.dart';
import 'package:astuto/theme.dart';

int _docs = 0;

/// The answers by Claude switched [on] or off by the server. On, as the
/// document the app ships with has them (remote/app.json): the paywall
/// offers the assistant and the coach only then.
void _cardAi({required bool on}) => Remote.adopt(
  RemoteConfig.parse(
    jsonEncode({
      'schema': 1,
      'hash': 'paywall-card-ai-${_docs++}',
      'app': {
        'flags': {'cardAi': on},
      },
      'strings': <String, Object?>{},
      'explore': null,
      'looks': null,
    }),
  ),
);

/// [n] answers said [sure]% sure, the first [right] of them right.
Map<String, Object> _judged(int n, {required int sure, required int right}) => {
  'knowit.judgements': jsonEncode([
    for (var i = 0; i < n; i++)
      {
        'c': sure,
        'k': i < right,
        'p': PillBank.cards[i].id,
        'd': dateKey(DateTime.now()),
      },
  ]),
};

/// A year on sale as the store hands it over, at a price the app never
/// writes itself, with its introductory offer if it has one.
Offering _yearAt(String price, {IntroductoryPrice? intro}) {
  const context = PresentedOfferingContext('default', null, null);
  final year = Package(
    '\$rc_annual',
    PackageType.annual,
    StoreProduct(
      'astuto_pro_year',
      'Astute+',
      'Astute+',
      29.99,
      price,
      'USD',
      introductoryPrice: intro,
    ),
    context,
  );
  return Offering('default', '', const {}, [year], annual: year);
}

IntroductoryPrice _freeFor(PeriodUnit unit, int units) =>
    IntroductoryPrice(0, '\$0.00', 'P$units', 1, unit, units);

/// The faces the app ships, so what fits on a small phone is measured in
/// the type a reader sees rather than the test's square stand-in.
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

/// Keeps what the paywall measures, to be read back.
class _Recorder implements AnalyticsSink {
  final List<(String, Map<String, Object>)> events = [];

  Map<String, Object>? last(String event) {
    for (final e in events.reversed) {
      if (e.$1 == event) return e.$2;
    }
    return null;
  }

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

/// The paywall opens on what the reader reached for: the record from the
/// journey, the whole day from the card after the fifth, the days from the
/// archive, and what the habit adds up to from everywhere else. Under the
/// button, a trial is told as the days it will go by.
void main() {
  late _Recorder sink;

  /// Whether the paywall opens as look B (see lookB).
  bool inB = false;
  late Subscription store;
  final Subscription before = Subscription.instance;

  setUpAll(_loadRealFonts);

  setUp(() {
    _cardAi(on: true);
    sink = _Recorder();
    Analytics.useForTest(sink);
    // No store unless a test answers for one: the plans as sold.
    store = Subscription(keyOverride: '');
    Subscription.useForTest(store);
  });

  tearDown(() {
    Analytics.useForTest(null);
    Subscription.useForTest(before);
    Remote.reset();
  });

  /// The paywall as [source] opens it, on a phone, for a reader on the free
  /// plan unless told otherwise, and one whose phone lets the app notify
  /// them only when [notifies] says so. Pushed over a screen of its own, as
  /// every door pushes it, so that it can be left. [app] stands in for the
  /// reader's state where a test needs its own.
  Future<void> open(
    WidgetTester tester,
    String source, {
    Map<String, Object> prefs = const {},
    bool plus = false,
    Size phone = const Size(390, 844),
    double notch = 47,
    Locale locale = const Locale('en'),
    bool notifies = false,
    AppState? app,
  }) async {
    tester.view.physicalSize = phone;
    tester.view.devicePixelRatio = 1.0;
    tester.view.padding = FakeViewPadding(top: notch);
    tester.view.viewPadding = FakeViewPadding(top: notch);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'knowit.onboarded': true,
      'knowit.plus': plus,
      ...prefs,
      if (inB) 'knowit.debug.paywallLook': 'b',
    });
    final AppState reader = app ?? AppState();
    await reader.init();
    reader.notificationsAllowed = notifies;
    final GlobalKey<NavigatorState> navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        // A tree of its own each time: one paywall opened over another in
        // the same test would keep the first one's state.
        key: UniqueKey(),
        navigatorKey: navigator,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        home: const Scaffold(body: Text('Under the paywall')),
      ),
    );
    navigator.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => PaywallScreen(app: reader, source: source),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// [title] in the list of what Astute+ gives, under the fold.
  Finder feature(String title) => find.descendant(
    of: find.byKey(const ValueKey('paywall-features')),
    matching: find.text(title),
  );

  /// The words under the headline.
  String line(WidgetTester tester) => tester
      .widgetList<Text>(
        find.descendant(
          of: find.byKey(const ValueKey('paywall-line')),
          matching: find.byType(Text),
        ),
      )
      .single
      .data!;

  /// The door's own words are B's and D's opening now; the page that
  /// ships opens on the outcome with its date (see 'the fold').
  void lookB() {
    final bool tools = debugToolsOn;
    debugToolsOn = true;
    inB = true;
    DebugLooks.paywall.value = PaywallLook.b;
    addTearDown(() {
      inB = false;
      DebugLooks.paywall.value = DebugLooks.paywallShips;
      debugToolsOn = tools;
    });
  }

  void inLookB() {
    final bool tools = debugToolsOn;
    setUp(() {
      debugToolsOn = true;
      inB = true;
      DebugLooks.paywall.value = PaywallLook.b;
    });
    tearDown(() {
      inB = false;
      DebugLooks.paywall.value = DebugLooks.paywallShips;
      debugToolsOn = tools;
    });
  }

  group('the fold', () {
    String month() =>
        DateFormat.MMMM('en')
            .format(DateTime.now().add(const Duration(days: 56)));

    testWidgets('shows what it sells: the hand, the door\'s words, two '
        'things it gives', (tester) async {
      for (final (String source, String title, List<String> said) in const [
        (
          'see the plans',
          'Be the one nobody fools.',
          [
            'An AI assistant that explains every card',
            'Books in 15 minutes, and every course',
          ],
        ),
        (
          'sixth card',
          'All five, yours.',
          [
            'An AI assistant that explains every card',
            'Books in 15 minutes, and every course',
          ],
        ),
        (
          'paths',
          'Every course, whole.',
          [
            'An AI assistant that explains every card',
            'Every book, in 15 minutes',
          ],
        ),
      ]) {
        await open(tester, source);
        expect(find.text(title), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('paywall-headline')),
            matching: find.byType(ShaderMask),
          ),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('paywall-show')), findsOneWidget);
        final Finder points = find.byKey(const ValueKey('paywall-points'));
        for (final String words in said) {
          expect(
            find.descendant(of: points, matching: find.text(words)),
            findsOneWidget,
            reason: '$source $words',
          );
        }
        // Both plans on the first screen, over the button.
        expect(
          tester
              .getBottomLeft(find.byKey(const ValueKey('paywall-plan-month')))
              .dy,
          lessThan(
            tester.getTopLeft(find.byKey(const ValueKey('paywall-cancel'))).dy,
          ),
        );
      }
    });

    testWidgets('never the same thing twice on one screen', (tester) async {
      const String ask = 'An AI assistant that explains every card';
      const String books = 'Books in 15 minutes, and every course';
      const String five = 'All five chosen for you';
      for (final (String source, List<String> said) in const [
        ('see the plans', [ask, books]),
        ('sixth card', [ask, books]),
        ('archive', [ask, books]),
        // The assistant's own door does not name the assistant again, nor a
        // book's door the books.
        ('card ai panel', [books, five]),
        ('book audio', [ask, five]),
        // A course's door has said the courses: the books alone.
        ('lesson', [ask, 'Every book, in 15 minutes']),
      ]) {
        await open(tester, source);
        final Finder points = find.byKey(const ValueKey('paywall-points'));
        final List<String> named = [
          for (final Text t in tester.widgetList<Text>(
            find.descendant(of: points, matching: find.byType(Text)),
          ))
            ?t.data,
        ];
        expect(named, said, reason: source);
      }
    });

    testWidgets('the first screen stands whole: the plans, the arrow and '
        'the button, on every phone', (tester) async {
      for (final (Size phone, double notch) in const [
        (Size(375, 667), 20.0),
        (Size(390, 844), 47.0),
        (Size(440, 956), 62.0),
      ]) {
        for (final Locale locale in const [
          Locale('en'),
          Locale('it'),
          Locale('de'),
        ]) {
          for (final String source in const ['see the plans', 'journey']) {
            await open(
              tester,
              source,
              phone: phone,
              notch: notch,
              locale: locale,
              prefs: _judged(12, sure: 80, right: 7),
            );
            final String at = '$phone $locale $source';
            expect(tester.takeException(), isNull, reason: at);
            final double foot = tester
                .getTopLeft(find.byKey(const ValueKey('paywall-cancel')))
                .dy;
            expect(
              tester
                  .getBottomLeft(
                    find.byKey(const ValueKey('paywall-plan-month')),
                  )
                  .dy,
              lessThan(foot),
              reason: at,
            );
            // The hand never climbs under the cross.
            final Finder hand = find.byKey(const ValueKey('paywall-show'));
            if (hand.evaluate().isNotEmpty) {
              expect(
                tester.getTopLeft(hand).dy,
                greaterThan(notch),
                reason: at,
              );
            }
          }
        }
      }
    });

    testWidgets('switched off by the server: the month, the plan, its end', (
      tester,
    ) async {
      Remote.adopt(
        RemoteConfig.parse(
          jsonEncode({
            'schema': 1,
            'hash': 'paywall-show-off',
            'app': {
              'flags': {'cardAi': true, 'paywall.show': false},
            },
            'strings': <String, Object?>{},
            'explore': null,
            'looks': null,
          }),
        ),
      );
      await open(tester, 'journey');
      expect(find.text('Sharper by ${month()}'), findsOneWidget);
      expect(find.byKey(const ValueKey('paywall-finish')), findsOneWidget);
      expect(find.byKey(const ValueKey('paywall-show')), findsNothing);
      expect(line(tester), 'Your plan: 5 cards a day, at your level');
    });

    testWidgets('the year first and picked, with its free days and saving', (
      tester,
    ) async {
      await open(tester, 'see the plans');
      final Finder year = find.byKey(const ValueKey('paywall-plan-year'));
      final Finder month = find.byKey(const ValueKey('paywall-plan-month'));
      expect(tester.getTopLeft(year).dy, lessThan(tester.getTopLeft(month).dy));
      expect(
        find.descendant(of: year, matching: find.text('€3,74 a month')),
        findsOneWidget,
      );
      // The free days are the button's to say, once.
      expect(find.textContaining('14 days free'), findsOneWidget);
      expect(find.text('14-day free trial'), findsNothing);
      expect(
        find.descendant(of: year, matching: find.textContaining('SAVE')),
        findsOneWidget,
      );
      expect(find.text('billed every month'), findsOneWidget);
      expect(find.text('Try 14 days free, then €44,99/yr'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('paywall-cancel')),
          matching: find.textContaining('Cancel 24 hours before'),
        ),
        findsOneWidget,
      );
      await tester.tap(month);
      await tester.pump();
      expect(find.text('Continue'), findsOneWidget);
      expect(find.text('Cancel any time'), findsOneWidget);
    });

    testWidgets('under the fold: the trial, then free against Astute+', (
      tester,
    ) async {
      await open(tester, 'see the plans');
      final Finder compare = find.byKey(const ValueKey('paywall-compare'));
      final Finder timeline = find.byKey(const ValueKey('paywall-timeline'));
      expect(compare, findsOneWidget);
      expect(timeline, findsOneWidget);
      expect(
        tester.getTopLeft(timeline).dy,
        lessThan(tester.getTopLeft(compare).dy),
      );
      expect(find.text('How your free trial works'), findsOneWidget);
    });
  });

  group('each door opens on what it was reached for', () {
    const String record = 'See how much you really know.';
    const String outcome = 'Be the one nobody fools.';
    for (final (String source, String headline, String letter) in const [
      ('journey', record, 'A'),
      ('calibration', record, 'A'),
      ('see the plans', outcome, 'B'),
      ('manage plan', outcome, 'B'),
      ('site preview', outcome, 'B'),
      ('debug', outcome, 'B'),
      ('a door nobody has named yet', outcome, 'B'),
      ('sixth card', 'All five, yours.', 'C'),
      ('archive', 'What you’ve read, day by day.', 'D'),
      ('course', 'Every course, whole.', 'E'),
      ('goal', 'Every course, whole.', 'E'),
      ('listen', 'Listen to all five,\nevery day.', 'F'),
      ('card ai panel', 'Have any card\nexplained.', 'G'),
      ('deeper why', 'Have any card\nexplained.', 'G'),
      ('book summary', 'Every book,\nin 15 minutes.', 'H'),
    ]) {
      testWidgets('$source: "$headline"', (tester) async {
        lookB();
        await open(tester, source);
        expect(find.text(headline), findsOneWidget);
        // The word it leans on is painted, and only that.
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('paywall-headline')),
            matching: find.byType(ShaderMask),
          ),
          findsOneWidget,
        );
        expect(PaywallVariant.of(source).letter, letter);
        expect(sink.last('paywall shown'), {
          'source': source,
          'variant': letter,
          'has_number': false,
          'plan_shown': 'year',
          // No store behind the test: a debug build's plans as sold, and
          // measured as a paywall that could not sell.
          'store_answered': false,
          'store': 'unreachable',
        });
      });
    }

    testWidgets('the line under each says what that door is about', (
      tester,
    ) async {
      lookB();
      await open(tester, 'journey');
      expect(
        line(tester),
        'How sure you are against how right you are, week by week.',
      );
      await open(tester, 'see the plans');
      expect(
        line(tester),
        'Five chosen for you. The ones you miss come back.',
      );
      // The free day as dealDay deals it: two of the reader's own, three the
      // morning after a week in a row.
      await open(tester, 'sixth card');
      expect(
        line(tester),
        'Free, $kOwnCardsFree of the 5 are chosen for you. With Astute+, '
        'all 5.',
      );
      // What is free and what is not, said by every door about a thing the
      // free plan gives a part of.
      expect(kFreeArchiveDays.value, 7);
      await open(tester, 'archive');
      expect(
        line(tester),
        'Free, the last seven days. With Astute+, all of them.',
      );
      await open(tester, 'paths');
      expect(line(tester), startsWith('Your first course is free, all of it.'));
      await open(tester, 'book summary');
      expect(line(tester), startsWith('Free, this week’s books.'));
      await open(tester, 'listen');
      expect(line(tester), startsWith('Free, the first of the day.'));
    });

    testWidgets('every feature, the assistant and the coach first', (
      tester,
    ) async {
      await open(tester, 'see the plans');
      final List<String> order = [
        'An AI assistant that explains every card',
        'Books in 15 minutes, and every course',
        'All five chosen for you',
        'A note on you, every week',
        'The gap, week by week',
        'Every day you’ve read',
      ];
      double last = -1;
      for (final String title in order) {
        expect(feature(title), findsOneWidget, reason: title);
        final double y = tester.getTopLeft(feature(title)).dy;
        expect(y, greaterThan(last), reason: title);
        last = y;
      }
      // Nothing shouts that it is new.
      expect(find.text('NEW'), findsNothing);
      // Nothing the free plan already has, and nothing never delivered.
      expect(find.textContaining('freeze'), findsNothing);
    });

    testWidgets('the assistant and the coach only while the answers by '
        'Claude are on: never sold when switched off', (tester) async {
      // The server switches them off, as it may for a reader or a build.
      _cardAi(on: false);
      await open(tester, 'see the plans');
      expect(find.textContaining('assistant'), findsNothing);
      expect(find.text('A note on you, every week'), findsNothing);
      expect(find.text('Five cards a day'), findsOneWidget);
      // The rest of it, all of it.
      for (final String title in [
        'Books in 15 minutes, and every course',
        'All five chosen for you',
        'The gap, week by week',
        'Every day you’ve read',
      ]) {
        expect(feature(title), findsOneWidget, reason: title);
      }

      // Switched on, both are offered again, first, in the table too.
      _cardAi(on: true);
      await open(tester, 'see the plans');
      const String assistant = 'An AI assistant that explains every card';
      expect(feature(assistant), findsOneWidget);
      expect(feature('A note on you, every week'), findsOneWidget);
      // On the first screen, among what one gets, and in the table.
      expect(find.text(assistant), findsNWidgets(3));
    });

    testWidgets('the door puts its own feature first', (tester) async {
      Future<String> first(String source) async {
        await open(tester, source);
        final Finder rows = find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('paywall-feature-'),
        );
        final Element top = rows.evaluate().reduce(
          (a, b) =>
              tester.getTopLeft(find.byWidget(a.widget)).dy <=
                  tester.getTopLeft(find.byWidget(b.widget)).dy
              ? a
              : b,
        );
        return (top.widget.key! as ValueKey<String>).value;
      }

      expect(await first('see the plans'), 'paywall-feature-ask');
      expect(await first('journey'), 'paywall-feature-gap');
      expect(await first('sixth card'), 'paywall-feature-five');
      expect(await first('archive'), 'paywall-feature-read');
      expect(await first('paths'), 'paywall-feature-books');
      expect(await first('book summary'), 'paywall-feature-books');
    });
  });

  group('the record door tells a reader their own numbers', () {
    inLookB();
    testWidgets('with twelve answers said how sure, and not with eleven', (
      tester,
    ) async {
      await open(tester, 'journey', prefs: _judged(12, sure: 80, right: 7));
      expect(
        line(tester),
        'You say 80% sure. You’re right 58% of the time. Astute+ shows if '
        'the gap closes.',
      );
      expect(sink.last('paywall shown')!['has_number'], isTrue);

      await open(tester, 'journey', prefs: _judged(11, sure: 80, right: 7));
      expect(line(tester), startsWith('How sure you are against how right'));
      expect(find.textContaining('80%'), findsNothing);
      expect(sink.last('paywall shown')!['has_number'], isFalse);
    });

    testWidgets('a reader more often right than sure is told so', (
      tester,
    ) async {
      await open(tester, 'journey', prefs: _judged(12, sure: 60, right: 10));
      expect(
        line(tester),
        'You say 60% sure. You’re right 83% of the time: you know more '
        'than you think.',
      );
    });

    testWidgets('within five points is a match, as the profile says', (
      tester,
    ) async {
      await open(tester, 'journey', prefs: _judged(12, sure: 70, right: 8));
      expect(
        line(tester),
        'You say 70% sure. You’re right 67% of the time: a close match. '
        'Astute+ shows if it holds.',
      );
    });

    testWidgets('the numbers belong to the record door alone', (tester) async {
      await open(tester, 'sixth card', prefs: _judged(12, sure: 80, right: 7));
      expect(find.textContaining('80%'), findsNothing);
      expect(sink.last('paywall shown')!['variant'], 'C');
      // Measured all the same: who could have been told.
      expect(sink.last('paywall shown')!['has_number'], isTrue);
    });
  });

  group('an iPhone SE holds every door whole', () {
    // The plans, the button and the links stay on screen; every feature
    // keeps its line, and on a short phone they scroll under the plans
    // rather than lose their words. German is the longest of the languages
    // whose letters the test's fonts carry.
    for (final Locale locale in const [Locale('en'), Locale('de')]) {
      testWidgets(locale.languageCode, (tester) async {
        final l = lookupAppLocalizations(locale);
        for (final (String source, Map<String, Object> prefs) in [
          ('journey', const <String, Object>{}),
          ('journey', _judged(12, sure: 80, right: 7)),
          ('sixth card', const <String, Object>{}),
          ('archive', const <String, Object>{}),
          ('see the plans', const <String, Object>{}),
        ]) {
          // The small print at its fullest: one line under the button, and
          // the three links.
          await open(
            tester,
            source,
            prefs: prefs,
            phone: const Size(375, 667),
            notch: 20,
            locale: locale,
            notifies: true,
          );
          expect(tester.takeException(), isNull, reason: source);
          for (final String words in [
            l.perkAskTitle,
            l.perkAskLine,
            l.perkCoachTitle,
            l.perkCoachLine,
            l.perkOwnFiveTitle,
            l.perkFiveShort,
            l.perkShelvesTitle,
            l.perkShelvesLine,
            l.perkGapTitle,
            l.perkGapShort,
            l.perkReadTitle,
            l.perkReadShort,
          ]) {
            expect(find.text(words), findsWidgets, reason: '$source $words');
          }
          expect(find.byKey(const ValueKey('paywall-cancel')), findsOneWidget);
          expect(find.text(l.restoreShort), findsOneWidget);
          // The way to buy is on the screen, not under the fold.
          final double screen =
              tester.view.physicalSize.height / tester.view.devicePixelRatio;
          expect(
            tester.getBottomLeft(find.byKey(const ValueKey('paywall-buy'))).dy,
            lessThanOrEqualTo(screen),
            reason: source,
          );
          expect(
            tester.getBottomLeft(find.text(l.restoreShort)).dy,
            lessThanOrEqualTo(screen),
            reason: source,
          );
        }
      });
    }
  });

  group('under the button, one line, the terms and the links', () {
    // The owner asked for the room back: no trial calendar over the button,
    // one line. Under it, in small print, what the law and the stores ask
    // for beside a subscription and nothing more: the price once any free
    // days are over, that it renews until cancelled, and where and by when
    // to cancel (Apple 3.1.2, Google Play, California's automatic-renewal
    // law).
    final Finder line = find.byKey(const ValueKey('paywall-cancel'));
    final Finder terms = find.byKey(const ValueKey('paywall-terms'));

    testWidgets('a trial: its days and price on the button, one line under '
        'it', (tester) async {
      store.answerForTest(
        offering: _yearAt('\$29.99', intro: _freeFor(PeriodUnit.week, 1)),
      );
      await open(tester, 'journey', notifies: true);
      // Nothing today on the button; the price on the year's row.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('paywall-buy')),
          matching: find.text('Try 7 days free, then \$29.99/yr'),
        ),
        findsOneWidget,
      );
      expect(find.text('\$29.99/yr'), findsOneWidget);
      expect(line, findsOneWidget);
      expect(
        find.descendant(
          of: line,
          matching: find.textContaining('Cancel 24 hours before'),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('we remind you'), findsNothing);
      for (final String said in const [
        'Renews automatically. Cancel any time in Google Play.',
      ]) {
        expect(
          find.descendant(of: terms, matching: find.textContaining(said)),
          findsOneWidget,
          reason: said,
        );
      }
      expect(find.text('Restore'), findsOneWidget);
      expect(find.text('Terms'), findsOneWidget);
      expect(find.text('Privacy'), findsOneWidget);
      expect(sink.last('paywall shown')!['store'], 'ready');
    });

    testWidgets('no trial on sale: the same one line', (tester) async {
      store.answerForTest(offering: _yearAt('\$29.99'));
      await open(tester, 'sixth card');
      expect(line, findsOneWidget);
      expect(
        find.descendant(
          of: terms,
          matching: find.textContaining(
            'Renews automatically. Cancel any time in Google Play.',
          ),
        ),
        findsOneWidget,
      );
      // Only the year is on sale, so only the year is shown: no month at a
      // price the store never gave.
      expect(find.text('Monthly'), findsNothing);
      expect(find.textContaining('€'), findsNothing);
    });
  });

  group('a store build shows only the prices the store gave', () {
    final bool preview = Subscription.previewWithoutStore;
    setUp(() => Subscription.previewWithoutStore = false);
    tearDown(() => Subscription.previewWithoutStore = preview);

    testWidgets('no answer: said as that, with a way to try again', (
      tester,
    ) async {
      await open(tester, 'sixth card');
      expect(find.text('Couldn’t reach Google Play'), findsOneWidget);
      expect(
        find.text(
          'The prices and the free trial come from the store. Check your '
          'connection and try again.',
        ),
        findsOneWidget,
      );
      // No price, no plan, and no button that would buy nothing.
      expect(find.textContaining('€'), findsNothing);
      expect(find.text('Yearly'), findsNothing);
      expect(find.byKey(const ValueKey('paywall-buy')), findsNothing);
      expect(find.textContaining('No payment is taken'), findsNothing);
      // What Apple asks for beside a subscription is there all the same.
      expect(find.text('Restore'), findsOneWidget);
      expect(find.text('Terms'), findsOneWidget);
      expect(find.text('Privacy'), findsOneWidget);
      expect(sink.last('paywall shown')!['store'], 'unreachable');
      // Trying again asks the store; with none behind the test nothing
      // changes, and nothing breaks.
      await tester.tap(find.byKey(const ValueKey('paywall-try-again')));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('Couldn’t reach Google Play'), findsOneWidget);
    });

    testWidgets('still asking: said as that, and the plans come with the '
        'answer', (tester) async {
      store.askingForTest(true);
      await open(tester, 'journey');
      expect(find.text('Asking Google Play for the prices…'), findsOneWidget);
      expect(find.textContaining('€'), findsNothing);
      expect(find.byKey(const ValueKey('paywall-buy')), findsNothing);
      expect(sink.last('paywall shown')!['store'], 'asking');
      store.answerForTest(
        offering: _yearAt('\$29.99', intro: _freeFor(PeriodUnit.week, 1)),
      );
      await tester.pump();
      expect(find.text('Asking Google Play for the prices…'), findsNothing);
      expect(find.text('Try 7 days free, then \$29.99/yr'), findsOneWidget);
    });

    testWidgets('on an iPhone: the App Store, then its price and one line', (
      tester,
    ) async {
      await open(tester, 'sixth card');
      expect(find.text('Couldn’t reach the App Store'), findsOneWidget);
      store.answerForTest(offering: _yearAt('\$29.99'));
      await tester.pump();
      // A year with no free days: charged today, and said so.
      expect(find.text('Cancel any time'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      // Where to cancel, as an iPhone names it.
      expect(
        find.textContaining('Cancel any time in Settings.'),
        findsOneWidget,
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    test('the terms are Apple’s on an iPhone and the site’s elsewhere', () {
      expect(termsUrlFor(TargetPlatform.iOS), kAppleEulaUrl);
      expect(termsUrlFor(TargetPlatform.android), kSiteTermsUrl);
      expect(kSiteTermsUrl, 'https://astutetheapp.com/terms');
    });
  });

  group('buying', () {
    late _Till till;

    setUp(() {
      till = _Till();
      Subscription.useForTest(till);
      till.answerForTest(
        offering: _yearAt('\$29.99', intro: _freeFor(PeriodUnit.week, 1)),
      );
    });

    Future<void> frames(WidgetTester tester, [int n = 4]) async {
      for (var i = 0; i < n; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    final Finder buy = find.byKey(const ValueKey('paywall-buy'));

    testWidgets('a second press starts no second purchase', (tester) async {
      await open(tester, 'sixth card');
      await tester.tap(buy);
      await tester.pump();
      await tester.tap(buy, warnIfMissed: false);
      await tester.pump();
      expect(till.buys, 1);
      expect(find.text('One moment…'), findsOneWidget);
      // Backed out of the store's sheet: the button is the offer again.
      till.reply.complete(PurchaseOutcome.cancelled);
      await frames(tester);
      expect(find.text('Try 7 days free, then \$29.99/yr'), findsOneWidget);
      await tester.tap(buy);
      await tester.pump();
      expect(till.buys, 2);
    });

    testWidgets('a payment waiting for approval is said as that', (
      tester,
    ) async {
      till.reply.complete(PurchaseOutcome.pending);
      await open(tester, 'journey');
      await tester.tap(buy);
      // The store's answer, then the paywall's way out: half a second of
      // it, as every page leaves.
      await frames(tester, 12);
      expect(
        find.text(
          'Waiting for approval. Astute+ opens as soon as the payment goes '
          'through.',
        ),
        findsOneWidget,
      );
      expect(find.byType(PaywallScreen), findsNothing);
      expect(sink.last('purchase ended')!['outcome'], 'pending');
      expect(sink.last('paywall closed')!['left_by'], 'pending');
    });

    testWidgets('the screen a purchase ends on comes before the plan is '
        'written down', (tester) async {
      final _SlowApp app = _SlowApp();
      till.reply.complete(PurchaseOutcome.bought);
      await open(tester, 'sixth card', app: app);
      await tester.tap(buy);
      // The store's answer, then the fade, a hundred and fifty
      // milliseconds of it.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 160));
      expect(app.asked, isTrue);
      expect(app.gate.isCompleted, isFalse);
      expect(find.byType(PurchaseSuccessScreen), findsOneWidget);
      // A free trial is said as one: nothing was bought today.
      expect(find.text('Free trial started.'), findsOneWidget);
      expect(find.text('Purchase complete.'), findsNothing);
      // The reader starts, and the paywall waits for the plan before it
      // goes.
      await frames(tester, 30);
      await tester.tap(find.text('Let’s start'));
      await frames(tester);
      expect(find.byType(PurchaseSuccessScreen), findsNothing);
      expect(find.byType(PaywallScreen), findsOneWidget);
      app.gate.complete();
      await frames(tester, 12);
      expect(app.isPlus, isTrue);
      expect(find.byType(PaywallScreen), findsNothing);
      expect(sink.last('paywall closed')!['left_by'], 'bought');
    });

    testWidgets('a plan charged today is a purchase complete', (tester) async {
      till.answerForTest(offering: _yearAt('\$29.99'));
      till.reply.complete(PurchaseOutcome.bought);
      await open(tester, 'sixth card');
      await tester.tap(buy);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 160));
      expect(find.text('Purchase complete.'), findsOneWidget);
      expect(find.text('Free trial started.'), findsNothing);
    });

    /// The store's sheet over the app, then gone: what the phone does while
    /// the reader pays.
    Future<void> sheetComesAndGoes(WidgetTester tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
    }

    final Finder confirming = find.byKey(const ValueKey('purchase-confirming'));

    testWidgets('paid, and the store still confirming: the screen a purchase '
        'ends on waits for it, with no way out, and the yes starts its take', (
      tester,
    ) async {
      final _SlowApp app = _SlowApp();
      await open(tester, 'sixth card', app: app);
      await tester.tap(buy);
      await tester.pump();
      await sheetComesAndGoes(tester);
      // Answered at once, it would never show: past that, the wait is up.
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pump(const Duration(milliseconds: 160));
      expect(find.byType(PurchaseSuccessScreen), findsOneWidget);
      expect(find.text('Confirming your payment…'), findsOneWidget);
      // No way back while it waits: the back gesture is held.
      await tester.binding.handlePopRoute();
      await frames(tester);
      expect(find.byType(PurchaseSuccessScreen), findsOneWidget);
      // Nor a start pressed before there is anything to start.
      await tester.tap(find.text('Let’s start'), warnIfMissed: false);
      await frames(tester);
      expect(find.byType(PurchaseSuccessScreen), findsOneWidget);
      // The store says yes: the wait fades and the take runs as drawn.
      till.reply.complete(PurchaseOutcome.bought);
      await frames(tester, 6);
      expect(confirming, findsNothing);
      expect(find.text('Free trial started.'), findsOneWidget);
      await frames(tester, 30);
      await tester.tap(find.text('Let’s start'));
      await frames(tester);
      expect(find.byType(PurchaseSuccessScreen), findsNothing);
      app.gate.complete();
      await frames(tester, 12);
      expect(app.isPlus, isTrue);
      expect(find.byType(PaywallScreen), findsNothing);
      expect(sink.last('paywall closed')!['left_by'], 'bought');
      expect(sink.last('purchase success shown')!['waiting'], isTrue);
    });

    testWidgets('a wait that ends in no closes with nothing celebrated', (
      tester,
    ) async {
      await open(tester, 'sixth card');
      await tester.tap(buy);
      await tester.pump();
      await sheetComesAndGoes(tester);
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pump(const Duration(milliseconds: 160));
      expect(confirming, findsOneWidget);
      till.reply.complete(PurchaseOutcome.failed);
      await frames(tester, 6);
      expect(find.byType(PurchaseSuccessScreen), findsNothing);
      expect(find.byType(PaywallScreen), findsOneWidget);
      expect(find.text('That did not go through.'), findsOneWidget);
      expect(find.text('Try 7 days free, then \$29.99/yr'), findsOneWidget);
    });

    testWidgets('backed out of the store’s sheet: answered at once, no wait '
        'is ever shown', (tester) async {
      await open(tester, 'sixth card');
      await tester.tap(buy);
      await tester.pump();
      await sheetComesAndGoes(tester);
      till.reply.complete(PurchaseOutcome.cancelled);
      await tester.pump(const Duration(milliseconds: 600));
      await frames(tester);
      expect(find.byType(PurchaseSuccessScreen), findsNothing);
      expect(find.text('Try 7 days free, then \$29.99/yr'), findsOneWidget);
    });
  });
}

/// A store that answers a purchase when the test says, and counts how often
/// it was asked to start one.
class _Till extends Subscription {
  _Till() : super(keyOverride: '');

  int buys = 0;

  /// Made on first use, inside the test's own clock: one made in setUp
  /// would answer on the real clock, which the test's frames never reach.
  late final Completer<PurchaseOutcome> reply = Completer<PurchaseOutcome>();

  @override
  Future<PurchaseOutcome> buy(Package package) {
    buys += 1;
    return reply.future;
  }
}

/// A reader's state whose plan takes as long to be written down as the test
/// says.
class _SlowApp extends AppState {
  final Completer<void> gate = Completer<void>();
  bool asked = false;

  @override
  Future<void> applyEntitlement(bool active) async {
    asked = true;
    await gate.future;
    await super.applyEntitlement(active);
  }
}
