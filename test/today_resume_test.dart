// The owner's bug: "every time I open the app, the same five cards open
// first". A reader shown a card is never shown it again on a later open: the
// day resumes where it was left, and the next day brings cards not yet seen.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/daily.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/served.dart';

/// A server that deals the same five every morning, whatever was read:
/// one whose reads from this phone never reached it.
class _SameFive implements ServedStore {
  _SameFive(this.cards);
  final List<Pill> cards;
  @override
  Future<ServedDay?> day(String uid, String date) async =>
      ServedDay(date: date, cards: cards, own: const {}, reviews: const {});
  @override
  Future<ServedDay?> askDay(String uid, String date, {required int tz}) =>
      day(uid, date);
  @override
  Future<ServedExplore?> explore(String uid) async => null;
  @override
  Future<List<Pill>> search(String query) async => const [];
}

Future<AppState> _open(DateTime at, Map<String, Object> prefs) async {
  SharedPreferences.setMockInitialValues(prefs);
  final AppState app = AppState(
    clock: () => at,
    hasPermission: () async => false,
    askPermission: () async => false,
    arm: (_) async {},
    disarm: () async {},
    pushWidget: (_) async {},
  );
  await app.init();
  return app;
}

Future<Map<String, Object>> _kept() async {
  final SharedPreferences p = await SharedPreferences.getInstance();
  return {for (final k in p.getKeys()) k: p.get(k)!};
}

void main() {
  setUp(() {
    PillBank.reset();
    resetCalendar();
  });

  for (final bool firstDays in [false, true]) {
    test('reopening never shows a read card again (firstDays: $firstDays)',
        () async {
      final Map<String, Object> start = {
        'knowit.onboarded': true,
        'knowit.firstDays': firstDays,
      };
      final DateTime day1 = DateTime(2026, 12, 13, 9);
      AppState app = await _open(day1, start);
      final List<String> deck1 = app.todaysDeck.map((p) => p.id).toList();
      await app.advance();
      await app.advance();
      final List<String> read = deck1.take(2).toList();

      // Reopened, the same day: where it was left.
      app = await _open(day1, await _kept());
      expect(app.todaysDeck.map((p) => p.id).toList(), deck1);
      expect(app.todayIndex, 2);
      expect(app.todaysDeck[app.todayIndex].id, isNot(isIn(read)));

      // Several more opens of the same day change nothing.
      for (var i = 0; i < 3; i++) {
        app = await _open(day1.add(Duration(hours: i + 1)), await _kept());
        expect(app.todayIndex, 2);
      }

      // The next days: none of what was read comes back.
      final Set<String> seen = {...read};
      for (var d = 1; d <= 4; d++) {
        app = await _open(day1.add(Duration(days: d)), await _kept());
        final ids = app.todaysDeck.map((p) => p.id).toList();
        expect(app.todayIndex, 0);
        expect(ids.where(seen.contains), isEmpty,
            reason: 'day $d re-dealt a card already read');
        while (!app.todayCompleted) {
          await app.advance();
        }
        seen.addAll(ids);
        app = await _open(day1.add(Duration(days: d, hours: 2)), await _kept());
        expect(app.todayCompleted, isTrue);
      }
    });
  }

  test('a served day that repeats read cards is dealt on the phone', () async {
    final DateTime day1 = DateTime(2026, 12, 13, 9);
    AppState app = await _open(day1, {'knowit.onboarded': true});
    final List<Pill> five = app.todaysDeck.toList();
    while (!app.todayCompleted) {
      await app.advance();
    }
    final Served before = Served.instance;
    Served.useForTest(Served(storeOverride: _SameFive(five), uidOverride: 'u'));
    addTearDown(() => Served.useForTest(before));
    final Map<String, Object> kept = await _kept()..remove('knowit.servedDay');
    app = await _open(day1.add(const Duration(days: 1)), kept);
    final Set<String> read = five.map((p) => p.id).toSet();
    expect(app.todaysDeck.where((p) => read.contains(p.id)), isEmpty);
    expect(app.dealtBy, 'phone');
  });
}
