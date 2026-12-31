/// A page as tall as the screen: who takes the room that is left, and who
/// gives it when there is none (lib/widgets/spare_page.dart).
library;

import 'package:astuto/widgets/spare_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const double _screen = 800;

/// A page with a head of 100 to 300, rows of 40 to 60, and [fixed] points
/// that never change.
Future<void> _pump(
  WidgetTester tester, {
  required int rows,
  double fixed = 200,
  double? tight,
  double inRow = 20,
  double? bare,
}) async {
  tester.view.physicalSize = const Size(400, _screen);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SparePage(
          least: 100,
          most: 300,
          tight: tight,
          rowLeast: 40,
          rowMost: 60,
          head: const SizedBox.expand(key: ValueKey('head')),
          foot: const SizedBox(key: ValueKey('foot'), height: 50),
          bare: bare == null
              ? null
              : SizedBox(key: const ValueKey('bare'), height: bare),
          body: [
            SizedBox(key: const ValueKey('fixed'), height: fixed),
            for (int i = 0; i < rows; i++)
              SpareRow(
                child: Container(
                  key: ValueKey('row-$i'),
                  constraints: BoxConstraints(minHeight: inRow),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

double _tall(WidgetTester tester, String key) =>
    tester.getSize(find.byKey(ValueKey(key))).height;

double _moves(WidgetTester tester) => tester
    .state<ScrollableState>(find.byType(Scrollable))
    .position
    .maxScrollExtent;

double _end(WidgetTester tester) =>
    tester.getRect(find.byKey(const ValueKey('foot'))).bottom;

void main() {
  testWidgets('with room to spare the rows stand apart, the head is as tall as '
      'it may be, and the foot is at the end of the screen', (tester) async {
    await _pump(tester, rows: 2);
    expect(_tall(tester, 'row-0'), 60);
    expect(_tall(tester, 'head'), 300);
    expect(_end(tester), _screen);
    expect(_moves(tester), 0);
  });

  testWidgets('the head takes what is left', (tester) async {
    // 800 less 50 at the foot, 200 that never change and six rows of 60.
    await _pump(tester, rows: 6);
    expect(_tall(tester, 'row-5'), 60);
    expect(_tall(tester, 'head'), 190);
    expect(_end(tester), _screen);
    expect(_moves(tester), 0);
  });

  testWidgets('the rows draw in before the head has less than its least', (
    tester,
  ) async {
    await _pump(tester, rows: 9);
    expect(_tall(tester, 'head'), 100);
    expect(_tall(tester, 'row-0'), 50);
    expect(_moves(tester), 0);
  });

  testWidgets('and none is shorter than what is in it', (tester) async {
    await _pump(tester, rows: 9, inRow: 52);
    expect(_tall(tester, 'row-0'), 52);
    expect(_tall(tester, 'head'), 100);
    expect(_moves(tester), 9 * 52 - 450);
  });

  testWidgets('for a little the head gives way, so that nothing moves', (
    tester,
  ) async {
    // Twelve rows of 40 leave 70 of the head's hundred.
    await _pump(tester, rows: 12, tight: 66);
    expect(_tall(tester, 'row-0'), 40);
    expect(_tall(tester, 'head'), 70);
    expect(_moves(tester), 0);
    expect(_end(tester), _screen);
  });

  testWidgets('for more than that it keeps its size, and the page moves', (
    tester,
  ) async {
    await _pump(tester, rows: 13, tight: 66);
    expect(_tall(tester, 'head'), 100);
    expect(_moves(tester), 70);
    // Where nothing is said of it, it gives nothing.
    await _pump(tester, rows: 12);
    expect(_tall(tester, 'head'), 100);
    expect(_moves(tester), 30);
  });

  testWidgets('then the foot gives its place, where it can be done without', (
    tester,
  ) async {
    // Thirteen rows of 40 leave 30 with the foot, 70 without it.
    await _pump(tester, rows: 13, tight: 66, bare: 10);
    expect(_tall(tester, 'head'), 70);
    expect(_moves(tester), 0);
    expect(tester.getRect(find.byKey(const ValueKey('bare'))).bottom, _screen);
    // With room for it, it is there, and what stands in for it is not.
    await _pump(tester, rows: 12, tight: 66, bare: 10);
    expect(_tall(tester, 'head'), 70);
    expect(_end(tester), _screen);
    // Where the page moves with or without it, it is said.
    await _pump(tester, rows: 16, tight: 66, bare: 10);
    expect(_tall(tester, 'head'), 100);
    expect(_moves(tester), 100 + 200 + 16 * 40 + 50 - _screen);
    expect(_end(tester), 100 + 200 + 16 * 40 + 50);
  });

  testWidgets('and what is not on the page is not touched nor read out', (
    tester,
  ) async {
    int said = 0, silent = 0;
    Future<void> pump(double fixed) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SparePage(
            least: 100,
            most: 300,
            head: const SizedBox.expand(),
            foot: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => said++,
              child: const SizedBox(height: 80, child: Text('the foot')),
            ),
            bare: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => silent++,
              child: const SizedBox(height: 20, child: Text('no foot')),
            ),
            body: [SizedBox(height: fixed)],
          ),
        ),
      ),
    );
    tester.view.physicalSize = const Size(400, _screen);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(500);
    await tester.tapAt(const Offset(200, _screen - 10));
    expect((said, silent), (1, 0));
    expect(find.semantics.byLabel('the foot'), findsOne);
    expect(find.semantics.byLabel('no foot'), findsNothing);
    await pump(660);
    await tester.tapAt(const Offset(200, _screen - 10));
    expect((said, silent), (1, 1));
    expect(find.semantics.byLabel('the foot'), findsNothing);
    expect(find.semantics.byLabel('no foot'), findsOne);
  });

  testWidgets('a row added or taken away, the page sets itself again', (
    tester,
  ) async {
    await _pump(tester, rows: 9);
    await _pump(tester, rows: 6);
    expect(_tall(tester, 'head'), 190);
    await _pump(tester, rows: 9);
    expect(_tall(tester, 'head'), 100);
    expect(_tall(tester, 'row-8'), 50);
  });
}
