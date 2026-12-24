// The large card of the day (lib/explore/blocks/core/daily_card_block.dart):
// which item a day has, the five kinds from the document the app ships, on
// a small phone and with large text, and taking a side.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/explore/blocks/core/daily_card_art.dart';
import 'package:astuto/explore/blocks/core/daily_card_block.dart';
import 'package:astuto/explore/blocks/core/daily_card_page.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/widgets/web/card_thumb.dart';

import 'core_harness.dart';

final List<Map<String, Object?>> _rows = [
  for (final Object? s
      in ((jsonDecode(File('remote/explore.json').readAsStringSync())
              as Map)['sections']
          as List))
    if (s is Map<String, Object?> && s['block'] == 'daily-card') s,
];

Map<String, Object?> _of(String kind) =>
    _rows.singleWhere((s) => s['kind'] == kind);

/// The row of [kind] with its item [i] only, on any day.
ExploreSection _one(String kind, [int i = 0]) => sectionsOf([
  {
    ..._of(kind),
    'items': [(_of(kind)['items']! as List)[i]],
  }..remove('audience'),
]).single;

void main() {
  setUpAll(() async {
    await loadFonts();
    final ThumbImage kept = CardThumb.image;
    CardThumb.image = (_) => MemoryImage(Uint8List(0));
    addTearDown(() => CardThumb.image = kept);
  });

  test('one a day, every day of the week, and none twice on a day', () {
    expect({for (final s in _rows) s['kind']}, kDailyKinds);
    final List<int> days = [for (final s in _rows) ...weekdaysOf(s['audience'])]
      ..sort();
    expect(days, [1, 2, 3, 4, 5, 6, 7]);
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
        for (final (Size size, double text) in [
          (const Size(320, 568), 1.0),
          if (i < 2) (const Size(375, 667), 2.0),
        ]) {
          await pumpSections(
            tester,
            CoreHost(app),
            [_one(kind, i)],
            size: size,
            text: text,
            calm: true,
          );
          expect(find.byType(DailyCard), findsOneWidget);
          expect(tester.takeException(), isNull, reason: '$kind $i $size');
        }
      }
    });
  }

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

  testWidgets('a side taken is kept, the other is heard, and the card opens '
      'on it the next time', (tester) async {
    final app = await readyApp();
    final CoreHost host = CoreHost(app);
    final ExploreSection row = _one('side');
    final String id = ((_of('side')['items']! as List).first as Map)['card'];
    Future<void> show() => pumpSections(
      tester,
      host,
      [row],
      size: const Size(390, 844),
      calm: true,
    );
    await show();
    await tester.tap(find.byKey(const ValueKey('side-0')));
    await tester.pumpAndSettle();
    expect(host.leaned.single.$1, id);
    expect(host.leaned.single.$2, 0);
    expect(find.text('The picture itself hasn’t changed.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('side-move')));
    await tester.pumpAndSettle();
    expect(find.text('You changed your mind.'), findsOneWidget);

    await app.recordAnswer(id, '1', confidence: 50);
    await tester.pumpWidget(const SizedBox());
    await show();
    await tester.pumpAndSettle();
    expect(find.text('The forger solved nothing.'), findsOneWidget);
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
}
