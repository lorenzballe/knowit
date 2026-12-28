// The light round the edge that stands between the last question and the
// first card (lib/screens/crafting_screen.dart), let go of by a tap, for the
// tests that walk the first run for something else.
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/screens/crafting_screen.dart';

/// Past the light, where it is up; nothing where it is not.
Future<void> pastTheLight(WidgetTester tester) async {
  if (find.byType(CraftingScreen).evaluate().isEmpty) return;
  await tester.tap(find.byType(CraftingScreen));
  for (var i = 0; i < 14; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(find.byType(CraftingScreen), findsNothing);
}
