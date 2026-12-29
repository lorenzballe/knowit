// When the app asks, reminds and rises, as the server can set it: the days
// between two questions, the day of each, the reminder's days and its word
// in the evening, the freezes, the streaks told, a new reader's light and
// how many subjects they can love (docs/REMOTE.md). As built while the
// document says nothing.
//
//   flutter test test/remote_days_test.dart
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:convert';

import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/daily.dart' show dealDay;
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/models/reminder.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/state/app_state.dart';

/// The numbers, lists and switches the server gives.
void _serve({
  Map<String, Object?> tunables = const {},
  Map<String, Object?> flags = const {},
}) => Remote.adopt(
  RemoteConfig.parse(
    jsonEncode({
      'schema': 1,
      'hash': 'days',
      'app': {'tunables': tunables, 'flags': flags},
    }),
  ),
);

/// A Wednesday, ten in the morning.
final DateTime _now = DateTime(2026, 12, 30, 10);

String _day(int back) =>
    dateKey(DateTime(_now.year, _now.month, _now.day - back));

/// Every plan of reminders put on the phone, the last one last.
final List<List<Reminder>> _armed = [];

/// A reader with [finished] days behind them, the last of them [last] days
/// ago, and today's five read up to [read] when it is open.
Future<AppState> _reader({
  int finished = 12,
  int last = 0,
  int read = 0,
  DateTime Function()? clock,
  Map<String, Object> more = const {},
}) async {
  final List<String> deck = dealDay(date: _now).cards
      .take(kPillsPerDay)
      .map((p) => p.id)
      .toList();
  SharedPreferences.setMockInitialValues({
    'knowit.onboarded': true,
    'knowit.installedOn': _day(60),
    'knowit.todayDate': _day(0),
    'knowit.todayDeckIds': deck,
    'knowit.todayIndex': last == 0 ? deck.length : read,
    'knowit.streak': finished,
    'knowit.lastCompletionDate': _day(last),
    'knowit.completedDates': [
      for (int back = finished - 1; back >= 0; back--) _day(back + last),
    ],
    'knowit.seenIds': [
      for (final String id in deck.take(last == 0 ? 5 : read)) id,
    ],
    ...more,
  });
  _armed.clear();
  final AppState app = AppState(
    clock: clock ?? () => _now,
    hasPermission: () async => true,
    askPermission: () async => true,
    arm: (plan) async => _armed.add(plan),
    disarm: () async {},
    pushWidget: (_) async {},
  );
  await app.init();
  return app;
}

