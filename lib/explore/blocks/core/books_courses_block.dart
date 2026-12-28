/// Books & courses on Explore for every subject: one shelf in the place of
/// four, the week's book, the courses and the books for this reader side by
/// side, and the way to the page that has them all (`explore.pages`, owner,
/// 28 December 2026: they stood one under the other half way down, and the
/// page went on for ever).
library;

import 'package:flutter/material.dart';

import '../../../courses/course_box.dart' show courseBoxSize;
import '../../../courses/course_progress.dart';
import '../../../courses/courses.dart';
import '../../../data/book_areas.dart' show favouring;
import '../../../data/books.dart';
import '../../../data/pill_bank.dart';
import '../../../l10n/l10n.dart';
import '../../../remote/remote.dart';
import '../../../state/app_state.dart';
import '../../../theme.dart';
import '../../../widgets/explore/explore_engine.dart' show explorePages;
import '../../../widgets/explore/first_shelves.dart' show ShelfLink;
import '../../explore_block.dart';
import 'books_block.dart' show BookCover, openBookPage, openLibrary;
import 'layout.dart';
import 'learn_block.dart' show LearnRow, courseShelf, courseTile;

class BooksCoursesBlock extends ExploreBlock with SectionLayout {
  const BooksCoursesBlock();

  @override
  String get name => 'books-courses';

  @override
  bool get onSubjectPages => false;

  /// The week's book, then a course and a book in turn, [limit] in all.
  static List<Object> pick(AppState app, {int limit = 10}) {
    final List<CardBook> turn = booksOf(PillBank.live, today: app.today);
    final String? weekly = bookOfTheWeek(PillBank.live, app.today);
    final List<CardBook> books = favouring([
      for (final CardBook b in turn)
        if (b.id != weekly) b,
    ], app.aims);
    final List<Course> courses = [
      for (final Object o in courseShelf(app)) if (o is Course) o,
    ];
    final List<Object> out = [...turn.where((b) => b.id == weekly).take(1)];
    for (int i = 0; out.length < limit; i++) {
      final int before = out.length;
      if (i < courses.length) out.add(courses[i]);
      if (i < books.length) out.add(books[i]);
      if (out.length == before) break;
    }
    return out.take(limit).toList();
  }

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final AppState app = host.app;
    CourseProgress.instance.load();
    final List<Object> shelf = pick(app, limit: section.limit ?? 10);
    if (shelf.isEmpty) return null;
    final l = context.l10n;
    final String? weekly = bookOfTheWeek(PillBank.live, app.today);
    final Size box = courseBoxSize(context);
    // A book as tall as a course: side by side they stand on one line.
    final double cover = box.height / 1.5;
    final String page = section.get<String>('page') ?? 'learn';
    final bool there = explorePages(Remote.config).any((p) => p.id == page);

    Widget under(String kind, String time, {bool free = false}) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: free ? l.bookFreeThisWeek : kind,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: context.p.ink,
              ),
            ),
            TextSpan(text: ' · $time'),
          ],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppText.body(size: 13.5, height: 1.3, color: context.p.inkMuted),
      ),
    );

    return SectionFrame(
      title: section.title(host.language) ?? l.booksAndCourses,
      line: section.subtitle(host.language),
      trailing: ShelfLink(
        key: const ValueKey('books-courses-all'),
        label: l.learnSeeAll,
        onTap: () => there
            ? host.openPage(page)
            : openLibrary(context, app, weekly: weekly),
      ),
      child: LearnRow(
        gap: 12,
        count: shelf.length,
        builder: (context, i) {
          final Object item = shelf[i];
          if (item is Course) {
            return SizedBox(
              width: box.width,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: box.height,
                    child: courseTile(
                      context,
                      app,
                      item,
                      from: 'books & courses',
                      note: (event, what) => host.note(section, event, what),
                    ),
                  ),
                  under(l.coverCourseLabel, l.minutesLabel(item.minutes)),
                ],
              ),
            );
          }
          final CardBook book = item as CardBook;
          return Semantics(
            button: true,
            child: GestureDetector(
              key: ValueKey('books-courses-${book.id}'),
              behavior: HitTestBehavior.opaque,
              onTap: () {
                host.note(section, 'book opened', {'book': book.id});
                openBookPage(context, app, book, weekly: weekly);
              },
              child: SizedBox(
                width: cover,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BookCover(
                      book: book,
                      width: cover,
                      listenMark: BookCover.canListen(app, book),
                    ),
                    under(
                      l.sourceKindBook,
                      l.minutesLabel(
                        PillBank.summaryOf(book.id)?.minutes ??
                            bookMinutes(book),
                      ),
                      free: book.id == weekly && !app.isPlus,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
