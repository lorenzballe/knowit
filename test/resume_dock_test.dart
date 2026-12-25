import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/books/book_player.dart';
import 'package:astuto/books/player_room.dart';
import 'package:astuto/books/resume_dock.dart';
import 'package:astuto/books/resume_kept.dart';
import 'package:astuto/data/book_summaries.dart';
import 'package:astuto/data/books.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/explore/blocks/core/books_block.dart'
    show kBookShelfWidth;
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/book_audio_client.dart';
import 'package:astuto/theme.dart';

import 'explore/core_harness.dart' show loadFonts;

/// What was left halfway comes back over the tab bar (the owner, 25 December
/// 2026), and only that: kept as it starts, let go when it is heard to its
/// end or put away.
void main() {
  setUpAll(loadFonts);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ResumeKept.item.value = null;
    BookPlayer.current.value = null;
    BookPlayerRoom.reset();
    BookAudioClient.reachable = () => true;
    // The server's switch for books read aloud, on.
    Remote.adopt(
      RemoteConfig.parse(
        jsonEncode({
          'schema': 1,
          'hash': 'resume',
          'app': {
            'flags': {'bookAudio': true},
          },
          'strings': <String, Object?>{},
          'explore': null,
          'looks': null,
        }),
      ),
    );
  });

  final CardBook book = booksOf(
    PillBank.live,
    today: DateTime(2026, 12, 25),
  ).firstWhere((b) => PillBank.summaryOf(b.id) != null);

  Future<AppState> dock(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final AppState app = AppState();
    await tester.runAsync(app.init);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.light),
        navigatorKey: BookPlayerRoom.navigator,
        navigatorObservers: [BookPlayerRoom.routes],
        home: Scaffold(body: ResumeDock(app: app)),
      ),
    );
    await tester.pumpAndSettle();
    return app;
  }

  final Finder capsule = find.byKey(const ValueKey('resume-dock'));
  double seen(WidgetTester tester) => tester
      .widget<AnimatedOpacity>(
        find.ancestor(of: capsule, matching: find.byType(AnimatedOpacity)).last,
      )
      .opacity;

  test(
    'kept as it starts, read again at the next launch, let go by hand',
    () async {
      await ResumeKept.keep(ResumeKind.book, book.id);
      ResumeKept.item.value = null;
      ResumeKept.restore(await SharedPreferences.getInstance());
      expect(ResumeKept.item.value?.id, book.id);
      // A lesson put away lets go of no book.
      await ResumeKept.clear(ResumeKind.lesson);
      expect(ResumeKept.item.value, isNotNull);
      await ResumeKept.clear(ResumeKind.book, book.id);
      ResumeKept.restore(await SharedPreferences.getInstance());
      expect(ResumeKept.item.value, isNull);
      expect(ResumeItem.decode('nonsense'), isNull);
    },
  );

  testWidgets('stands on Explore and the profile, never on Today; swiped '
      'down it does not come back', (tester) async {
    ResumeKept.item.value = null;
    final AppState app = await dock(tester);
    expect(capsule, findsNothing);

    await app.summaries.keep(book.id, const SummaryPlace(part: 1, read: {0}));
    await ResumeKept.keep(ResumeKind.book, book.id);
    await tester.pumpAndSettle();
    expect(capsule, findsOneWidget);
    expect(seen(tester), 0);

    BookPlayerRoom.today.value = false;
    await tester.pumpAndSettle();
    expect(seen(tester), 1);
    expect(
      find.descendant(of: capsule, matching: find.text(book.book.title)),
      findsWidgets,
    );

    await tester.fling(capsule, const Offset(0, 300), 1500);
    await tester.pumpAndSettle();
    expect(capsule, findsNothing);
    expect(ResumeKept.item.value, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a week later it is no longer offered', (tester) async {
    await dock(tester);
    BookPlayerRoom.today.value = false;
    await ResumeKept.keep(ResumeKind.book, book.id);
    await tester.pumpAndSettle();
    expect(capsule, findsOneWidget);
    ResumeKept.item.value = ResumeItem(
      ResumeKind.book,
      book.id,
      DateTime.now().subtract(Duration(days: kResumeDays.value + 1)),
    );
    await tester.pumpAndSettle();
    expect(capsule, findsNothing);
  });

  test('every book says what it gives, whole, in two lines on the shelf', () {
    final Object? doc = jsonDecode(
      File('remote/explore.json').readAsStringSync(),
    );
    Map? lines;
    void look(Object? o) {
      if (o is Map) {
        if (o['block'] == 'books' && o['lines'] is Map)
          lines = o['lines'] as Map;
        o.values.forEach(look);
      } else if (o is List) {
        o.forEach(look);
      }
    }

    look(doc);
    final List<String> bad = [];
    for (final CardBook b in booksOf(
      PillBank.live,
      today: DateTime(2026, 12, 25),
    )) {
      final Object? words = (lines?[b.id] as Map?)?['en'];
      if (words is! String) {
        bad.add('${b.id}: none');
        continue;
      }
      final TextPainter p = TextPainter(
        text: TextSpan(
          text: words,
          style: AppText.body(size: 12.5, height: 1.3),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 2,
      )..layout(maxWidth: kBookShelfWidth.fallback.toDouble());
      if (p.didExceedMaxLines) bad.add('${b.id}: $words');
    }
    expect(bad, isEmpty, reason: bad.join('\n'));
  });
}
