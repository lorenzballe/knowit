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

import 'package:astuto/books/summary_reader.dart';
import 'package:astuto/data/books.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/explore/blocks/bets/bets_day.dart';
import 'package:astuto/explore/blocks/bets/three.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/book_summary.dart' show SummaryRef;
import 'package:astuto/models/pill.dart';
import 'package:astuto/paths/chapter_end.dart';
import 'package:astuto/paths/path_steps.dart';
import 'package:astuto/paths/paths.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/archive_screen.dart';
import 'package:astuto/screens/first_card_screen.dart';
import 'package:astuto/screens/first_contact.dart';
import 'package:astuto/screens/intro_screen.dart';
import 'package:astuto/screens/journey_screen.dart';
import 'package:astuto/screens/loves_screen.dart';
import 'package:astuto/screens/paywall_screen.dart';
import 'package:astuto/screens/profile_screen.dart';
import 'package:astuto/screens/today_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/account.dart';
import 'package:astuto/sync/board.dart' show MemoryBoardStore;
import 'package:astuto/sync/subscription.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/deeper_sheet.dart';
import 'package:astuto/widgets/pill_card.dart';
import 'package:astuto/widgets/pill_card_stack.dart';
import 'package:astuto/widgets/streak_moment.dart';
import 'package:astuto/widgets/web/card_thumb.dart';

