import 'dart:math' as math;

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
import 'sixth_invite.dart';
import 'subject_icon.dart';

/// The card after the fifth, on the free plan: the rim, Astute+'s name,
/// and one true thing about the reader's day in place of the same sale
/// every evening — what came at random, what is waiting, where they are
/// better than the cards they are dealt — with what Astute+ would have done
/// with it under it, then the door to the paywall ([onAction]). What it
/// says is chosen in lib/state/sixth_line.dart; this only says it, the
/// same on the deck after the fifth and on the shelf, and keeps what it
/// said for the day.
///
/// It offers three evenings in seven, not every one: on the others it
/// invites the reader to something of theirs to open
/// (lib/widgets/sixth_invite.dart).
class SixthCard extends StatelessWidget {
  const SixthCard({
    super.key,
    required this.app,
    required this.onAction,
    this.onExplore,
  });

  final AppState app;

  /// The door: the paywall.
  final VoidCallback onAction;

  /// To Explore, at its top.
  final VoidCallback? onExplore;

  @override
  Widget build(BuildContext context) {
    // On Astute+ nothing is sold: the same card gives the next step of the
    // reader's path, or says the day goes on and opens Explore.
    if (app.isPlus) {
      return SixthInviteCard(app: app, onExplore: onExplore ?? () {});
    }
    // Counted after the frame, as what it says is kept below.
    WidgetsBinding.instance.addPostFrameCallback((_) => app.noteSixthEvening());
    if (!sixthOffersTonight(app)) {
      return SixthInviteCard(app: app, onExplore: onExplore ?? () {});
    }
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
      own: _colours(app),
      rim: MagicCard.kRim.on(app.remoteHere),
      action: plusActionOf(context),
      onAction: onAction,
    );
  }
}

/// The reader's subjects, the loved first, no two neighbours of one colour
/// where they have more to choose from.
List<String> _colours(AppState app) => [
  ...app.lovedTopics,
  ...app.pickedTopics,
];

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
      // All five in colour: what the offer gives, shown.
      picture: own.isEmpty ? null : DayFive(random: 0, own: own),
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
      SixthKind.tomorrow ||
      SixthKind.today => DayFive(random: said.n, own: own),
      _ => own.isEmpty ? null : DayFive(random: 0, own: own),
    },
    action: action,
    onAction: onAction,
    // A sentence rather than an offer: a size smaller, on as many lines
    // as it needs.
    headlineSize: 31,
    headlineLines: 5,
  );
}

/// The day's five as a fan of cards: the reader's own in their subjects'
/// colours, then the ones that come at random, dark, a question mark on
/// each. Every few seconds the dark ones light up in the reader's own
/// colours, one after another, and go dark again: what Astute+ would do,
/// shown rather than said. Still for a reader who asked for less motion.
class DayFive extends StatefulWidget {
  const DayFive({super.key, required this.random, required this.own});

  final int random;
  final List<String> own;

  @override
  State<DayFive> createState() => _DayFiveState();
}

class _DayFiveState extends State<DayFive> with SingleTickerProviderStateMixin {
  static const Duration _turn = Duration(milliseconds: 4600);
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: _turn * 4,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.random == 0 || MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
      _c.value = 0;
    } else if (!_c.isAnimating && _c.value == 0) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// How lit the [i]th of the five is, 0 to 1, at [t] of one turn.
  static double _lit(double t, int i) {
    double part(double from, double dur) =>
        Curves.easeInOutCubic.transform(((t - from) / dur).clamp(0.0, 1.0));
    return part(.3 + .045 * i, .12) - part(.82, .12);
  }

  @override
  Widget build(BuildContext context) {
    final List<String> loved = widget.own
        .where((k) => kMixSubjects.any((s) => s.key == k))
        .toSet()
        .toList();
    final int own = math.min(5 - widget.random, loved.length).clamp(0, 5);
    // Astute+'s cards come from the same mix, round it again.
    String subjectAt(int i) => loved.isEmpty
        ? kMixSubjects[(i * 4 + 1) % kMixSubjects.length].key
        : loved[i % loved.length];
    // Each a shade lighter than the one under it, so the fan reads.
    Color dark(int i) => Color.alphaBlend(
      context.p.ink.withValues(alpha: 0.08 + 0.028 * i),
      context.p.surface,
    );
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) {
          final double tall = math.min(
            box.maxHeight * 0.84,
            box.maxWidth * 0.52,
          );
          final double wide = tall * 0.7;
          final double step = math.min(
            wide * 0.56,
            (box.maxWidth - wide * 1.24) / 4,
          );
          return AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final double t = (_c.value * 4) % 1;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  for (int i = 0; i < 5; i++)
                    () {
                      final TopicStyle s = kTopics[subjectAt(i)]!;
                      final double lit = i < own ? 1 : _lit(t, i);
                      final double off = i - 2;
                      return Positioned(
                        left: box.maxWidth / 2 - wide / 2 + off * step,
                        top:
                            (box.maxHeight - tall) / 2 +
                            off * off * tall * 0.02 -
                            (i < own ? 0 : tall * 0.05 * lit),
                        width: wide,
                        height: tall,
                        child: Transform.rotate(
                          angle: off * 0.1,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Color.lerp(dark(i), s.color, lit),
                              borderRadius: BorderRadius.circular(tall * 0.12),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x73000000),
                                  blurRadius: 14,
                                  offset: Offset(-3, 5),
                                ),
                              ],
                            ),
                            // The mark at the head, where a card has it, so
                            // it shows on every one of the fan.
                            child: Align(
                              alignment: const Alignment(-0.72, -0.8),
                              child: SizedBox.square(
                                dimension: tall * 0.19,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    if (lit < 1)
                                      Opacity(
                                        opacity: 1 - lit,
                                        child: Text(
                                          '?',
                                          textScaler: TextScaler.noScaling,
                                          style: AppText.display(
                                            size: tall * 0.18,
                                            weight: FontWeight.w600,
                                            height: 1,
                                            color: context.p.ink.withValues(
                                              alpha: 0.75,
                                            ),
                                          ),
                                        ),
                                      ),
                                    if (lit > 0)
                                      Opacity(
                                        opacity: lit,
                                        child: SubjectIcon(
                                          subject: s.name,
                                          size: tall * 0.16,
                                          ink: inkOn(s.color),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }(),
                ],
              );
            },
          );
        },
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
