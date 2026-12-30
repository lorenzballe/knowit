/// See all at the end of a shelf of cards: every card of that shelf's kind
/// on a page of its own (owner, 21 December 2026: See all on every row).
library;

import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../../models/pill.dart';
import '../../../remote/knobs.dart';
import '../../../screens/pill_list_screen.dart';
import '../../../widgets/explore/first_shelves.dart' show ShelfLink;
import '../../explore_block.dart';
import '../../../widgets/dress.dart' show AstuteRoute;

class CardsSeeAll extends StatelessWidget {
  const CardsSeeAll({
    super.key,
    required this.host,
    required this.section,
    required this.title,
    required this.shown,
    this.line,
    this.all,
    this.where,
  });

  final ExploreHost host;
  final ExploreSection section;

  /// The shelf's name and line, which head the page too.
  final String title;
  final String? line;

  /// The cards on the shelf, first on the page as well.
  final List<Pill> shown;

  /// The rest of the shelf's own list, where it has a longer one.
  final List<Pill> Function()? all;

  /// What a card of the bank must be to belong on the shelf: the page is
  /// filled with those, in the day's order.
  final bool Function(Pill)? where;

  /// The most cards the page holds. 0 takes See all off the shelves.
  static const RemoteNumber kMost = RemoteNumber(
    'explore.seeAllCards',
    fallback: 60,
    min: 0,
    max: 200,
  );

  /// The page's cards: worked out at the tap, not as the shelf is drawn.
  List<Pill> cards() {
    final Set<String> have = {};
    Iterable<Pill> every() sync* {
      yield* shown;
      if (all case final all?) yield* all();
      if (where case final fits?) {
        yield* host
            .cardsFor(ExploreSection(id: 'see-all', block: section.block))
            .where((p) => p.book == null && p.place == null && fits(p));
      }
    }

    return every()
        .where((p) => have.add(p.id))
        .take(kMost.value.toInt())
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    // Only a shelf that is a kind of card (numbers, a subject) has more of
    // it to show: a pick of the day is whole as it stands (owner, 22
    // December 2026). The document can say otherwise, shelf by shelf.
    final Object? said = section.json['seeAll'];
    if (kMost.value <= 0 || !(said is bool ? said : where != null)) {
      return const SizedBox.shrink();
    }
    return ShelfLink(
      key: ValueKey('cards-all-${section.id}'),
      label: context.l10n.learnSeeAll,
      onTap: () {
        host.note(section, 'shelf see all opened', {'shelf': section.block});
        Navigator.of(context).push(
          AstuteRoute<void>(
            builder: (_) => PillListScreen(
              app: host.app,
              title: title,
              line: line,
              pills: cards(),
              source: 'shelf cards',
            ),
          ),
        );
      },
    );
  }
}
