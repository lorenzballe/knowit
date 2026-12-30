import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/topics.dart';
import '../../l10n/l10n.dart';
import '../../models/pill.dart';
import '../../theme.dart';
import '../small_print.dart';
import '../balanced_text.dart';
import '../subject_icon.dart';
import 'web_card_page.dart';

/// What a card shows in its drawing's place: nothing (it is on the phone and
/// comes in a moment, or never will), its shapes while it is fetched, or that
/// there is no signal to fetch it with.
enum PosterWait { none, loading, offline }

/// A free card before its page has drawn, and in the page's place where it
/// cannot be drawn: the card's head as the kit sets it in the app — the
/// ground, the subject's mark and name, the question at the size the page
/// sets it — so when the page comes up it only adds what is under them.
///
/// The measures are the kit's own (`.kit-app` in astute-card.css): the
/// padding a native card has, the head at eleven points, the question at
/// 3.4% of the card's height and never under eighteen, a gap of 2.1%
/// between them. Kept in step by eye on the cameras (tool/web_card_shots.dart).
///
/// Where the page will not come — a later kit, a platform with no WebView,
/// a page that failed — [fallback] says "tap to reveal" at its foot, and
/// the card is read like any card that only tells: turned over, its answer
/// on the back. Where the drawing is on its way
/// ([PosterWait.loading]) its shapes stand in its place, and where there is
/// no signal to fetch it ([PosterWait.offline]) the card says so and asks
/// again, on its own and at a tap.
class WebCardPoster extends StatelessWidget {
  const WebCardPoster({
    super.key,
    required this.pill,
    this.fallback = false,
    this.wait = PosterWait.none,
    this.onRetry,
    this.chip,
    this.level,
    this.note,
  });

  final Pill pill;
  final bool fallback;

  /// What stands where the page's drawing will.
  final PosterWait wait;

  /// Asks for the page again, at a tap ([PosterWait.offline]).
  final VoidCallback? onRetry;

  /// The chip beside the subject (`AGAIN`, `FOR YOU`) and the line under
  /// the head, as the page draws them.
  final String? chip;

  /// The reader's level in the card's subject, after its name.
  final int? level;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final Color ground = groundOf(pill);
    final Color ink = pill.web?.ground == null ? pill.ink : inkOn(ground);
    return ColoredBox(
      color: ground,
      child: LayoutBuilder(
        builder: (context, box) {
          final double h = box.maxHeight.isFinite ? box.maxHeight : 600;
          final double size = math.max(h * 0.034, 18);
          final Widget words = FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: math.max(0, box.maxWidth - 56),
              child: BalancedText(
                countsHeld(pill.question),
                style: AppText.display(
                  size: size,
                  weight: FontWeight.w800,
                  height: 1.13,
                  spacing: -0.012 * size,
                  color: ink,
                ),
              ),
            ),
          );
          return Pad(
            padding: const EdgeInsets.fromLTRB(28, 26, 28, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CardMark(pill: pill, size: 16, ink: ink),
                    const Gap.across(9),
                    Flexible(
                      child: Text(
                        [
                          context.l10n.subjectOf(pill.topic).toUpperCase(),
                          if (level case final int n)
                            context.l10n.cardLevelChip(n),
                        ].join('  ·  '),
                        key: level == null
                            ? null
                            : const ValueKey('card-level'),
                        maxLines: 1,
                        style: AppText.label(
                          size: 13,
                          spacing: 1.5,
                          height: 1,
                          color: quietInk(ink, 0.72),
                        ),
                      ),
                    ),
                    if (chip case final String chip) ...[
                      const Gap.across(8),
                      Container(
                        padding: margins(
                          context,
                          const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                        ),
                        decoration: BoxDecoration(
                          color: ink.withValues(alpha: 0.09),
                          borderRadius: rounded(99),
                        ),
                        child: Text(
                          chip,
                          style: AppText.label(
                            size: 11.5,
                            spacing: 1,
                            height: 1,
                            color: quietInk(ink, 0.7),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (note case final String note) ...[
                  SizedBox(height: h * 0.011),
                  Text(
                    note,
                    style: AppText.body(
                      size: 13.5,
                      weight: FontWeight.w500,
                      height: 1.25,
                      color: quietInk(ink, 0.66),
                    ),
                  ),
                ],
                SizedBox(height: h * 0.021),
                // As the kit sets it, and smaller only where it would not
                // fit: at a large text size on a small phone a long question
                // ran past the card's foot. It has all the room down to the
                // foot, the fallback's line kept there.
                if (wait == PosterWait.none)
                  Expanded(
                    child: Align(alignment: Alignment.topLeft, child: words),
                  )
                else ...[
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: h * 0.42),
                    child: words,
                  ),
                  Expanded(
                    flex: 4,
                    child: Pad(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: wait == PosterWait.loading
                          ? _Coming(ink: ink)
                          : _NoSignal(ink: ink, onRetry: onRetry),
                    ),
                  ),
                ],
                if (fallback)
                  Text(
                    context.l10n.tapToReveal,
                    style: AppText.body(
                      size: 13,
                      weight: FontWeight.w500,
                      color: quietInk(ink, 0.6),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The shapes of a drawing and its answers, breathing while they come, as a
/// feed holds a post's place.
class _Coming extends StatefulWidget {
  const _Coming({required this.ink});

  final Color ink;

  @override
  State<_Coming> createState() => _ComingState();
}

class _ComingState extends State<_Coming> with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _breath.stop();
    } else if (!_breath.isAnimating) {
      _breath.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final BoxDecoration shape = BoxDecoration(
      color: widget.ink.withValues(alpha: 0.12),
      borderRadius: rounded(18),
    );
    return Semantics(
      key: const ValueKey('card-coming'),
      label: context.l10n.cardComing,
      child: FadeTransition(
        opacity: Tween<double>(
          begin: 0.45,
          end: 1,
        ).animate(CurvedAnimation(parent: _breath, curve: Curves.easeInOut)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 6, child: DecoratedBox(decoration: shape)),
            const Gap(10),
            Expanded(child: DecoratedBox(decoration: shape)),
            const Gap(10),
            Expanded(child: DecoratedBox(decoration: shape)),
          ],
        ),
      ),
    );
  }
}

/// No signal: what is missing, and the way to ask for it again.
class _NoSignal extends StatelessWidget {
  const _NoSignal({required this.ink, this.onRetry});

  final Color ink;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 250,
          child: Semantics(
            button: true,
            label: '${l.cardNoSignal}. ${l.tryAgain}',
            excludeSemantics: true,
            onTap: onRetry,
            child: GestureDetector(
              key: const ValueKey('card-retry'),
              behavior: HitTestBehavior.opaque,
              onTap: onRetry,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: ink,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.refresh_rounded,
                      size: 30,
                      color: inkOn(ink),
                    ),
                  ),
                  const Gap(16),
                  Text(
                    l.cardNoSignal,
                    textAlign: TextAlign.center,
                    style: AppText.body(
                      size: 17,
                      weight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                  const Gap(4),
                  BalancedText(
                    l.cardNoSignalLine,
                    textAlign: TextAlign.center,
                    style: AppText.body(
                      size: 14,
                      height: 1.3,
                      weight: FontWeight.w500,
                      color: quietInk(ink, 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
