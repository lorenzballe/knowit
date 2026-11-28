// Photographs the end of the day in the real app, on an iPhone:
//
// * the first day's celebration (lib/widgets/first_day.dart) as it is
//   taken, the fifth card thrown: the ring going round (first-<lang>-<theme>
//   -1), the confetti thrown as it closes (-2), the confetti at its widest
//   (-3) and the settled finish (-4); in Italian and in English, at night
//   and on paper; and for a reader who asked for less motion, the still
//   finish (first-<lang>-<theme>-still);
// * the points moment of the days after the first (lib/widgets/
//   points_moment.dart) over the finished day's shelf, the card after the
//   fifth thrown: as it opens (points-<lang>-<theme>-1), at its widest (-2)
//   and as it goes (-3); with less motion (-still); and the shelf once it
//   has gone (-4);
// * both on the 320-wide phone in German (first-de-small, points-de-small).
//
//   SHOTS=/some/folder LANG_SHOT=it flutter test tool/day_end_shots.dart --update-goldens
//
// A camera, not a check: it lives outside test/ so CI never runs it. SHOTS
// is where the pictures go (tool/shots by default); LANG_SHOT is the
// phone's language, Italian when not given (English is shot too, by
// name). Shadows soft, as a phone draws them.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/daily.dart' show dealDay;
import 'package:astuto/data/first_days.dart' show FirstCard, kFirstDays;
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/main.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/sync/push.dart';
import 'package:astuto/widgets/pill_card_stack.dart';
import 'package:astuto/widgets/web/card_thumb.dart';

import '../test/flutter_test_config.dart' show NoPicture;

