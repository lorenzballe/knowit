// Photographs the screens with their parts in another order, or fewer of
// them, as the server can set them (RemoteParts in lib/remote/knobs.dart, the
// looks and the parts of lib/remote/remote_screens.dart): each picture is
// the real screen with a document that says something other than the build,
// so that what moves is seen to move and to leave no hole behind.
//
//   SHOTS=/some/folder flutter test tool/remote_parts_shots.dart
//   … --plain-name 'done'      only the finished day's
//
// A camera, not a check: it lives outside test/ so CI never runs it.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/intro_screen.dart';
import 'package:astuto/screens/journey_screen.dart';
import 'package:astuto/screens/paywall_screen.dart';
import 'package:astuto/screens/today_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/subscription.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/deeper_sheet.dart';
import 'package:astuto/widgets/pill_card.dart';
import 'package:astuto/widgets/web/card_thumb.dart';

import '../test/explore/bets_host.dart' show loadBetsFonts;

class _Phone {
  const _Phone(this.size, this.top, this.bottom);
  final Size size;
  final double top, bottom;
}

const _Phone _tall = _Phone(Size(402, 874), 62, 34);
const _Phone _small = _Phone(Size(375, 667), 20, 0);

int _docs = 0;

/// The document the server gives: [parts], and the numbers and lists of
/// `app.tunables`, and its switches.
void _serve({
  Map<String, Object?> parts = const {},
  Map<String, Object?> tunables = const {},
  Map<String, Object?> flags = const {},
}) => Remote.adopt(
  RemoteConfig.parse(
    jsonEncode({
      'schema': 1,
      'hash': 'parts-shots-${_docs++}',
      'app': {'tunables': tunables, 'flags': flags},
      ...parts,
    }),
  ),
);

/// A card's picture, from the site's own folder rather than the network.
ImageProvider _local(Uri url) {
  final String path = url.path.startsWith('/cards/')
      ? url.path.substring('/cards/'.length)
      : url.path;
  final File file = File('web/cards/$path');
  return MemoryImage(file.existsSync() ? file.readAsBytesSync() : Uint8List(0));
}

/// The day's five, a picture each, from five subjects.
List<Pill> _five() {
  final Map<String, Pill> bySubject = {};
  for (final Pill p in PillBank.cards) {
    if (p.web?.thumbs?.front != null) bySubject.putIfAbsent(p.topic, () => p);
  }
  return bySubject.values.take(kPillsPerDay).toList();
}

/// A reader twelve days in, today's five read.
Future<AppState> _reader(
  WidgetTester tester, {
  bool plus = false,
  Map<String, Object> more = const {},
}) async {
  final DateTime now = DateTime.now();
  String day(int back) =>
      dateKey(DateTime(now.year, now.month, now.day - back));
  final List<String> deck = [for (final Pill p in _five()) p.id];
  SharedPreferences.setMockInitialValues({
    'knowit.onboarded': true,
    'knowit.plus': plus,
    'knowit.todayDate': day(0),
    'knowit.todayDeckIds': deck,
    'knowit.todayIndex': deck.length,
    'knowit.lastCompletionDate': day(0),
    'knowit.streak': 12,
    'knowit.bestStreak': 12,
    'knowit.completedDates': [for (int back = 11; back >= 0; back--) day(back)],
    'knowit.seenIds': [...PillBank.cards.take(60).map((p) => p.id), ...deck],
    'knowit.likedIds': [PillBank.cards[7].id],
    ...more,
  });
  final AppState app = AppState();
  await tester.runAsync(app.init);
  return app;
}

