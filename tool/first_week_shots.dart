// The evenings of a reader's first week in the real app, on the free plan:
// the card after the fifth as each evening has it (lib/state/sixth_line.dart),
// and what rises once it is thrown — Astute+'s page on the second
// (lib/state/first_offers.dart), What you want to learn on the fourth
// (AppState.skillsAskDue), Which parts on the fifth, the tip that Profile
// holds the rest on the sixth — or the finished day's shelf.
//
//   SHOTS=/some/folder flutter test tool/first_week_shots.dart \
//     --update-goldens [--name "evening 4 (en|it) dark"]
//
// Two pictures an evening: `<evening>-<lang>-<theme>-card` and `-after`; and
// the whole first run, a picture a page (`run-<lang>-<n>-<page>`), by
// --name "the first run en".
// The switches are the embedded document's, the ones that are live. PHONE
// is big (390 by 844, as built), se (375 by 667) or max (440 by 956).
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader, MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/first_days.dart' show openingFor;
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/main.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/sync/subscription.dart';
import 'package:astuto/widgets/pill_card_stack.dart';
import 'package:astuto/widgets/web/card_thumb.dart';

const Map<String, (Size, double, double)> _phones = {
  'big': (Size(390, 844), 47, 34),
  'se': (Size(375, 667), 20, 0),
  'max': (Size(440, 956), 62, 34),
};

/// The plans on sale: a year at 44.99 with two weeks free, a month at 6.99.
class _Store extends Subscription {
  _Store() : super(keyOverride: '');

  static _Store answered() {
    const PresentedOfferingContext context = PresentedOfferingContext(
      'default',
      null,
      null,
    );
    final Package year = Package(
      r'$rc_annual',
      PackageType.annual,
      const StoreProduct(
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
    final Package month = Package(
      r'$rc_monthly',
      PackageType.monthly,
      const StoreProduct(
        'com.astuto.app.plus.monthly',
        'Astute+',
        'Astute+',
        6.99,
        '€6.99',
        'EUR',
      ),
      context,
    );
    final _Store store = _Store();
    // ignore: invalid_use_of_visible_for_testing_member
    store.answerForTest(
      offering: Offering(
        'default',
        '',
        const {},
        [year, month],
        annual: year,
        monthly: month,
      ),
    );
    // ignore: invalid_use_of_visible_for_testing_member
    store.holdForTest(null);
    return store;
  }
}

/// The cards' pictures, from this checkout.
final Map<String, ImageProvider> _pictures = {};
ImageProvider _picture(Uri url) {
  final List<String> path = url.pathSegments;
  final String rel = path.sublist(path.indexOf('cards') + 1).join('/');
  return _pictures.putIfAbsent(rel, () {
    final File file = File('web/cards/$rel');
    return MemoryImage(
      file.existsSync() ? file.readAsBytesSync() : Uint8List(0),
    );
  });
}

String _day(int back) {
  final DateTime now = DateTime.now();
  return dateKey(DateTime(now.year, now.month, now.day - back));
}

/// The cards of the opening read before the [n]th day: five a day.
List<Pill> _before(int n) => [
  for (final Pill p in openingFor(DateTime.now()).reversed.take(5 * (n - 1))) p,
];

/// The reader on the evening of their [n]th day, those before it read, and
/// what those evenings asked answered as most would: the reminder yes, the
/// city later, nothing bought.
Map<String, Object> _reader(int n, String theme) => {
  'knowit.onboarded': true,
  'knowit.firstDays': true,
  'knowit.plus': false,
  'knowit.installedOn': _day(n - 1),
  'knowit.loved': ['space', 'history', 'psychology'],
  'knowit.streak': n - 1,
  'knowit.bestStreak': n - 1,
  if (n > 1) 'knowit.lastCompletionDate': _day(1),
  'knowit.completedDates': [for (int i = n - 1; i >= 1; i--) _day(i)],
  if (n > 1) ...{
    'knowit.pushAsked': true,
    'knowit.firstDayCelebratedOn': _day(n - 1),
    'knowit.heldOnce': true,
  },
  // Five a day before today's, and what a reader answers in them: two in
  // three right. LIKED is on for one who has liked a card.
  if (n > 1) ...{
    'knowit.seenIds': [for (final Pill p in _before(n)) p.id],
    'knowit.judgements': jsonEncode([
      for (final (int i, Pill p) in _before(n).where((p) => p.isGraded).indexed)
        {'c': 70, 'k': i % 3 != 2, 'p': p.id, 'd': _day(1)},
    ]),
    if (Platform.environment['LIKED'] == '1')
      'knowit.likedIds': [_before(n).first.id],
  },
  // The fourth evening's card said the fourth's thing: the sixth's says
  // another.
  if (n > 4) 'knowit.sixthSaid': '${_day(n - 4)}|tomorrow',
  if (n > 2) 'knowit.firstWeekOfferedOn': _day(n - 2),
  if (n > 3) 'knowit.reviewAsked': true,
  if (n > 4) 'knowit.skillsAskedOn': _day(n - 4),
  if (n > 5) 'knowit.partsOffer': 'done',
  if (n > 6) 'knowit.profileTipShown': true,
  'knowit.locationPermission': 'denied',
  'knowit.placeAsks': 9,
  'knowit.accountOffered': true,
  'knowit.widgetAsked': true,
  'knowit.levelTold': 99,
  'knowit.theme': theme,
};

void main() {
  setUpAll(() async {
    for (final MapEntry<String, String> e in {
      'Fraunces': 'assets/fonts/Fraunces.ttf',
      'Figtree': 'assets/fonts/Figtree.ttf',
      'MaterialIcons':
          '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    }.entries) {
      final FontLoader loader = FontLoader(e.key);
      final Uint8List bytes = await File(e.value).readAsBytes();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
      await loader.load();
    }
    PillBank.fetch = (url) async => null;
    Remote.fetch = (url) async => null;
    CardThumb.image = _picture;
  });

  final String out = Platform.environment['SHOTS'] ?? 'shots';
  final (Size size, double top, double bottom) =
      _phones[Platform.environment['PHONE'] ?? 'big']!;

  Future<void> frames(WidgetTester tester, int n) async {
    for (int f = 0; f < n; f++) {
      await tester.pump(const Duration(milliseconds: 90));
    }
  }

  /// The pictures on screen, decoded off the frame clock.
  Future<void> pictures(WidgetTester tester) async {
    for (int i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)),
      );
      await tester.pump(const Duration(milliseconds: 40));
    }
    // And come in: a cover fades over the words that stood for it.
    await frames(tester, 8);
  }

