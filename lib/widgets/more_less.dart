import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../theme.dart';

/// More or less like this, on the back of a card: two small marks beside
/// the save, faint until pressed. A press leans the subject's weight in the
/// mix (Tune your mix shows it), with a tap felt and a word said over the
/// marks for a moment: "More Space", "Less Space". Once answered, the card
/// keeps a quiet tick where the two were.
class MoreLessControl extends StatefulWidget {
  const MoreLessControl({
    super.key,
    required this.ink,
    required this.wash,
    required this.subject,
    required this.onPick,
  });

  final Color ink;
  final Color wash;

  /// The subject's name, as the card's head says it.
  final String subject;

  /// True for more.
  final ValueChanged<bool> onPick;

  /// The room the two take beside the save.
  static const double width = 72;

  @override
  State<MoreLessControl> createState() => _MoreLessControlState();
}

class _MoreLessControlState extends State<MoreLessControl> {
  bool? _picked;
  bool _saying = false;
  Timer? _t;

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  void _pick(bool more) {
    if (_picked != null) return;
    HapticFeedback.lightImpact();
    setState(() {
      _picked = more;
      _saying = true;
    });
    widget.onPick(more);
    _t = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _saying = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Color ink = widget.ink;
    Widget mark(bool more) => Semantics(
      button: true,
      label: more ? l.moreLikeThis : l.lessLikeThis,
      child: GestureDetector(
        key: ValueKey(more ? 'more-like-this' : 'less-like-this'),
        behavior: HitTestBehavior.opaque,
        onTap: () => _pick(more),
        child: SizedBox(
          width: 36,
          height: 44,
          child: Center(
            child: Icon(
              more ? Icons.add_circle_outline : Icons.remove_circle_outline,
              size: 17,
              color: ink.withValues(alpha: 0.42),
            ),
          ),
        ),
      ),
    );
    return SizedBox(
      width: MoreLessControl.width,
      height: 44,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: _picked == null
                ? Row(
                    key: const ValueKey('asking'),
                    mainAxisSize: MainAxisSize.min,
                    children: [mark(false), mark(true)],
                  )
                : Icon(
                    Icons.check_rounded,
                    key: const ValueKey('answered'),
                    size: 17,
                    color: ink.withValues(alpha: 0.5),
                  ),
          ),
          // The word, over the marks, for a moment.
          Positioned(
            bottom: 40,
            right: -40,
            left: -40,
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: _saying ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: AnimatedSlide(
                  offset: _saying ? Offset.zero : const Offset(0, 0.3),
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  child: Center(
                    child: Container(
                      key: const ValueKey('more-less-said'),
                      padding: margins(
                        context,
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      ),
                      decoration: BoxDecoration(
                        color: ink,
                        borderRadius: rounded(999),
                      ),
                      child: Text(
                        _picked == false
                            ? l.lessOfSubject(widget.subject)
                            : l.moreOfSubject(widget.subject),
                        maxLines: 1,
                        style: AppText.body(
                          size: 11.5,
                          weight: FontWeight.w600,
                          color: widget.wash,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