/// The store with a year on sale, two weeks free before it, and a month.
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
  const month = Package(
    r'$rc_monthly',
    PackageType.monthly,
    StoreProduct(
      'com.astuto.app.plus.monthly',
      'Astute+',
      'Astute+',
      9.99,
      '€9.99',
      'EUR',
    ),
    context,
  );
  return const Offering(
    'default',
    '',
    {},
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

/// Waits for the pictures on screen to come, as a phone would.
Future<void> _pictures(WidgetTester tester) async {
  for (int round = 0; round < 3; round++) {
    await tester.runAsync(() async {
      for (final Element e in find.byType(Image).evaluate().toList()) {
        try {
          await precacheImage((e.widget as Image).image, e, onError: (_, _) {});
        } catch (_) {}
      }
      await Future<void>.delayed(const Duration(milliseconds: 120));
    });
    await _frames(tester, 5);
  }
}

Future<void> _shoot(WidgetTester tester, String name) async {
  final String? dir = Platform.environment['SHOTS'];
  if (dir == null) return;
  final RenderRepaintBoundary b = tester.renderObject(
    find.byKey(const ValueKey('shot')),
  );
  await tester.runAsync(() async {
    final ui.Image image = await b.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    await Directory(dir).create(recursive: true);
    await File('$dir/$name.png').writeAsBytes(data!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  final Subscription before = Subscription.instance;
  setUpAll(() async {
    await loadBetsFonts();
    CardThumb.image = _local;
    PillBank.fetch = (url) async => null;
    Remote.fetch = (url) async => null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => Directory.systemTemp.path,
        );
  });
  setUp(Remote.reset);
  tearDown(() {
    Subscription.useForTest(before);
    Remote.reset();
    Remote.who = null;
  });

  Future<void> host(
    WidgetTester tester,
    Widget child, {
    _Phone phone = _tall,
    Brightness light = Brightness.dark,
    int frames = 16,
  }) async {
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
          locale: Locale(Platform.environment['LANG_SHOT'] ?? 'en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(light),
          home: child,
        ),
      ),
    );
    await _frames(tester, frames);
    await _pictures(tester);
  }

  // ── The finished day ─────────────────────────────────────────────────

  Widget today(AppState app) => Builder(
    builder: (context) => Scaffold(
      backgroundColor: context.p.surface,
      body: SafeArea(child: TodayScreen(app: app)),
    ),
  );

  for (final (String name, _Phone phone) in [('402', _tall), ('375', _small)]) {
    testWidgets('done as built $name', (tester) async {
      _serve();
      await host(tester, today(await _reader(tester)), phone: phone);
      await _shoot(tester, 'done-built-$name');
    });

    testWidgets('done the ways on first $name', (tester) async {
      _serve(
        tunables: {
          'done.parts': ['actions', 'shelf', 'tomorrow'],
        },
      );
      await host(tester, today(await _reader(tester)), phone: phone);
      await _shoot(tester, 'done-actions-first-$name');
    });

    for (final String head in ['title', 'masthead']) {
      testWidgets('done head $head $name', (tester) async {
        _serve(
          parts: {
            'looks': {'doneHead': head},
          },
        );
        await host(tester, today(await _reader(tester)), phone: phone);
        await _shoot(tester, 'done-head-$head-$name');
      });
    }
  }

  // ── The paywall, and the free days' offer ────────────────────────────

  void sell() => Subscription.useForTest(
    Subscription(keyOverride: '')
      ..answerForTest(offering: _onSale())
      ..holdForTest(null),
  );

  Future<void> down(WidgetTester tester, Finder scroll, double by) async {
    await tester.drag(scroll, Offset(0, -by), warnIfMissed: false);
    await _frames(tester, 10);
  }

  for (final (String name, Object? below) in [
    ('built', null),
    ('compare-first', ['compare', 'science', 'faq']),
  ]) {
    testWidgets('paywall under the fold, $name', (tester) async {
      sell();
      _serve(
        parts: {
          'paywall': {'below': below},
        },
      );
      final AppState app = await _reader(tester);
      await host(tester, PaywallScreen(app: app, source: 'see the plans'));
      final Finder scroll = find.byKey(const ValueKey('paywall-scroll'));
      await down(tester, scroll, 620);
      await _shoot(tester, 'paywall-below-$name-1');
      await down(tester, scroll, 620);
      await _shoot(tester, 'paywall-below-$name-2');
    });
  }

  for (final (String name, _Phone phone) in [('402', _tall), ('375', _small)]) {
    testWidgets('trial perks, four others $name', (tester) async {
      sell();
      _serve(
        tunables: {
          'trial.perks': ['read', 'gap', 'books', 'five', 'ask'],
        },
      );
      final AppState app = await _reader(tester);
      await host(
        tester,
        TrialOfferScreen(app: app, onDone: () {}),
        phone: phone,
      );
      await _shoot(tester, 'trial-perks-$name');
    });
  }

  // ── A card in words, and Go deeper ───────────────────────────────────

  /// A card in words of the bank with the most parts to its back.
  Pill words() =>
      ([
            for (final Pill p in PillBank.cards)
              if (p.web == null &&
                  p.asksSomething &&
                  p.trap.isNotEmpty &&
                  p.showsMove)
                p,
          ]..sort((a, b) {
            int parts(Pill p) =>
                (p.hasSimply ? 1 : 0) +
                (p.hasCounterpoint ? 1 : 0) +
                (p.showsAsk ? 1 : 0) +
                (p.why.isNotEmpty ? 1 : 0) +
                (p.views.length == 2 ? 1 : 0);
            return parts(b).compareTo(parts(a));
          }))
          .first;

  Widget back(Pill pill) => Builder(
    builder: (context) => Scaffold(
      backgroundColor: context.p.surface,
      body: Center(
        child: SizedBox(
          width: 366,
          height: 640,
          child: PillCard(
            pill: pill,
            flipped: true,
            given: const Answer('0', confidence: 70),
            onSave: () {},
            onShare: () {},
            onNote: () {},
          ),
        ),
      ),
    ),
  );

  for (final (String name, Object? parts) in [
    ('built', null),
    ('keep-first', ['keep', 'other', 'simply', 'trap']),
  ]) {
    testWidgets('card back $name', (tester) async {
      _serve(tunables: {'cards.back': parts});
      await host(tester, back(words()));
      await _shoot(tester, 'card-back-$name');
    });
  }

  for (final String foot in ['a', 'b', 'c', 'd']) {
    testWidgets('card foot $foot', (tester) async {
      _serve(
        parts: {
          'looks': {'cardFoot': foot},
        },
      );
      await host(tester, back(words()));
      await _shoot(tester, 'card-foot-$foot');
    });
  }

  Future<void> deeper(
    WidgetTester tester,
    String name, {
    Brightness light = Brightness.dark,
  }) async {
    final AppState app = await _reader(tester, plus: true);
    final Pill pill = PillBank.cards.firstWhere(
      (p) => p.simply.isNotEmpty && p.why.isNotEmpty && p.views.length == 2,
    );
    await host(
      tester,
      Builder(
        builder: (context) => Scaffold(
          backgroundColor: context.p.surface,
          body: Center(
            child: TextButton(
              onPressed: () => showDeeperSheet(context, app, pill),
              child: const Text('open'),
            ),
          ),
        ),
      ),
      light: light,
    );
    await tester.tap(find.text('open'));
    await _frames(tester, 24);
    // Drawn up as far as it goes.
    await tester.drag(find.byType(DeeperSheet), const Offset(0, -500));
    await _frames(tester, 10);
    await _shoot(tester, name);
  }

  for (final String style in [
    'app',
    'playful',
    'column',
    'panels',
    'magazine',
  ]) {
    testWidgets('deeper set as $style', (tester) async {
      _serve(
        parts: {
          'looks': {'deeper': style},
        },
      );
      await deeper(tester, 'deeper-$style');
    });
  }

  testWidgets('deeper, the two views first', (tester) async {
    _serve(
      tunables: {
        'deeper.parts': ['sides', 'simply'],
      },
    );
    await deeper(tester, 'deeper-sides-first');
  });

  // ── The opening and Your journey ─────────────────────────────────────

  testWidgets('intro, the source second', (tester) async {
    _serve(
      tunables: {
        'intro.scenes': ['source', 'tomorrow'],
      },
    );
    await host(
      tester,
      IntroScreen(onContinue: () {}, onSignIn: (_) async => false),
    );
    await tester.tapAt(const Offset(190, 120));
    await _frames(tester, 14);
    await _shoot(tester, 'intro-source-second');
  });

  for (final (String name, List<String>? parts) in [
    ('built', null),
    ('reason-first', ['reason', 'habits', 'weekGoal', 'subjects', 'learn']),
  ]) {
    testWidgets('journey $name', (tester) async {
      _serve(tunables: {'journey.chapters': parts});
      final AppState app = await _reader(tester, plus: true);
      await host(tester, JourneyScreen(app: app, onBack: () {}));
      await _frames(tester, 16);
      await _shoot(tester, 'journey-$name-1');
      await down(tester, find.byType(Scrollable).first, 700);
      await _shoot(tester, 'journey-$name-2');
    });
  }
}
