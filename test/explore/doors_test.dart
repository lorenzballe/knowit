// The two doors at the head of Explore: every course and every book, a tap
// away from the top of the page, in the order the server gives them, or none.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/explore/blocks/core/books_block.dart';
import 'package:astuto/explore/blocks/core/learn_block.dart';
import 'package:astuto/main.dart';
import 'package:astuto/remote/remote.dart';

const ValueKey<String> _courses = ValueKey('explore-door-courses');
const ValueKey<String> _books = ValueKey('explore-door-books');

Future<void> _settle(WidgetTester tester, [int times = 12]) async {
  for (int i = 0; i < times; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

Future<void> _explore(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'knowit.onboarded': true,
    'knowit.pushAsked': true,
    'knowit.accountOffered': true,
    'knowit.widgetAsked': true,
  });
  await tester.pumpWidget(const AstutoApp());
  await _settle(tester);
  await tester.tap(find.byKey(const ValueKey('tab-Explore')));
  await _settle(tester);
}

void _give(List<String> doors) {
  final RemoteConfig before = Remote.config;
  addTearDown(() => Remote.adopt(before));
  Remote.adopt(
    RemoteConfig.parse(
      jsonEncode({
        'schema': 1,
        'hash': 'doors-${doors.join('-')}',
        'app': {
          'tunables': {'explore.doors': doors},
        },
        'strings': <String, Object?>{},
        'explore': null,
        'looks': null,
      }),
    ),
  );
}

void main() {
  testWidgets('each opens its whole list, and back is Explore', (tester) async {
    await _explore(tester);
    expect(
      tester.getTopLeft(find.byKey(_courses)).dx,
      lessThan(tester.getTopLeft(find.byKey(_books)).dx),
    );
    for (final (ValueKey<String>, Type) door in [
      (_courses, MiniCoursesScreen),
      (_books, LibraryScreen),
    ]) {
      await tester.tap(find.byKey(door.$1));
      await _settle(tester, 16);
      expect(find.byType(door.$2), findsOneWidget);
      Navigator.of(tester.element(find.byType(door.$2))).pop();
      await _settle(tester, 16);
      expect(find.byType(door.$2), findsNothing);
      expect(find.byKey(door.$1).hitTestable(), findsOneWidget);
    }
  });

  testWidgets('the server turns them round, and takes them away', (
    tester,
  ) async {
    _give(['books']);
    await _explore(tester);
    expect(find.byKey(_books), findsOneWidget);
    expect(find.byKey(_courses), findsNothing);
    _give([]);
    await _settle(tester);
    expect(find.byKey(_books), findsNothing);
    expect(find.byKey(const ValueKey('subject-All-on')), findsOneWidget);
  });
}
