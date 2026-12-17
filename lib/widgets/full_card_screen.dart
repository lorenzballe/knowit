/// A card of the day on the whole screen (`present: full`,
/// lib/remote/today_plan.dart): opened from its cover, the card grows to
/// the screen on its own colour, is answered and turned there as on the
/// deck, and goes back to the deck read once its back has been reached.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../models/place.dart';
import '../theme.dart';
import 'flip_card.dart';
import 'glass_round.dart';
import 'pill_card.dart';

/// Opens [pill] on the whole screen; true once it was read there (its back
/// reached), false when it was closed before.
Future<bool> openFullCard(
  BuildContext context, {
  required Pill pill,
  required Answer? Function(String id) answerFor,
  required void Function(
    String id,
    String response,
    int? confidence,
    String? reason,
  )
  onAnswer,
  bool isReview = false,
  bool isOwn = false,
  Place? home,
  bool Function(String id)? isSaved,
  void Function(Pill pill)? onSave,
  void Function(Pill pill)? onShare,
  bool Function(String id)? isLiked,
  void Function(Pill pill)? onLike,
}) async {
  final bool? read = await Navigator.of(context).push<bool>(
    PageRouteBuilder<bool>(
      opaque: false,
      transitionDuration: const Duration(milliseconds: 420),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, _, _) => FullCardScreen(
        pill: pill,
        answerFor: answerFor,
        onAnswer: onAnswer,
        isReview: isReview,
        isOwn: isOwn,
        home: home,
        isSaved: isSaved,
        onSave: onSave,
        onShare: onShare,
        isLiked: isLiked,
        onLike: onLike,
      ),
      transitionsBuilder: (_, animation, _, child) {
        final Animation<double> eased = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: eased,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.9, end: 1).animate(eased),
            child: child,
          ),
        );
      },
    ),
  );
  return read ?? false;
}

/// The card, on the whole screen.
class FullCardScreen extends StatefulWidget {
  const FullCardScreen({
    super.key,
    required this.pill,
    required this.answerFor,
    required this.onAnswer,
    this.isReview = false,
    this.isOwn = false,
    this.home,
    this.isSaved,
    this.onSave,
    this.onShare,
    this.isLiked,
    this.onLike,
  });

  final Pill pill;
  final Answer? Function(String id) answerFor;
  final void Function(
    String id,
    String response,
    int? confidence,
    String? reason,
  )
  onAnswer;
  final bool isReview;
  final bool isOwn;
  final Place? home;
  final bool Function(String id)? isSaved;
  final void Function(Pill pill)? onSave;
  final void Function(Pill pill)? onShare;
  final bool Function(String id)? isLiked;
  final void Function(Pill pill)? onLike;

  @override
  State<FullCardScreen> createState() => _FullCardScreenState();
}

class _FullCardScreenState extends State<FullCardScreen> {
  bool _flipped = false;
  bool _answeredHere = false;

  /// Whether the back has been reached once: the card is read.
  bool _read = false;

  Pill get pill => widget.pill;

  /// A tap on the card turns it, as on the deck: a card that asks turns
  /// once it is answered, never on a stray tap.
  void _tap() {
    final bool mustAnswer =
        widget.answerFor(pill.id) == null || widget.isReview;
    if (pill.asksSomething && mustAnswer && !_answeredHere) return;
    HapticFeedback.selectionClick();
    setState(() {
      _flipped = !_flipped;
      if (_flipped) _read = true;
    });
  }

  void _answer(String response, int? confidence, String? reason) {
    if (pill.isGraded && !pill.challenge.accepts(response)) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.mediumImpact();
    }
    widget.onAnswer(pill.id, response, confidence, reason);
    setState(() {
      _answeredHere = true;
      _flipped = true;
      _read = true;
    });
  }

  void _close() => Navigator.of(context).pop(_read);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Color ground = pill.color;
    final Color ink = pill.ink;
    final bool light =
        ThemeData.estimateBrightnessForColor(ground) == Brightness.light;
    final Answer? given = widget.answerFor(pill.id);
    final bool saved = widget.isSaved?.call(pill.id) ?? false;
    final bool liked = widget.isLiked?.call(pill.id) ?? false;
    final bool canAnswer = given == null || widget.isReview || _answeredHere;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: light ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
      child: PopScope<bool>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _close();
        },
        child: Material(
          key: ValueKey('full-card-${pill.id}'),
          color: ground,
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 12, 0),
                  child: SizedBox(
                    height: 44,
                    child: Row(
                      children: [
                        const Spacer(),
                        GlassRound(
                          symbol: GlassRound.close,
                          label: l.closeLabel,
                          onPressed: _close,
                          fallback: Semantics(
                            button: true,
                            label: l.closeLabel,
                            child: GestureDetector(
                              key: const ValueKey('full-card-close'),
                              behavior: HitTestBehavior.opaque,
                              onTap: _close,
                              child: SizedBox.square(
                                dimension: 44,
                                child: Center(
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: ink.withValues(alpha: 0.12),
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 19,
                                      color: ink,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
                    child: GestureDetector(
                      key: const ValueKey('full-card-face'),
                      behavior: HitTestBehavior.opaque,
                      onTap: _tap,
                      child: FlipCard(
                        showBack: _flipped,
                        front: PillCard(
                          pill: pill,
                          flipped: false,
                          isReview: widget.isReview,
                          isOwn: widget.isOwn,
                          home: widget.home,
                          given: given,
                          saved: saved,
                          onSave: widget.onSave == null
                              ? null
                              : () => setState(() => widget.onSave!(pill)),
                          liked: liked,
                          onLike: widget.onLike == null
                              ? null
                              : () => setState(() => widget.onLike!(pill)),
                          onShare: widget.onShare == null
                              ? null
                              : () => widget.onShare!(pill),
                          onAnswer: canAnswer ? _answer : null,
                        ),
                        back: PillCard(
                          pill: pill,
                          flipped: true,
                          isReview: widget.isReview,
                          isOwn: widget.isOwn,
                          home: widget.home,
                          given: given,
                          saved: saved,
                          onSave: widget.onSave == null
                              ? null
                              : () => setState(() => widget.onSave!(pill)),
                          liked: liked,
                          onLike: widget.onLike == null
                              ? null
                              : () => setState(() => widget.onLike!(pill)),
                          onShare: widget.onShare == null
                              ? null
                              : () => widget.onShare!(pill),
                        ),
                      ),
                    ),
                  ),
                ),
                // Read, the way back to the day, said: the card goes on.
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  child: _read
                      ? Padding(
                          key: const ValueKey('full-card-on'),
                          padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                          child: SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: FilledButton(
                              key: const ValueKey('full-card-continue'),
                              style: FilledButton.styleFrom(
                                backgroundColor: ink,
                                foregroundColor: ground,
                                shape: const StadiumBorder(),
                                textStyle: AppText.body(
                                  size: 16,
                                  weight: FontWeight.w700,
                                ),
                              ),
                              onPressed: _close,
                              child: Text(l.todayFullContinue),
                            ),
                          ),
                        )
                      : const SizedBox(height: 14),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
