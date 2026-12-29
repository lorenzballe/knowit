// The large card of the day (lib/explore/blocks/core/daily_card_block.dart):
// which item a day has, the kinds from the document the app ships, on
// a small phone and with large text, and taking a side.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/explore/blocks/core/daily_card_art.dart';
import 'package:astuto/explore/blocks/core/daily_card_block.dart';
import 'package:astuto/explore/blocks/core/daily_card_page.dart';
import 'package:astuto/explore/blocks/core/daily_card_play.dart';
import 'package:astuto/explore/blocks/core/daily_card_rows.dart';
import 'package:astuto/explore/blocks/core/daily_card_stance.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/widgets/web/card_thumb.dart';

import 'core_harness.dart';

/// The document's own, in its order.
final List<Map<String, Object?>> _document = [
  for (final Object? s
      in (jsonDecode(File('remote/explore.json').readAsStringSync())
              as Map)['sections']
          as List)
    s! as Map<String, Object?>,
];

final List<Map<String, Object?>> _rows = [
  for (final s in _document)
    if (s['block'] == 'daily-card') s,
];

/// The rows of drawn cards, which take a day of the week each from a row a
/// build without them goes on showing (`givesWay`).
final List<Map<String, Object?>> _drawn = [
  for (final s in _document)
    if (s['block'] == 'daily-drawn') s,
];

/// The days [s] gives up to a block this build has.
List<int> _given(Map<String, Object?> s) => [
  for (final Object? d in ((s['givesWay'] as Map?)?['weekdays'] as List?) ?? [])
    d! as int,
];

/// The true stories' row, as it was published until 28 December 2026: the
/// owner threw its stories out, and the row comes back with those written
/// next. The app still draws it, and its cards still open where held.
const Map<String, Object?> _trueStories = {
  'id': 'daily-story',
  'block': 'daily-card',
  'kind': 'story',
  'look': 'row',
  'start': '2026-12-28',
  'title': {'en': 'True stories'},
  'subtitle': {'en': 'Things that really happened.'},
  'subjectPages': false,
  'items': [
    {
      'card': 'cinema-unfinished-6',
      'question':
          'A great director was given unlimited money. There is no film.',
      'image': 'daily/s-inferno.webp',
      'colour': '#160B05',
    },
    {
      'card': 'medicine-doctors-who-were-right-1',
      'question': 'Lemons had beaten scurvy. Then it came back.',
      'image': 'daily/s-scurvy.webp',
      'colour': '#140C06',
    },
    {
      'card': 'space-reusable-boosters-6',
      'question': 'The seals came back damaged. Every flight landed safely.',
      'image': 'daily/s-shuttle.webp',
      'colour': '#050B1C',
    },
    {
      'card': 'medicine-germ-theory-3',
      'question': 'A professor drank cholera to prove it was harmless.',
      'image': 'daily/s-cholera.webp',
      'colour': '#100A06',
    },
    {
      'card': 'life-big-choices-1',
      'question': '20,000 people let a coin decide their lives.',
      'image': 'daily/s-coin.webp',
      'colour': '#0B0D18',
    },
    {
      'card': 'history-clothes-4',
      'question': 'Merchants were banned from silk. So they hid it.',
      'image': 'daily/s-silk.webp',
      'colour': '#1A0208',
    },
    {
      'card': 'nature-recent-losses-7',
      'question': 'They brought in a snail to eat a snail.',
      'image': 'daily/s-tahiti.webp',
      'colour': '#08120F',
    },
    {
      'card': 'economics-corruption-2',
      'question': 'No one could fine a diplomat. Some still paid.',
      'image': 'daily/s-diplomats.webp',
      'colour': '#0B0D14',
    },
    {
      'card': 'nature-pests-1',
      'question': 'The more they sprayed, the more pests came.',
      'image': 'daily/s-spray.webp',
      'colour': '#0A0808',
    },
    {
      'card': 'history-british-6',
      'question':
          'A census ranked people by caste. Everyone wanted a new answer.',
      'image': 'daily/s-india.webp',
      'colour': '#1A0D06',
    },
    {
      'card': 'weird_facts-odd-fines-6',
      'question': 'In Rome, a slap cost 25 coins. Forever.',
      'image': 'daily/s-slap.webp',
      'colour': '#0B0B0D',
    },
  ],
};