Future<void> _loadFonts() async {
  final fonts = {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
    'MaterialIcons':
        '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  };
  for (final entry in fonts.entries) {
    final loader = FontLoader(entry.key);
    final bytes = await File(entry.value).readAsBytes();
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
    await loader.load();
  }
}

void _prefs(Map<String, Object> values) {
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues(values);
}

void _push(Push push) {
  // ignore: invalid_use_of_visible_for_testing_member
  Push.useForTest(push);
}

/// The system's notification prompt, there to be put, and answered yes.
class _Asker extends Push {
  @override
  bool get canAsk => true;

  @override
  Future<String?> ask() async => 'token-a';

  @override
  Future<String?> refresh() async => null;
}

String _day(int back) {
  final DateTime now = DateTime.now();
  return dateKey(DateTime(now.year, now.month, now.day - back));
}

/// Today's five, as the day deals them.
List<String> _five() =>
    dealDay(date: DateTime.now()).cards
        .take(kPillsPerDay)
        .map((p) => p.id)
        .toList();

/// [n] answers given today on cards of middling difficulty outside the
/// five (either day's), right as [right] says, said [sure] sure.
String _answers(List<bool> right, List<int> sure) {
  final List<String> five = [..._five(), ..._openingFive()];
  final List<Pill> cards = PillBank.cards
      .where((p) => p.isGraded && p.difficulty == Difficulty.medium)
      .where((p) => !five.contains(p.id))
      .take(right.length)
      .toList();
  return jsonEncode([
    for (var i = 0; i < cards.length; i++)
      {'c': sure[i], 'k': right[i], 'p': cards[i].id, 'd': _day(0)},
  ]);
}

/// The opening's first five, as a new reader of this build is dealt them
/// (lib/data/first_days.dart): Nature, Food, Thinking, Psychology, Science.
List<String> _openingFive() => [
  for (final FirstCard c in kFirstDays)
    if (c.day == 1) c.id,
];

/// A new reader on the free plan, on their first day, dealt the opening's
/// five, four of them read in the evening, four answers given, three right,
/// 80, 70, 60 and 70 sure: 70% sure, 75% right, a close match.
Map<String, Object> _firstDay(String theme) {
  final List<String> five = _openingFive();
  return {
    'knowit.onboarded': true,
    'knowit.firstDays': true,
    'knowit.plus': false,
    'knowit.todayDate': _day(0),
    'knowit.todayDeckIds': five,
    'knowit.todayIndex': kPillsPerDay - 1,
    'knowit.seenIds': five.take(kPillsPerDay - 1).toList(),
    'knowit.readStarts': '{"${_day(0)}":1145}',
    'knowit.judgements': _answers([true, true, false, true], [80, 70, 60, 70]),
    'knowit.theme': theme,
  };
}

/// A reader on their fourth day, three kept in a row before it, four of
/// today's five read and three answers given, all right; everything the
/// shell asks at a finished day already asked, and the levels told, so the
/// evening has nothing but its points.
Map<String, Object> _laterDay(String theme) {
  final List<String> five = _five();
  return {
    'knowit.onboarded': true,
    'knowit.plus': false,
    'knowit.streak': 3,
    'knowit.bestStreak': 3,
    'knowit.lastCompletionDate': _day(1),
    'knowit.completedDates': [_day(3), _day(2), _day(1)],
    'knowit.todayDate': _day(0),
    'knowit.todayDeckIds': five,
    'knowit.todayIndex': kPillsPerDay - 1,
    'knowit.seenIds': five.take(kPillsPerDay - 1).toList(),
    'knowit.readStarts':
        '{"${_day(3)}":1150,"${_day(2)}":1140,"${_day(1)}":1160,'
        '"${_day(0)}":1145}',
    'knowit.judgements': _answers([true, true, true], [70, 80, 70]),
    'knowit.pushAsked': true,
    'knowit.accountOffered': true,
    'knowit.widgetAsked': true,
    'knowit.locationPermission': 'denied',
    'knowit.placeAsks': 2,
    'knowit.levelTold': 99,
    'knowit.theme': theme,
  };
}

void main() {
  setUpAll(() async {
    await _loadFonts();
    PillBank.fetch = (url) async => null;
    Remote.fetch = (url) async => null;
    // A card's picture fails at once, as under test, so a card on the shelf
    // is drawn as it is without one rather than waiting, grey, on a network
    // there is none of here.
    CardThumb.image = NoPicture.new;
  });

  final String out = Platform.environment['SHOTS'] ?? 'shots';
  final Locale phone = Locale(Platform.environment['LANG_SHOT'] ?? 'it');

  void speak(Locale locale) {
    final dispatcher = TestWidgetsFlutterBinding.instance.platformDispatcher;
    dispatcher.localeTestValue = locale;
    dispatcher.localesTestValue = [locale];
  }

  setUp(() {
    final dispatcher = TestWidgetsFlutterBinding.instance.platformDispatcher;
    // A European phone's clock.
    dispatcher.alwaysUse24HourFormatTestValue = true;
    final view = dispatcher.views.first;
    view.physicalSize = const Size(390, 844) * 3;
    view.devicePixelRatio = 3;
    // An iPhone's notch and home bar.
    view.padding = const FakeViewPadding(top: 47 * 3, bottom: 34 * 3);
    view.viewPadding = const FakeViewPadding(top: 47 * 3, bottom: 34 * 3);
    speak(phone);
    _push(_Asker());
  });

  tearDown(() {
    final dispatcher = TestWidgetsFlutterBinding.instance.platformDispatcher;
    dispatcher.views.first.reset();
    dispatcher.clearLocaleTestValue();
    dispatcher.clearLocalesTestValue();
    dispatcher.clearAlwaysUse24HourTestValue();
    dispatcher.clearAccessibilityFeaturesTestValue();
    _push(Push());
  });

  Future<void> settle(WidgetTester tester, {int frames = 14}) async {
    for (int f = 0; f < frames; f++) {
      await tester.pump(const Duration(milliseconds: 90));
    }
  }

  Future<void> shoot(String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('$out/$name.png'),
  );

  /// The card on top of the deck, thrown from its question.
  Future<void> fling(WidgetTester tester) async {
    final Rect deck = tester.getRect(find.byType(PillCardStack));
    await tester.flingFrom(
      Offset(deck.center.dx, deck.top + 90),
      const Offset(-320, 0),
      900,
    );
  }

  /// Frames a sixtieth of a second apart until [what] is there, at most
  /// three seconds of them; then how long ago it came, in milliseconds.
  Future<int> until(WidgetTester tester, Finder what) async {
    for (int f = 0; f < 180; f++) {
      if (what.evaluate().isNotEmpty) return 0;
      await tester.pump(const Duration(milliseconds: 16));
    }
    throw StateError('never came: $what');
  }

  /// [at] milliseconds after a moment came, from [since] after it.
  Future<int> to(WidgetTester tester, int since, int at) async {
    if (at > since) await tester.pump(Duration(milliseconds: at - since));
    return at;
  }

  Future<void> open(
    WidgetTester tester,
    Map<String, Object> prefs, {
    bool still = false,
  }) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    debugDisableShadows = false;
    if (still) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
    }
    _prefs(prefs);
    await tester.pumpWidget(const AstutoApp());
    await settle(tester, frames: 20);
  }

  Future<void> leave(WidgetTester tester) async {
    // The evening's own beats run out first: the shelf's moments look for
    // their turn a little after it lands.
    await settle(tester, frames: 40);
    await tester.pumpWidget(const SizedBox());
    debugDefaultTargetPlatformOverride = null;
    debugDisableShadows = true;
  }

  final Finder celebration = find.byKey(const ValueKey('first-day'));
  final Finder moment = find.byKey(const ValueKey('points-moment'));

  // The first day's celebration, frame by frame: the ring going round, the
  // throw, the confetti at its widest, coming down round the ring and the
  // words, the finish.
  for (final String lang in {phone.languageCode, 'en'}) {
    for (final String theme in ['dark', 'light']) {
      testWidgets('first-$lang-$theme', (tester) async {
        speak(Locale(lang));
        await open(tester, _firstDay(theme));
        await fling(tester);
        int at = await until(tester, celebration);
        at = await to(tester, at, 820);
        await shoot('first-$lang-$theme-1');
        at = await to(tester, at, 1420);
        await shoot('first-$lang-$theme-2');
        at = await to(tester, at, 1900);
        await shoot('first-$lang-$theme-3');
        at = await to(tester, at, 2700);
        await shoot('first-$lang-$theme-fall');
        at = await to(tester, at, 4400);
        await shoot('first-$lang-$theme-4');
        await leave(tester);
      });
    }
    testWidgets('first-$lang-dark-still', (tester) async {
      speak(Locale(lang));
      await open(tester, _firstDay('dark'), still: true);
      await fling(tester);
      await until(tester, celebration);
      await settle(tester, frames: 4);
      await shoot('first-$lang-dark-still');
      await leave(tester);
    });
  }

  // The points moment over the shelf of a fourth day: as it opens, at its
  // widest, as it goes; with less motion; and the shelf after it.
  for (final String lang in {phone.languageCode, 'en'}) {
    for (final String theme in ['dark', 'light']) {
      testWidgets('points-$lang-$theme', (tester) async {
        speak(Locale(lang));
        await open(tester, _laterDay(theme));
        await fling(tester);
        await settle(tester, frames: 12);
        // The card after the fifth, thrown: the shelf lands.
        expect(find.byKey(const ValueKey('magic-card')), findsOneWidget);
        await fling(tester);
        int at = await until(tester, moment);
        at = await to(tester, at, 560);
        await shoot('points-$lang-$theme-1');
        at = await to(tester, at, 980);
        await shoot('points-$lang-$theme-2');
        at = await to(tester, at, 1980);
        await shoot('points-$lang-$theme-3');
        at = await to(tester, at, 2900);
        await tester.pump();
        expect(moment, findsNothing);
        await shoot('points-$lang-$theme-4');
        await leave(tester);
      });
    }
    testWidgets('points-$lang-dark-still', (tester) async {
      speak(Locale(lang));
      await open(tester, _laterDay('dark'), still: true);
      await fling(tester);
      await settle(tester, frames: 12);
      await fling(tester);
      await until(tester, moment);
      await tester.pump(const Duration(milliseconds: 800));
      await shoot('points-$lang-dark-still');
      await leave(tester);
    });
  }

  // The 320-wide phone, no notch, in German.
  Future<void> small(WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 568) * 3;
    tester.view.padding = const FakeViewPadding(top: 20 * 3);
    tester.view.viewPadding = const FakeViewPadding(top: 20 * 3);
    speak(const Locale('de'));
  }

  testWidgets('first-de-small', (tester) async {
    await small(tester);
    await open(tester, _firstDay('dark'));
    await fling(tester);
    int at = await until(tester, celebration);
    at = await to(tester, at, 1700);
    await shoot('first-de-small-peak');
    await to(tester, at, 4400);
    await shoot('first-de-small');
    await leave(tester);
  });

  testWidgets('points-de-small', (tester) async {
    await small(tester);
    await open(tester, _laterDay('dark'));
    await fling(tester);
    await settle(tester, frames: 12);
    await fling(tester);
    final int at = await until(tester, moment);
    await to(tester, at, 980);
    await shoot('points-de-small');
    await leave(tester);
  });
}
