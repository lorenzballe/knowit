import 'package:flutter/material.dart';

import '../../../data/pill_bank.dart';
import '../../../data/pills_repository.dart' show stableHash;
import '../../../l10n/l10n.dart';
import '../../../models/pill.dart';
import '../../../remote/knobs.dart';
import '../../../theme.dart';
import '../../../widgets/card_edge.dart';
import '../../../widgets/explore/first_shelves.dart' show ShelfFrame;
import '../../../widgets/scaled_text.dart';
import '../../../widgets/subject_icon.dart';
import '../../explore_block.dart';
import 'layout.dart';
import 'shelves.dart';

/// How many cards the shelf holds; 0 takes it away (`hard.cards`).
const RemoteNumber kHardCards = RemoteNumber(
  'hard.cards',
  fallback: 8,
  min: 0,
  max: 20,
);

/// The answers a card needs before it can be here (`hard.answers`): real
/// readers', never fewer than the thirty the server counts from.
const RemoteNumber kHardAnswers = RemoteNumber(
  'hard.answers',
  fallback: 100,
  min: 30,
  max: 100000,
);

/// The most readers, out of a hundred, who may have got it right
/// (`hard.share`).
const RemoteNumber kHardShare = RemoteNumber(
  'hard.share',
  fallback: 35,
  min: 5,
  max: 49,
);

/// Under this many cards there is no shelf.
const int _least = 4;

/// The cards readers get wrong most, each under the share of them who had
/// it right: a dare. Counted from first answers alone
/// (functions/src/scorecard.ts, crowdOf), and not there until enough
/// readers have answered.
///
/// The share is said before the card is answered, here and nowhere else, so
/// a card with two ways to answer never comes: "few got it" would give it
/// away.
class HardBlock extends ExploreBlock with SectionLayout {
  const HardBlock();

  @override
  String get name => 'hard';

  /// The cards and their shares, 0 to 100, in the day's order.
  static List<(Pill, int)> cardsOf(ExploreShelves shelves) {
    final crowd = shelves.served?.crowd;
    if (crowd == null || crowd.isEmpty || kHardCards.value == 0) {
      return const [];
    }
    final Set<String> top = {
      for (final (Pill p, _) in shelves.top(month: false)) p.id,
    };
    final String day = shelves.dealtOn ?? '';
    final List<(Pill, int)> all = [
      for (final e in crowd.entries)
        if (e.value.answers >= kHardAnswers.value && !top.contains(e.key))
          if (PillBank.byId(e.key) case final Pill p
              when _fits(p) && shelves.unread(p))
            if ((e.value.right * 100 / e.value.answers).round()
                case final int share when share <= kHardShare.value)
              (p, share),
    ];
    final Set<String> mine = {
      for (final Pill p in shelves.only(all.map((c) => c.$1))) p.id,
    };
    all
      ..removeWhere((c) => !mine.contains(c.$1.id))
      ..sort(
        (a, b) =>
            stableHash('$day:${a.$1.id}')
                .compareTo(stableHash('$day:${b.$1.id}')),
      );
    // One of a subject at a time, so the row is not all of one colour.
    final Map<String, int> had = {};
    final List<((Pill, int), int, int)> turns = [
      for (final (int i, (Pill, int) c) in all.indexed)
        (c, had.update(c.$1.topic, (n) => n + 1, ifAbsent: () => 0), i),
    ]..sort((a, b) => a.$2 != b.$2 ? a.$2 - b.$2 : a.$3 - b.$3);
    final List<(Pill, int)> dealt = [
      for (final t in turns.take(kHardCards.value.toInt())) t.$1,
    ];
    return dealt.length < _least ? const [] : dealt;
  }

  static bool _fits(Pill p) =>
      p.book == null &&
      !p.isAboutAPlace &&
      switch (p.challenge) {
        PickOne(:final options) => options.length > 2,
        TypeNumber() || Estimate() => true,
        _ => false,
      };

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final List<(Pill, int)> cards = cardsOf(ExploreShelves.of(host));
    if (cards.isEmpty) return null;
    final l = context.l10n;
    final List<Pill> pills = [for (final c in cards) c.$1];
    return ShelfFrame(
      key: const ValueKey('hard-shelf'),
      title: section.title(host.language) ?? l.hardTitle,
      line: section.subtitle(host.language) ?? l.hardLine,
      child: SizedBox(
        height: 236,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: margins(context, const EdgeInsets.symmetric(horizontal: 20)),
          itemCount: cards.length,
          separatorBuilder: (_, _) => const Gap.across(10),
          itemBuilder: (context, i) {
            host.seen(section, pills[i]);
            return _Dare(
              key: ValueKey('hard-${pills[i].id}'),
              pill: pills[i],
              share: cards[i].$2,
              read: host.isRead(pills[i]),
              onTap: () => host.open(section, pills, pills[i]),
            );
          },
        ),
      ),
    );
  }
}

/// One card: the share who had it right, large, and what they were asked.
class _Dare extends StatelessWidget {
  const _Dare({
    super.key,
    required this.pill,
    required this.share,
    required this.read,
    required this.onTap,
  });

  final Pill pill;
  final int share;
  final bool read;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Color ink = pill.ink;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 204,
        padding: margins(context, const EdgeInsets.fromLTRB(17, 13, 17, 16)),
        decoration: cardFace(context, pill.color, radius: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    '$share%',
                    textScaler: TextScaler.noScaling,
                    style: AppText.display(
                      size: 56,
                      weight: FontWeight.w700,
                      height: 1,
                      spacing: -2.4,
                      color: ink,
                    ),
                  ),
                ),
                Pad(
                  padding: const EdgeInsets.only(top: 5),
                  child: read
                      ? Semantics(
                          label: l.readMark,
                          child: Icon(
                            Icons.check_circle_rounded,
                            size: 20,
                            color: ink,
                          ),
                        )
                      : CardMark(pill: pill, size: 20, ink: ink),
                ),
              ],
            ),
            const Gap(3),
            Text(
              l.hardRight,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(
                size: 13.5,
                weight: FontWeight.w700,
                color: ink,
              ),
            ),
            const Gap(13),
            Expanded(
              child: ScaledText(
                text: pill.question,
                min: 12,
                max: 17,
                alignment: Alignment.bottomLeft,
                styleFor: (size) => AppText.display(
                  size: size,
                  weight: FontWeight.w600,
                  height: 1.16,
                  spacing: -0.4 * size / 17,
                  color: ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
