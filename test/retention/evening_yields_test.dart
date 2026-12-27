import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/analytics.dart';
import 'package:astuto/data/daily.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/main.dart';
import 'package:astuto/retention/retention_live.dart';
import 'package:astuto/screens/today_done_view.dart';

/// Nothing is sent anywhere; it only lets the usage-data card be asked.
class _Quiet implements AnalyticsSink {
  @override
  dynamic noSuchMethod(Invocation i) => Future<void>.value();
}

String _key(int d) => dateKey(DateTime.now().add(Duration(days: d)));

List<String> _deck() =>
    dealDay(date: DateTime.now()).cards.map((p) => p.id).toList();

/// The day finished on an earlier launch: the app opens on its shelf.
Map<String, Object> _finished(int days, {bool pushAsked = true}) => {
  'knowit.onboarded': true,
  'knowit.plus': false,
  'knowit.pushAsked': pushAsked,
  'knowit.todayDate': _key(0),
  'knowit.todayDeckIds': _deck(),
  'knowit.todayIndex': 5,
  'knowit.lastCompletionDate': _key(0),
  'knowit.completedDates': [for (int i = days - 1; i >= 0; i--) _key(-i)],
  'knowit.streak': days,
  'knowit.streakTold': ['2', '3', '7'],
  'knowit.likedIds': [_deck().first],
  'knowit.accountOffered': true,
  'knowit.widgetAsked': true,
  'knowit.locationPermission': 'denied',
  'knowit.partsOffer': _key(-1),
  // What the reader wants to learn, asked on the fourth evening, was asked
  // on another.
  'knowit.skillsAskedOn': _key(-1),
};

Future<void> _wait(WidgetTester tester) async {
  for (int i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// The evening's retention screens give way to every other evening moment
/// and come on a plain evening.
void main() {
  setUp(() {
    RetentionEvening.enabled = true;
    RetentionEvening.resetForTest();
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(402, 874) * 3;
    view.devicePixelRatio = 3;
  });
  tearDown(() {
    Analytics.useForTest(null);
    Analytics.canAskForTest = null;
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
  });

  testWidgets('day one: no retention screen', (tester) async {
    SharedPreferences.setMockInitialValues(_finished(1, pushAsked: false));
    await tester.pumpWidget(const AstutoApp());
    await _wait(tester);
    expect(find.byType(DayEndScreen), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a plain later day: the day\'s end rises', (tester) async {
    SharedPreferences.setMockInitialValues(_finished(4));
    await tester.pumpWidget(const AstutoApp());
    await _wait(tester);
    expect(find.byType(DayEndScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the evening What you want to learn is due: the day\'s end '
      'waits', (tester) async {
    SharedPreferences.setMockInitialValues(
      _finished(4)..remove('knowit.skillsAskedOn'),
    );
    await tester.pumpWidget(const AstutoApp());
    await _wait(tester);
    expect(find.byType(TodayDoneView), findsOneWidget);
    expect(find.byType(DayEndScreen), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a consent day: the card shows, the day\'s end waits', (
    tester,
  ) async {
    Analytics.canAskForTest = true;
    await Analytics.startForTest(_Quiet());
    SharedPreferences.setMockInitialValues(_finished(4));
    await tester.pumpWidget(const AstutoApp());
    await _wait(tester);
    expect(find.byType(TodayDoneView), findsOneWidget);
    expect(find.byKey(const ValueKey('consent-card')), findsOneWidget);
    expect(find.byType(DayEndScreen), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
