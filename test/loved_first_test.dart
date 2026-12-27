// A reader who has just said what they love opens their first day on it.
//
//   flutter test test/loved_first_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/topics.dart';
import 'package:astuto/state/app_state.dart';

void main() {
  for (final List<String> loves in [
    ['economics', 'psychology', 'technology'],
    ['history', 'art', 'music'],
    ['space', 'science', 'maths'],
    ['philosophy', 'cinema', 'language'],
    // Three whose opening has only a card to read, for two places to read.
    ['music', 'art', 'space'],
  ]) {
    test('the first card of the first day is ${loves.first}', () async {
      SharedPreferences.setMockInitialValues({});
      final AppState app = AppState();
      await app.init();
      await app.passedIntro();
      await app.setLoved(loves);
      await app.completeOnboarding();
      expect(app.todaysDeck.first.topic, kTopics[loves.first]!.name);
      // And every subject loved has its card in the five.
      expect(
        app.todaysDeck.map((p) => p.topic).toSet(),
        containsAll([for (final String k in loves) kTopics[k]!.name]),
      );
    });
  }

  test('with nothing loved the day is as it was dealt', () async {
    SharedPreferences.setMockInitialValues({});
    final AppState app = AppState();
    await app.init();
    await app.passedIntro();
    await app.setLoved(const []);
    await app.completeOnboarding();
    expect(app.todaysDeck, hasLength(5));
  });
}
