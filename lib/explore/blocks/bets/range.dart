/// Bet a range (139a): a share set on a track, a range either side of it,
/// and the narrower the range the more it pays, if the answer is in it.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../../theme.dart';
import '../../explore_block.dart';
import 'answers.dart';
import 'bet_host.dart';
import 'bets_day.dart';
import 'block.dart';
import 'deal.dart';
import 'parts.dart';
import 'slip.dart';

/// The block: a row of shares to bet a range on, the day's slip under it.
class RangeBlock extends BetBlock {
  const RangeBlock();

  @override
  String get name => 'bets-range';

  @override
  int get defaultLimit => 4;

  /// A share the card takes as a number: the guess at the range's middle
  /// is the card's answer.
  @override
  bool fits(BetAnswer a) => a.share && !a.isPick;

  @override
  String title(AppLocalizations l, BetSection shelf) => l.betsRangeTitle;

  @override
  String line(AppLocalizations l, BetSection shelf) => l.betsRangeLine;

  @override
  Widget? trailing(BetSection shelf) =>
      shelf.flag('wallet', false) ? const BetWallet() : null;

  @override
  Widget body(
    BuildContext context,
    ExploreHost host,
    BetSection shelf,
    List<BetAnswer> cards,
  ) {
    final BetTileSize size = sizeOf(shelf);
    final List<RangeWidth> widths = rangeWidthsOf(shelf);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BetTiles(
          size: size,
          count: cards.length,
          onSeen: (i) => host.seen(shelf.section, cards[i].pill),
          builder: (context, i) => RangeTile(
            key: ValueKey('bets-range-${cards[i].pill.id}'),
            host: host,
            shelf: shelf,
            answer: cards[i],
            cards: cards,
            size: size,
            widths: widths,
          ),
        ),
        if (shelf.flag('slip', true)) ...[
          const SizedBox(height: 28),
          BetSlip(
            onlySection: shelf.id,
            kinds: const {'range'},
            widths: widths,
          ),
        ],
      ],
    );
  }
}

/// The range either side of [guess] at [width], held to nought and a
/// hundred.
(double lo, double hi) rangeAround(double guess, RangeWidth width) => (
  math.max(0, guess - width.half).toDouble(),
  math.min(100, guess + width.half).toDouble(),
);

/// Lays a range on [answer]'s card: [guess] at its middle, the width at
/// [at] of [widths]. It pays the width's points if the answer is in it, and
/// the guess is kept as the card's answer. What a tile and the challenge's
/// screen both do.
Future<void> layRange(
  ExploreHost host,
  BetSection shelf,
  BetAnswer answer, {
  required double guess,
  required int at,
  required List<RangeWidth> widths,
}) async {
  final RangeWidth width = widths[at.clamp(0, widths.length - 1)];
  final (double lo, double hi) = rangeAround(guess, width);
  final bool hit = answer.value >= lo && answer.value <= hi;
  final String response = plainResponse(guess);
  await layBet(
    host,
    shelf.section,
    Bet(
      kind: 'range',
      section: shelf.id,
      pill: answer.pill.id,
      said: response,
      right: answer.accepts(response),
      points: hit ? width.pays : 0,
      facts: {
        'w': at,
        'half': width.half,
        'pays': width.pays,
        'lo': lo,
        'hi': hi,
        'hit': hit,
      },
      at: DateTime.now().millisecondsSinceEpoch,
    ),
    pill: answer.pill,
    response: response,
  );
}

/// One share to bet a range on.
class RangeTile extends StatelessWidget {
  const RangeTile({
    super.key,
    required this.host,
    required this.shelf,
    required this.answer,
    required this.cards,
    required this.size,
    required this.widths,
  });

  final ExploreHost host;
  final BetSection shelf;
  final BetAnswer answer;

