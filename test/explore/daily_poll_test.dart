// A question with a few answers (lib/explore/blocks/core/daily_card_poll.dart):
// what it says before its answer is out, on the day, and after; which come
// first in the row; and what the server's counts add to it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/explore/blocks/core/daily_card_block.dart';
import 'package:astuto/explore/blocks/core/daily_card_poll.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/state/daily_played.dart';
import 'package:astuto/sync/daily_says.dart';

import 'core_harness.dart';

const Map<String, Object?> _words = {
  'lock': {'en': 'Lock it in'},
  'first': {'en': 'You’re among the first to answer'},
  'many': {'en': '{n} have answered so far'},
  'got': {'en': 'You got it'},
  'missed': {'en': 'Not quite'},
  'same': {'en': '{n} said the same'},
  'wrong': {'en': '{n} got it wrong'},
  'wrongToo': {'en': '{n} got it wrong too'},
  'later': {'en': 'The answer comes on {day}'},
  'soon': {'en': 'The answer is on its way'},
  'back': {'en': 'The answer is in'},
  'ask': {'en': 'Ask a friend'},
  'next': {'en': 'Next question'},
};

const Map<String, Object?> _doors = {
  'id': 'doors',
  'question': 'Do you switch?',
  'options': ['Yes', 'No', 'Either'],
  'correct': 0,
  'line': 'Two times in three.',
};
const Map<String, Object?> _rope = {
  'id': 'rope',
  'question': 'How high does it rise?',
  'options': ['A hair', 'A hand'],
  'correct': 1,
  'line': 'About sixteen centimetres.',
};

const Map<String, Object?> _walk = {
  'id': 'walk',
  'question': 'How long is the walk?',
  'options': ['An hour', 'A day'],
  'correct': 0,
  'line': 'An hour.',
};
const Map<String, Object?> _coins = {
  'id': 'coins',
  'question': 'Which coin?',
  'options': ['The first', 'The last'],
  'correct': 1,
  'line': 'The last.',
};

/// A row of the week, its answers out on Sunday.
Map<String, Object?> _week([
  List<Map<String, Object?>> items = const [_doors, _rope],
  Map<String, Object?> more = const {},
]) => {
  'id': 'daily-week',
  'block': 'daily-card',
  'kind': 'poll',
  'title': {'en': 'This week’s puzzle'},
  'per': 'week',
  'start': '2026-12-28',
  'reveal': 7,
  ..._words,
  'items': items,
  ...more,
};

ExploreSection _section(Map<String, Object?> json) => sectionsOf([json]).single;

/// Six of ten say yes, three no, one that it is all the same.
const SayCounts _ten = SayCounts({0: 6, 1: 3, 2: 1});

