// The layer that sharpens books (lib/models/book_sharpen.dart): its content
// held to each summary, the reader's record kept and brought back, and the
// check, exercise, takeaway and review drawn.
//
//   flutter test test/book_sharpen_test.dart
//   flutter test test/book_sharpen_test.dart --update-goldens --dart-define=SHOTS=true
//
// With SHOTS the tests photograph the book's page, a part with its check
// answered, the exercise and the takeaway into tool/shots/gallery/books/
// (gitignored).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/books/sharpen_view.dart';
import 'package:astuto/books/summary_reader.dart';
import 'package:astuto/data/book_sharpen_content.dart';
import 'package:astuto/data/books.dart';
import 'package:astuto/data/embedded_summaries.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/sharpen_shelf.dart';
import 'package:astuto/explore/blocks/core/books_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/book_sharpen.dart';
import 'package:astuto/models/book_summary.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';

import 'explore/core_harness.dart';

const _shots = bool.fromEnvironment('SHOTS');

/// The parts of [book]'s summary: the one built in, or the one staged to
/// join the bank (tool/books/staging/summaries/).
int? _partsOf(String book) {
  for (final MapEntry<String, String> e in kEmbeddedSummaries.entries) {
    if (e.key.startsWith('summaries/$book.json')) {
      return BookSummary.parse(e.value).parts.length;
    }
  }
  final File staged = File('tool/books/staging/summaries/$book.json');
  if (!staged.existsSync()) return null;
  return (jsonDecode(staged.readAsStringSync())['parts'] as List).length;
}

Future<void> _shot(String name) async {
  if (!_shots) return;
  await expectLater(
    find.byType(MaterialApp).first,
    matchesGoldenFile('../tool/shots/gallery/books/$name.png'),
  );
}