Map<String, Object?> _of(String kind) => _rows.singleWhere(
  (s) => s['kind'] == kind,
  orElse: () => kind == 'story' ? _trueStories : const {},
);

/// The row of [kind] with its item [i] only, on any day.
ExploreSection _one(String kind, [int i = 0, String? look]) => sectionsOf([
  {
    ..._of(kind),
    'look': ?look,
    'items': [(_of(kind)['items']! as List)[i]],
  }..remove('audience'),
]).single;

final Object? _shock = (_of('estimate')['items']! as List).firstWhere(
  (i) => (i as Map)['card'] == 'life-boredom-1',
);

void main() {
  setUpAll(() async {
    await loadFonts();
    final ThumbImage kept = CardThumb.image;
    CardThumb.image = (_) => MemoryImage(Uint8List(0));
    addTearDown(() => CardThumb.image = kept);
  });

  test('one a day, every day of the week, and none twice on a day', () {
    // Every kind but the true stories, out until there are new ones.
    expect({
      for (final s in _rows) s['kind'],
    }, kDailyKinds.difference({'story'}));
    // As a build that has never heard of the drawn rows reads it...
    List<int> days(Iterable<Map<String, Object?>> rows) =>
        [for (final s in rows) ...weekdaysOf(s['audience'])]..sort();
    expect(days(_rows), [1, 2, 3, 4, 5, 6, 7]);
    // ... and as this one does: a day given up is another row's.
    expect(
      [
        ...days(_drawn),
        for (final s in _rows)
          for (final int d in weekdaysOf(s['audience']))
            if (!_given(s).contains(d)) d,
      ]..sort(),
      [1, 2, 3, 4, 5, 6, 7],
    );
    expect(days(_drawn), [6, 7]);
  });

  test('a week keeps its person; a turn at a time, each day the next', () {
    final DateTime start = DateTime(2026, 12, 28);
    int week(int day) => dailyTurn(
      DateTime(2026, 12, 28 + day),
      start: start,
      count: 8,
      weekdays: const [1, 6],
      weekly: true,
    );
    expect([week(0), week(5), week(7), week(12), week(56)], [0, 0, 1, 1, 0]);
    int turn(int day) => dailyTurn(
      DateTime(2026, 12, 28 + day),
      start: start,
      count: 7,
      weekdays: const [5, 7],
    );
    expect([turn(4), turn(6), turn(11), turn(13)], [0, 1, 2, 3]);
    // A phone whose clock is before the start, and across a change of hour.
    expect(turn(-3), inInclusiveRange(0, 6));
    expect(week(7 * 20), 20 % 8);
    expect(dailyTurn(start, start: start, count: 0), 0);
  });

  test('every item is one this build draws, its card in the bank and of the '
      'kind it is opened as', () {
    for (final Map<String, Object?> s in _rows) {
      final String kind = s['kind']! as String;
      for (final Object? raw in s['items']! as List) {
        final Map<String, Object?> json = raw! as Map<String, Object?>;
        final Pill? pill = json['card'] == null
            ? null
            : PillBank.byId(json['card']! as String);
        expect(
          DailyItem(json, 'en', pill).fits(kind),
          isTrue,
          reason: '$kind: ${json['card'] ?? json['name']}',
        );
        if (kind == 'story') expect(pill!.scene, isA<StoryScene>());
        if (json['image'] case final String image) {
          expect(File('web/cards/$image').existsSync(), isTrue, reason: image);
        }
      }
    }
  });

  test('an item whose card is gone is passed over; none left, no card', () {
    final Map<String, Object?> hard = _of('hard');
    final List<Object?> items = [
      {'card': 'no-such-card', 'question': 'Gone?'},
      (hard['items']! as List).first,
    ];
    ExploreSection row(List<Object?> items) => sectionsOf([
      {...hard, 'items': items}..remove('audience'),
    ]).single;
    final DateTime day = DateTime(2026, 12, 28);
    expect(dailyItemOf(row(items), day, 'en')!.pill, isNotNull);
    expect(dailyItemOf(row(items.take(1).toList()), day, 'en'), isNull);
    expect(dailyItemOf(row(const []), day, 'en'), isNull);
  });

  for (final String kind in kDailyKinds) {
    testWidgets('$kind: every item on a small phone, and with large text', (
      tester,
    ) async {
      final app = await readyApp(const {}, () => DateTime(2026, 12, 30));
      final int count = (_of(kind)['items']! as List).length;
      for (int i = 0; i < count; i++) {
        for (final (Size size, double text, String? look) in [
          (const Size(320, 568), 1.0, null),
          (const Size(320, 568), 1.0, 'card'),
          if (i < 2) (const Size(375, 667), 2.0, null),
          if (i < 2) (const Size(375, 667), 2.0, 'card'),
        ]) {
          await pumpSections(
            tester,
            CoreHost(app),
            [_one(kind, i, look)],
            size: size,
            text: text,
            calm: true,
          );
          expect(
            find.byType(switch ((kind, look)) {
              ('side', _) => StanceRow,
              ('estimate', _) => PlayRow,
              ('number', null) => NumberOpen,
              ('hard', null) => HardRow,
              ('story', null) => PosterRow,
              _ => DailyCard,
            }),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull, reason: '$kind $i $size');
        }
      }
    });
  }

  test('a row has the next ones each time, those not read first', () {
    final ExploreSection story = sectionsOf([_of('story')]).single;
    final int all = (_of('story')['items']! as List).length;
    List<String> row(DateTime day, [Set<String> read = const {}]) => [
      for (final DailyItem i in dailyRowOf(
        story,
        day,
        'en',
        count: 4,
        isRead: (p) => read.contains(p.id),
      ))
        i.pill!.id,
    ];
    final List<String> one = row(DateTime(2027, 1, 3));
    final List<String> two = row(DateTime(2027, 1, 10));
    expect(all, greaterThanOrEqualTo(8));
    expect(one, hasLength(4));
    expect({...one, ...two}, hasLength(8));
    final List<String> after = row(DateTime(2027, 1, 3), {one.first});
    expect(after, isNot(contains(one.first)));
    expect(after.first, one[1]);
  });

  testWidgets('hard cards open with the row beside them; a poster plays its '
      'story', (tester) async {
    final app = await readyApp(const {}, () => DateTime(2026, 12, 31));
    final CoreHost host = CoreHost(app);
    await pumpSections(
      tester,
      host,
      [
        sectionsOf([
          {..._of('hard')}..remove('audience'),
        ]).single,
      ],
      size: const Size(390, 844),
      calm: true,
    );
    final Finder first = find.byType(HardCard).first;
    final Pill hard = tester.widget<HardCard>(first).pill;
    await tester.tap(first);
    expect(host.opened.last, ('daily-hard', hard.id));
    // The bank's own follow the day's.
    final Set<Object?> own = {
      for (final Object? i in _of('hard')['items']! as List)
        (i! as Map)['card'],
    };
    await tester.drag(first, const Offset(-3000, 0));
    await tester.pumpAndSettle();
    expect(
      tester
          .widgetList<HardCard>(find.byType(HardCard))
          .where((c) => !own.contains(c.pill.id)),
      isNotEmpty,
    );

    await tester.pumpWidget(const SizedBox());
    final ExploreSection story = sectionsOf([
      {..._of('story')}..remove('audience'),
    ]).single;
    await pumpSections(
      tester,
      host,
      [story],
      size: const Size(390, 844),
      calm: true,
    );
    final DailyItem poster = dailyRowOf(
      story,
      app.today,
      'en',
      count: kDailyRow.value,
      isRead: host.isRead,
    ).first;
    await tester.tap(find.byKey(ValueKey('daily-story-${poster.pill!.id}')));
    expect(host.opened.last, ('daily-story', poster.pill!.id));
  });

  testWidgets('its picture moves, and stands still for less motion', (
    tester,
  ) async {
    final app = await readyApp();
    await pumpSections(
      tester,
      CoreHost(app),
      [_one('number')],
      size: const Size(390, 844),
      calm: true,
    );
    DotsPainter dots() => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((c) => c.painter)
        .whereType<DotsPainter>()
        .single;
    expect(dots().t, 1);
    await tester.pumpWidget(const SizedBox());
    await pumpSections(tester, CoreHost(app), [
      _one('number'),
    ], size: const Size(390, 844));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(dots().t, inExclusiveRange(0, 1));
    await tester.pump(const Duration(seconds: 4));
    expect(dots().t, 1);
  });

  testWidgets('claims stand in a row; a view said opens both sides, the far '
      'one first, and the next claim; where they stood is kept', (
    tester,
  ) async {
    final app = await readyApp();
    final CoreHost host = CoreHost(app);
    final List<Object?> items = _of('side')['items']! as List;
    final Map<Object?, Object?> item = items.first! as Map;
    final String id = item['card']! as String;
    final List<Object?> sides = item['sides']! as List;
    final Finder forIt = find.text((sides[0]! as Map)['title']! as String);
    final Finder against = find.text((sides[1]! as Map)['title']! as String);
    final Finder scale = find.byKey(const ValueKey('stance-scale'));
    Finder claim(int i) => find.text((items[i]! as Map)['question']! as String);
    final ExploreSection row = sectionsOf([
      {..._of('side'), 'audience': null, 'items': items.take(3).toList()},
    ]).single;
    Future<void> show() => pumpSections(
      tester,
      host,
      [row],
      size: const Size(390, 1500),
      calm: true,
    );
    await show();
    host.pushScreen = tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push;
    // The next one is seen to be there, and nothing is open yet.
    expect(claim(0), findsOneWidget);
    expect(claim(1), findsOneWidget);
    expect(find.text('See both sides'), findsNothing);
    final Rect at = tester.getRect(scale.first);
    // Dragged all the way: the row stays where it is.
    final double left = tester.getTopLeft(claim(0)).dx;
    await tester.dragFrom(at.center, Offset(at.width / 2, 0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(claim(0)).dx, left);
    expect(host.leaned.single.$1, id);
    expect(host.leaned.single.$2, 0);
    expect(find.text('I completely agree'), findsOneWidget);

    await tester.tap(find.text('See both sides'));
    await tester.pumpAndSettle();
    // The far side speaks first, alone; the near one is a button away.
    final Finder on = find.byKey(const ValueKey('stance-voice'));
    expect(against, findsOneWidget);
    expect(forIt, findsNothing);
    expect(find.byKey(const ValueKey('stance-next')), findsNothing);
    await tester.tap(on);
    await tester.pumpAndSettle();
    expect(forIt, findsOneWidget);
    expect(against, findsNothing);
    // Then a question to leave with, asked at the scale too.
    await tester.tap(on);
    await tester.pumpAndSettle();
    expect(find.text(item['ask']! as String), findsOneWidget);
    expect(find.text('And now, where do you stand?'), findsOneWidget);
    // Moved after reading: noted, and not a second answer.
    await tester.tapAt(tester.getCenter(scale));
    await tester.pumpAndSettle();
    expect(find.text('I see both sides'), findsOneWidget);
    expect(find.text('And now, where do you stand?'), findsNothing);
    expect(find.text('You changed your mind'), findsOneWidget);
    expect(host.leaned, hasLength(1));
    expect(host.notes.last.$2, 'stance moved');
    // The next claim is asked before its reasons are given.
    await tester.tap(find.byKey(const ValueKey('stance-next')));
    // The scale not touched yet keeps moving: no settling.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(claim(1), findsOneWidget);
    expect(on, findsNothing);
    await tester.tapAt(tester.getCenter(scale));
    await tester.pumpAndSettle();
    expect(host.leaned, hasLength(2));
    expect(on, findsOneWidget);

    await app.recordAnswer(id, '1', confidence: 90);
    await tester.pumpWidget(const SizedBox());
    await show();
    await tester.pumpAndSettle();
    expect(find.text('I completely disagree'), findsOneWidget);
  });

  testWidgets('a claim is read without scrolling, on a phone of any size', (
    tester,
  ) async {
    final app = await readyApp();
    final List<Object?> items = _of('side')['items']! as List;
    // With the room each phone keeps for its clock and its home bar.
    for (final (Size size, double top, double foot) in const [
      (Size(390, 844), 59, 34),
      (Size(375, 667), 20, 0),
      (Size(360, 780), 28, 24),
      (Size(440, 956), 62, 34),
    ]) {
      final CoreHost host = CoreHost(app);
      await pumpSections(
        tester,
        host,
        sectionsOf([
          {..._of('side'), 'audience': null},
        ]),
        size: size,
        calm: true,
      );
      final StanceRow row = tester.widget(find.byType(StanceRow));
      final List<DailyItem> all = dailyRowOf(
        row.section,
        DateTime(2026, 12, 29),
        'en',
        count: items.length,
        isRead: (_) => false,
      );
      expect(all, hasLength(items.length));
      for (int i = 0; i < all.length; i++) {
        for (final double at in const [.6, -.6]) {
          await tester.pumpWidget(
            MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: MediaQuery(
                data: MediaQueryData(
                  size: size,
                  padding: EdgeInsets.only(top: top, bottom: foot),
                  disableAnimations: true,
                ),
                child: StancePage(
                  key: ValueKey('$size-$i-$at'),
                  items: all,
                  start: i,
                  words: row.words,
                  of: (_) => (first: at, at: at),
                  onSettle: (_, _) {},
                ),
              ),
            ),
          );
          final ScrollableState page = tester.state(
            find
                .descendant(
                  of: find.byKey(const ValueKey('stance-page')),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          expect(
            page.position.maxScrollExtent,
            0,
            reason: '${all[i].text('question')} on $size',
          );
          expect(tester.takeException(), isNull);
        }
      }
    }
  });

  testWidgets('a guess is pulled, locked and told on its card, and kept', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    DailyPlayed.reset();
    final app = await readyApp();
    final CoreHost host = CoreHost(app);
    final Map<Object?, Object?> item = _shock as Map;
    Future<void> show() => pumpSections(
      tester,
      host,
      [_one('estimate', (_of('estimate')['items']! as List).indexOf(_shock))],
      size: const Size(390, 844),
      calm: true,
    );
    await show();
    expect(find.byKey(const ValueKey('guess-lock')), findsNothing);
    expect(find.text(item['line']! as String), findsNothing);
    final Rect bar = tester.getRect(find.byKey(const ValueKey('guess-bar')));
    await tester.tapAt(Offset(bar.left + bar.width * .4, bar.center.dy));
    await tester.pumpAndSettle();
    expect(find.text('40%'), findsOneWidget);
    expect(host.notes, isEmpty);
    await tester.tap(find.byKey(const ValueKey('guess-lock')));
    await tester.pumpAndSettle();
    expect(find.text('67%'), findsOneWidget);
    expect(find.text('You said 40% · off by 27'), findsOneWidget);
    expect(find.text(item['line']! as String), findsOneWidget);
    expect(host.notes.single.$2, 'daily played');
    // Told once: the bar no longer moves, and it is there on coming back.
    await tester.tapAt(Offset(bar.left + bar.width * .9, bar.center.dy));
    await tester.pumpAndSettle();
    expect(find.text('67%'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    DailyPlayed.reset();
    await show();
    await tester.pumpAndSettle();
    expect(find.text('You said 40% · off by 27'), findsOneWidget);
    DailyPlayed.reset();
  });

  testWidgets('a person opens their story, on a small phone with large text '
      'too', (tester) async {
    for (final double text in [1, 2]) {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final DailyItem item = dailyItemOf(
        _one('person'),
        DateTime(2026, 12, 28),
        'en',
      )!;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(320, 568),
              textScaler: TextScaler.linear(text),
            ),
            child: DailyCardPage(
              item: item,
              kind: 'person',
              tag: 't',
              takeTitle: 'What to take from it',
              sourceWord: 'Source',
              photoWord: 'Photo',
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Marie Curie'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.textContaining('Photo:'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('the words of a person are there the whole way in and out', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final DailyItem item = dailyItemOf(
      _one('person'),
      DateTime(2026, 12, 28),
      'en',
    )!;
    final String line = item.text('line')!;
    final GlobalKey<NavigatorState> nav = GlobalKey();
    final Widget words = DailyTitle(line, size: 30);
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        home: Align(
          child: SizedBox(
            width: 350,
            height: 560,
            child: PersonFace(
              tag: 't',
              image: item.text('image')!,
              tall: 470,
              corners: 30,
              sink: Colors.black,
              fade: DailyFrame.sinking(Colors.black),
              type: 30,
              under: 76,
              words: words,
              child: words,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    // The strongest the line is said anywhere, by what fades it.
    double said() {
      double most = 0;
      for (final Element e in find.textContaining('She').evaluate()) {
        double here = 1;
        e.visitAncestorElements((a) {
          final Widget w = a.widget;
          if (w is Opacity) here *= w.opacity;
          if (w is FadeTransition) here *= w.opacity.value;
          return true;
        });
        most = here > most ? here : most;
      }
      return most;
    }

    expect(said(), 1);
    Future<void> whole(String way) async {
      for (int i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(said(), greaterThan(.6), reason: '$way, frame $i');
      }
    }

    nav.currentState!.push(
      DailyCardPage.route(
        item: item,
        kind: 'person',
        tag: 't',
        takeTitle: 'What to take from it',
        sourceWord: 'Source',
        photoWord: 'Photo',
      ),
    );
    await whole('in');
    nav.currentState!.pop();
    await whole('out');
    expect(tester.takeException(), isNull);
  });

  group('the day’s card says it is the day’s', () {
    // Monday 28 December 2026 to the Sunday after.
    DateTime on(int weekday) => DateTime(2026, 12, 27 + weekday, 9, 41);
    ExploreSection of(DateTime day) => sectionsOf([..._rows, ..._drawn])
        .singleWhere(
          (s) =>
              weekdaysOf(s.audience).contains(day.weekday) && !givesWay(s, day),
        );
    const List<String> names = [
      'MONDAY',
      'TUESDAY',
      'WEDNESDAY',
      'THURSDAY',
      'FRIDAY',
      'SATURDAY',
      'SUNDAY',
    ];

    /// The day's rows as the document has them: a test starts from the
    /// build's own, which has none.
    void adopt(String hash, [Map<String, Object?> flags = const {}]) =>
        Remote.adopt(
          RemoteConfig.parse(
            jsonEncode({
              'schema': 1,
              'hash': hash,
              'app': {'flags': flags},
              'strings': <String, Object?>{},
              'explore': {
                'sections': [..._rows, ..._drawn],
              },
              'looks': null,
            }),
          ),
        );
    late RemoteConfig before;
    setUp(() => before = Remote.config);
    tearDown(() => Remote.adopt(before));

    testWidgets('the weekday stands by its name, and tomorrow’s name under '
        'it, every day of the week', (tester) async {
      adopt('the-week');
      for (int weekday = 1; weekday <= 7; weekday++) {
        final DateTime day = on(weekday);
        final AppState app = await readyApp(const {}, () => day);
        await pumpSections(tester, CoreHost(app), [
          of(day),
        ], size: const Size(390, 1000));
        expect(tester.takeException(), isNull);
        expect(find.text(names[weekday - 1]), findsOneWidget);
        final String next = of(day.add(const Duration(days: 1))).title('en')!;
        final Finder line = find.byKey(const ValueKey('daily-tomorrow'));
        expect(line, findsOneWidget, reason: names[weekday - 1]);
        expect(
          find.descendant(
            of: line,
            matching: find.text('Tomorrow: $next', findRichText: true),
            matchRoot: true,
          ),
          findsOneWidget,
          reason: names[weekday - 1],
        );
      }
    });

    testWidgets('each of the two has its switch; and what stands there all '
        'week says neither', (tester) async {
      adopt('the-week');
      final DateTime day = on(2);
      final AppState app = await readyApp(const {}, () => day);
      Future<void> pump(ExploreSection s) =>
          pumpSections(tester, CoreHost(app), [s], size: const Size(390, 1000));
      final Finder weekday = find.byKey(const ValueKey('daily-weekday'));
      final Finder tomorrow = find.byKey(const ValueKey('daily-tomorrow'));
      final Map<String, Object?> json = _rows.singleWhere(
        (r) => r['id'] == of(day).id,
      );
      await pump(ExploreSection.fromJson({...json}..remove('audience')));
      expect(weekday, findsNothing);
      expect(tomorrow, findsNothing);

      for (final (String flag, bool ofDay, bool ofNext) in const [
        ('daily.weekday', false, true),
        ('daily.tomorrow', true, false),
      ]) {
        adopt('without-$flag', {flag: false});
        await pump(of(day));
        expect(weekday, ofDay ? findsOneWidget : findsNothing, reason: flag);
        expect(tomorrow, ofNext ? findsOneWidget : findsNothing, reason: flag);
      }
    });
  });
}
