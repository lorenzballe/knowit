import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/screens/personalize_screen.dart';
import 'package:astuto/state/app_state.dart';

Future<AppState> _state(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({'knowit.onboarded': false});
  final AppState app = AppState(
    hasPermission: () async => false,
    askPermission: () async => false,
    arm: (_) async {},
    disarm: () async {},
    pushWidget: (_) async {},
  );
  await tester.runAsync(app.init);
  return app;
}

Widget _app(Widget child, {Size size = const Size(402, 874)}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: MediaQuery(
    data: MediaQueryData(size: size),
    child: child,
  ),
);

Future<void> _settle(WidgetTester tester) async {
  for (int f = 0; f < 15; f++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('the four questions walk through and commit the goal', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    final AppState app = await _state(tester);
    bool done = false;
    await tester.pumpWidget(
      _app(PersonalizeScreen(app: app, onDone: () => done = true)),
    );
    await _settle(tester);
    expect(find.byKey(const ValueKey('personalize-back')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('personal-why-work')));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('personal-minutes-10')));
    await _settle(tester);
    // Back from the third, and forward again.
    await tester.tap(find.byKey(const ValueKey('personalize-back')));
    await _settle(tester);
    expect(find.byKey(const ValueKey('personal-minutes-10')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('personal-minutes-10')));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('personal-when-evening')));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('personal-goal-30')));
    await _settle(tester);
    expect(find.text('30'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('personal-commit')));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    expect(done, isTrue);
    expect(tester.takeException(), isNull);
  });

  for (final (Size size, Locale locale) in [
    (const Size(375, 667), const Locale('it')),
    (const Size(320, 568), const Locale('de')),
  ]) {
    testWidgets('every page fits $size in ${locale.languageCode}', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(size);
      final AppState app = await _state(tester);
      for (int page = 0; page < PersonalizeScreen.pages; page++) {
        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: PersonalizeScreen(app: app, onDone: () {}, startAt: page),
          ),
        );
        await _settle(tester);
        expect(tester.takeException(), isNull, reason: 'page $page');
        expect(find.byKey(const ValueKey('personalize-skip')), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
        await _settle(tester);
      }
    });
  }

  testWidgets('with less motion every page still answers at once', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    final AppState app = await _state(tester);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(402, 874),
            disableAnimations: true,
          ),
          child: PersonalizeScreen(app: app, onDone: () {}),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('personal-why-impress')));
    await _settle(tester);
    expect(find.byKey(const ValueKey('personal-minutes-2')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
