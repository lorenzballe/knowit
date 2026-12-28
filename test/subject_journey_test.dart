// A subject's own journey: the way in from Explore when the subject is in
// view, and the page itself, open on Astute+ and veiled on the free plan.
//
// Photographs, with --dart-define=SHOTS=true:
//   flutter test test/subject_journey_test.dart --update-goldens --dart-define=SHOTS=true

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart' show dateKey;
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/main.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/screens/paywall_screen.dart';
import 'package:astuto/screens/subject_home_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';

const bool _shots = bool.fromEnvironment('SHOTS');
const String _dir =
    '/tmp/claude-0/s/601910392173/scratchpad/shots/subjectjourney';
final AppLocalizations en = lookupAppLocalizations(const Locale('en'));

Future<void> _loadFonts() async {
  final fonts = {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
    'MaterialIcons':
        '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  };
  for (final face in fonts.entries) {
    final loader = FontLoader(face.key);
    final bytes = await File(face.value).readAsBytes();
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
    await loader.load();
  }
}

Future<void> _shoot(String name) async {
  if (!_shots) return;
  await expectLater(
    find.byType(MaterialApp).first,
    matchesGoldenFile(Uri.file('$_dir/$name.png')),
  );
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 90));
  }
}

/// A reader some weeks into Economics: cards read across eight weeks,
/// answers right and wrong, a few due again, a book begun.
Map<String, Object> _reader({required bool plus, bool paper = false}) {
  final DateTime now = DateTime.now();
  final List<Pill> econ = PillBank.live
      .where((p) => p.topic == 'Economics' && p.book == null && p.place == null)
      .toList();
  final List<Pill> read = econ.take(46).toList();
  final Map<String, List<String>> days = {};
  for (int i = 0; i < read.length; i++) {
    // More each week, as a habit takes.
    final int ago = (i * i) % 52;
    days
        .putIfAbsent(dateKey(now.subtract(Duration(days: ago))), () => [])
        .add(read[i].id);
  }
  String right(Pill p) {
    for (final r in ['0', '1', '2', '3', 'true', 'false']) {
      if (p.challenge.accepts(r)) return r;
    }
    return '0';
  }

  final String yesterday = dateKey(now.subtract(const Duration(days: 1)));
  final String later = dateKey(now.add(const Duration(days: 9)));
  final List<Pill> answered = read.where((p) => p.isGraded).take(24).toList();
  final Map<String, Object> answers = {
    for (int i = 0; i < answered.length; i++)
      answered[i].id: {
        'r': i % 5 == 0 ? 'zz' : right(answered[i]),
        's': 1,
        'd': i < 3 ? yesterday : later,
      },
  };
  final List<Pill> book = PillBank.live
      .where((p) => p.topic == 'Economics' && p.book != null)
      .toList();
  return {
    'knowit.onboarded': true,
    'knowit.plus': plus,
    if (paper) 'knowit.theme': 'light',
    'knowit.seenIds': [
      ...read.map((p) => p.id),
      ...book.take(2).map((p) => p.id),
    ],
    'knowit.readDays': jsonEncode(days),
    'knowit.answersJson': jsonEncode(answers),
  };
}

Future<AppState> _app(WidgetTester tester, Map<String, Object> prefs) async {
  return await tester.runAsync(() async {
    SharedPreferences.setMockInitialValues(prefs);
    final AppState app = AppState();
    await app.init();
    return app;
  }) as AppState;
}

Future<void> _pumpPage(
  WidgetTester tester,
  AppState app, {
  Brightness brightness = Brightness.dark,
  Locale? locale,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      theme: buildAstutoTheme(brightness),
      home: SubjectHomeScreen(app: app, topicKey: 'economics'),
    ),
  );
  await _settle(tester);
}

