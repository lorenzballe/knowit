/// Every book, at the foot of Explore's Books & courses: the library itself
/// (books_block.dart), its chips and its groups, laid down the page the
/// reader is on rather than behind a link to another (owner, 28 December
/// 2026).
library;

import 'package:flutter/material.dart';

import '../../../data/books.dart';
import '../../../data/pill_bank.dart';
import '../../../l10n/l10n.dart';
import '../../explore_block.dart';
import 'books_block.dart';
import 'chapter_head.dart';
import 'layout.dart';

class LibraryBlock extends ExploreBlock
    with SectionLayout
    implements EndlessBlock {
  const LibraryBlock();

  @override
  String get name => 'library';

  /// Away from the end of the page, its name and its first rows.
  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    if (booksOf(
      PillBank.live,
      today: host.app.today,
      subject: host.subject,
    ).isEmpty) {
      return null;
    }
    final double width = MediaQuery.sizeOf(context).width;
    final String? weekly = bookOfTheWeek(PillBank.live, host.app.today);
    final LibraryShelves shelves = LibraryShelves.of(
      context.l10n,
      host.app,
      width: width,
      weekly: weekly,
      weekFirst: false,
      picked: host.subject,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Head(host: host, section: section),
        for (final (int i, Object item) in shelves.items.take(6).indexed)
          _Aside(
            child: LibraryItem(
              app: host.app,
              item: item,
              first: i == 0,
              width: width,
              weekly: weekly,
            ),
          ),
      ],
    );
  }

  @override
  Widget sliver(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) => LibrarySliver(
    key: ValueKey('library-${section.id}'),
    host: host,
    section: section,
  );
}

class _Aside extends StatelessWidget {
  const _Aside({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: LibraryShelves.side),
    child: child,
  );
}

/// The library's name, as a chapter of the page.
class _Head extends StatelessWidget {
  const _Head({required this.host, required this.section});

  final ExploreHost host;
  final ExploreSection section;

  @override
  Widget build(BuildContext context) {
    final String title =
        section.title(host.language) ?? context.l10n.booksLibraryTitle;
    final String? line = section.subtitle(host.language);
    return opensChapter(section)
        ? Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: ChapterHead(title: title, line: line, rule: ruled(section)),
          )
        : SectionFrame(title: title, line: line, child: const SizedBox());
  }
}

/// The library standing last: its name, its chips, then its groups, each row
/// of covers built as it comes near the screen.
class LibrarySliver extends StatefulWidget {
  const LibrarySliver({super.key, required this.host, required this.section});

  final ExploreHost host;
  final ExploreSection section;

  @override
  State<LibrarySliver> createState() => _LibrarySliverState();
}

class _LibrarySliverState extends State<LibrarySliver> {
  /// What the chips narrow it to, or null for every book.
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final ExploreHost host = widget.host;
    final double width = MediaQuery.sizeOf(context).width;
    final String? weekly = bookOfTheWeek(PillBank.live, host.app.today);
    final LibraryShelves shelves = LibraryShelves.of(
      context.l10n,
      host.app,
      width: width,
      weekly: weekly,
      // The page set it apart at its top.
      weekFirst: false,
      picked: host.subject ?? _picked,
    );
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, i) {
        if (i == 0) {
          return host.watch(
            widget.section,
            _Head(host: host, section: widget.section),
          );
        }
        if (i == 1) {
          // On a subject's page the books are its own already.
          if (host.subject != null) return const SizedBox.shrink();
          return _Aside(
            child: LibraryChips(
              shelves: shelves,
              onPick: (s) {
                host.note(widget.section, 'books narrowed', {'to': s ?? 'all'});
                setState(() => _picked = s);
              },
            ),
          );
        }
        return _Aside(
          child: LibraryItem(
            app: host.app,
            item: shelves.items[i - 2],
            first: i == 2,
            width: width,
            weekly: weekly,
          ),
        );
      }, childCount: shelves.items.length + 2),
    );
  }
}
