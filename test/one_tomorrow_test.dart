// What the evening says of tomorrow is what the morning opens on: the card
// the first day's end shows, the question the reminder quotes and the one
// the widget holds are the first card of the next day's five, on every day
// of a new reader's first week and after it, whatever subjects they said
// they love.
//
//   flutter test test/one_tomorrow_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/state/app_state.dart';

void main() {
  setUp(() => PillBank.fetch = (url) async => null);

  for (final List<String> loves in [
    <String>[],
    ['philosophy', 'cinema', 'language'],
    ['space', 'science', 'maths'],
  ]) {
    test('nine evenings for ${loves.isEmpty ? 'nobody' : loves}', () async {
      SharedPreferences.setMockInitialValues({});
      DateTime now = DateTime(2027, 1, 11, 20);
      AppState app = AppState(clock: () => now);
      await app.init();
      await app.passedIntro();
      await app.setLoved(loves);
      await app.completeOnboarding();
      for (int day = 0; day < 9; day++) {
        for (int i = 0; i < kPillsPerDay; i++) {
          await app.advance();
        }
        expect(app.todayCompleted, isTrue);
        final DateTime tomorrow = dayShift(app.today, 1);
        final List<String> said = [for (final p in app.tomorrowsDeck) p.id];
        final String lead = app.leadOn(tomorrow).id;
        final int atRandom = app.randomTomorrow;
        final Map<String, String> widget =
            app.homeWidgetData()['aheadId']! as Map<String, String>;
        expect(lead, said.first, reason: 'the reminder, evening $day');
        expect(widget[dateKey(tomorrow)], said.first, reason: 'the widget');

        now = DateTime(2027, 1, 12 + day, 20);
        app = AppState(clock: () => now);
        await app.init();
        expect(
          [for (final p in app.todaysDeck) p.id],
          said,
          reason: 'morning ${day + 1}',
        );
        expect(app.randomToday, atRandom, reason: 'as many at random');
        if (loves.isNotEmpty) {
          expect(
            [for (final k in loves) kTopics[k]!.name],
            contains(app.todaysDeck.first.topic),
          );
        }
      }
    });
  }
}
