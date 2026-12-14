import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/time_sheet.dart';

// Picking the daily reminder's time raised Android's green dial on an
// iPhone. It is the shared sheet with a wheel, and answers as before.

Widget _host({required ValueChanged<TimeOfDay?> onPicked, bool h24 = true}) =>
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildAstutoTheme(Brightness.dark),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: h24),
        child: child!,
      ),
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async => onPicked(
                await showAstuteTimePicker(
                  context: context,
                  initialTime: const TimeOfDay(hour: 20, minute: 30),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

void _size(WidgetTester t, Size s, double text) {
  final view = t.view;
  view.physicalSize = s * 2;
  view.devicePixelRatio = 2;
  t.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  testWidgets('a wheel, not the Material dial; Done returns the time', (
    t,
  ) async {
    _size(t, const Size(390, 844), 1);
    TimeOfDay? got;
    bool called = false;
    await t.pumpWidget(
      _host(
        onPicked: (v) {
          got = v;
          called = true;
        },
      ),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsNothing);
    expect(find.byKey(const ValueKey('time-sheet-wheel')), findsOneWidget);
    expect(find.text('Daily nudge'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('time-sheet-set')));
    await t.pumpAndSettle();
    expect(called, isTrue);
    expect(got, const TimeOfDay(hour: 20, minute: 30));
  });

  testWidgets('Cancel returns null', (t) async {
    _size(t, const Size(390, 844), 1);
    bool called = false;
    TimeOfDay? got = const TimeOfDay(hour: 1, minute: 1);
    await t.pumpWidget(
      _host(
        onPicked: (v) {
          got = v;
          called = true;
        },
      ),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('time-sheet-cancel')));
    await t.pumpAndSettle();
    expect(called, isTrue);
    expect(got, isNull);
  });

  for (final bool h24 in [true, false]) {
    testWidgets('fits 320x568 at 2x text (24h: $h24)', (t) async {
      _size(t, const Size(320, 568), 2);
      await t.pumpWidget(_host(onPicked: (_) {}, h24: h24));
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(find.byKey(const ValueKey('time-sheet-set')), findsOneWidget);
    });
  }
}
