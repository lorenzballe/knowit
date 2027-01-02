/// The welcome of the new start: five pages that only a finger turns.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/start/start_open.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/launch_intro.dart';

Future<StartWelcomeState> _open(
  WidgetTester tester, {
  bool still = false,
  VoidCallback? onStart,
}) async {
  tester.view
    ..physicalSize = const Size(1170, 2532)
    ..devicePixelRatio = 3
    ..padding = const FakeViewPadding(top: 141, bottom: 102)
    ..viewPadding = const FakeViewPadding(top: 141, bottom: 102);
  addTearDown(tester.view.reset);
  LaunchIntro.played = false;
  addTearDown(() => LaunchIntro.played = false);
  SharedPreferences.setMockInitialValues({});
  final AppState app = AppState(
    hasPermission: () async => true,
    askPermission: () async => true,
    arm: (_) async {},
    disarm: () async {},
    pushWidget: (_) async {},
  );
  await tester.runAsync(app.init);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildAstutoTheme(Brightness.dark),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: Scaffold(
            backgroundColor: Colors.black,
            body: StartWelcome(
              app: app,
              onStart: onStart ?? () {},
              onSignIn: () {},
              leaving: false,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return tester.state(find.byType(StartWelcome));
}

/// The page drifts for as long as it is up, so it never settles: this waits.
Future<void> _wait(WidgetTester tester, double seconds) async {
  for (int i = 0; i < seconds * 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _swipe(WidgetTester tester, double by) async {
  final TestGesture finger = await tester.startGesture(const Offset(195, 300));
  for (int i = 0; i < 8; i++) {
    await finger.moveBy(Offset(by / 8, 0));
    await tester.pump(const Duration(milliseconds: 16));
  }
  await finger.up();
}

void main() {
  testWidgets('the ring becomes the wall, and no page turns by itself', (
    tester,
  ) async {
    final StartWelcomeState page = await _open(tester);
    await _wait(tester, 1.9);
    expect(page.lay.value, 0, reason: 'the ring is still up');
    await _wait(tester, 4);
    expect(page.lay.value, 1, reason: 'the cards are on the wall');
    await _wait(tester, 30);
    expect(page.at.value, 0, reason: 'nobody touched it');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a finger turns every page, on and back', (tester) async {
    final StartWelcomeState page = await _open(tester);
    await _wait(tester, 6);
    expect(page.scenes, [0, 1, 2, 3, 4]);
    for (int i = 1; i < 5; i++) {
      await _swipe(tester, -150);
      await _wait(tester, 4.5);
      expect(page.at.value, i);
      expect(
        find.byKey(const ValueKey('intro-how')),
        i == 3 ? findsOneWidget : findsNothing,
      );
    }
    await _swipe(tester, -150);
    await _wait(tester, 2);
    expect(page.at.value, 4, reason: 'there is no page after the last');
    for (int i = 3; i >= 0; i--) {
      await _swipe(tester, 150);
      await _wait(tester, 4.5);
      expect(page.at.value, i);
    }
    await _swipe(tester, 150);
    await _wait(tester, 2);
    expect(page.at.value, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the ribbon is looked at, then is the twenty by name', (
    tester,
  ) async {
    final StartWelcomeState page = await _open(tester);
    await _wait(tester, 6);
    await _swipe(tester, -150);
    await _wait(tester, 1.4);
    expect(page.at.value, 0.5);
    expect(find.text('History'), findsNothing);
    await _wait(tester, 3);
    expect(page.at.value, 1);
    for (final String name in ['Economics', 'History', 'Life']) {
      expect(find.text(name), findsOneWidget);
    }
  });

  testWidgets('a hand in a hurry is never kept waiting', (tester) async {
    int started = 0;
    final StartWelcomeState page = await _open(
      tester,
      onStart: () => started++,
    );
    await _wait(tester, 0.6);
    // While the ring is still drawing itself, and again on the ribbon.
    await _swipe(tester, -150);
    await _wait(tester, 1.5);
    expect(page.at.value, 0.5);
    await _swipe(tester, -150);
    await _wait(tester, 3);
    expect(page.at.value, 2);
    expect(page.lay.value, 1);
    await tester.tap(find.byKey(const ValueKey('intro-start')));
    await _wait(tester, 0.5);
    expect(started, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('with less motion asked for, each page is simply there', (
    tester,
  ) async {
    final StartWelcomeState page = await _open(tester, still: true);
    expect(page.lay.value, 1);
    await _swipe(tester, -150);
    await tester.pump();
    expect(page.at.value, 1);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('History'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
