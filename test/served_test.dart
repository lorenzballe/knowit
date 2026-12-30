import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/card_json.dart';
import 'package:astuto/data/daily.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/served.dart';

/// A day the server might deal: five cards of the bank, four the reader's own.
ServedDay _aDay(String date, {bool fromCache = false}) {
  final List<Pill> cards =
      PillBank.cards.where((p) => !p.asksSomething).take(3).toList()..addAll(
        PillBank.cards.where((p) => p.asksSomething && p.isGraded).take(2),
      );
  return ServedDay(
    date: date,
    cards: cards,
    own: cards.skip(1).map((p) => p.id).toSet(),
    reviews: const {},
    fromCache: fromCache,
  );
}

/// [answer] as a phone's platform hands it over: every map inside it is a
/// `Map<Object?, Object?>`, where a document read from the store is not.
Object? _asAnswered(Object? answer) {
  const StandardMessageCodec codec = StandardMessageCodec();
  return codec.decodeMessage(codec.encodeMessage(answer));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(
    () => SharedPreferences.setMockInitialValues({'knowit.onboarded': true}),
  );
  tearDown(() => Served.useForTest(Served()));

  final String today = dateKey(DateTime.now());

  test('a served day survives JSON, a card the app cannot draw refuses the '
      'whole day, and a later build\'s card is passed over', () {
    final ServedDay day = _aDay(today);
    final ServedDay? back = ServedDay.parse(day.toJson());
    expect(back, isNotNull);
    expect(back!.cards.map((p) => p.id), day.cards.map((p) => p.id));
    expect(back.own, day.own);
    expect(back.reviews, day.reviews);
    // A day written by a server from before the welcome went says so;
    // the phone reads it and pays the word no mind.
    expect(ServedDay.parse({...day.toJson(), 'welcome': true}), isNotNull);
    final Map<String, Object?> broken = day.toJson();
    (broken['cards'] as List)[0] = {
      ...cardToJson(day.cards.first),
      'question': '',
    };
    expect(ServedDay.parse(broken), isNull);
    expect(ServedDay.parse({'date': today, 'cards': []}), isNull);

    // A kind of card this build does not know yet: the rest of the day is
    // still the server's.
    final Map<String, Object?> later = day.toJson();
    (later['cards'] as List)[0] = {
      ...cardToJson(day.cards.first),
      'kind': 'hologram',
    };
    expect(
      ServedDay.parse(later)!.cards.map((p) => p.id),
      day.cards.skip(1).map((p) => p.id),
    );
    // A day of nothing but: the phone deals its own.
    expect(
      ServedDay.parse({
        'date': today,
        'cards': [
          {...cardToJson(day.cards.first), 'kind': 'hologram'},
        ],
      }),
      isNull,
    );
  });

  test(
    'the morning takes the server\'s day, keeps it, and a restart resumes it',
    () async {
      final MemoryServedStore store = MemoryServedStore();
      final ServedDay day = _aDay(today);
      store.days['me:$today'] = day;
      Served.useForTest(Served(storeOverride: store, uidOverride: 'me'));

      final AppState app = AppState();
      await app.init();
      // The server's five, in the order of a day (lib/data/score.dart).
      expect(
        app.todaysDeck.map((p) => p.id).toSet(),
        day.cards.map((p) => p.id).toSet(),
      );
      expect(app.ownIdsToday, day.own);
      expect(app.dealtBy, 'server');
      expect(store.asked, 0, reason: 'the document was there');

      // The phone kept it: a second launch reads the phone, not the server.
      store.refusing = true;
      final AppState again = AppState();
      await again.init();
      expect(
        again.todaysDeck.map((p) => p.id).toSet(),
        day.cards.map((p) => p.id).toSet(),
      );
    },
  );

  test(
    'no document yet: the server is asked to deal; no server: the phone deals',
    () async {
      final MemoryServedStore store = MemoryServedStore();
      store.onAsk[today] = _aDay(today);
      Served.useForTest(Served(storeOverride: store, uidOverride: 'me'));
      final AppState asked = AppState();
      await asked.init();
      expect(store.asked, 1);
      expect(asked.dealtBy, 'server');

      SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
      Served.useForTest(
        Served(
          storeOverride: MemoryServedStore()..refusing = true,
          uidOverride: 'me',
        ),
      );
      final AppState alone = AppState();
      await alone.init();
      expect(alone.dealtBy, 'phone');
      expect(alone.todaysDeck, hasLength(kPillsPerDay));
      // A first day: two of the reader's own, three at random.
      expect(
        alone.ownIdsToday,
        hasLength(
          ownCardsFor(plus: false, streak: 0, sunday: isSunday(DateTime.now())),
        ),
      );
      for (final p in alone.todaysDeck) {
        expect(PillBank.byId(p.id), isNotNull, reason: 'dealt from the bank');
      }
    },
  );

  test(
    'a day the server is asked for is read as the platform hands it over',
    () {
      final ServedDay sent = _aDay('2026-12-31');
      final Object? raw = _asAnswered(sent.toJson());
      expect(raw, isA<Map<Object?, Object?>>());
      expect(raw, isNot(isA<Map<String, Object?>>()));
      final ServedDay? day = ServedDay.parse(raw);
      expect(day?.date, '2026-12-31');
      expect(day!.cards.map((p) => p.id), sent.cards.map((p) => p.id));
      expect(day.own, sent.own);
      // And kept on the phone for the morning, it is the same day.
      final ServedDay? kept = ServedDay.parse(jsonDecode(jsonEncode(day)));
      expect(kept?.cards.map((p) => p.id), sent.cards.map((p) => p.id));
    },
  );

  test('a day read from the phone\'s copy of the store says so', () async {
    final MemoryServedStore store = MemoryServedStore();
    store.days['me:$today'] = _aDay(today, fromCache: true);
    Served.useForTest(Served(storeOverride: store, uidOverride: 'me'));
    final AppState app = AppState();
    await app.init();
    expect(app.dealtBy, 'server-cached');
  });

  test(
    'the evening asks for tomorrow, and the finished day names it',
    () async {
      final MemoryServedStore store = MemoryServedStore();
      final String tomorrow = dateKey(
        DateTime.now().add(const Duration(days: 1)),
      );
      store.onAsk[tomorrow] = _aDay(tomorrow);
      Served.useForTest(Served(storeOverride: store, uidOverride: 'me'));
      final AppState app = AppState();
      await app.init();
      expect(app.dealtBy, 'phone');
      for (var i = 0; i < kPillsPerDay; i++) {
        await app.advance();
      }
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      // Once for today (no document, the phone dealt), once for tomorrow.
      expect(store.asked, 2);
      expect(app.servedTomorrow?.date, tomorrow);
      // The server's five, in the order the morning will show them.
      final List<String> said = [for (final p in app.tomorrowsDeck) p.id];
      expect(said, unorderedEquals(_aDay(tomorrow).cards.map((p) => p.id)));
      expect(
        app.leadOn(DateTime.now().add(const Duration(days: 1))).id,
        said.first,
      );
      // And the morning finds it kept on the phone without asking.
      expect(
        (await Served.instance.keptDay(
          DateTime.now().add(const Duration(days: 1)),
        ))?.date,
        tomorrow,
      );
      store.days['me:$tomorrow'] = _aDay(tomorrow);
      final AppState morning = AppState(
        clock: () => DateTime.now().add(const Duration(days: 1)),
      );
      await morning.init();
      expect(morning.dealtBy, startsWith('server'));
      expect([for (final p in morning.todaysDeck) p.id], said);
    },
  );

  test('a slow server does not hold the splash: past the start wait the '
      'phone deals', () async {
    final MemoryServedStore store = MemoryServedStore()
      ..slow = const Duration(seconds: 2);
    store.days['me:$today'] = _aDay(today);
    Served.useForTest(
      Served(
        storeOverride: store,
        uidOverride: 'me',
        startWait: const Duration(milliseconds: 150),
      ),
    );
    final Stopwatch took = Stopwatch()..start();
    final AppState app = AppState();
    await app.init();
    expect(app.dealtBy, 'phone');
    expect(app.todaysDeck, hasLength(kPillsPerDay));
    expect(
      took.elapsed,
      lessThan(const Duration(seconds: 1)),
      reason: 'the day came ${took.elapsedMilliseconds} ms after the start',
    );
  });

  test('from the late afternoon tomorrow is fetched as the app goes, once, '
      'and its first pages with it', () async {
    final MemoryServedStore store = MemoryServedStore();
    final DateTime now = DateTime.now();
    final String tomorrow = dateKey(now.add(const Duration(days: 1)));
    store.onAsk[tomorrow] = _aDay(tomorrow);
    Served.useForTest(Served(storeOverride: store, uidOverride: 'me'));
    final AppState app = AppState();
    await app.init();
    final int atStart = store.asked;

    // Before the server deals tomorrow itself, the phone does not ask.
    await app.askTomorrowIfDue(
      now: DateTime(now.year, now.month, now.day, 16, 30),
    );
    expect(store.asked, atStart);
    expect(app.servedTomorrow, isNull);

    await app.askTomorrowIfDue(
      now: DateTime(now.year, now.month, now.day, 17, 30),
    );
    expect(store.asked, atStart + 1);
    expect(app.servedTomorrow?.date, tomorrow);
    expect(
      (await Served.instance.keptDay(now.add(const Duration(days: 1))))?.date,
      tomorrow,
      reason: 'the morning finds it on the phone',
    );

    // Kept: leaving again does not ask again.
    await app.askTomorrowIfDue(
      now: DateTime(now.year, now.month, now.day, 21, 0),
    );
    expect(store.asked, atStart + 1);
  });

  test(
    'Explore as served: shelves whole, the reader\'s own, and offline said',
    () async {
      final List<Pill> some = PillBank.cards.take(12).toList();
      final ServedExplore shelves = ServedExplore(
        day: today,
        today: some.take(8).toList(),
        asking: some.skip(8).toList(),
        topWeek: [ServedRank(some[0], 40), ServedRank(some[1], 30)],
        topMonth: [ServedRank(some[1], 300)],
        loved: [ServedRank(some[2], 4000)],
        bySubject: {},
        because: 'space',
        mine: some.where((p) => p.topic == 'Space').toList(),
        forYou: some.skip(3).take(8).toList(),
        fromCache: true,
      );
      final MemoryServedStore store = MemoryServedStore()..shelves = shelves;
      final Served served = Served(storeOverride: store, uidOverride: 'me');
      Served.useForTest(served);
      expect(await served.explore(), same(shelves));
      expect(served.lastExplore?.forYou, hasLength(8));
      expect(served.lastExplore?.fromCache, isTrue);
      // A second read within ten minutes is the same reading.
      store.shelves = null;
      expect(await served.explore(), same(shelves));
      expect(
        await served.explore(force: true),
        same(shelves),
        reason: 'nothing newer keeps the last',
      );
    },
  );

  test(
    'the search: the server\'s answer when it has one, the phone\'s otherwise',
    () async {
      final MemoryServedStore store = MemoryServedStore()
        ..hits = PillBank.cards.take(2).toList();
      final Served served = Served(storeOverride: store, uidOverride: 'me');
      expect((await served.search('why'))?.length, 2);
      store.refusing = true;
      expect(await served.search('why'), isNull);
      expect(
        await Served().search('why'),
        isNull,
        reason: 'no account, no server',
      );
    },
  );

  test('how the crowd answered rides on Explore: counts only, a share when enough answered', () {
    final ServedExplore? got = ServedExplore.parse({
      'day': '2026-11-08',
      'crowd': {
        'a-card': [50, 18],
        'odd': [3],
        'words': ['x', 'y'],
      },
    }, null);
    expect(got, isNotNull);
    expect(got!.crowd.keys, ['a-card']);
    expect(got.wrongShare('a-card'), closeTo(0.64, 1e-9));
    expect(got.wrongShare('never-answered'), isNull);
    // A server from before the crowd was published: nothing, and no share.
    expect(ServedExplore.parse({'day': '2026-11-08'}, null)!.crowd, isEmpty);
  });
}
