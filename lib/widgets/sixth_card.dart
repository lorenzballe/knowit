import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../data/topics.dart';
import '../l10n/l10n.dart';
import '../screens/mix_screen.dart' show kMixSubjects;
import '../screens/today_done_view.dart' show plusActionOf, weekNoteOf;
import '../state/app_state.dart';
import '../state/sixth_line.dart';
import '../theme.dart';
import 'magic_card.dart';
import 'subject_icon.dart';

/// The card after the fifth, on the free plan: the rim, Astute+'s name,
/// and one true thing about the reader's day in place of the same sale
/// every evening — what came at random, what is waiting, where they are
/// better than the cards they are dealt — with what Astute+ would have done
/// with it under it, then the door to the paywall ([onAction]). What it
/// says is chosen in lib/state/sixth_line.dart; this only says it, the
/// same on the deck after the fifth and on the shelf, and keeps what it
/// said for the day.
class SixthCard extends StatelessWidget {
  const SixthCard({super.key, required this.app, required this.onAction});

  final AppState app;

  /// The door: the paywall.
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    // On the reader's first day the card only makes its offer: what the
    // day lacked ("three will come at random") is no word to follow the
    // first day's celebration with (owner, 20 December 2026).
    final SixthLine? said =
        app.installedOn.isNotEmpty && app.daysSinceInstall == 0
        ? null
        : sixthLineOf(app);
    if (said != null) {
      final String kept = said.keptAs(app.today);
      if (app.sixthSaid != kept) {
        // Kept after the frame: what a card says is a side effect of the
        // day, not of painting it.
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => app.noteSixthSaid(kept),
        );
      }
    }
    return sixthCardOf(
      context,
      said,
      note: weekNoteOf(context, app),
      own: [
        ...app.lovedTopics,
        ...app.pickedTopics,
      ],
      rim: MagicCard.kRim.on(app.remoteHere),
      action: plusActionOf(context),
      onAction: onAction,
    );
  }
}

/// The card that says [said], with the week's [note] over it and the
/// door's [action]: as the deck and the shelf show it, and as the tests
/// measure it. With nothing to say, the offer as it always read.
MagicCard sixthCardOf(
  BuildContext context,
  SixthLine? said, {
  (String, String)? note,
  List<String> own = const [],
  bool rim = false,
  required String action,
  required VoidCallback onAction,
}) {
  final l = context.l10n;
  if (said == null) {
    return MagicCard(
      key: const ValueKey('sixth-plain'),
      eyebrow: l.plusNameCaps,
      rim: rim,
      note: note,
      headline: l.plusCardHeadline,
      line: l.magicLine,
      action: action,
      onAction: onAction,
    );
  }
  final (String headline, String line) = sixthWords(context, said);
  return MagicCard(
    key: ValueKey('sixth-${said.kind.name}'),
    eyebrow: l.plusNameCaps,
    rim: rim,
    note: note,
    headline: headline,
    line: line,
    picture: switch (said.kind) {
      SixthKind.tomorrow || SixthKind.today => _Five(random: said.n, own: own),
      _ => null,
    },
    action: action,
    onAction: onAction,
    // A sentence rather than an offer: a size smaller, on as many lines
    // as it needs.
    headlineSize: 31,
    headlineLines: 5,
  );
}

/// The day's five as small cards: the reader's own in their subjects'
/// colours, then the ones that come at random, blank.
class _Five extends StatelessWidget {
  const _Five({required this.random, required this.own});

  final int random;
  final List<String> own;

  @override
  Widget build(BuildContext context) {
    final List<String> mine = own
        .where((k) => kMixSubjects.any((s) => s.key == k))
        .toSet()
        .take((5 - random).clamp(0, 5))
        .toList();
    return ExcludeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < 5; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: i < mine.length
                      ? kTopics[mine[i]]!.color
                      : context.p.ink.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: i < mine.length
                    ? Center(
                        child: SubjectIcon(
                          subject: kTopics[mine[i]]!.name,
                          size: 24,
                          ink: inkOn(kTopics[mine[i]]!.color),
                        ),
                      )
                    : null,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// [said] in the reader's language: the thing that is true, set large, and
/// what Astute+ would have done with it, under it.
(String, String) sixthWords(BuildContext context, SixthLine said) {
  final l = context.l10n;
  final String locale = Localizations.localeOf(context).toString();
  return switch (said.kind) {
    SixthKind.tomorrow => (
      l.sixthRandomTomorrow(said.n),
      l.sixthRandomTomorrowPlus,
    ),
    SixthKind.today => (l.sixthRandomToday(said.n), l.sixthRandomTodayPlus),
    SixthKind.sure => (
      l.elided(
        l.sixthSureWrong(
          NumberFormat.percentPattern(locale).format(said.n / 100),
        ),
      ),
      l.sixthSureWrongPlus,
    ),
    SixthKind.misses => (l.sixthMisses(said.n), l.sixthMissesPlus),
    SixthKind.level => (
      l.elided(l.sixthLevel(l.subjectName(said.subject!), said.n, said.of)),
      l.sixthLevelPlus(l.subjectName(said.subject!)),
    ),
  };
}