  Future<void> shoot(WidgetTester tester, String name) async {
    await pictures(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$out/$name.png'),
    );
  }

  Future<void> fling(WidgetTester tester) async {
    final Rect deck = tester.getRect(find.byType(PillCardStack));
    await tester.flingFrom(
      Offset(deck.center.dx, deck.top + 90),
      const Offset(-320, 0),
      900,
    );
    await frames(tester, 10);
  }

  /// The phone, its language and its store, as each picture has them.
  void phone(WidgetTester tester, String lang) {
    final TestPlatformDispatcher dispatcher = tester.platformDispatcher;
    dispatcher.localeTestValue = Locale(lang);
    dispatcher.localesTestValue = [Locale(lang)];
    final TestFlutterView view = tester.view;
    view.physicalSize = size * 3;
    view.devicePixelRatio = 3;
    view.padding = FakeViewPadding(top: top * 3, bottom: bottom * 3);
    view.viewPadding = FakeViewPadding(top: top * 3, bottom: bottom * 3);
    addTearDown(view.reset);
    addTearDown(dispatcher.clearLocaleTestValue);
    addTearDown(dispatcher.clearLocalesTestValue);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('astut/widget'),
      (call) async => call.method == 'installed' ? const <Object?>[] : null,
    );
    final Subscription before = Subscription.instance;
    // ignore: invalid_use_of_visible_for_testing_member
    Subscription.useForTest(_Store.answered());
    // ignore: invalid_use_of_visible_for_testing_member
    addTearDown(() => Subscription.useForTest(before));
  }

  // The whole first run as it is live, a picture at every page a reader
  // stops on, and how many taps it took: from the welcome to the day's five.
  for (final String lang in ['en', 'it']) {
    testWidgets('the first run $lang', (tester) async {
      phone(tester, lang);
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      debugDisableShadows = false;
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.setMockInitialValues({'knowit.theme': 'dark'});
      await tester.pumpWidget(const AstutoApp());
      await frames(tester, 30);
      int taps = 0;
      int page = 0;
      Future<void> stop(String name) =>
          shoot(tester, 'run-$lang-${page++}-$name');
      Future<void> press(Finder f, [int wait = 16]) async {
        taps++;
        await tester.tap(f.first);
        await frames(tester, wait);
      }

      Finder key(String k) => find.byKey(ValueKey(k));
      await stop('welcome');
      await press(key('intro-start'), 24);
      await stop('why');
      await press(key('personal-why-curiosity'), 24);
      await stop('when');
      await press(key('personal-when-morning'), 24);
      await stop('goal');
      await press(key('personal-commit'), 24);
      await stop('loves');
      for (final String s in ['space', 'history', 'psychology']) {
        await press(key('love-$s'), 6);
      }
      await stop('loves-three');
      await press(key('loves-done'), 10);
      await stop('after-three');
      await frames(tester, 60);
      await stop('card');
      debugPrint('the first run $lang: $taps taps, $page pages');
      await tester.pumpWidget(const SizedBox());
      await frames(tester, 4);
      debugDefaultTargetPlatformOverride = null;
      debugDisableShadows = true;
    });
  }

  for (int n = 1; n <= 7; n++) {
    for (final String lang in ['en', 'it']) {
      for (final String theme in ['dark', 'light']) {
        testWidgets('evening $n $lang $theme', (tester) async {
          phone(tester, lang);
          debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
          debugDisableShadows = false;
          // ignore: invalid_use_of_visible_for_testing_member
          SharedPreferences.setMockInitialValues(_reader(n, theme));
          await tester.pumpWidget(const AstutoApp());
          await frames(tester, 20);
          for (int i = 0; i < kPillsPerDay; i++) {
            await fling(tester);
          }
          await frames(tester, 20);
          // The first evening's celebration, closed as it is read.
          final Finder close = find.byKey(const ValueKey('first-day-close'));
          if (close.evaluate().isNotEmpty) {
            await tester.tap(close);
            await frames(tester, 14);
          }
          await shoot(tester, '$n-$lang-$theme-card');
          if (find.byType(PillCardStack).evaluate().isNotEmpty) {
            await fling(tester);
          }
          await frames(tester, 55);
          await shoot(tester, '$n-$lang-$theme-after');
          await tester.pumpWidget(const SizedBox());
          await frames(tester, 4);
          debugDefaultTargetPlatformOverride = null;
          debugDisableShadows = true;
        });
      }
    }
  }
}
