// Photographs the screens the server composes (lib/remote/remote_screens.dart,
// lib/remote/remote_messages.dart), for the owner: a banner on Today's
// finished day, a card in Profile, Profile in another order with another
// head, and the paywall with another headline — each from an example in
// remote/examples/, at night and on paper, on a 402 by 874 phone and a 375
// by 667 one.
//
//   SHOTS=/some/folder flutter test tool/remote_kit_shots.dart
//
// A camera, not a check: it lives outside test/ so CI never runs it.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/daily.dart' show dealDay;
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/remote/remote_messages.dart' show MessageLog;
import 'package:astuto/screens/paywall_screen.dart';
import 'package:astuto/screens/profile_screen.dart';
import 'package:astuto/screens/today_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/account.dart';
import 'package:astuto/sync/board.dart';
import 'package:astuto/sync/subscription.dart';
import 'package:astuto/widgets/remote_message.dart' show resetMessageSittingForTest;
import 'package:astuto/theme.dart';

import '../test/explore/bets_host.dart' show loadBetsFonts;

class _Phone {
  const _Phone(this.size, this.top, this.bottom);
  final Size size;
  final double top, bottom;
  String get name => '${size.width.round()}x${size.height.round()}';
}

const List<_Phone> _phones = [
  _Phone(Size(402, 874), 62, 34),
  _Phone(Size(375, 667), 20, 0),
];

int _docs = 0;

/// An example of remote/examples/, as its part.
Object? _example(String file) =>
    jsonDecode(File('remote/examples/$file').readAsStringSync());

void _serve(Map<String, Object?> parts) => Remote.adopt(
  RemoteConfig.parse(
    jsonEncode({'schema': 1, 'hash': 'kit-shots-${_docs++}', ...parts}),
  ),
);

/// The example messages, with no dates: every one of them due now.
Map<String, Object?> _messages(String id, String place) {
  final Map<String, Object?> doc = _example('messages-winter.json')! as Map<String, Object?>;
  final List<Object?> all = doc['messages']! as List<Object?>;
  final Map<String, Object?> m = Map.of(
    all.firstWhere((m) => (m! as Map)['id'] == id)! as Map<String, Object?>,
  );
  m.remove('audience');
  m.remove('subjects');
  m['place'] = place;
  return {
    'messages': [m],
  };
}

