// The page behind the gear at the top of Profile, and the server's word on
// it (`profile.settings`): what stands there, in which order, and that an
// empty list puts it all back on Profile and takes the gear away.
//
//   flutter test test/profile_settings_test.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/remote/gate.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/profile_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/account.dart';
import 'package:astuto/sync/board.dart';
import 'package:astuto/theme.dart';

import 'profile_settings_door.dart';

/// A document that says only which sections stand behind the gear.
void _server(List<String>? settings) => Remote.adopt(
  RemoteConfig.parse(
    jsonEncode({
      'schema': 1,
      'hash': 'settings-${settings?.join('-')}',
      'app': {'flags': {}, 'tunables': {}},
      'strings': {},
      'explore': null,
      'looks': null,
      if (settings != null) 'profile': {'settings': settings},
    }),
  ),
);

Future<void> _settle(WidgetTester tester) async {
  for (int i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

Future<void> _show(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
  final AppState app = AppState();
  await app.init();
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildAstutoTheme(Brightness.light),
      home: Scaffold(
        body: ProfileScreen(
          app: app,
          account: Account(
            uidOverride: 'me',
            boardsOverride: MemoryBoardStore(),
          ),
          onSignedOut: () {},
        ),
      ),
    ),
  );
  await _settle(tester);
}

/// How far down each of these stands on the page in front, or null when it
/// is not there.
double? _at(WidgetTester tester, String text) {
  final Finder found = find.text(text);
  return found.evaluate().isEmpty ? null : tester.getTopLeft(found.first).dy;
}

const String _gear = 'profile-settings';

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    // Tall enough that either page is laid out whole.
    view.physicalSize = const Size(390, 4200) * 3;
    view.devicePixelRatio = 3;
  });

  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset();
    _server(null);
  });

  testWidgets('as built: the reader on Profile, the settings behind the gear, '
      'and the way back', (tester) async {
    await _show(tester);
    expect(find.byKey(const ValueKey(_gear)), findsOneWidget);
    expect(_at(tester, 'YOUR TOPICS'), isNotNull);
    for (final String s in ['DAILY NUDGE', 'APPEARANCE', 'ACCOUNT', 'ABOUT']) {
      expect(_at(tester, s), isNull, reason: '$s is not on Profile');
    }

    await openProfileSettings(tester);
    expect(find.byType(ProfileSettingsScreen), findsOneWidget);
    final List<double?> order = [
      for (final String s in ['DAILY NUDGE', 'APPEARANCE', 'ACCOUNT', 'ABOUT'])
        _at(tester, s),
    ];
    expect(order, everyElement(isNotNull));
    expect(order, orderedEquals([...order]..sort((a, b) => a!.compareTo(b!))));

    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await _settle(tester);
    expect(find.byType(ProfileSettingsScreen), findsNothing);
    expect(_at(tester, 'YOUR TOPICS'), isNotNull);
  });

  testWidgets('an empty list from the server: everything on Profile, and no '
      'gear', (tester) async {
    _server(const []);
    await _show(tester);
    expect(find.byKey(const ValueKey(_gear)), findsNothing);
    for (final String s in [
      'YOUR TOPICS',
      'DAILY NUDGE',
      'APPEARANCE',
      'ACCOUNT',
      'ABOUT',
    ]) {
      expect(_at(tester, s), isNotNull, reason: '$s is on Profile');
    }
  });

  testWidgets('a section the server takes out of the settings is back on '
      'Profile, and only there', (tester) async {
    _server(const ['more', 'account', 'about']);
    await _show(tester);
    expect(_at(tester, 'DAILY NUDGE'), isNotNull);
    expect(_at(tester, 'APPEARANCE'), isNotNull);
    expect(_at(tester, 'ACCOUNT'), isNull);
    await openProfileSettings(tester);
    expect(
      find.descendant(
        of: find.byType(ProfileSettingsScreen),
        matching: find.text('DAILY NUDGE'),
      ),
      findsNothing,
    );
    expect(_at(tester, 'ACCOUNT'), isNotNull);
  });

  testWidgets('a newer version waits in a row behind the gear, until this '
      'phone has it', (tester) async {
    final int before = Remote.build;
    addTearDown(() {
      Remote.build = before;
      UpdateGate.resetForTest();
    });
    Remote.adopt(
      RemoteConfig.parse(
        jsonEncode({
          'schema': 1,
          'hash': 'a-newer-build',
          'app': {
            'flags': {},
            'tunables': {},
            'gate': {
              'suggestBuild': {'android': 8, 'ios': 8},
            },
          },
        }),
      ),
    );
    Remote.build = 7;
    await _show(tester);
    await openProfileSettings(tester);
    expect(find.byKey(const ValueKey('update-row')), findsOneWidget);

    Remote.build = 8;
    await tester.pumpWidget(const SizedBox.shrink());
    await _show(tester);
    await openProfileSettings(tester);
    expect(find.byKey(const ValueKey('update-row')), findsNothing);
  });
}