  /// The row it stands in: what the viewer pages through once it is open.
  final List<BetAnswer> cards;
  final BetTileSize size;
  final List<RangeWidth> widths;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final pill = answer.pill;
    final BetsDay day = BetsDay.instance;
    final BetInk ink = BetInk.of(context, pill, shelf.tone());
    final BetNumbers n = BetNumbers(
      Localizations.localeOf(context).languageCode,
    );
    final String key = BetsDay.draftKey('range', pill.id);
    final Bet? bet = day.betOn('range', pill.id);
    final bool elsewhere = bet == null && host.app.answerFor(pill.id) != null;
    final Map draft = day.draft(key) is Map ? day.draft(key) as Map : const {};
    final int middle = (widths.length - 1) ~/ 2;
    final double guess = bet != null
        ? (double.tryParse(bet.said) ?? 50)
        : (draft['g'] as num?)?.toDouble() ?? 50;
    final int wi = bet != null
        ? (bet.facts['w'] as num?)?.toInt() ?? middle
        : ((draft['w'] as num?)?.toInt() ?? middle).clamp(0, widths.length - 1);
    final RangeWidth width = widths[wi.clamp(0, widths.length - 1)];
    // The widths set alike on one line each: the room a chip has, less its
    // padding and its edge.
    final List<String> widthLabels = [
      for (final RangeWidth w in widths) l.betsRangeWidth(w.half, w.pays),
    ];
    final double inner = size.inner(MediaQuery.sizeOf(context).width);
    final double chipSize = chipSizeFor(
      context,
      widthLabels,
      (inner - 6 * (widths.length - 1)) / widths.length - 16,
    );
    final (double lo, double hi) = rangeAround(guess, width);
    final bool laid = bet != null;
    final bool open = !laid && !elsewhere;
    final String said = n.percent(answer.value);

    void keep({double? g, int? w}) =>
        day.keepDraft(key, {'g': g ?? guess, 'w': w ?? wi});

    Future<void> lay() async {
      BetFeel.lay();
      await layRange(host, shelf, answer, guess: guess, at: wi, widths: widths);
    }

    final bool hit = laid && bet.facts['hit'] == true;
    final int pays = laid ? (bet.facts['pays'] as num?)?.toInt() ?? 0 : 0;

    // What the tile shows under the widths: the bet to lay, or what it came
    // to. Room is kept for the longest of what it can come to.
    Widget settled(String verdict) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BetVerdict(
          verdict,
          key: ValueKey('bets-range-said-${pill.id}'),
          ink: ink,
        ),
        BetWhy(pill, ink: ink),
      ],
    );
    final Widget foot = laid
        ? settled(hit ? l.betsInRange(pays, said) : l.betsMissedRange(said))
        : elsewhere
        ? Text(
            l.betsAnsweredAlready,
            style: AppText.body(
              size: 12.5,
              weight: FontWeight.w600,
              color: ink.sub,
            ),
          )
        : Align(
            alignment: Alignment.centerLeft,
            child: BetButton(
              key: ValueKey('bets-range-bet-${pill.id}'),
              label: l.betsBet,
              ink: ink,
              onTap: lay,
            ),
          );

    Widget game(Widget foot) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              n.percent(guess),
              style: AppText.display(
                size: 34,
                weight: FontWeight.w600,
                height: 1,
                spacing: -1,
                color: ink.ink,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                n.range(lo, hi),
                textAlign: TextAlign.right,
                style: AppText.body(
                  size: 11,
                  weight: FontWeight.w700,
                  height: 1,
                  color: ink.ink,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        BetTrack(
          key: ValueKey('bets-range-track-${pill.id}'),
          ink: ink,
          value: guess,
          band: width.half.toDouble(),
          label: l.betsYourGuess,
          say: n.percent,
          answer: laid ? (answer.value, answer.value) : null,
          onChanged: open ? (v) => keep(g: v) : null,
        ),
        const SizedBox(height: 12),
        BetChips(
          labels: widthLabels,
          width: inner,
          style: AppText.body(size: chipSize, weight: FontWeight.w700),
          builder: (j) => BetChip(
            key: ValueKey('bets-range-${pill.id}-w$j'),
            label: widthLabels[j],
            size: chipSize,
            ink: ink,
            on: j == wi,
            dim: !open && j != wi,
            onTap: open
                ? () {
                    if (j == wi) return;
                    BetFeel.tick();
                    keep(w: j);
                  }
                : null,
          ),
        ),
        const SizedBox(height: 12),
        foot,
      ],
    );

    return BetFrame(
      pill: pill,
      ink: ink,
      size: size,
      read: host.isRead(pill),
      onOpen: open
          ? null
          : () => host.review(shelf.section, [
              for (final c in cards) c.pill,
            ], pill),
      game: game(
        BetFoot(
          state: laid ? 'laid' : (elsewhere ? 'elsewhere' : 'open'),
          shown: foot,
          room: [
            settled(l.betsInRange(widths.first.pays, said)),
            settled(l.betsMissedRange(said)),
            BetButton(label: l.betsBet, ink: ink, onTap: null),
          ],
        ),
      ),
    );
  }
}