void main() {
  setUp(Remote.reset);
  tearDown(Remote.reset);

  group('the days between two questions (asks.gapDays)', () {
    test('as built one a sitting is all: a question put today holds back '
        'no other', () async {
      final AppState app = await _reader();
      expect(app.shouldOfferAccount, isTrue);
      expect(app.shouldAskForPlace, isTrue);
      expect(app.shouldAskForWidget, isTrue);
      await app.notedAsk();
      expect(app.askedLately, isFalse);
      expect(app.shouldOfferAccount, isTrue);
      expect(app.shouldAskForPlace, isTrue);
      expect(app.shouldAskForWidget, isTrue);
    });

    test(
      'with days between them every other waits, over a restart too',
      () async {
        _serve(tunables: {'asks.gapDays': 3});
        final AppState app = await _reader();
        expect(app.shouldOfferAccount, isTrue);
        await app.notedAsk();
        expect(app.askedLately, isTrue);
        expect(app.shouldOfferAccount, isFalse);
        expect(app.shouldAskForPlace, isFalse);
        expect(app.shouldAskForWidget, isFalse);
        expect(app.skillsAskDue, isFalse);

        for (final (int ago, bool free) in const [(2, false), (3, true)]) {
          final AppState later = await _reader(
            more: {'knowit.askedOn': _day(ago)},
          );
          expect(later.askedLately, !free, reason: '$ago days ago');
          expect(later.shouldOfferAccount, free, reason: '$ago days ago');
          expect(later.shouldAskForWidget, free, reason: '$ago days ago');
        }
      },
    );

    test('and the store\'s rating with them', () async {
      final Map<String, Object> asked = {
        'knowit.pushAsked': true,
        'knowit.askedOn': _day(1),
      };
      expect((await _reader(more: asked)).shouldAskForReview, isTrue);
      _serve(tunables: {'asks.gapDays': 2});
      expect((await _reader(more: asked)).shouldAskForReview, isFalse);
    });
  });

  group('the day of each', () {
    test('the account and the widget wait for the server\'s day', () async {
      expect((await _reader(finished: 2)).shouldOfferAccount, isTrue);
      expect((await _reader(finished: 2)).shouldAskForWidget, isTrue);
      _serve(tunables: {'account.offerDay': 5, 'widgetAsk.day': 4});
      expect((await _reader(finished: 4)).shouldOfferAccount, isFalse);
      expect((await _reader(finished: 5)).shouldOfferAccount, isTrue);
      expect((await _reader(finished: 3)).shouldAskForWidget, isFalse);
      expect((await _reader(finished: 4)).shouldAskForWidget, isTrue);
    });

    test('the store\'s second ask moves, and the third comes at a hundred '
        'days though a phone keeps thirty', () async {
      Map<String, Object> asked(int times) => {
        'knowit.pushAsked': true,
        'knowit.reviewAsks': times,
        'knowit.reviewAskedOn': _day(40),
      };
      expect(
        (await _reader(finished: 21, more: asked(1))).shouldAskForReview,
        isFalse,
      );
      _serve(tunables: {'review.laterDay': 21});
      expect(
        (await _reader(finished: 21, more: asked(1))).shouldAskForReview,
        isTrue,
      );
      // Thirty kept, and the days a card was read in: ninety-nine, then a
      // hundred.
      for (final (int days, bool due) in const [(99, false), (100, true)]) {
        final AppState app = await _reader(
          finished: 30,
          more: {
            ...asked(2),
            'knowit.readDays': jsonEncode({
              for (int back = 0; back < days; back++) _day(back): ['a'],
            }),
          },
        );
        expect(app.shouldAskForReview, due, reason: '$days days read');
      }
    });

    test('a sheet waits a second and a half, and never comes before the '
        'evening\'s moment', () {
      expect(AppState.asksWaitMs, 1500);
      expect(AppState.kDoneMoment.value, 650);
      _serve(tunables: {'asks.waitMs': 4000});
      expect(AppState.asksWaitMs, 4000);
      _serve(tunables: {'done.momentMs': 2000});
      expect(AppState.asksWaitMs, 2500);
    });
  });

  group('the reminder', () {
    test('goes on for as many days as the server says', () async {
      List<int> days(AppState app) => [
        for (final Reminder r in app.reminderPlan(now: _now))
          if (r.id < 100) r.id,
      ];
      // Today is read: from tomorrow to the fourteenth day.
      final AppState app = await _reader();
      expect(days(app), [for (int i = 1; i <= 14; i++) i + 1]);
      _serve(tunables: {'push.daysAhead': 5});
      expect(days(app), [for (int i = 1; i <= 5; i++) i + 1]);
    });

    List<Reminder> evenings(List<Reminder> plan) => [
      for (final Reminder r in plan)
        if (r.id >= AppState.kEveningId) r,
    ];

    test('has no word in the evening as built', () async {
      expect(
        evenings((await _reader(last: 1)).reminderPlan(now: _now)),
        isEmpty,
      );
    });

    test('says once, on the evening of the first unread day, that there is '
        'still time, with the next card\'s question', () async {
      _serve(flags: {'push.evening': true});
      final AppState open = await _reader(last: 1, read: 2);
      final Reminder tonight = evenings(open.reminderPlan(now: _now)).single;
      expect(tonight.when, DateTime(2026, 12, 30, 20, 30));
      expect(tonight.title, 'Still time for today’s five');
      expect(tonight.body, open.todaysDeck[2].question);

      // Today read, it is tomorrow's; nothing finished yet, or the day lost
      // already, there is none.
      final AppState done = await _reader();
      expect(
        evenings(done.reminderPlan(now: _now)).single.when,
        DateTime(2026, 12, 31, 20, 30),
      );
      expect(
        evenings((await _reader(last: 3)).reminderPlan(now: _now)),
        isEmpty,
      );
      expect(
        evenings(
          (await _reader(
            finished: 0,
            last: 1,
            more: {'knowit.lastCompletionDate': ''},
          )).reminderPlan(now: _now),
        ),
        isEmpty,
      );
    });

    test('is taken back the moment the day is read', () async {
      _serve(flags: {'push.evening': true});
      final AppState app = await _reader(last: 1, read: 4);
      await Future<void>.delayed(Duration.zero);
      expect(evenings(_armed.last).single.when.day, 30);
      _armed.clear();
      await app.advance();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(app.todayCompleted, isTrue);
      expect(evenings(_armed.last).single.when.day, 31);
      // Nor does the day's own word come after the day is read.
      expect(_armed.last.where((r) => r.when.day == 30), isEmpty);
    });

    test(
      'keeps clear of the reader\'s own hour, and off with the switch',
      () async {
        _serve(flags: {'push.evening': true});
        expect(
          evenings(
            (await _reader(
              last: 1,
              more: {'knowit.notifyHour': '19:00'},
            )).reminderPlan(now: _now),
          ),
          isEmpty,
        );
        _serve(
          flags: {'push.evening': true},
          tunables: {'push.eveningHour': 22},
        );
        expect(
          evenings(
            (await _reader(
              last: 1,
              more: {'knowit.notifyHour': '19:00'},
            )).reminderPlan(now: _now),
          ).single.when,
          DateTime(2026, 12, 30, 22, 30),
        );
        expect(
          evenings(
            (await _reader(
              last: 1,
              more: {'knowit.notifications': false},
            )).reminderPlan(now: _now),
          ),
          isEmpty,
        );
      },
    );

    test('at its most stays inside the sixty-four iOS keeps', () async {
      _serve(
        flags: {'push.evening': true},
        tunables: {'push.daysAhead': 30, 'push.eveningDays': 7},
      );
      final List<Reminder> plan = (await _reader(last: 1))
          .reminderPlan(now: DateTime(2026, 12, 30, 6));
      // One of the seven is the evening the week has its word on.
      final Reminder week = plan.singleWhere(
        (r) => r.id == AppState.kWeekGoalNudgeId,
      );
      expect(evenings(plan), hasLength(6));
      expect(
        evenings(plan).map((r) => dateKey(r.when)),
        isNot(contains(dateKey(week.when))),
      );
      expect(plan.length, lessThanOrEqualTo(40));
      expect({for (final Reminder r in plan) r.id}, hasLength(plan.length));
    });
  });

  group('the streak', () {
    test('is told at seven as built, and at the server\'s days', () async {
      Future<bool> due(int days) async =>
          (await _reader(finished: days)).streakMomentDue;
      expect(await due(7), isTrue);
      expect(await due(30), isFalse);
      _serve(
        tunables: {
          'streak.moments': ['30', '100', 'soon'],
        },
      );
      expect(await due(7), isFalse);
      expect(await due(30), isTrue);
      _serve(tunables: {'streak.moments': <String>[]});
      expect(await due(7), isFalse);
      _serve(tunables: {'streak.moments': 30});
      expect(await due(7), isTrue, reason: 'no list is as built');
    });

    test('has the freezes the server allows, and takes none back', () async {
      final AppState free = await _reader();
      expect((free.freezes, free.freezeCapacity), (1, 1));
      _serve(tunables: {'freeze.free': 2, 'freeze.plus': 5});
      expect((await _reader()).freezeCapacity, 2);
      expect((await _reader(more: {'knowit.plus': true})).freezeCapacity, 5);

      // The seventh day in a row earns the second.
      final AppState sixth = await _reader(finished: 6, last: 1, read: 4);
      await sixth.advance();
      expect((sixth.streak, sixth.freezes), (7, 2));

      _serve(tunables: {'freeze.free': 0});
      expect((await _reader()).freezes, 0, reason: 'a new reader has none');
      final AppState holds = await _reader(more: {'knowit.freezes': 1});
      expect(holds.freezes, 1, reason: 'who holds one keeps it');
    });
  });

  group('a new reader', () {
    Future<AppState> fresh([Map<String, Object> more = const {}]) async {
      SharedPreferences.setMockInitialValues(more);
      final AppState app = AppState(
        clock: () => _now,
        hasPermission: () async => false,
        askPermission: () async => false,
        arm: (_) async {},
        disarm: () async {},
        pushWidget: (_) async {},
      );
      await app.init();
      return app;
    }

    test('starts in the dark, or in the light the server says, once', () async {
      final AppState built = await fresh();
      await built.passedIntro();
      expect(built.themeMode, ThemeMode.dark);
      final SharedPreferences kept = await SharedPreferences.getInstance();
      expect(kept.getString('knowit.theme'), isNull);

      for (final (int first, ThemeMode mode) in const [
        (1, ThemeMode.system),
        (2, ThemeMode.light),
      ]) {
        _serve(tunables: {'theme.first': first});
        final AppState app = await fresh();
        await app.passedIntro();
        expect(app.themeMode, mode);
        // Kept: the number going back turns nobody's app over.
        Remote.reset();
        final AppState again = AppState(clock: () => _now);
        await again.init();
        expect(again.themeMode, mode);
      }
    });

    test('and one already in, or who chose, keeps theirs', () async {
      _serve(tunables: {'theme.first': 2});
      expect((await _reader()).themeMode, ThemeMode.dark);
      final AppState chose = await fresh({'knowit.theme': 'system'});
      await chose.passedIntro();
      expect(chose.themeMode, ThemeMode.system);
    });

    test('loves three subjects, or as many as the server says; brought '
        'down, nothing said is forgotten', () async {
      const List<String> five = ['space', 'food', 'music', 'sport', 'art'];
      final AppState built = await _reader();
      await built.setLoved(five);
      expect(built.lovedTopics, five.take(3));

      _serve(tunables: {'firstRun.lovesMost': 5});
      final AppState app = await _reader();
      await app.setLoved(five);
      expect(app.lovedTopics, five);
      expect(app.profile.loved, five);

      Remote.reset();
      expect((await _reader(more: {'knowit.loved': five})).lovedTopics, five);
    });
  });

  test('how often a card asks how sure (cards.surePct)', () async {
    await _reader();
    final List<Pill> cards = [
      for (final Pill p in PillBank.cards)
        if (p.isGraded && p.sureOdds == null) p,
    ].take(400).toList();
    int asked() => cards.where((p) => SureAsk.of(p, on: _now)).length;
    expect(asked(), cards.length);
    _serve(tunables: {'cards.surePct': 50});
    expect(asked(), inInclusiveRange(150, 250));
    _serve(tunables: {'cards.surePct': 0});
    expect(asked(), 0);
  });
}