import '../test/explore/bets_host.dart'
    show BetsPage, BetsTestHost, loadBetsFonts;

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

  // ── Profile, and the streak told ─────────────────────────────────────

  for (final String top in ['a', 'b', 'c']) {
    testWidgets('profile top $top', (tester) async {
      _serve(
        parts: {
          'looks': {'profileTop': top},
        },
      );
      final AppState app = await _reader(tester);
      await host(
        tester,
        Builder(
          builder: (context) => Scaffold(
            backgroundColor: context.p.surface,
            body: SafeArea(
              child: ProfileScreen(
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
      await _shoot(tester, 'profile-top-$top');
    });
  }

  for (final int days in [100, 365]) {
    testWidgets('streak told at $days', (tester) async {
      await host(
        tester,
        StreakMomentScreen(days: days, freezes: 2, plus: false),
        phone: days == 365 ? _small : _tall,
        frames: 30,
      );
      await _shoot(tester, 'streak-$days');
    });
  }

  // ── The first run ────────────────────────────────────────────────────

  testWidgets('loves six', (tester) async {
    _serve(tunables: {'firstRun.lovesMost': 6});
    const List<String> six = [
      'space',
      'psychology',
      'food',
      'history',
      'music',
      'economics',
    ];
    await host(tester, LovesScreen(onDone: (_) {}, initial: six));
    await _shoot(tester, 'loves-six');
    await host(
      tester,
      FirstMirrorScreen(loved: six, onDone: (_) {}, onFix: () {}),
      phone: _small,
    );
    await _shoot(tester, 'loves-six-mirror');
  });

  for (final Brightness light in Brightness.values) {
    testWidgets('first card second of two ${light.name}', (tester) async {
      final AppState app = await _reader(
        tester,
        more: {'knowit.seenIds': <String>[]},
      );
      final List<Pill> two = [
        for (final Pill p in PillBank.cards)
          if (p.web == null && !p.asksSomething && p.scene == null) p,
      ].take(2).toList();
      await host(
        tester,
        FirstCardScreen(
          app: app,
          card: two.first,
          more: two.sublist(1),
          onDone: () {},
        ),
        light: light,
      );
      await _shoot(tester, 'first-card-1of2-${light.name}');
      await tester.flingFrom(
        tester.getCenter(find.byType(PillCardStack)),
        const Offset(-260, 0),
        1600,
      );
      await _frames(tester, 16);
      await _shoot(tester, 'first-card-2of2-${light.name}');
    });
  }

  // ── Today's challenge ────────────────────────────────────────────────

  for (final (
        String name,
        Map<String, Object?> numbers,
        Map<String, Object?> flags,
        Brightness light,
      )
      in [
        ('built', const {}, const {}, Brightness.dark),
        ('no-hand', const {}, {'challenge.hand': false}, Brightness.dark),
        (
          'no-hand-line',
          {'challenge.title': 44, 'challenge.facts': 1},
          {'challenge.hand': false, 'challenge.line': true},
          Brightness.light,
        ),
        (
          'small-title-no-facts',
          {'challenge.title': 26, 'challenge.facts': 0},
          const {},
          Brightness.dark,
        ),
        ('play-tall', {'challenge.play': 620}, const {}, Brightness.dark),
      ]) {
    testWidgets('challenge $name', (tester) async {
      final AppState app = await _reader(tester);
      await tester.runAsync(BetsDay.instance.load);
      await tester.runAsync(ThreeDays.instance.load);
      _serve(tunables: numbers, flags: flags);
      await host(
        tester,
        SafeArea(
          child: BetsPage(
            host: BetsTestHost(app, records: true),
            sections: [
              for (final (String id, String title) in const [
                ('three', ''),
                ('line-of-day', 'Line of the day'),
              ])
                ExploreSection.fromJson({
                  'id': id,
                  'block': id,
                  if (title.isNotEmpty) 'title': {'en': title},
                }),
            ],
          ),
        ),
        light: light,
      );
      if (name.startsWith('play')) {
        await tester.tap(find.byKey(const ValueKey('five-start')));
        await _frames(tester, 14);
        await _pictures(tester);
      }
      await _shoot(tester, 'challenge-$name');
    });
  }

  // ── A side taken with no "why" ───────────────────────────────────────

  testWidgets('no why', (tester) async {
    _serve(tunables: {'cards.why': 0});
    final Pill pill = PillBank.cards.firstWhere(
      (p) => p.challenge is TakeASide && p.web == null,
    );
    final Map<String, Answer> given = {};
    await host(
      tester,
      Builder(
        builder: (context) => Scaffold(
          backgroundColor: context.p.surface,
          body: SafeArea(
            child: PillCardStack(
              isSaved: (_) => false,
              onSave: (_) {},
              onShare: (_) {},
              deck: [pill],
              index: 0,
              onAdvance: () {},
              answerFor: (id) => given[id],
              reviewIds: const {},
              onAnswer: (id, response, confidence, reason) =>
                  given[id] = Answer(response),
            ),
          ),
        ),
      ),
    );
    await _shoot(tester, 'no-why-front');
    await tester.tap(find.text((pill.challenge as TakeASide).positions.first));
    await _frames(tester, 20);
    await _shoot(tester, 'no-why-turned');
  });

  // ── A book ───────────────────────────────────────────────────────────

  for (final (
        String name,
        int part,
        bool end,
        Map<String, Object?> numbers,
        Map<String, Object?> flags,
      )
      in [
        ('built', 0, false, const {}, const {}),
        ('text-210', 0, false, {'books.text': 210}, const {}),
        ('part-end-built', 0, true, const {}, const {}),
        ('part-end-no-question', 0, true, const {}, {'books.check': false}),
        ('second-free', 1, false, {'books.freeParts': 2}, const {}),
        ('third-gate', 2, false, {'books.freeParts': 2}, const {}),
      ]) {
    testWidgets('book $name', (tester) async {
      _serve(tunables: numbers, flags: flags);
      final AppState app = await _reader(tester);
      const String id = 'the-psychology-of-money';
      await host(
        tester,
        SummaryReaderScreen(
          app: app,
          book: booksOf(
            PillBank.live,
            today: app.today,
          ).firstWhere((b) => b.id == id),
          summaryRef: PillBank.summaryOf(id)!,
          at: part,
        ),
      );
      if (end) {
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('summary-next')),
          400,
          scrollable: find.byType(Scrollable).last,
        );
        await _frames(tester, 6);
      }
      await _shoot(tester, 'book-$name');
    });
  }

  for (final (String name, Map<String, Object?> flags) in [
    ('built', const {}),
    ('no-exercise', {'books.exercise': false}),
    ('no-takeaway', {'books.takeaway': false}),
    ('neither', {'books.exercise': false, 'books.takeaway': false}),
  ]) {
    testWidgets('book end $name', (tester) async {
      _serve(flags: flags);
      final AppState app = await _reader(tester, plus: true);
      const String id = 'the-psychology-of-money';
      final SummaryRef ref = PillBank.summaryOf(id)!;
      await host(
        tester,
        SummaryReaderScreen(
          app: app,
          book: booksOf(
            PillBank.live,
            today: app.today,
          ).firstWhere((b) => b.id == id),
          summaryRef: ref,
          at: ref.parts - 1,
        ),
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('summary-finish')),
        500,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.byKey(const ValueKey('summary-finish')));
      await _frames(tester, 14);
      await _shoot(tester, 'book-end-$name');
    });
  }

  // ── A path's questions done, the archive, a line for the day ─────────

  testWidgets('path end', (tester) async {
    _serve(tunables: {'path.passPct': 40});
    final AppState app = await _reader(tester, plus: true);
    final LearnPath path = everySubjectPath().firstWhere(
      (p) => p.chapters.first.steps.last is CheckStep,
    );
    final PathChapter chapter = path.chapters.first;
    final List<Pill> asked = [
      for (final PathStep s in chapter.steps)
        if (s is CardsStep) ...s.cards,
    ].take(5).toList();
    await host(
      tester,
      PathCheckEnd(
        app: app,
        path: path,
        check: chapter.steps.whereType<CheckStep>().last,
        asked: asked,
        right: [for (int i = 0; i < asked.length; i++) i.isEven && i < 4],
      ),
    );
    await _shoot(tester, 'path-end-40');
  });

  testWidgets('archive of three days', (tester) async {
    _serve(tunables: {'free.archiveDays': 3});
    final AppState app = await _reader(tester);
    await host(tester, ArchiveScreen(app: app, onBack: () {}));
    final Finder locked = find.byKey(const ValueKey('archive-locked'));
    await tester.scrollUntilVisible(
      locked,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await _frames(tester, 6);
    await _shoot(tester, 'archive-3-days');
  });

  testWidgets('line of the day, the server\'s', (tester) async {
    final AppState app = await _reader(tester);
    _serve(
      parts: {
        'explore': {
          'lines': [
            {
              'text':
                  'I will honour Christmas in my heart, and try to keep it '
                  'all the year.',
              'author': 'Charles Dickens',
              'work': 'A Christmas Carol',
              'year': '1843',
              'theme': 'life',
              'url': 'https://www.gutenberg.org/ebooks/46',
              'on': dateKey(app.today),
            },
          ],
        },
      },
    );
    await host(
      tester,
      SafeArea(
        child: BetsPage(
          host: BetsTestHost(app, records: true),
          sections: [
            ExploreSection.fromJson({
              'id': 'line-of-day',
              'block': 'line-of-day',
              'title': {'en': 'Line of the day'},
            }),
          ],
        ),
      ),
    );
    await _shoot(tester, 'line-of-day-server');
  });
}
