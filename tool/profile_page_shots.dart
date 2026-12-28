// Photographs the whole of Profile in one picture, and the page behind its
// gear, on the owner's phone (390 points wide), at night and on paper: how
// long the page about the reader is, and what stands on it.
//
//   flutter test tool/profile_page_shots.dart --update-goldens \
//     --dart-define=PAGE_DIR=/some/folder
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/daily.dart' show dealDay;
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/main.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/models/place.dart';
import 'package:astuto/sync/place_finder.dart';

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

/// A phone that can be asked where it is, as a reader's can: the settings
/// have the row for the place then.
class _Phone implements PlaceFinder {
  @override
  bool get canAsk => true;

  @override
  Future<LocationAccess> access() async => LocationAccess.notAsked;

  @override
  Future<LocationAccess> ask() async => LocationAccess.denied;

  @override
  Future<bool?> precise() async => null;

  @override
  Future<Place?> find() async => null;

  @override
  Future<bool> openSettings() async => false;
}

void _prefs(Map<String, Object> values) {
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues(values);
}

/// A reader three weeks in: most days read, a few missed, answers that
/// start a little over half right and end three in four, the cards harder
/// as they go. [plus] has today's five read; the free reader is three in.
Map<String, Object> _reader({required bool plus, required String theme}) {
  final rand = math.Random(11);
  final DateTime now = DateTime.now();
  final DateTime today = DateTime(now.year, now.month, now.day);
  String day(int back) => dateKey(today.subtract(Duration(days: back)));
  // Missed: five days ago (so the streak is four, or five with today), and
  // two more further back.
  const Set<int> missed = {5, 11, 16};
  const int first = 21;

  // The cards that ask, by how hard; the bank's easy cards ask nothing, and
  // are read between them.
  List<Pill> asking(Difficulty d) => [
    for (final Pill p in PillBank.cards)
      if (p.isGraded && p.difficulty == d) p,
  ];
  final List<Pill> medium = asking(Difficulty.medium);
  final List<Pill> hardest = asking(Difficulty.hard);
  final List<Pill> told = [
    for (final Pill p in PillBank.cards)
      if (!p.isGraded) p,
  ];

  final List<String> seen = [];
  final List<String> completed = [];
  final List<Map<String, Object>> judged = [];
  var m = 0, h = 0, r = 0;
  for (int back = first; back >= 1; back--) {
    if (missed.contains(back)) continue;
    completed.add(day(back));
    final double t = (first - back) / first;
    for (int i = 0; i < kPillsPerDay; i++) {
      if (i >= 3) {
        seen.add(told[r++ % told.length].id);
        continue;
      }
      final bool hard = rand.nextDouble() < 0.2 + 0.4 * t;
      final Pill card = hard
          ? hardest[h++ % hardest.length]
          : medium[m++ % medium.length];
      seen.add(card.id);
      {
        final double chance = (hard ? 0.4 : 0.55) + 0.25 * t;
        judged.add({
          'c': 60 + 10 * rand.nextInt(4),
          'k': rand.nextDouble() < chance,
          'p': card.id,
          'd': day(back),
        });
      }
    }
  }

  final List<String> deck = dealDay(date: now).cards
      .take(kPillsPerDay)
      .map((p) => p.id)
      .toList();
  final int readNow = plus ? kPillsPerDay : 3;
  // Today's answers: the free reader is three cards in, the Astute+ reader
  // done, two of them right either way.
  for (final (int i, String id) in deck.take(readNow).indexed) {
    final Pill? card = PillBank.byId(id);
    if (card == null || !card.isGraded) continue;
    judged.add({'c': 70, 'k': i != 1, 'p': id, 'd': day(0)});
  }
  if (plus) completed.add(day(0));

  return {
    'knowit.onboarded': true,
    'knowit.plus': plus,
    'knowit.streak': plus ? 5 : 4,
    'knowit.bestStreak': 9,
    'knowit.lastCompletionDate': plus ? day(0) : day(1),
    'knowit.completedDates': completed,
    'knowit.seenIds': [...seen, ...deck.take(readNow)],
    'knowit.judgements': jsonEncode(judged),
    'knowit.todayDate': day(0),
    'knowit.todayDeckIds': deck,
    'knowit.todayIndex': readNow,
    'knowit.theme': theme,
  };
}

const String _dir = String.fromEnvironment(
  'PAGE_DIR',
  defaultValue: 'shots/profile-page',
);
const String _lang = String.fromEnvironment('PAGE_LANG', defaultValue: 'en');
const int _wide = int.fromEnvironment('PAGE_WIDTH', defaultValue: 390);

void main() {
  setUpAll(_loadFonts);
  // ignore: invalid_use_of_visible_for_testing_member
  setUp(() => PlaceFinder.useForTest(_Phone()));

  void phone(double height, double ratio) {
    final dispatcher = TestWidgetsFlutterBinding.instance.platformDispatcher;
    final view = dispatcher.views.first;
    view.physicalSize = Size(_wide * ratio, height * ratio);
    view.devicePixelRatio = ratio;
    view.padding = FakeViewPadding(top: 47 * ratio, bottom: 34 * ratio);
    view.viewPadding = FakeViewPadding(top: 47 * ratio, bottom: 34 * ratio);
    dispatcher.localeTestValue = const Locale(_lang);
    dispatcher.localesTestValue = [const Locale(_lang)];
  }

  tearDown(() {
    // ignore: invalid_use_of_visible_for_testing_member
    PlaceFinder.useForTest(null);
    final dispatcher = TestWidgetsFlutterBinding.instance.platformDispatcher;
    dispatcher.views.first.reset();
    dispatcher.clearLocaleTestValue();
    dispatcher.clearLocalesTestValue();
  });

  Future<void> settle(WidgetTester tester) async {
    for (int f = 0; f < 14; f++) {
      await tester.pump(const Duration(milliseconds: 90));
    }
  }

  Future<void> shoot(String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('$_dir/$name.png'),
  );

  for (final String theme in ['dark', 'light']) {
    for (final bool plus in [false, true]) {
      final String who = '$theme-${plus ? 'plus' : 'free'}';
      testWidgets('page $who', (tester) async {
        phone(3300, 2);
        _prefs(_reader(plus: plus, theme: theme));
        await tester.pumpWidget(const AstutoApp());
        await settle(tester);
        await tester.tap(find.byKey(const ValueKey('tab-Profile')));
        await settle(tester);
        await shoot('page-$who');
        final Finder gear = find.byKey(const ValueKey('profile-settings'));
        if (gear.evaluate().isEmpty) return;
        await tester.tap(gear);
        await settle(tester);
        await shoot('settings-page-$who');
      });

      testWidgets('phone $who', (tester) async {
        phone(844, 3);
        _prefs(_reader(plus: plus, theme: theme));
        await tester.pumpWidget(const AstutoApp());
        await settle(tester);
        await tester.tap(find.byKey(const ValueKey('tab-Profile')));
        await settle(tester);
        await shoot('phone-$who');
        final Finder gear = find.byKey(const ValueKey('profile-settings'));
        if (gear.evaluate().isEmpty) return;
        await tester.tap(gear);
        await settle(tester);
        await shoot('settings-$who');
      });
    }
  }
}