void main() {
  setUpAll(() async {
    if (_shots) await _loadFonts();
  });

  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(402, 874) * 3;
    view.devicePixelRatio = 3;
  });

  tearDown(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
  });

  testWidgets('its three figures stand in boxes of one height, whichever '
      'words take two lines', (tester) async {
    final AppState app = await _app(tester, _reader(plus: true, paper: false));
    // "QUESTA SETTIMANA" takes two lines, its neighbours one.
    await _pumpPage(tester, app, locale: const Locale('it'));
    expect(tester.takeException(), isNull);
    final List<Rect> boxes = [
      for (final String k in ['right', 'week', 'due'])
        tester.getRect(find.byKey(ValueKey('subject-stat-$k'))),
    ];
    for (final Rect r in boxes) {
      expect(r.top, moreOrLessEquals(boxes.first.top));
      expect(r.height, moreOrLessEquals(boxes.first.height));
      expect(r.width, moreOrLessEquals(boxes.first.width));
    }
  });

  for (final paper in [false, true]) {
    final String tone = paper ? 'light' : 'dark';

    for (final plus in [true, false]) {
      final String plan = plus ? 'plus' : 'free';
      testWidgets('Explore leads to the subject in view, $plan, $tone', (
        tester,
      ) async {
        SharedPreferences.setMockInitialValues(
          _reader(plus: plus, paper: paper),
        );
        await tester.pumpWidget(const AstutoApp());
        await _settle(tester);
        await tester.tap(find.byKey(const ValueKey('tab-Explore')));
        await _settle(tester);
        expect(
          find.byKey(const ValueKey('subject-journey-entry')),
          findsNothing,
        );
        // The doors to Courses and Books stand before the subjects.
        final Finder chip = find.byKey(const ValueKey('subject-Economics-off'));
        await tester.scrollUntilVisible(
          chip,
          60,
          scrollable: find.descendant(
            of: find.byKey(const ValueKey('explore-chips')),
            matching: find.byType(Scrollable),
          ),
        );
        await _settle(tester);
        await tester.tap(chip);
        await _settle(tester);
        // Never first: the subject's shelves come before it. On a day
        // whose deal gives the subject few shelves it may already be in
        // view, but always under a shelf of its own section.
        final Finder entry = find.byKey(
          const ValueKey('subject-journey-entry'),
          skipOffstage: false,
        );
        if (entry.evaluate().isNotEmpty) {
          final Finder section = find.ancestor(
            of: entry,
            matching: find.byWidgetPredicate(
              (w) =>
                  w.key is ValueKey<String> &&
                  (w.key! as ValueKey<String>).value.startsWith('section-'),
            ),
          );
          expect(section, findsOneWidget);
          expect(
            tester.getTopLeft(entry).dy,
            greaterThan(tester.getTopLeft(section).dy + 100),
            reason: 'a shelf comes before the way into the journey',
          );
        }
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('subject-journey-entry')),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await _settle(tester);
        expect(
          find.byKey(const ValueKey('subject-journey-entry')),
          findsOneWidget,
        );
        expect(find.text('Your Economics journey'), findsOneWidget);
        expect(
          find.byKey(
            ValueKey(plus ? 'subject-entry-open' : 'subject-entry-lock'),
          ),
          findsOneWidget,
        );
        if (plus) await _shoot('explore-entry-$tone');
        await tester.tap(find.byKey(const ValueKey('subject-journey-entry')));
        await _settle(tester);
        expect(find.byType(SubjectHomeScreen), findsOneWidget);
        expect(
          find.byKey(const ValueKey('subject-locked')),
          plus ? findsNothing : findsOneWidget,
        );
      });
    }

    testWidgets('the page on Astute+, with the reader\'s own data, $tone', (
      tester,
    ) async {
      final AppState app = await _app(
        tester,
        _reader(plus: true, paper: paper),
      );
      await _pumpPage(
        tester,
        app,
        brightness: paper ? Brightness.light : Brightness.dark,
      );
      expect(tester.takeException(), isNull);
      final SubjectHome home = subjectHomeOf(app, 'economics');
      final SubjectJourney j = subjectJourneyOf(app, 'economics');
      expect(home.level.read, greaterThanOrEqualTo(46));
      expect(j.weeks.fold(0, (a, b) => a + b), greaterThan(0));
      expect(j.due, hasLength(3));
      expect(find.byKey(const ValueKey('subject-headline')), findsOneWidget);
      expect(find.text('${home.level.read}'), findsWidgets);
      expect(find.byKey(const ValueKey('subject-stat-right')), findsOneWidget);
      expect(find.byKey(const ValueKey('subject-review')), findsOneWidget);
      expect(find.byKey(const ValueKey('subject-weeks')), findsOneWidget);
      expect(find.byKey(const ValueKey('subject-locked')), findsNothing);
      expect(find.byKey(const ValueKey('subject-unlock')), findsNothing);
      await _shoot('page-plus-$tone');
      final ScrollableState list = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      list.position.jumpTo(900);
      await _settle(tester);
      expect(find.text(en.sjCourses, skipOffstage: false), findsOneWidget);
      await _shoot('page-plus-sections-$tone');
    });

    testWidgets(
      'the page on the free plan: veiled, one way to Astute+, $tone',
      (tester) async {
        final AppState app = await _app(
          tester,
          _reader(plus: false, paper: paper),
        );
        await _pumpPage(
          tester,
          app,
          brightness: paper ? Brightness.light : Brightness.dark,
        );
        expect(tester.takeException(), isNull);
        // The reader's own number in the clear, the rest veiled.
        expect(find.byKey(const ValueKey('subject-headline')), findsOneWidget);
        expect(find.byKey(const ValueKey('subject-locked')), findsOneWidget);
        expect(find.text(en.sjLockedTitle('Economics')), findsOneWidget);
        await _shoot('page-locked-$tone');
        await tester.tap(find.byKey(const ValueKey('subject-unlock-cta')));
        await _settle(tester);
        expect(find.byType(PaywallScreen), findsOneWidget);
      },
    );
  }

  testWidgets('an empty subject says so, and fits', (tester) async {
    final AppState app = await _app(tester, {
      'knowit.onboarded': true,
      'knowit.plus': true,
    });
    await _pumpPage(tester, app);
    expect(tester.takeException(), isNull);
    expect(find.text(en.sjWeeksEmpty('Economics')), findsOneWidget);
    expect(find.byKey(const ValueKey('subject-review')), findsNothing);
  });
}
