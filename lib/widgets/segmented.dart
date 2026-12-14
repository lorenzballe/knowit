import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

/// The one segmented control: a choice of two to four, as iOS 26 sets one.
///
/// A thin wash of the page's ink for the track, no line round it; on it the
/// choice as a raised thumb — the page's own surface lifted on a soft
/// shadow in the light, a brighter wash in the dark — that slides to the
/// segment picked. The words are Figtree semibold, the chosen full ink, the
/// rest muted. A tap on a new segment ticks.
class AppSegmented extends StatelessWidget {
  const AppSegmented({
    super.key,
    required this.labels,
    required this.selected,
    required this.onPick,
    this.keyOf,
    this.semanticsKeyOf,
    this.height = 40,
    this.labelSize = 14,
  });

  final List<String> labels;
  final int selected;

  /// Null shows the choice and takes no tap.
  final ValueChanged<int>? onPick;

  /// A key for segment i's tap target, for tests.
  final Key? Function(int i)? keyOf;

  /// A key for segment i's semantics node, for tests.
  final Key? Function(int i, bool on)? semanticsKeyOf;

  final double height;
  final double labelSize;

  static const double _pad = 3;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final bool dark = p.isDark;
    final bool calm = MediaQuery.disableAnimationsOf(context);
    final Duration move = calm
        ? Duration.zero
        : const Duration(milliseconds: 260);
    final int n = labels.length;
    final int at = selected.clamp(0, n - 1);
    final double outer = height / 2;
    final double inner = outer - _pad;
    return Container(
      height: height,
      padding: const EdgeInsets.all(_pad),
      decoration: BoxDecoration(
        color: p.ink.withValues(alpha: dark ? 0.08 : 0.055),
        borderRadius: BorderRadius.circular(outer),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: move,
            curve: Curves.easeOutCubic,
            alignment: Alignment(n == 1 ? 0 : -1 + 2 * at / (n - 1), 0),
            child: FractionallySizedBox(
              widthFactor: 1 / n,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: dark
                      ? Color.lerp(p.surface, p.ink, 0.17)
                      : Color.lerp(p.surface, Colors.white, 0.85),
                  borderRadius: BorderRadius.circular(inner),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: dark ? 0.32 : 0.09),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: dark ? 0.2 : 0.04),
                      blurRadius: 1.5,
                      offset: const Offset(0, 0.5),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (int i = 0; i < n; i++)
                Expanded(
                  child: Semantics(
                    key: semanticsKeyOf?.call(i, i == at),
                    button: true,
                    selected: i == at,
                    enabled: onPick != null,
                    child: GestureDetector(
                      key: keyOf?.call(i),
                      behavior: HitTestBehavior.opaque,
                      onTap: onPick == null
                          ? null
                          : () {
                              if (i != at) HapticFeedback.selectionClick();
                              onPick!(i);
                            },
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: AnimatedDefaultTextStyle(
                              duration: move,
                              style: AppText.body(
                                size: labelSize,
                                weight: FontWeight.w600,
                                height: 1.1,
                                color: i == at
                                    ? p.ink
                                    : p.ink.withValues(alpha: 0.58),
                              ),
                              child: Text(labels[i], maxLines: 1),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