Widget _frame(Widget home) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: buildAstutoTheme(Brightness.light),
  debugShowCheckedModeBanner: false,
  home: home,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);

  group('content', () {
    test('the five books of personal finance and economics are there', () {
      expect(kBookSharpen.keys, {
        'the-psychology-of-money',
        'rich-dad-poor-dad',
        'the-intelligent-investor',
        'thinking-fast-and-slow',
        'the-little-book-of-common-sense-investing',
      });
    });

    for (final BookSharpen b in kBookSharpen.values) {
      test('${b.book}: a check for every part, each one answerable', () {
        expect(b.checks.length, _partsOf(b.book), reason: 'one per part');
        for (final SharpenQuestion q in [...b.checks, ...b.reviews]) {
          expect(q.options.length, inInclusiveRange(2, 4));
          expect(q.options.where((o) => o.right).length, 1, reason: q.prompt);
          for (final SharpenOption o in q.options) {
            expect(o.why.split(' ').length, greaterThan(3), reason: o.text);
          }
        }
        expect(b.reviews.length, kReviewAfter.length);
        expect(b.exercise.steps, isNotEmpty);
        expect(b.takeaways.length, inInclusiveRange(2, 5));
      });
    }
  });

  group('the shelf', () {
    Future<SharpenShelf> shelf([Map<String, Object> prefs = const {}]) async {
      SharedPreferences.setMockInitialValues(prefs);
      return SharpenShelf()..restore(await SharedPreferences.getInstance());
    }

    test('the first answer stands', () async {
      final SharpenShelf s = await shelf();
      await s.answer('rich-dad-poor-dad', 2, 1);
      await s.answer('rich-dad-poor-dad', 2, 0);
      expect(s.of('rich-dad-poor-dad').answers, {2: 1});
    });

    test('reviews come back after three days, then two weeks', () async {
      final SharpenShelf s = await shelf();
      const String b = 'the-intelligent-investor';
      final DateTime done = DateTime(2026, 12, 1);
      await s.finish(b, done);
      await s.finish(b, done.add(const Duration(days: 9)));
      expect(s.due(done.add(const Duration(days: 2))), isEmpty);
      final List<DueReview> first = s.due(done.add(const Duration(days: 3)));
      expect([for (final r in first) (r.book, r.index)], [(b, 0)]);
      await s.review(b, 0);
      expect(s.due(done.add(const Duration(days: 13))), isEmpty);
      expect(s.due(done.add(const Duration(days: 14))).single.index, 1);
      await s.review(b, 1);
      expect(s.due(done.add(const Duration(days: 60))), isEmpty);
    });

    test('everything is kept between starts', () async {
      final SharpenShelf s = await shelf();
      const String b = 'thinking-fast-and-slow';
      await s.answer(b, 0, 1);
      await s.takeExercise(b, DateTime(2026, 12, 2));
      await s.keepTakeaway(
        b,
        '  A confident story is not evidence.  ',
        DateTime(2026, 12, 3),
      );
      final SharpenShelf again = SharpenShelf()
        ..restore(await SharedPreferences.getInstance());
      final SharpenRecord r = again.of(b);
      expect(r.answers, {0: 1});
      expect(r.exerciseAt, DateTime(2026, 12, 2));
      expect(again.takeaways.single.line, 'A confident story is not evidence.');
    });

    test('something unreadable is let go', () async {
      final SharpenShelf s = await shelf({'knowit.sharpen': '{not json'});
      expect(s.takeaways, isEmpty);
    });
  });

  group('drawn', () {
    testWidgets('a check answered wrong says why, and why the right one is', (
      tester,
    ) async {
      final AppState app = await readyApp();
      await tester.pumpWidget(
        _frame(
          Scaffold(
            body: ListView(
              children: [
                ChapterCheck(app: app, book: 'rich-dad-poor-dad', part: 2),
              ],
            ),
          ),
        ),
      );
      final SharpenQuestion q = sharpenOf('rich-dad-poor-dad')!.checks[2];
      await tester.tap(find.byKey(const ValueKey('sharpen-option-0')));
      await tester.pump();
      expect(find.text('Not quite'), findsOneWidget);
      expect(find.text(q.options[0].why), findsOneWidget);
      expect(
        find.textContaining(q.options[q.right].why.substring(5)),
        findsOneWidget,
      );
      expect(app.sharpen.of('rich-dad-poor-dad').answers, {2: 0});
    });

    testWidgets('the exercise is taken on, then done; the takeaway kept', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(420, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final AppState app = await readyApp();
      const String b = 'the-little-book-of-common-sense-investing';
      await tester.pumpWidget(
        _frame(
          Scaffold(
            body: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                ExerciseCard(app: app, book: b),
                const SizedBox(height: 14),
                TakeawayCard(app: app, book: b),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('sharpen-exercise-act')));
      await tester.pump();
      expect(app.sharpen.of(b).exerciseAt, isNotNull);
      expect(find.text('On your list this week'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('sharpen-takeaway-0')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('sharpen-takeaway-keep')));
      await tester.pump();
      expect(app.sharpen.takeaways.single.line, sharpenOf(b)!.takeaways[0]);
      expect(
        find.byKey(const ValueKey('sharpen-takeaway-kept')),
        findsOneWidget,
      );
    });

    testWidgets('a review due comes back, and the profile keeps the line', (
      tester,
    ) async {
      final AppState app = await readyApp();
      const String b = 'the-psychology-of-money';
      await app.sharpen.finish(b, app.today.subtract(const Duration(days: 3)));
      await app.sharpen.keepTakeaway(
        b,
        'Wealth is what I don\'t spend.',
        app.today,
      );
      await tester.pumpWidget(
        _frame(
          Scaffold(
            body: ListView(
              children: [
                BookReviewCard(app: app, titleOf: bookTitleOf),
                TakeawaysBox(app: app, titleOf: bookTitleOf),
              ],
            ),
          ),
        ),
      );
      expect(find.byKey(const ValueKey('sharpen-review')), findsOneWidget);
      expect(find.text('“Wealth is what I don\'t spend.”'), findsOneWidget);
      final SharpenQuestion q = sharpenOf(b)!.reviews[0];
      await tester.tap(find.byKey(ValueKey('sharpen-option-${q.right}')));
      await tester.pump();
      expect(find.text('Right'), findsOneWidget);
      expect(app.sharpen.of(b).reviewed, {0});
    });

    testWidgets('in the reader: a part with its check, and the last page', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final AppState app = await readyApp({'knowit.plus': true});
      const String id = 'the-psychology-of-money';
      final CardBook book = booksOf(
        PillBank.live,
        today: app.today,
      ).firstWhere((b) => b.id == id);

      await tester.pumpWidget(_frame(BookScreen(app: app, book: book)));
      await tester.pump(const Duration(milliseconds: 400));
      await _shot('1-book-page');

      await tester.pumpWidget(
        _frame(
          SummaryReaderScreen(
            app: app,
            book: book,
            summaryRef: PillBank.summaryOf(id)!,
            at: 3,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      await _shot('2-chapter');
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('sharpen-check-3')),
        400,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.byKey(const ValueKey('sharpen-option-0')));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('sharpen-verdict')),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(find.byKey(const ValueKey('sharpen-verdict')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Not quite'), findsOneWidget);
      await _shot('3-check-feedback');

      await tester.pumpWidget(
        _frame(
          SummaryReaderScreen(
            key: const ValueKey('reader-end'),
            app: app,
            book: book,
            summaryRef: PillBank.summaryOf(id)!,
            at: _summaryParts(id) - 1,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('summary-finish')),
        500,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.byKey(const ValueKey('summary-finish')));
      for (int i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
      expect(app.sharpen.of(id).finishedAt, isNotNull);
      await tester.ensureVisible(
        find.byKey(const ValueKey('sharpen-exercise')),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('sharpen-exercise-act')));
      await tester.pump(const Duration(milliseconds: 300));
      await _shot('4-exercise');
      await tester.ensureVisible(
        find.byKey(const ValueKey('sharpen-takeaway')),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('sharpen-takeaway-1')));
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey('sharpen-takeaway-keep')),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('sharpen-takeaway-keep')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(app.sharpen.of(id).takeaway, sharpenOf(id)!.takeaways[1]);
      await _shot('5-takeaway');
      expect(tester.takeException(), isNull);
    });
  });
}

int _summaryParts(String id) => _partsOf(id)!;