Offering _onSale() {
  const context = PresentedOfferingContext('default', null, null);
  final year = Package(
    r'$rc_annual',
    PackageType.annual,
    StoreProduct(
      'com.astuto.app.plus.yearly',
      'Astute+',
      'Astute+',
      29.99,
      '€29.99',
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
  final month = Package(
    r'$rc_monthly',
    PackageType.monthly,
    StoreProduct(
      'com.astuto.app.plus.monthly',
      'Astute+',
      'Astute+',
      3.99,
      '€3.99',
      'EUR',
    ),
    context,
  );
  return Offering(
    'default',
    '',
    const {},
    [year, month],
    annual: year,
    monthly: month,
  );
}

Future<void> _frames(WidgetTester tester, int n) async {
  for (int i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _shoot(WidgetTester tester, String name) async {
  final String? dir = Platform.environment['SHOTS'];
  if (dir == null) return;
  final RenderRepaintBoundary b = tester.renderObject(
    find.byKey(const ValueKey('shot')),
  );
  await tester.runAsync(() async {
    final ui.Image image = await b.toImage(pixelRatio: 3);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    await Directory(dir).create(recursive: true);
    await File('$dir/$name.png').writeAsBytes(data!.buffer.asUint8List());
  });
}

/// A reader twelve days in, today's five read.
Future<AppState> _reader(WidgetTester tester, {bool finished = true}) async {
  final DateTime now = DateTime.now();
  String day(int back) => dateKey(now.subtract(Duration(days: back)));
  final List<String> deck = dealDay(
    date: now,
  ).cards.take(kPillsPerDay).map((p) => p.id).toList();
  SharedPreferences.setMockInitialValues({
    'knowit.onboarded': true,
    if (finished) ...{
      'knowit.todayDate': day(0),
      'knowit.todayDeckIds': deck,
      'knowit.todayIndex': deck.length,
      'knowit.lastCompletionDate': day(0),
      'knowit.seenIds': deck,
    },
    'knowit.streak': 12,
    'knowit.completedDates': [for (int back = 11; back >= 0; back--) day(back)],
  });
  final AppState app = AppState();
  await tester.runAsync(app.init);
  return app;
}

void main() {
  final Subscription before = Subscription.instance;
  setUpAll(() async {
    await loadBetsFonts();
    PillBank.fetch = (url) async => null;
    Remote.fetch = (url) async => null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => Directory.systemTemp.path,
        );
  });
  setUp(() {
    Remote.reset();
    MessageLog.resetForTest();
    resetMessageSittingForTest();
  });
  tearDown(() {
    Subscription.useForTest(before);
    Remote.reset();
    Remote.who = null;
  });

  Future<void> host(
    WidgetTester tester,
    _Phone phone,
    Brightness light,
    Widget child,
  ) async {
    tester.view.physicalSize = phone.size * 3;
    tester.view.devicePixelRatio = 3;
    final FakeViewPadding pad = FakeViewPadding(
      top: phone.top * 3,
      bottom: phone.bottom * 3,
    );
    tester.view.padding = pad;
    tester.view.viewPadding = pad;
    addTearDown(tester.view.reset);
    debugDisableShadows = false;
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() {
      debugDisableShadows = true;
      debugDefaultTargetPlatformOverride = null;
    });
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('shot'),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(light),
          home: child,
        ),
      ),
    );
    await _frames(tester, 16);
  }

  Widget profile(AppState app) => Builder(
    builder: (context) => Scaffold(
      backgroundColor: context.p.surface,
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

  for (final _Phone phone in _phones) {
    for (final Brightness light in Brightness.values) {
      final String look = light == Brightness.dark ? 'dark' : 'light';
      final String tag = '${phone.name}-$look';

      testWidgets('today banner $tag', (tester) async {
        _serve({'messages': _messages('second-week-plans', 'today')});
        final AppState app = await _reader(tester);
        await host(
          tester,
          phone,
          light,
          Builder(
            builder: (context) => Scaffold(
              backgroundColor: context.p.surface,
              body: SafeArea(child: TodayScreen(app: app)),
            ),
          ),
        );
        expect(
          find.byKey(const ValueKey('message-second-week-plans')),
          findsOneWidget,
        );
        await _shoot(tester, 'today-banner-$tag');
      });

      testWidgets('profile card $tag', (tester) async {
        _serve({'messages': _messages('winter-books', 'profile')});
        final AppState app = await _reader(tester);
        await host(tester, phone, light, profile(app));
        expect(find.byKey(const ValueKey('message-winter-books')), findsOneWidget);
        await _shoot(tester, 'profile-card-$tag');
      });

      testWidgets('profile banner $tag', (tester) async {
        _serve({'messages': _messages('space-week', 'profile')});
        final AppState app = await _reader(tester);
        await host(tester, phone, light, profile(app));
        expect(find.byKey(const ValueKey('message-space-week')), findsOneWidget);
        await _shoot(tester, 'profile-banner-$tag');
      });

      testWidgets('profile reordered $tag', (tester) async {
        _serve({'profile': _example('profile-library-first.json')});
        final AppState app = await _reader(tester);
        await host(tester, phone, light, profile(app));
        await _shoot(tester, 'profile-reordered-$tag');
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -420));
        await _frames(tester, 8);
        await _shoot(tester, 'profile-reordered-down-$tag');
      });

      testWidgets('paywall spring $tag', (tester) async {
        Subscription.useForTest(
          Subscription(keyOverride: '')
            ..answerForTest(offering: _onSale())
            ..holdForTest(null),
        );
        _serve({'paywall': _example('paywall-spring.json')});
        final AppState app = await _reader(tester);
        await host(
          tester,
          phone,
          light,
          PaywallScreen(app: app, source: 'see the plans'),
        );
        expect(find.textContaining('spring', findRichText: true), findsWidgets);
        await _shoot(tester, 'paywall-spring-$tag');
      });

      testWidgets('library sheet $tag', (tester) async {
        _serve({'messages': _messages('library-tour', 'profile')});
        final AppState app = await _reader(tester);
        await host(tester, phone, light, profile(app));
        await _frames(tester, 10);
        expect(find.byKey(const ValueKey('message-library-tour')), findsOneWidget);
        await _shoot(tester, 'sheet-$tag');
      });
    }
  }
}