void main() {
  setUpAll(loadFonts);

  // Monday 28 December 2026, the first day of the first question.
  late DateTime now;
  late MemorySaysStore store;
  setUp(() async {
    now = DateTime(2026, 12, 28, 9, 41);
    SharedPreferences.setMockInitialValues({});
    DailyPlayed.reset();
    await DailyPlayed.load();
    store = MemorySaysStore({
      for (final String id in ['doors', 'rope'])
        DailySays.keyOf('poll', id): _ten,
    });
    DailySays.useForTest(store);
  });
  tearDown(() {
    DailyPlayed.reset();
    DailySays.useForTest(null, on: false);
  });

  Future<AppState> show(
    WidgetTester tester,
    Map<String, Object?> json, {
    CoreHost Function(AppState app)? host,
    bool calm = true,
  }) async {
    final AppState app = await readyApp(const {}, () => now);
    await tester.pumpWidget(const SizedBox());
    await pumpSections(
      tester,
      (host ?? CoreHost.new)(app),
      [_section(json)],
      size: const Size(390, 1000),
      calm: calm,
    );
    await tester.pump();
    return app;
  }

  Finder key(String name) => find.byKey(ValueKey(name));

  Future<void> answer(WidgetTester tester, int i) async {
    await tester.tap(key('poll-answer-$i'));
    await tester.pumpAndSettle();
    await tester.tap(key('poll-lock'));
    await tester.pump();
    await tester.pumpAndSettle();
  }

  testWidgets('locked in, the others are told and the answer is not: it says '
      'the day', (tester) async {
    late CoreHost host;
    await show(tester, _week(), host: (app) => host = CoreHost(app));
    expect(find.text('Do you switch?'), findsOneWidget);
    expect(find.text('The answer comes on Sunday'), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
    // Nothing picked: nothing to lock in.
    await tester.tap(key('poll-lock'));
    await tester.pumpAndSettle();
    expect(store.said, isEmpty);
    // A mind is changed before it is locked in, and not after.
    await tester.tap(key('poll-answer-0'));
    await tester.pumpAndSettle();
    await answer(tester, 1);
    expect(store.said, [(DailySays.keyOf('poll', 'doors'), 1)]);
    await tester.tap(key('poll-answer-0'));
    await tester.pumpAndSettle();
    expect(store.said, hasLength(1));
    expect(host.notes.single.$2, 'daily played');
    // The ten others, whom the reader is not one of.
    expect(find.text('60%'), findsOneWidget);
    // The reader's own is drawn twice, on its fill and beside it.
    expect(find.text('30%'), findsNWidgets(2));
    expect(find.text('10%'), findsOneWidget);
    expect(
      find.text('The answer comes on Sunday').hitTestable(),
      findsOneWidget,
    );
    expect(find.text('11 have answered so far'), findsOneWidget);
    expect(find.text('Ask a friend'), findsOneWidget);
    // Who is right is nowhere to be seen.
    expect(find.text('Two times in three.'), findsNothing);
    expect(find.text('Not quite'), findsNothing);
    expect(find.byIcon(Icons.check_rounded), findsNothing);
    // And the day it is out the phone will say so.
    expect(DailyPlayed.owedOn('2027-01-03'), 'Do you switch?');
  });

  testWidgets('from the day after it is a line, which opens it again', (
    tester,
  ) async {
    await show(tester, _week());
    await answer(tester, 1);
    now = DateTime(2026, 12, 30, 8);
    await show(tester, _week());
    expect(key('poll-folded'), findsOneWidget);
    expect(find.text('Do you switch?'), findsNothing);
    final double line = tester.getSize(key('poll-folded')).height;
    expect(line, lessThan(130));
    expect(find.textContaining('The answer comes on Sunday'), findsOneWidget);
    await tester.tap(key('poll-folded'));
    await tester.pumpAndSettle();
    expect(find.text('Do you switch?'), findsOneWidget);
    expect(find.text('60%'), findsOneWidget);
    // Not answered yet, it is never folded.
    DailyPlayed.reset();
    SharedPreferences.setMockInitialValues({});
    await DailyPlayed.load();
    await show(tester, _week());
    expect(key('poll-folded'), findsNothing);
    expect(find.text('Lock it in'), findsOneWidget);
  });

  testWidgets('on the day the answer is told, with who got it wrong, a beat '
      'after it is met', (tester) async {
    await show(tester, _week());
    await answer(tester, 1);
    now = DateTime(2027, 1, 3, 8);
    await show(tester, _week());
    expect(find.text('The answer is in'), findsOneWidget);
    expect(find.text('Two times in three.'), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Two times in three.'), findsOneWidget);
    // Four of the ten others did not say yes.
    expect(find.text('Not quite · 40% got it wrong too'), findsOneWidget);
    // It stays the whole day, and is a line the day after.
    await show(tester, _week());
    await tester.pumpAndSettle();
    expect(find.text('Two times in three.'), findsOneWidget);
  });

  testWidgets('who was right is told so', (tester) async {
    await show(tester, _week());
    await answer(tester, 0);
    now = DateTime(2027, 1, 3, 8);
    await show(tester, _week());
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('You got it · 40% got it wrong'), findsOneWidget);
  });

  testWidgets('an answer nobody has yet is on its way, never made up', (
    tester,
  ) async {
    final Map<String, Object?> open = {..._doors}
      ..remove('correct')
      ..remove('line');
    await show(tester, _week([open]));
    await answer(tester, 1);
    // Nothing is owed: nobody knows there will be an answer.
    expect(DailyPlayed.owedOn('2027-01-03'), isNull);
    now = DateTime(2027, 1, 3, 8);
    await show(tester, _week([open]));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await tester.tap(key('poll-folded'));
    await tester.pumpAndSettle();
    expect(find.text('The answer is on its way'), findsOneWidget);
    expect(find.textContaining('got it wrong'), findsNothing);
    // Written into the document the same evening, it comes back first.
    await show(tester, _week());
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Two times in three.'), findsOneWidget);
  });

  testWidgets('with nobody right it is a poll; with no day, told at once', (
    tester,
  ) async {
    final Map<String, Object?> poll = {..._doors}
      ..remove('correct')
      ..remove('line');
    final Map<String, Object?> once = {..._week()}
      ..remove('per')
      ..remove('reveal');
    await show(tester, {
      ...once,
      'items': [poll],
    });
    expect(find.textContaining('The answer'), findsNothing);
    await answer(tester, 2);
    expect(find.text('60%'), findsOneWidget);
    expect(find.text('11 have answered so far'), findsOneWidget);
    expect(find.textContaining('The answer'), findsNothing);
    expect(find.textContaining('wrong'), findsNothing);
    await show(tester, {
      ...once,
      'items': [_rope],
    });
    await answer(tester, 1);
    expect(find.text('About sixteen centimetres.'), findsOneWidget);
    // Six of ten said a hair, and one something that is not there.
    expect(find.textContaining('You got it'), findsOneWidget);
  });

  testWidgets('few are not made into a crowd, and without the server the card '
      'plays all the same', (tester) async {
    DailySays.useForTest(
      MemorySaysStore({
        DailySays.keyOf('poll', 'doors'): const SayCounts({0: 2}),
      }),
    );
    await show(tester, _week());
    await answer(tester, 1);
    expect(find.textContaining('%'), findsNothing);
    expect(find.text('You’re among the first to answer'), findsOneWidget);
    DailySays.useForTest(null);
    DailyPlayed.reset();
    SharedPreferences.setMockInitialValues({});
    await DailyPlayed.load();
    await show(tester, _week());
    await answer(tester, 1);
    expect(find.textContaining('%'), findsNothing);
    expect(find.text('You’re among the first to answer'), findsNothing);
    expect(
      find.text('The answer comes on Sunday').hitTestable(),
      findsOneWidget,
    );
    now = DateTime(2027, 1, 3, 8);
    await show(tester, _week());
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Not quite'), findsOneWidget);
  });

  test('last week’s answer comes first while it is owed, then this week’s', () {
    final ExploreSection week = _section(
      _week(const [_doors, _rope, _walk, _coins]),
    );
    List<String> row(DateTime day) => [
      for (final PollAsk a in pollRowOf(week, day, 'en', count: 1)) a.item.id,
    ];
    expect(row(DateTime(2026, 12, 30)), ['doors']);
    expect(row(DateTime(2027, 1, 5)), ['rope']);
    DailyPlayed.keep('doors', 1);
    DailyPlayed.sayOn('doors', '2026-12-29');
    // Answered, and not back since Sunday: its answer is waiting.
    expect(row(DateTime(2027, 1, 5)), ['doors', 'rope']);
    // For a fortnight after it is out (daily.owedDays), and no longer.
    expect(row(DateTime(2027, 1, 17)), ['doors', 'walk']);
    expect(row(DateTime(2027, 1, 18)), ['coins']);
    // Told on a day, it is there that day and gone the next.
    DailyPlayed.tell('doors', '2027-01-05');
    expect(row(DateTime(2027, 1, 5)), ['doors', 'rope']);
    expect(row(DateTime(2027, 1, 6)), ['rope']);
  });

  test('a day of its own on a question wins over the section’s', () {
    final ExploreSection section = _section({
      ..._week([
        {..._doors, 'reveal': '2027-02-10'},
      ]),
    });
    final PollAsk ask = pollRowOf(section, DateTime(2026, 12, 30), 'en').single;
    expect(ask.reveal, DateTime(2027, 2, 10));
    expect(ask.stage(DateTime(2027, 2, 9)), PollStage.asks);
    DailyPlayed.keep('doors', 0);
    expect(ask.stage(DateTime(2027, 2, 9)), PollStage.waits);
    expect(ask.stage(DateTime(2027, 2, 10)), PollStage.told);
  });

  testWidgets(
    'the day’s notification says the answer is in, to who is owed it',
    (tester) async {
      final AppState app = await show(tester, _week());
      String? titleOn(DateTime day) => app
          .reminderPlan(now: now)
          .where((n) => n.when.day == day.day && n.when.month == day.month)
          .map((n) => n.title)
          .firstOrNull;
      final DateTime sunday = DateTime(2027, 1, 3);
      expect(titleOn(sunday), isNot('The answer is in'));
      await answer(tester, 1);
      expect(titleOn(sunday), 'The answer is in');
      expect(titleOn(DateTime(2027, 1, 2)), isNot('The answer is in'));
    },
  );

  testWidgets(
    'the document folds nothing, asks no friend and sets the height',
    (tester) async {
      serverSays(
        flags: const {'daily.pollFold': false, 'daily.ask': false},
        numbers: const {'daily.poll': 500},
      );
      await show(tester, _week());
      final double tall = tester.getSize(find.byType(PollCard)).height;
      expect(tall, greaterThanOrEqualTo(500));
      await answer(tester, 1);
      expect(find.text('Ask a friend'), findsNothing);
      now = DateTime(2026, 12, 30, 8);
      await show(tester, _week());
      expect(key('poll-folded'), findsNothing);
      expect(find.text('60%'), findsOneWidget);
    },
  );

  test('what cannot be asked is left out', () {
    bool fits(Map<String, Object?> more) =>
        DailyItem({..._doors, ...more}, 'en').fits('poll');
    expect(fits(const {}), isTrue);
    for (final Map<String, Object?> wrong in const [
      {'question': null},
      {
        'options': ['Only one'],
      },
    ]) {
      expect(fits(wrong), isFalse, reason: '$wrong');
    }
  });
}
