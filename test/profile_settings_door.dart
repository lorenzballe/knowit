/// For the tests that want a row of the page behind the gear at the top of
/// Profile: the reminder, the look, the place, the plan, the policy.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/screens/profile_screen.dart';

/// Opens the settings, from Profile at its top.
Future<void> openProfileSettings(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('profile-settings')));
  for (int i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

/// The list of the settings.
Finder get settingsList => find
    .descendant(
      of: find.byType(ProfileSettingsScreen),
      matching: find.byType(Scrollable),
    )
    .first;
