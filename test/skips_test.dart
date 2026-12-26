// The first run's question after the loves (`firstRun.skips`): the subjects
// a reader would rather not have, out of the mix and back again.
//
//   flutter test test/skips_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/remote/remote_screens.dart';
import 'package:astuto/screens/loves_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';

Widget _host(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: buildAstutoTheme(Brightness.dark),
  debugShowCheckedModeBanner: false,
  home: child,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('it stands between the loves and the skills, only when asked', () {
    String? after(String? s, {bool on = true}) =>
        OnboardingRemote.next(s, lovesOn: true, skillsOn: true, skipsOn: on);
    expect(after('loves'), 'skips');
    expect(after('skips'), 'skills');
    expect(after('loves', on: false), 'skills');
  });

  test('skipped subjects leave the mix, never a loved one, and come back when '
      'the question is answered again', () async {
    SharedPreferences.setMockInitialValues({});
    final AppState app = AppState();
    await app.init();
    await app.setLoved(['space', 'history']);
    final Map<String, double> before = {...app.topicWeights};
    await app.setSkips(['sport', 'space', 'maths']);
    expect(app.topicWeights.keys, isNot(contains('sport')));
    expect(app.topicWeights.keys, isNot(contains('maths')));
    expect(app.topicWeights.keys, contains('space'));
    expect(app.pickedTopics, contains('thinking'));
    expect(app.pickedTopics, isNot(contains('sport')));
    await app.setLoved(['space', 'sport'], by: 'back');
    expect(app.topicWeights.keys, contains('sport'));
    expect(app.topicWeights.keys, isNot(contains('maths')));
    await app.setLoved(['space', 'history']);
    await app.setSkips(['maths']);
    expect(app.topicWeights.keys, contains('sport'));
    await app.setSkips(const []);
    expect(app.topicWeights.keys.toSet(), before.keys.toSet());
  });

  test('none skipped leaves everything as it was', () async {
    SharedPreferences.setMockInitialValues({});
    final AppState app = AppState();
    await app.init();
    await app.setSkips(const [], by: 'skip');
    expect(app.topicWeights, isEmpty);
  });

  testWidgets('a tap puts a subject out, up to the most, and says so', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 59 * 3, bottom: 34 * 3);
    addTearDown(tester.view.reset);
    const String shots = String.fromEnvironment('OUT');
    if (shots.isNotEmpty) {
      for (final (String f, String p) in [
        ('Fraunces', 'assets/fonts/Fraunces.ttf'),
        ('Figtree', 'assets/fonts/Figtree.ttf'),
        (
          'MaterialIcons',
          '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
        ),
      ]) {
        final loader = FontLoader(
          f,
        )..addFont(Future.value(File(p).readAsBytesSync().buffer.asByteData()));
        await loader.load();
      }
    }
    List<String>? said;
    await tester.pumpWidget(
      _host(
        LovesScreen(
          skips: 3,
          onDone: (k) => said = k,
          onSkip: () {},
          last: false,
          page: 4,
          count: 7,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Any you’d rather skip?'), findsOneWidget);
    for (final String k in ['sport', 'maths', 'space']) {
      await tester.tap(find.byKey(ValueKey('love-$k')));
      await tester.pump(const Duration(milliseconds: 300));
    }
    await tester.pump(const Duration(milliseconds: 300));
    if (shots.isNotEmpty) {
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$shots/skips.png'),
      );
    }
    await tester.tap(find.byKey(const ValueKey('love-history')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('3 at most: tap one to put it back.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byKey(const ValueKey('loves-done')));
    expect(said, ['sport', 'maths', 'space']);
  });
}
