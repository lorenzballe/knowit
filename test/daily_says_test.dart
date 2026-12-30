// What everybody says on the things of the day (lib/sync/daily_says.dart):
// read before it is needed, said once, kept when it cannot go.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/sync/daily_says.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => DailySays.useForTest(null, on: false));

  test('counts are read as the server writes them, and nothing else is', () {
    expect(
      SayCounts.parse(const {
        'at': {'0': 3, '50': 2.0, '100': 1},
      }),
      const SayCounts({0: 3, 50: 2, 100: 1}),
    );
    // Places off the line, nobody at them, and words are left out.
    expect(
      SayCounts.parse(const {
        'at': {'-1': 3, '101': 2, 'x': 4, '7': 0, '8': 'many', '9': 5},
      }),
      const SayCounts({9: 5}),
    );
    for (final Object? wrong in const [
      null,
      'at',
      <Object?>[],
      {'n': 4},
      {'at': 7},
    ]) {
      expect(SayCounts.parse(wrong), isNull, reason: '$wrong');
    }
  });

  test('the reader is taken out of the others, once', () {
    const SayCounts all = SayCounts({10: 1, 90: 3});
    expect(all.n, 4);
    expect(all.without(10), const SayCounts({90: 3}));
    expect(all.without(90), const SayCounts({10: 1, 90: 2}));
    expect(all.without(50), all);
    expect(all.plus(50), const SayCounts({10: 1, 50: 1, 90: 3}));
    expect(all.share((p) => p > 50), .75);
    expect(SayCounts.none.share((_) => true), 0);
    expect(all.hashCode, const SayCounts({90: 3, 10: 1}).hashCode);
  });

  test('asked for once, and told to whoever listens', () async {
    final MemorySaysStore store = MemorySaysStore({
      'side~a': const SayCounts({90: 7}),
    });
    DailySays.useForTest(store);
    int told = 0;
    void hear() => told++;
    DailySays.revision.addListener(hear);
    addTearDown(() => DailySays.revision.removeListener(hear));
    expect(DailySays.others('side~a'), isNull);
    await DailySays.want('side', 'a');
    expect(DailySays.others('side~a'), const SayCounts({90: 7}));
    await DailySays.want('side', 'a');
    expect(told, 1);
    // Nobody yet is known too: it is not the same as not knowing.
    await DailySays.want('side', 'b');
    expect(DailySays.others('side~b'), SayCounts.none);
    // While the card is looked at they come in, and only news is told.
    told = 0;
    await DailySays.again('side~a');
    expect(told, 0);
    store.counts['side~a'] = const SayCounts({10: 1, 90: 7});
    await DailySays.again('side~a');
    expect(told, 1);
    expect(DailySays.others('side~a')!.n, 8);
    // What was never asked for is not asked again.
    await DailySays.again('side~c');
    expect(DailySays.others('side~c'), isNull);
  });

  test('said once, and the reader is never one of the others', () async {
    final MemorySaysStore store = MemorySaysStore({
      'poll~a': const SayCounts({0: 4}),
    });
    DailySays.useForTest(store);
    await DailySays.want('poll', 'a');
    await DailySays.say('poll', 'a', 0);
    expect(store.counts['poll~a']!.n, 5);
    expect(DailySays.others('poll~a'), const SayCounts({0: 4}));
    // Kept, so the next run knows who the reader is among them, and what is
    // known already is not said again.
    final MemorySaysStore next = MemorySaysStore({
      'poll~a': const SayCounts({0: 5}),
    });
    DailySays.useForTest(next);
    await DailySays.want('poll', 'a', me: 0);
    await DailySays.resend();
    expect(next.said, isEmpty);
    expect(DailySays.others('poll~a'), const SayCounts({0: 4}));
  });

  test('what cannot go is kept, and goes at the next run', () async {
    final MemorySaysStore down = MemorySaysStore()..failing = true;
    DailySays.useForTest(down);
    await DailySays.want('guess', 'a');
    await DailySays.say('guess', 'a', 40);
    await DailySays.say('side', 'b~c', 90);
    expect(DailySays.others('guess~a'), isNull);

    final MemorySaysStore up = MemorySaysStore();
    DailySays.useForTest(up);
    await DailySays.resend();
    // A name may hold the mark that divides it from its kind.
    expect(up.said, [('guess~a', 40), ('side~b~c', 90)]);
    await DailySays.resend();
    expect(up.said, hasLength(2));
    expect(DailySays.others('guess~a'), SayCounts.none);
  });

  test('said before anybody counted, it is counted when asked about', () async {
    // An answer kept by a build that had no counts (the claims of before).
    final MemorySaysStore store = MemorySaysStore({
      'side~old': const SayCounts({10: 2}),
    });
    DailySays.useForTest(store);
    await DailySays.want('side', 'old', me: 90);
    expect(store.said, [('side~old', 90)]);
    expect(DailySays.others('side~old'), const SayCounts({10: 2}));
  });

  test('with no store nothing is asked, and an answer still waits', () async {
    DailySays.useForTest(null);
    await DailySays.want('side', 'a');
    await DailySays.say('side', 'a', 10);
    await DailySays.resend();
    await DailySays.again('side~a');
    expect(DailySays.others('side~a'), isNull);
    final MemorySaysStore up = MemorySaysStore();
    DailySays.useForTest(up);
    await DailySays.resend();
    expect(up.said, [('side~a', 10)]);
  });

  test('what was kept and cannot be read is let go', () async {
    for (final String broken in ['not json', '[]', '{"unsent":7}']) {
      SharedPreferences.setMockInitialValues({'daily.says': broken});
      final MemorySaysStore store = MemorySaysStore();
      DailySays.useForTest(store);
      await DailySays.resend();
      await DailySays.say('side', 'a', 50);
      expect(store.said, [('side~a', 50)], reason: broken);
    }
  });

  test('a change of mind is counted where it is now', () async {
    final MemorySaysStore store = MemorySaysStore();
    DailySays.useForTest(store);
    await DailySays.say('side', 'a', 90);
    await DailySays.say('side', 'a', 50);
    expect(store.counts['side~a'], const SayCounts({50: 1}));
    expect(DailySays.others('side~a'), SayCounts.none);
    expect(mapEquals(store.counts['side~a']!.at, {50: 1}), isTrue);
  });
}
