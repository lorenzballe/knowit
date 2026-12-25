// Less of this, more of that: swipes down counted into "we got it", the
// weekly suggestion from what was read to the end, and the first run's loves
// as weights on the wheel (lib/state/less_more.dart, AppState).
//
//   flutter test test/less_more_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/state/less_more.dart';
import 'package:astuto/state/reading_log.dart';
import 'package:astuto/sync/reader_snapshot.dart';

import 'package:astuto/l10n/l10n.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/less_more.dart';

import 'explore/core_harness.dart';

void main() {
  List<Pill> of(String key, int n) => PillBank.cards
      .where((p) => p.topic == kTopics[key]!.name)
      .take(n)
      .toList();

  group('the counting', () {
    test('the subject said most, a tie to the newest', () {
      expect(mostSaid(['sport', 'art', 'sport']), 'sport');
      expect(mostSaid(['sport', 'art']), 'art');
      expect(mostSaid([]), isNull);
    });

    test('a month shares out every card, and a cut shows in it', () {
      final w = {'sport': 1.0, 'history': 1.0, 'art': 1.0, 'thinking': 1.0};
      final before = shareOf(w, cards: 150);
      expect(before.values.fold(0, (a, b) => a + b), 150);
      expect(before.containsKey('thinking'), isFalse);
      final after = shareOf(cutTo(w, 'sport', 50), cards: 150);
      expect(after['sport']!, lessThan(before['sport']!));
    });

    test('loves seed the wheel; a cut never drops a subject off it', () {
      final seeded = seededBy(
        const {},
        ['space'],
        keys: ['space', 'art'],
        pct: 50,
      );
      expect(seeded, {'space': 1.0, 'art': 0.5});
      expect(cutTo({'art': 0.1}, 'art', 10)['art'], greaterThan(0.06));
    });

    test('loves keep what "why" leaned, and the same answer twice is the '
        'same wheel', () {
      // The first run's "why" leaned economics up before the loves.
      final why = {'space': 1.0, 'economics': 1.6, 'art': 1.0, 'sport': 1.0};
      final seeded = seededBy(why, ['space'], keys: why.keys, pct: 50);
      expect(seeded['space'], 1.0);
      expect(seeded['economics'], closeTo(0.8, 1e-9));
      expect(seeded['art'], 0.5);
      expect(seeded['economics']!, greaterThan(seeded['art']!));
      // Answered again, the same: nothing halves twice.
      final again = seededBy(
        seeded,
        ['space'],
        keys: why.keys,
        pct: 50,
        before: ['space'],
      );
      expect(again, seeded);
      // Another love instead: only the two that changed move.
      final swapped = seededBy(
        seeded,
        ['art'],
        keys: why.keys,
        pct: 50,
        before: ['space'],
      );
      expect(swapped['art'], 1.0);
      expect(swapped['space'], 0.5);
      expect(swapped['economics'], closeTo(0.8, 1e-9));
      expect(swapped['sport'], 0.5);
    });
  });

  group('swiped down', () {
    test('three in, "we got it" is due; undo takes one back', () async {
      final app = await readyApp();
      final sport = of('sport', 3);
      await app.dislike(sport[0].id);
      await app.dislike(sport[1].id);
      expect(app.understood, isNull);
      await app.dislike(sport[2].id);
      expect(app.understood?.less, 'sport');
      await app.undislike(sport[2].id);
      expect(app.understood, isNull);
      expect(app.isDisliked(sport[2].id), isFalse);
    });

    test('kept, the cut is on the wheel and the count starts again', () async {
      final app = await readyApp({
        'knowit.topicWeights': '{"sport":1.0,"history":1.0,"art":0.6}',
        'knowit.topics': ['sport', 'history', 'art', 'thinking'],
      });
      for (final p in of('sport', 3)) {
        await app.dislike(p.id);
      }
      final plan = app.understood!;
      expect(plan.after, lessThan(plan.before));
      await app.answerUnderstood(keep: true);
      expect(app.topicWeights['sport'], 0.5);
      expect(app.lessSignals, isEmpty);
      expect(app.understood, isNull);
      // And it keeps quiet for its days, whatever is thrown down next.
      for (final p in of('history', 3)) {
        await app.dislike(p.id);
      }
      expect(app.understood, isNull);
      app.understoodOn = '';
      expect(app.understood?.less, 'history');
    });

    test('a subject already at its least is not said to be less', () async {
      final app = await readyApp({
        'knowit.topicWeights': '{"sport":0.08,"history":3.0,"art":3.0}',
        'knowit.topics': ['sport', 'history', 'art', 'thinking'],
      });
      for (final p in of('sport', 3)) {
        await app.dislike(p.id);
      }
      expect(app.understood, isNull);
    });
  });

  testWidgets('asked for twice, "we got it" opens once, and Sounds good '
      'closes it for good', (tester) async {
    final app = (await tester.runAsync(readyApp))!;
    await tester.runAsync(() async {
      for (final p in of('sport', 4)) {
        await app.dislike(p.id);
      }
    });
    late BuildContext home;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAstutoTheme(Brightness.dark),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            home = context;
            return const Scaffold(body: Text('home'));
          },
        ),
      ),
    );
    showUnderstood(home, app);
    await tester.pump(const Duration(milliseconds: 100));
    showUnderstood(home, app);
    await tester.pumpAndSettle();
    expect(find.byType(UnderstoodScreen), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('understood-ok')));
    await tester.pumpAndSettle();
    expect(find.byType(UnderstoodScreen, skipOffstage: false), findsNothing);
    expect(find.text('home'), findsOneWidget);
    expect(app.understood, isNull);
  });

  group('the weekly suggestion', () {
    test('the theme read to the end most, once a week; no is kept', () async {
      final app = await readyApp();
      final cards = of('history', 40);
      final String genre = cards.first.genre;
      final same = cards.where((p) => p.genre == genre).take(3).toList();
      expect(same.length, 3);
      final int now = app.today.millisecondsSinceEpoch ~/ 1000 + 3600;
      app.readingLog = [
        for (final p in same)
          CardReadEntry(id: p.id, at: now, msFront: 3000, msBack: 9000),
      ];
      expect(app.weeklySuggestion?.genre, genre);
      expect(app.weeklySuggestion?.n, 3);
      await app.answerSuggestion(genre, yes: false);
      expect(app.weeklySuggestion, isNull);
    });

    test('yes leans the theme', () async {
      final app = await readyApp();
      await app.answerSuggestion('history.ancient_rome', yes: true);
      expect(app.taste['genre:history.ancient_rome'], greaterThan(0));
    });
  });

  test('loves from an older build become weights once', () async {
    final app = await readyApp({
      'knowit.loved': ['space'],
    });
    expect(app.topicWeights['space'], 1.0);
    expect(app.topicWeights['art'], 0.5);
  });

  test('answering the loves again sets the same wheel', () async {
    final app = await readyApp();
    await app.setLoved(const ['space']);
    final first = Map.of(app.topicWeights);
    await app.setLoved(const ['space']);
    expect(app.topicWeights, first);
  });

  test('an old backup\'s loves become weights on restore', () async {
    final app = await readyApp();
    final old = ReaderSnapshot.fromJson({
      ...app.snapshot().toJson(),
      'lovedTopics': ['space'],
      'lovesSeeded': false,
      'topicWeights': {'space': 1.0, 'art': 1.0},
    });
    await app.adopt(old);
    expect(app.topicWeights['art'], 0.5);
    expect(app.topicWeights['space'], 1.0);
  });
}
