// "Most people get this wrong": real answers only, never a card whose
// answer the share would give away, and nothing until there are enough.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/sync/served.dart';

import 'core_harness.dart';

class _Store implements ServedStore {
  _Store(this.page);
  final ServedExplore page;
  @override
  Future<ServedExplore?> explore(String uid) async => page;
  @override
  Future<ServedDay?> day(String uid, String date) async => null;
  @override
  Future<ServedDay?> askDay(String uid, String date, {required int tz}) async =>
      null;
  @override
  Future<List<Pill>> search(String query) async => const [];
}

Future<void> _serve(Map<String, ({int answers, int right})> crowd) async {
  Served.useForTest(
    Served(
      uidOverride: 'me',
      storeOverride: _Store(
        ServedExplore(
          day: '2026-12-24',
          today: const [],
          asking: const [],
          topWeek: const [],
          topMonth: const [],
          loved: const [],
          bySubject: const {},
          crowd: crowd,
        ),
      ),
    ),
  );
  await Served.instance.explore();
}

List<Pill> _cards(bool Function(PickOne) fits, int count) => [
  for (final Pill p in PillBank.live)
    if (p.book == null && !p.isAboutAPlace)
      if (p.challenge case final PickOne c when fits(c)) p,
].take(count).toList();

void main() {
  setUpAll(loadFonts);
  tearDown(() => Served.useForTest(Served()));

  final Finder shelf = find.byKey(const ValueKey('hard-shelf'));
  final sections = sectionsOf([
    {'id': 'hard', 'block': 'hard'},
  ]);

  testWidgets('nothing until readers have answered enough', (tester) async {
    final List<Pill> cards = _cards((c) => c.options.length > 2, 12);
    final app = await readyApp();
    await _serve({for (final p in cards) p.id: (answers: 40, right: 2)});
    await pumpSections(tester, CoreHost(app), sections);
    expect(shelf, findsNothing);
  });

  testWidgets('the cards most got wrong, with their share', (tester) async {
    final List<Pill> hard = _cards((c) => c.options.length > 2, 6);
    final List<Pill> easy = _cards((c) => c.options.length > 2, 12).sublist(6);
    final List<Pill> two = _cards((c) => c.options.length == 2, 6);
    final app = await readyApp();
    await _serve({
      for (final p in hard) p.id: (answers: 1000, right: 180),
      for (final p in easy) p.id: (answers: 1000, right: 700),
      for (final p in two) p.id: (answers: 1000, right: 180),
    });
    final host = CoreHost(app);
    await pumpSections(tester, host, sections, size: const Size(1600, 900));
    expect(shelf, findsOneWidget);
    expect(find.text('18%'), findsNWidgets(6));
    for (final Pill p in [...easy, ...two]) {
      expect(find.byKey(ValueKey('hard-${p.id}')), findsNothing);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('it fits a small phone at large text', (tester) async {
    final List<Pill> hard = _cards((c) => c.options.length > 2, 6);
    final app = await readyApp();
    await _serve({for (final p in hard) p.id: (answers: 1000, right: 180)});
    for (final Locale locale in const [Locale('en'), Locale('de')]) {
      await pumpSections(
        tester,
        CoreHost(app, language: locale.languageCode),
        sections,
        size: const Size(320, 568),
        text: 2,
        locale: locale,
      );
      expect(shelf, findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
